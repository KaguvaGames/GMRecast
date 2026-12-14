// GMRecast: building navmeshes (solo, tiled, tile cache), rebuilding tiles, saving and loading.
// The pipeline is Recast's own (RecastDemo's Sample_SoloMesh / Sample_TileMesh / Sample_TempObstacles), driven by a
// BuildInput: a flattened copy of a geometry in Recast coordinates.
#include "GMRecast_internal.h"

#include <DetourCommon.h>
#include <fastlz.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>

namespace gmrecast
{
    double now_ms()
    {
        using namespace std::chrono;
        return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
    }

    // --------------------------------------------------------------------------------------------------------------
    // Tile cache helpers (as in RecastDemo)
    // --------------------------------------------------------------------------------------------------------------
    struct FastLZCompressor : dtTileCacheCompressor
    {
        int maxCompressedSize(const int bufferSize) override { return (int)((float)bufferSize * 1.05f) + 66; }
        dtStatus compress(const unsigned char* buffer, const int bufferSize, unsigned char* compressed,
                          const int /*maxCompressedSize*/, int* compressedSize) override
        {
            *compressedSize = fastlz_compress((const void*)buffer, bufferSize, compressed);
            return DT_SUCCESS;
        }
        dtStatus decompress(const unsigned char* compressed, const int compressedSize, unsigned char* buffer,
                            const int maxBufferSize, int* bufferSize) override
        {
            *bufferSize = fastlz_decompress(compressed, compressedSize, buffer, maxBufferSize);
            return *bufferSize <= 0 ? DT_FAILURE : DT_SUCCESS;
        }
    };

    struct LinearAllocator : dtTileCacheAlloc
    {
        unsigned char* buffer = nullptr;
        size_t capacity = 0, top = 0, high = 0;
        explicit LinearAllocator(size_t cap) { buffer = (unsigned char*)dtAlloc(cap, DT_ALLOC_PERM); capacity = buffer ? cap : 0; }
        ~LinearAllocator() override { dtFree(buffer); }
        void reset() override { high = std::max(high, top); top = 0; }
        void* alloc(const size_t size) override
        {
            // keep allocations aligned for the structs the tile cache builder puts here
            const size_t aligned = (size + 15) & ~(size_t)15;
            if (!buffer || top + aligned > capacity) return nullptr;
            unsigned char* mem = buffer + top;
            top += aligned;
            return mem;
        }
        void free(void* /*ptr*/) override {}
    };

    struct MeshProcess : dtTileCacheMeshProcess
    {
        NavMesh* owner = nullptr;
        void process(dtNavMeshCreateParams* params, unsigned char* polyAreas, unsigned short* polyFlags) override
        {
            for (int i = 0; i < params->polyCount; ++i)
            {
                const unsigned char a = polyAreas[i] < kMaxAreas ? polyAreas[i] : 1;
                polyFlags[i] = owner ? owner->area_flags[a] : 1;
            }
            if (owner && owner->links.count() > 0)
            {
                params->offMeshConVerts = owner->links.verts.data();
                params->offMeshConRad = owner->links.rad.data();
                params->offMeshConDir = owner->links.dir.data();
                params->offMeshConAreas = owner->links.areas.data();
                params->offMeshConFlags = owner->links.flags.data();
                params->offMeshConUserID = owner->links.ids.data();
                params->offMeshConCount = owner->links.count();
            }
        }
    };

    NavMesh::~NavMesh()
    {
        dtFreeNavMeshQuery(query);
        dtFreeTileCache(tc);
        dtFreeNavMesh(nav);
        delete talloc;
        delete tcomp;
        delete tproc;
    }

    // --------------------------------------------------------------------------------------------------------------
    // Build input
    // --------------------------------------------------------------------------------------------------------------
    std::shared_ptr<BuildInput> snapshot_geom(const Geom& g)
    {
        auto in = std::make_shared<BuildInput>();
        in->axes = g.axes;
        std::memcpy(in->area_flags, g.area_flags, sizeof(in->area_flags));
        bool first = true;
        for (const Part& p : g.parts)
        {
            if (!p.enabled) continue;
            if (p.kind == kPartTriangles)
            {
                const int base = (int)(in->verts.size() / 3);
                in->verts.insert(in->verts.end(), p.verts.begin(), p.verts.end());
                for (int t : p.tris) in->tris.push_back(base + t);
                in->tri_areas.insert(in->tri_areas.end(), p.tris.size() / 3, p.area);
                for (size_t i = 0; i + 2 < p.verts.size(); i += 3)
                {
                    const float* v = &p.verts[i];
                    if (first) { dtVcopy(in->bmin, v); dtVcopy(in->bmax, v); first = false; }
                    else { dtVmin(in->bmin, v); dtVmax(in->bmax, v); }
                }
            }
            else if (p.kind == kPartVolume)
            {
                Volume vol;
                vol.verts = p.poly;
                vol.hmin = p.hmin;
                vol.hmax = p.hmax;
                vol.area = p.area;
                in->volumes.push_back(std::move(vol));
            }
            else
            {
                Links& l = in->links;
                l.verts.insert(l.verts.end(), p.a, p.a + 3);
                l.verts.insert(l.verts.end(), p.b, p.b + 3);
                l.rad.push_back(p.radius);
                l.dir.push_back(p.bidir ? (unsigned char)DT_OFFMESH_CON_BIDIR : (unsigned char)0);
                l.areas.push_back(p.area);
                l.flags.push_back(p.flags);
                l.ids.push_back((unsigned int)p.id);
            }
        }
        return in;
    }

    void BuildInput::build_grid(float cell, const float* omin, const float* omax)
    {
        grid_cell = cell;
        grid_ox = omin[0];
        grid_oz = omin[2];
        grid_w = std::max(1, (int)std::ceil((omax[0] - omin[0]) / cell));
        grid_h = std::max(1, (int)std::ceil((omax[2] - omin[2]) / cell));
        grid.assign((size_t)grid_w * (size_t)grid_h, {});
        const int nt = (int)(tris.size() / 3);
        for (int t = 0; t < nt; ++t)
        {
            float mnx = 1e30f, mnz = 1e30f, mxx = -1e30f, mxz = -1e30f;
            for (int k = 0; k < 3; ++k)
            {
                const float* v = &verts[(size_t)tris[(size_t)t * 3 + k] * 3];
                mnx = std::min(mnx, v[0]); mxx = std::max(mxx, v[0]);
                mnz = std::min(mnz, v[2]); mxz = std::max(mxz, v[2]);
            }
            const int x0 = std::clamp((int)std::floor((mnx - grid_ox) / cell), 0, grid_w - 1);
            const int x1 = std::clamp((int)std::floor((mxx - grid_ox) / cell), 0, grid_w - 1);
            const int z0 = std::clamp((int)std::floor((mnz - grid_oz) / cell), 0, grid_h - 1);
            const int z1 = std::clamp((int)std::floor((mxz - grid_oz) / cell), 0, grid_h - 1);
            for (int z = z0; z <= z1; ++z)
                for (int x = x0; x <= x1; ++x) grid[(size_t)z * grid_w + x].push_back(t);
        }
    }

    void BuildInput::tris_in_rect(float minx, float minz, float maxx, float maxz, std::vector<int>& out,
                                  std::vector<int>& stamp, int& stamp_id) const
    {
        out.clear();
        if (grid.empty())
        {
            const int nt = (int)(tris.size() / 3);
            for (int t = 0; t < nt; ++t) out.push_back(t);
            return;
        }
        if (stamp.size() != tris.size() / 3) stamp.assign(tris.size() / 3, 0);
        ++stamp_id;
        const int x0 = std::clamp((int)std::floor((minx - grid_ox) / grid_cell), 0, grid_w - 1);
        const int x1 = std::clamp((int)std::floor((maxx - grid_ox) / grid_cell), 0, grid_w - 1);
        const int z0 = std::clamp((int)std::floor((minz - grid_oz) / grid_cell), 0, grid_h - 1);
        const int z1 = std::clamp((int)std::floor((maxz - grid_oz) / grid_cell), 0, grid_h - 1);
        for (int z = z0; z <= z1; ++z)
            for (int x = x0; x <= x1; ++x)
                for (int t : grid[(size_t)z * grid_w + x])
                    if (stamp[(size_t)t] != stamp_id) { stamp[(size_t)t] = stamp_id; out.push_back(t); }
    }

    // --------------------------------------------------------------------------------------------------------------
    // Rasterization shared by every kind of build
    // --------------------------------------------------------------------------------------------------------------
    namespace
    {
        struct Ctx : rcContext
        {
            Ctx() : rcContext(false) {}
        };

        rcConfig make_config(const BuildParams& p)
        {
            rcConfig cfg{};
            cfg.cs = p.cs;
            cfg.ch = p.ch;
            cfg.walkableSlopeAngle = p.agent_slope;
            cfg.walkableHeight = std::max(3, (int)std::ceil(p.agent_height / p.ch));
            cfg.walkableClimb = std::max(0, (int)std::floor(p.agent_climb / p.ch));
            cfg.walkableRadius = std::max(0, (int)std::ceil(p.agent_radius / p.cs));
            cfg.maxEdgeLen = (int)(p.edge_max_len / p.cs);
            cfg.maxSimplificationError = p.edge_max_error;
            cfg.minRegionArea = (int)(p.region_min * p.region_min);
            cfg.mergeRegionArea = (int)(p.region_merge * p.region_merge);
            cfg.maxVertsPerPoly = p.verts_per_poly;
            cfg.detailSampleDist = p.detail_sample_dist < 0.9f * p.cs ? 0 : p.detail_sample_dist;
            cfg.detailSampleMaxError = p.detail_sample_max_error;
            dtVcopy(cfg.bmin, p.bmin);
            dtVcopy(cfg.bmax, p.bmax);
            return cfg;
        }

        // Our own walkable marking: the part's area for triangles facing up within the slope (both faces when
        // two_sided), 0 for the rest
        int mark_walkable(const BuildInput& in, const std::vector<int>& tri_ids, float slope_deg, bool two_sided,
                          std::vector<int>& tris_out, std::vector<unsigned char>& areas_out)
        {
            const float thr = std::cos(slope_deg / 180.0f * RC_PI);
            tris_out.resize(tri_ids.size() * 3);
            areas_out.resize(tri_ids.size());
            int walkable = 0;
            for (size_t i = 0; i < tri_ids.size(); ++i)
            {
                const int t = tri_ids[i];
                const int* src = &in.tris[(size_t)t * 3];
                tris_out[i * 3] = src[0];
                tris_out[i * 3 + 1] = src[1];
                tris_out[i * 3 + 2] = src[2];
                const float* v0 = &in.verts[(size_t)src[0] * 3];
                const float* v1 = &in.verts[(size_t)src[1] * 3];
                const float* v2 = &in.verts[(size_t)src[2] * 3];
                float e0[3], e1[3], n[3];
                dtVsub(e0, v1, v0);
                dtVsub(e1, v2, v0);
                dtVcross(n, e0, e1);
                const float len = dtVlen(n);
                unsigned char area = 0;
                if (len > 1e-12f)
                {
                    float ny = n[1] / len;
                    if (two_sided) ny = std::fabs(ny);
                    if (ny > thr) area = in.tri_areas[(size_t)t];
                }
                areas_out[i] = area;
                if (area) ++walkable;
            }
            return walkable;
        }

        struct HfDeleter
        {
            void operator()(rcHeightfield* p) const { rcFreeHeightField(p); }
            void operator()(rcCompactHeightfield* p) const { rcFreeCompactHeightfield(p); }
            void operator()(rcContourSet* p) const { rcFreeContourSet(p); }
            void operator()(rcPolyMesh* p) const { rcFreePolyMesh(p); }
            void operator()(rcPolyMeshDetail* p) const { rcFreePolyMeshDetail(p); }
            void operator()(rcHeightfieldLayerSet* p) const { rcFreeHeightfieldLayerSet(p); }
        };

        struct Scratch
        {
            std::vector<int> ids, tris, stamp;
            std::vector<unsigned char> areas;
            int stamp_id = 0;
            int input_tris = 0, walkable_tris = 0;
        };

        // Rasterizes the input inside cfg's bounds into a compact heightfield (eroded, volumes marked).
        // Returns nullptr when there is nothing walkable (not an error) or on failure (err set)
        std::unique_ptr<rcCompactHeightfield, HfDeleter> rasterize(Ctx& ctx, const BuildInput& in, const BuildParams& p,
                                                                   rcConfig& cfg, Scratch& s, std::int32_t& err)
        {
            err = kOk;
            std::unique_ptr<rcHeightfield, HfDeleter> hf(rcAllocHeightfield());
            if (!hf) { err = fail(kOutOfMemory, "out of memory (heightfield)"); return nullptr; }
            if (!rcCreateHeightfield(&ctx, *hf, cfg.width, cfg.height, cfg.bmin, cfg.bmax, cfg.cs, cfg.ch))
            {
                err = fail(kOutOfMemory, "could not create the heightfield (" + std::to_string(cfg.width) + " x " +
                                             std::to_string(cfg.height) + " cells): use a bigger cell_size or tiles");
                return nullptr;
            }
            in.tris_in_rect(cfg.bmin[0], cfg.bmin[2], cfg.bmax[0], cfg.bmax[2], s.ids, s.stamp, s.stamp_id);
            if (s.ids.empty()) return nullptr;
            s.input_tris += (int)s.ids.size();
            s.walkable_tris += mark_walkable(in, s.ids, p.agent_slope, p.two_sided != 0, s.tris, s.areas);
            if (!rcRasterizeTriangles(&ctx, in.verts.data(), (int)(in.verts.size() / 3), s.tris.data(), s.areas.data(),
                                      (int)s.ids.size(), *hf, cfg.walkableClimb))
            {
                err = fail(kBuildFailed, "could not rasterize the triangles");
                return nullptr;
            }
            if (p.filter_low_hanging) rcFilterLowHangingWalkableObstacles(&ctx, cfg.walkableClimb, *hf);
            if (p.filter_ledge) rcFilterLedgeSpans(&ctx, cfg.walkableHeight, cfg.walkableClimb, *hf);
            if (p.filter_low_height) rcFilterWalkableLowHeightSpans(&ctx, cfg.walkableHeight, *hf);

            std::unique_ptr<rcCompactHeightfield, HfDeleter> chf(rcAllocCompactHeightfield());
            if (!chf) { err = fail(kOutOfMemory, "out of memory (compact heightfield)"); return nullptr; }
            if (!rcBuildCompactHeightfield(&ctx, cfg.walkableHeight, cfg.walkableClimb, *hf, *chf))
            {
                err = fail(kBuildFailed, "could not build the compact heightfield");
                return nullptr;
            }
            hf.reset();
            if (!rcErodeWalkableArea(&ctx, cfg.walkableRadius, *chf))
            {
                err = fail(kBuildFailed, "could not erode the walkable area");
                return nullptr;
            }
            for (const Volume& v : in.volumes)
                rcMarkConvexPolyArea(&ctx, v.verts.data(), (int)(v.verts.size() / 3), v.hmin, v.hmax, v.area, *chf);
            return chf;
        }

        // Builds Detour tile data for one tile (or the solo mesh). Returns true with data == nullptr when the tile
        // is empty; false on failure (err set)
        bool build_tile_data(const BuildInput& in, const NavMesh& nm, int tx, int ty, Scratch& s, unsigned char** data,
                             int* size, std::int32_t& err)
        {
            *data = nullptr;
            *size = 0;
            err = kOk;
            const BuildParams& p = nm.p;
            Ctx ctx;
            rcConfig cfg = make_config(p);
            if (p.kind == kSolo)
            {
                rcCalcGridSize(cfg.bmin, cfg.bmax, cfg.cs, &cfg.width, &cfg.height);
            }
            else
            {
                const float tcs = (float)p.tile_size * p.cs;
                cfg.tileSize = p.tile_size;
                cfg.borderSize = cfg.walkableRadius + 3;
                cfg.width = cfg.tileSize + cfg.borderSize * 2;
                cfg.height = cfg.tileSize + cfg.borderSize * 2;
                cfg.bmin[0] = p.bmin[0] + (float)tx * tcs;
                cfg.bmin[2] = p.bmin[2] + (float)ty * tcs;
                cfg.bmax[0] = p.bmin[0] + (float)(tx + 1) * tcs;
                cfg.bmax[2] = p.bmin[2] + (float)(ty + 1) * tcs;
                cfg.bmin[0] -= (float)cfg.borderSize * cfg.cs;
                cfg.bmin[2] -= (float)cfg.borderSize * cfg.cs;
                cfg.bmax[0] += (float)cfg.borderSize * cfg.cs;
                cfg.bmax[2] += (float)cfg.borderSize * cfg.cs;
            }
            auto chf = rasterize(ctx, in, p, cfg, s, err);
            if (!chf) return err == kOk;

            if (p.partition == 1)
            {
                if (!rcBuildRegionsMonotone(&ctx, *chf, cfg.borderSize, cfg.minRegionArea, cfg.mergeRegionArea))
                { err = fail(kBuildFailed, "could not build monotone regions"); return false; }
            }
            else if (p.partition == 2)
            {
                if (!rcBuildLayerRegions(&ctx, *chf, cfg.borderSize, cfg.minRegionArea))
                { err = fail(kBuildFailed, "could not build layer regions"); return false; }
            }
            else
            {
                if (!rcBuildDistanceField(&ctx, *chf)) { err = fail(kBuildFailed, "could not build the distance field"); return false; }
                if (!rcBuildRegions(&ctx, *chf, cfg.borderSize, cfg.minRegionArea, cfg.mergeRegionArea))
                { err = fail(kBuildFailed, "could not build watershed regions"); return false; }
            }

            std::unique_ptr<rcContourSet, HfDeleter> cset(rcAllocContourSet());
            if (!cset) { err = fail(kOutOfMemory, "out of memory (contours)"); return false; }
            if (!rcBuildContours(&ctx, *chf, cfg.maxSimplificationError, cfg.maxEdgeLen, *cset))
            { err = fail(kBuildFailed, "could not build contours"); return false; }
            if (cset->nconts == 0) return true;

            std::unique_ptr<rcPolyMesh, HfDeleter> pmesh(rcAllocPolyMesh());
            if (!pmesh) { err = fail(kOutOfMemory, "out of memory (poly mesh)"); return false; }
            if (!rcBuildPolyMesh(&ctx, *cset, cfg.maxVertsPerPoly, *pmesh))
            { err = fail(kBuildFailed, "could not triangulate the contours"); return false; }
            std::unique_ptr<rcPolyMeshDetail, HfDeleter> dmesh(rcAllocPolyMeshDetail());
            if (!dmesh) { err = fail(kOutOfMemory, "out of memory (detail mesh)"); return false; }
            if (!rcBuildPolyMeshDetail(&ctx, *pmesh, *chf, cfg.detailSampleDist, cfg.detailSampleMaxError, *dmesh))
            { err = fail(kBuildFailed, "could not build the detail mesh"); return false; }
            chf.reset();
            cset.reset();
            if (pmesh->npolys == 0) return true;
            if (pmesh->nverts >= 0xffff)
            { err = fail(kBuildFailed, "too many vertices in one tile (" + std::to_string(pmesh->nverts) + "): use smaller tiles"); return false; }

            for (int i = 0; i < pmesh->npolys; ++i)
            {
                unsigned char a = pmesh->areas[i];
                if (a >= kMaxAreas) a = pmesh->areas[i] = 1;
                pmesh->flags[i] = nm.area_flags[a];
            }
            dtNavMeshCreateParams params{};
            params.verts = pmesh->verts;
            params.vertCount = pmesh->nverts;
            params.polys = pmesh->polys;
            params.polyAreas = pmesh->areas;
            params.polyFlags = pmesh->flags;
            params.polyCount = pmesh->npolys;
            params.nvp = pmesh->nvp;
            params.detailMeshes = dmesh->meshes;
            params.detailVerts = dmesh->verts;
            params.detailVertsCount = dmesh->nverts;
            params.detailTris = dmesh->tris;
            params.detailTriCount = dmesh->ntris;
            if (in.links.count() > 0)
            {
                params.offMeshConVerts = in.links.verts.data();
                params.offMeshConRad = in.links.rad.data();
                params.offMeshConDir = in.links.dir.data();
                params.offMeshConAreas = in.links.areas.data();
                params.offMeshConFlags = in.links.flags.data();
                params.offMeshConUserID = in.links.ids.data();
                params.offMeshConCount = in.links.count();
            }
            params.walkableHeight = p.agent_height;
            params.walkableRadius = p.agent_radius;
            params.walkableClimb = p.agent_climb;
            params.tileX = tx;
            params.tileY = ty;
            params.tileLayer = 0;
            rcVcopy(params.bmin, pmesh->bmin);
            rcVcopy(params.bmax, pmesh->bmax);
            params.cs = cfg.cs;
            params.ch = cfg.ch;
            params.buildBvTree = true;
            if (!dtCreateNavMeshData(&params, data, size))
            { err = fail(kBuildFailed, "could not create the Detour tile data"); return false; }
            return true;
        }

        struct TileCacheData
        {
            unsigned char* data = nullptr;
            int size = 0;
        };

        // Rasterizes one tile column into compressed tile cache layers
        bool build_tile_layers(const BuildInput& in, const NavMesh& nm, int tx, int ty, Scratch& s,
                               std::vector<TileCacheData>& out, std::int32_t& err)
        {
            out.clear();
            err = kOk;
            const BuildParams& p = nm.p;
            Ctx ctx;
            rcConfig cfg = make_config(p);
            const float tcs = (float)p.tile_size * p.cs;
            cfg.tileSize = p.tile_size;
            cfg.borderSize = cfg.walkableRadius + 3;
            cfg.width = cfg.tileSize + cfg.borderSize * 2;
            cfg.height = cfg.tileSize + cfg.borderSize * 2;
            cfg.bmin[0] = p.bmin[0] + (float)tx * tcs - (float)cfg.borderSize * cfg.cs;
            cfg.bmin[2] = p.bmin[2] + (float)ty * tcs - (float)cfg.borderSize * cfg.cs;
            cfg.bmax[0] = p.bmin[0] + (float)(tx + 1) * tcs + (float)cfg.borderSize * cfg.cs;
            cfg.bmax[2] = p.bmin[2] + (float)(ty + 1) * tcs + (float)cfg.borderSize * cfg.cs;
            auto chf = rasterize(ctx, in, p, cfg, s, err);
            if (!chf) return err == kOk;

            std::unique_ptr<rcHeightfieldLayerSet, HfDeleter> lset(rcAllocHeightfieldLayerSet());
            if (!lset) { err = fail(kOutOfMemory, "out of memory (layers)"); return false; }
            if (!rcBuildHeightfieldLayers(&ctx, *chf, cfg.borderSize, cfg.walkableHeight, *lset))
            { err = fail(kBuildFailed, "could not build heightfield layers"); return false; }

            FastLZCompressor comp;
            const int n = std::min(lset->nlayers, std::max(1, p.max_layers));
            for (int i = 0; i < n; ++i)
            {
                const rcHeightfieldLayer* layer = &lset->layers[i];
                dtTileCacheLayerHeader header{};
                header.magic = DT_TILECACHE_MAGIC;
                header.version = DT_TILECACHE_VERSION;
                header.tx = tx;
                header.ty = ty;
                header.tlayer = i;
                dtVcopy(header.bmin, layer->bmin);
                dtVcopy(header.bmax, layer->bmax);
                header.width = (unsigned char)layer->width;
                header.height = (unsigned char)layer->height;
                header.minx = (unsigned char)layer->minx;
                header.maxx = (unsigned char)layer->maxx;
                header.miny = (unsigned char)layer->miny;
                header.maxy = (unsigned char)layer->maxy;
                header.hmin = (unsigned short)layer->hmin;
                header.hmax = (unsigned short)layer->hmax;
                TileCacheData t;
                if (dtStatusFailed(dtBuildTileCacheLayer(&comp, &header, layer->heights, layer->areas, layer->cons,
                                                         &t.data, &t.size)))
                {
                    for (auto& o : out) dtFree(o.data);
                    out.clear();
                    err = fail(kBuildFailed, "could not compress a tile cache layer");
                    return false;
                }
                out.push_back(t);
            }
            return true;
        }

        int ilog2(unsigned int v)
        {
            int r = 0;
            while (v > 1) { v >>= 1; ++r; }
            return r;
        }
        unsigned int next_pow2(unsigned int v)
        {
            unsigned int r = 1;
            while (r < v && r < 0x80000000u) r <<= 1;
            return r;
        }

        bool init_tiled(NavMesh& nm, std::int32_t& err)
        {
            const BuildParams& p = nm.p;
            const int layers = p.kind == kObstacles ? std::max(1, p.max_layers) : 1;
            const unsigned int want = (unsigned int)std::max(1, p.tw * p.th * layers);
            int tile_bits = std::min(ilog2(next_pow2(want)), 14);
            const int poly_bits = 22 - tile_bits;
            dtNavMeshParams params{};
            dtVcopy(params.orig, p.bmin);
            params.tileWidth = (float)p.tile_size * p.cs;
            params.tileHeight = (float)p.tile_size * p.cs;
            params.maxTiles = 1 << tile_bits;
            params.maxPolys = 1 << poly_bits;
            nm.nav = dtAllocNavMesh();
            if (!nm.nav) { err = fail(kOutOfMemory, "out of memory (navmesh)"); return false; }
            if (dtStatusFailed(nm.nav->init(&params)))
            { err = fail(kBuildFailed, "could not init the tiled navmesh"); return false; }
            if (p.kind == kObstacles)
            {
                dtTileCacheParams tcp{};
                dtVcopy(tcp.orig, p.bmin);
                tcp.cs = p.cs;
                tcp.ch = p.ch;
                tcp.width = p.tile_size;
                tcp.height = p.tile_size;
                tcp.walkableHeight = p.agent_height;
                tcp.walkableRadius = p.agent_radius;
                tcp.walkableClimb = p.agent_climb;
                tcp.maxSimplificationError = p.edge_max_error;
                tcp.maxTiles = (int)std::min<unsigned int>(next_pow2(want), 1u << 16);
                tcp.maxObstacles = p.max_obstacles;
                nm.talloc = new LinearAllocator(32000);
                nm.tcomp = new FastLZCompressor;
                nm.tproc = new MeshProcess;
                nm.tproc->owner = &nm;
                nm.tc = dtAllocTileCache();
                if (!nm.tc || !nm.talloc->buffer) { err = fail(kOutOfMemory, "out of memory (tile cache)"); return false; }
                if (dtStatusFailed(nm.tc->init(&tcp, nm.talloc, nm.tcomp, nm.tproc)))
                { err = fail(kBuildFailed, "could not init the tile cache"); return false; }
            }
            return true;
        }

        bool init_query(NavMesh& nm, std::int32_t& err)
        {
            nm.query = dtAllocNavMeshQuery();
            if (!nm.query) { err = fail(kOutOfMemory, "out of memory (query)"); return false; }
            if (dtStatusFailed(nm.query->init(nm.nav, nm.p.max_nodes)))
            { err = fail(kBuildFailed, "could not init the navmesh query"); return false; }
            nm.ext[0] = nm.ext[2] = nm.p.agent_radius * 4.0f;
            nm.ext[1] = nm.p.agent_height * 2.0f;
            return true;
        }

        // Tile cache allocations grow with the tile size: the RecastDemo default 32000 is too small for big tiles
        void ensure_allocator(NavMesh& nm)
        {
            const size_t need = (size_t)nm.p.tile_size * (size_t)nm.p.tile_size * 64 + 32000;
            if (nm.talloc && nm.talloc->capacity < need)
            {
                dtFree(nm.talloc->buffer);
                nm.talloc->buffer = (unsigned char*)dtAlloc(need, DT_ALLOC_PERM);
                nm.talloc->capacity = nm.talloc->buffer ? need : 0;
                nm.talloc->top = 0;
            }
        }
    }

    // --------------------------------------------------------------------------------------------------------------
    // Build
    // --------------------------------------------------------------------------------------------------------------
    std::shared_ptr<NavMesh> build_navmesh(const BuildInput& in, const BuildParams& bp, const std::atomic<bool>* cancel)
    {
        const double t0 = now_ms();
        auto nm = std::make_shared<NavMesh>();
        nm->p = bp;
        std::memcpy(nm->area_flags, in.area_flags, sizeof(nm->area_flags));
        nm->links = in.links;
        BuildParams& p = nm->p;
        std::int32_t err = kOk;
        Scratch s;

        if (p.kind == kSolo)
        {
            unsigned char* data = nullptr;
            int size = 0;
            if (!build_tile_data(in, *nm, 0, 0, s, &data, &size, err)) return nullptr;
            if (!data)
            {
                fail(kBuildFailed, s.walkable_tris == 0
                                       ? "nothing walkable: no triangle faces up within agent_max_slope (check the "
                                         "axes, the winding or set two_sided)"
                                       : "nothing walkable left after filtering (agent_radius / agent_height / "
                                         "region_min_size too big for the level?)");
                return nullptr;
            }
            nm->nav = dtAllocNavMesh();
            if (!nm->nav) { dtFree(data); fail(kOutOfMemory, "out of memory (navmesh)"); return nullptr; }
            if (dtStatusFailed(nm->nav->init(data, size, DT_TILE_FREE_DATA)))
            {
                dtFree(data);
                fail(kBuildFailed, "could not init the navmesh");
                return nullptr;
            }
            p.tw = p.th = 1;
        }
        else
        {
            if (!init_tiled(*nm, err)) return nullptr;
            ensure_allocator(*nm);
            BuildInput& gin = const_cast<BuildInput&>(in);
            if (gin.grid.empty()) gin.build_grid((float)p.tile_size * p.cs, p.bmin, p.bmax);
            int tiles = 0;
            for (int ty = 0; ty < p.th; ++ty)
            {
                for (int tx = 0; tx < p.tw; ++tx)
                {
                    if (cancel && cancel->load()) { fail(kFailed, "cancelled"); return nullptr; }
                    if (p.kind == kObstacles)
                    {
                        std::vector<TileCacheData> layers;
                        if (!build_tile_layers(in, *nm, tx, ty, s, layers, err)) return nullptr;
                        for (auto& l : layers)
                        {
                            if (dtStatusFailed(nm->tc->addTile(l.data, l.size, DT_COMPRESSEDTILE_FREE_DATA, nullptr)))
                            {
                                dtFree(l.data);
                                continue;
                            }
                        }
                        if (!layers.empty())
                        {
                            nm->tc->buildNavMeshTilesAt(tx, ty, nm->nav);
                            ++tiles;
                        }
                    }
                    else
                    {
                        unsigned char* data = nullptr;
                        int size = 0;
                        if (!build_tile_data(in, *nm, tx, ty, s, &data, &size, err)) return nullptr;
                        if (!data) continue;
                        if (dtStatusFailed(nm->nav->addTile(data, size, DT_TILE_FREE_DATA, 0, nullptr)))
                        {
                            dtFree(data);
                            fail(kLimitReached, "could not add a tile (too many tiles or polygons)");
                            return nullptr;
                        }
                        ++tiles;
                    }
                }
            }
            if (tiles == 0)
            {
                fail(kBuildFailed, s.walkable_tris == 0
                                       ? "nothing walkable: no triangle faces up within agent_max_slope (check the "
                                         "axes, the winding or set two_sided)"
                                       : "nothing walkable left after filtering (agent_radius / agent_height / "
                                         "region_min_size too big for the level?)");
                return nullptr;
            }
        }
        if (!init_query(*nm, err)) return nullptr;
        nm->input_tris = s.input_tris;
        nm->walkable_tris = s.walkable_tris;
        nm->build_ms = now_ms() - t0;
        return nm;
    }

    std::int32_t remove_tile(NavMesh& nm, int tx, int ty)
    {
        if (nm.p.kind == kSolo) return fail(kNotSupported, "a solo navmesh has no tiles to remove (build with tile_size > 0)");
        if (tx < 0 || ty < 0 || tx >= nm.p.tw || ty >= nm.p.th) return fail(kInvalidArgument, "tile out of the grid");
        if (nm.tc)
        {
            dtCompressedTileRef refs[64];
            const int n = nm.tc->getTilesAt(tx, ty, refs, 64);
            for (int i = 0; i < n; ++i) nm.tc->removeTile(refs[i], nullptr, nullptr);
        }
        const dtMeshTile* tiles[64];
        const int n = nm.nav->getTilesAt(tx, ty, tiles, 64);
        for (int i = 0; i < n; ++i) nm.nav->removeTile(nm.nav->getTileRef(tiles[i]), nullptr, nullptr);
        set_ok();
        return kOk;
    }

    std::int32_t rebuild_tile(NavMesh& nm, const BuildInput& in, int tx, int ty)
    {
        if (nm.p.kind == kSolo) return fail(kNotSupported, "a solo navmesh cannot rebuild tiles (build with tile_size > 0)");
        if (tx < 0 || ty < 0 || tx >= nm.p.tw || ty >= nm.p.th) return fail(kInvalidArgument, "tile out of the grid");
        const double t0 = now_ms();
        std::memcpy(nm.area_flags, in.area_flags, sizeof(nm.area_flags));
        nm.links = in.links;
        BuildInput& gin = const_cast<BuildInput&>(in);
        if (gin.grid.empty()) gin.build_grid((float)nm.p.tile_size * nm.p.cs, nm.p.bmin, nm.p.bmax);
        Scratch s;
        std::int32_t err = kOk;
        if (nm.p.kind == kObstacles)
        {
            std::vector<TileCacheData> layers;
            if (!build_tile_layers(in, nm, tx, ty, s, layers, err)) return err;
            remove_tile(nm, tx, ty);
            for (auto& l : layers)
                if (dtStatusFailed(nm.tc->addTile(l.data, l.size, DT_COMPRESSEDTILE_FREE_DATA, nullptr))) dtFree(l.data);
            if (!layers.empty() && dtStatusFailed(nm.tc->buildNavMeshTilesAt(tx, ty, nm.nav)))
                return fail(kBuildFailed, "could not build the tile from its layers");
        }
        else
        {
            unsigned char* data = nullptr;
            int size = 0;
            if (!build_tile_data(in, nm, tx, ty, s, &data, &size, err)) return err;
            remove_tile(nm, tx, ty);
            if (data && dtStatusFailed(nm.nav->addTile(data, size, DT_TILE_FREE_DATA, 0, nullptr)))
            {
                dtFree(data);
                return fail(kLimitReached, "could not add the tile (too many polygons for the tile grid)");
            }
        }
        nm.input_tris = s.input_tris;
        nm.walkable_tris = s.walkable_tris;
        nm.build_ms = now_ms() - t0;
        set_ok();
        return kOk;
    }

    // --------------------------------------------------------------------------------------------------------------
    // Save / load
    //   header: "GMRN" u32 version, BuildParams, area flags, query extents, links, then
    //   solo/tiled: dtNavMeshParams, tile count, per tile: u32 ref, i32 size, data (padded to 4)
    //   obstacles:  tile count, per compressed tile: i32 size, data (padded to 4)
    // --------------------------------------------------------------------------------------------------------------
    namespace
    {
        constexpr std::uint32_t kMagic = 0x4E524D47; // "GMRN"
        constexpr std::uint32_t kVersion = 1;

        struct Writer
        {
            unsigned char* out;
            size_t cap, pos = 0;
            bool ok = true;
            void raw(const void* p, size_t n)
            {
                if (out)
                {
                    if (pos + n > cap) { ok = false; return; }
                    std::memcpy(out + pos, p, n);
                }
                pos += n;
            }
            template <class T> void put(const T& v) { raw(&v, sizeof(T)); }
            void pad()
            {
                static const unsigned char z[4]{};
                raw(z, (4 - (pos & 3)) & 3);
            }
        };

        struct Reader
        {
            const unsigned char* in;
            size_t size, pos = 0;
            bool ok = true;
            bool raw(void* p, size_t n)
            {
                if (!ok || pos + n > size) { ok = false; return false; }
                std::memcpy(p, in + pos, n);
                pos += n;
                return true;
            }
            template <class T> bool get(T& v) { return raw(&v, sizeof(T)); }
            void pad() { pos += (4 - (pos & 3)) & 3; }
        };

        size_t write_all(const NavMesh& nm, Writer& w)
        {
            w.put(kMagic);
            w.put(kVersion);
            w.put(nm.p);
            w.raw(nm.area_flags, sizeof(nm.area_flags));
            w.raw(nm.ext, sizeof(nm.ext));
            const std::int32_t nl = nm.links.count();
            w.put(nl);
            if (nl > 0)
            {
                w.raw(nm.links.verts.data(), sizeof(float) * 6 * (size_t)nl);
                w.raw(nm.links.rad.data(), sizeof(float) * (size_t)nl);
                w.raw(nm.links.dir.data(), (size_t)nl);
                w.raw(nm.links.areas.data(), (size_t)nl);
                w.pad();
                w.raw(nm.links.flags.data(), sizeof(unsigned short) * (size_t)nl);
                w.pad();
                w.raw(nm.links.ids.data(), sizeof(unsigned int) * (size_t)nl);
            }
            if (nm.p.kind == kObstacles)
            {
                std::int32_t count = 0;
                for (int i = 0; i < nm.tc->getTileCount(); ++i)
                {
                    const dtCompressedTile* t = nm.tc->getTile(i);
                    if (t && t->header && t->dataSize) ++count;
                }
                w.put(count);
                for (int i = 0; i < nm.tc->getTileCount(); ++i)
                {
                    const dtCompressedTile* t = nm.tc->getTile(i);
                    if (!t || !t->header || !t->dataSize) continue;
                    const std::int32_t sz = t->dataSize;
                    w.put(sz);
                    w.raw(t->data, (size_t)sz);
                    w.pad();
                }
                // the obstacles (not part of the compressed tiles): type + 8 floats each, re-added on load
                std::int32_t nobs = 0;
                for (int i = 0; i < nm.tc->getObstacleCount(); ++i)
                {
                    const dtTileCacheObstacle* ob = nm.tc->getObstacle(i);
                    if (ob->state == DT_OBSTACLE_PROCESSING || ob->state == DT_OBSTACLE_PROCESSED) ++nobs;
                }
                w.put(nobs);
                for (int i = 0; i < nm.tc->getObstacleCount(); ++i)
                {
                    const dtTileCacheObstacle* ob = nm.tc->getObstacle(i);
                    if (ob->state != DT_OBSTACLE_PROCESSING && ob->state != DT_OBSTACLE_PROCESSED) continue;
                    float v[8] = {0, 0, 0, 0, 0, 0, 0, 0};
                    switch (ob->type)
                    {
                    case DT_OBSTACLE_CYLINDER:
                        dtVcopy(v, ob->cylinder.pos); v[3] = ob->cylinder.radius; v[4] = ob->cylinder.height; break;
                    case DT_OBSTACLE_BOX:
                        dtVcopy(v, ob->box.bmin); dtVcopy(v + 3, ob->box.bmax); break;
                    case DT_OBSTACLE_ORIENTED_BOX:
                        dtVcopy(v, ob->orientedBox.center); dtVcopy(v + 3, ob->orientedBox.halfExtents);
                        v[6] = ob->orientedBox.rotAux[0]; v[7] = ob->orientedBox.rotAux[1]; break;
                    }
                    const std::int32_t type = ob->type;
                    w.put(type);
                    w.raw(v, sizeof(v));
                }
            }
            else
            {
                const dtNavMeshParams* np = nm.nav->getParams();
                w.put(*np);
                std::int32_t count = 0;
                const dtNavMesh* nav = nm.nav;
                for (int i = 0; i < nav->getMaxTiles(); ++i)
                {
                    const dtMeshTile* t = nav->getTile(i);
                    if (t && t->header && t->dataSize) ++count;
                }
                w.put(count);
                for (int i = 0; i < nav->getMaxTiles(); ++i)
                {
                    const dtMeshTile* t = nav->getTile(i);
                    if (!t || !t->header || !t->dataSize) continue;
                    const std::uint32_t ref = (std::uint32_t)nav->getTileRef(t);
                    const std::int32_t sz = t->dataSize;
                    w.put(ref);
                    w.put(sz);
                    w.raw(t->data, (size_t)sz);
                    w.pad();
                }
            }
            return w.pos;
        }
    }

    std::int32_t save_size(const NavMesh& nm)
    {
        Writer w{nullptr, 0};
        const size_t n = write_all(nm, w);
        if (n > 0x7fffffff) return fail(kOutOfMemory, "navmesh too big to save");
        return (std::int32_t)n;
    }

    std::int32_t save_navmesh(const NavMesh& nm, unsigned char* out, std::size_t cap)
    {
        Writer w{out, cap};
        const size_t n = write_all(nm, w);
        if (!w.ok) return fail(kBufferTooSmall, "buffer too small: the navmesh needs " + std::to_string(n) + " bytes");
        set_ok();
        return (std::int32_t)n;
    }

    std::shared_ptr<NavMesh> load_navmesh(const unsigned char* data, std::size_t size)
    {
        Reader r{data, size};
        std::uint32_t magic = 0, version = 0;
        r.get(magic);
        r.get(version);
        if (!r.ok || magic != kMagic) { fail(kInvalidData, "not a GMRecast navmesh"); return nullptr; }
        if (version != kVersion) { fail(kInvalidData, "navmesh saved by another GMRecast version (" + std::to_string(version) + ")"); return nullptr; }
        auto nm = std::make_shared<NavMesh>();
        r.get(nm->p);
        r.raw(nm->area_flags, sizeof(nm->area_flags));
        r.raw(nm->ext, sizeof(nm->ext));
        std::int32_t nl = 0;
        r.get(nl);
        const BuildParams& p = nm->p;
        if (!r.ok || nl < 0 || nl > 1000000 || p.kind < kSolo || p.kind > kObstacles || !valid_axes(p.axes) || p.cs <= 0 ||
            p.ch <= 0 || p.max_nodes <= 0 || p.max_nodes > 65535 || p.tw <= 0 || p.th <= 0 || p.tile_size < 0)
        { fail(kInvalidData, "damaged navmesh header"); return nullptr; }
        if (nl > 0)
        {
            Links& l = nm->links;
            l.verts.resize((size_t)nl * 6);
            l.rad.resize((size_t)nl);
            l.dir.resize((size_t)nl);
            l.areas.resize((size_t)nl);
            l.flags.resize((size_t)nl);
            l.ids.resize((size_t)nl);
            r.raw(l.verts.data(), sizeof(float) * 6 * (size_t)nl);
            r.raw(l.rad.data(), sizeof(float) * (size_t)nl);
            r.raw(l.dir.data(), (size_t)nl);
            r.raw(l.areas.data(), (size_t)nl);
            r.pad();
            r.raw(l.flags.data(), sizeof(unsigned short) * (size_t)nl);
            r.pad();
            r.raw(l.ids.data(), sizeof(unsigned int) * (size_t)nl);
        }
        std::int32_t err = kOk;
        if (p.kind == kObstacles)
        {
            if (!init_tiled(*nm, err)) return nullptr;
            ensure_allocator(*nm);
            std::int32_t count = 0;
            r.get(count);
            if (!r.ok || count < 0) { fail(kInvalidData, "damaged navmesh data"); return nullptr; }
            for (int i = 0; i < count; ++i)
            {
                std::int32_t sz = 0;
                if (!r.get(sz) || sz <= 0 || r.pos + (size_t)sz > r.size) { fail(kInvalidData, "damaged navmesh tile"); return nullptr; }
                unsigned char* t = (unsigned char*)dtAlloc((size_t)sz, DT_ALLOC_PERM);
                if (!t) { fail(kOutOfMemory, "out of memory (tile)"); return nullptr; }
                r.raw(t, (size_t)sz);
                r.pad();
                if (dtStatusFailed(nm->tc->addTile(t, sz, DT_COMPRESSEDTILE_FREE_DATA, nullptr)))
                {
                    dtFree(t);
                    fail(kInvalidData, "damaged navmesh tile (tile cache refused it)");
                    return nullptr;
                }
            }
            for (int ty = 0; ty < p.th; ++ty)
                for (int tx = 0; tx < p.tw; ++tx) nm->tc->buildNavMeshTilesAt(tx, ty, nm->nav);
            // the obstacles: added again (they get new ids) and applied before the navmesh is handed out
            std::int32_t nobs = 0;
            r.get(nobs);
            if (!r.ok || nobs < 0 || nobs > p.max_obstacles) { fail(kInvalidData, "damaged navmesh obstacles"); return nullptr; }
            for (int i = 0; i < nobs; ++i)
            {
                std::int32_t type = 0;
                float v[8];
                r.get(type);
                if (!r.raw(v, sizeof(v))) { fail(kInvalidData, "damaged navmesh obstacles"); return nullptr; }
                for (float f : v) if (!std::isfinite(f)) { fail(kInvalidData, "damaged navmesh obstacles"); return nullptr; }
                dtStatus st = DT_FAILURE;
                for (int tries = 0; tries < 2; ++tries)
                {
                    if (type == DT_OBSTACLE_CYLINDER) st = nm->tc->addObstacle(v, v[3], v[4], nullptr);
                    else if (type == DT_OBSTACLE_BOX) st = nm->tc->addBoxObstacle(v, v + 3, nullptr);
                    else if (type == DT_OBSTACLE_ORIENTED_BOX) st = nm->tc->addBoxObstacle(v, v + 3, std::atan2(-v[7], v[6]), nullptr);
                    else { fail(kInvalidData, "damaged navmesh obstacles"); return nullptr; }
                    if (!(st & DT_BUFFER_TOO_SMALL)) break;
                    // the request queue is full: apply what is queued, then try again
                    for (int k = 0; k < 4096; ++k) { bool done = false; nm->tc->update(0, nm->nav, &done); if (done) break; }
                }
                if (dtStatusFailed(st)) { fail(kInvalidData, "could not add a saved obstacle"); return nullptr; }
            }
            for (int k = 0; k < 4096; ++k) { bool done = false; nm->tc->update(0, nm->nav, &done); if (done) break; }
        }
        else
        {
            dtNavMeshParams np{};
            std::int32_t count = 0;
            r.get(np);
            r.get(count);
            if (!r.ok || count < 0 || (p.kind == kSolo && count != 1)) { fail(kInvalidData, "damaged navmesh data"); return nullptr; }
            nm->nav = dtAllocNavMesh();
            if (!nm->nav) { fail(kOutOfMemory, "out of memory (navmesh)"); return nullptr; }
            if (p.kind == kTiled && dtStatusFailed(nm->nav->init(&np))) { fail(kInvalidData, "damaged navmesh parameters"); return nullptr; }
            for (int i = 0; i < count; ++i)
            {
                std::uint32_t ref = 0;
                std::int32_t sz = 0;
                r.get(ref);
                if (!r.get(sz) || sz <= 0 || r.pos + (size_t)sz > r.size) { fail(kInvalidData, "damaged navmesh tile"); return nullptr; }
                unsigned char* t = (unsigned char*)dtAlloc((size_t)sz, DT_ALLOC_PERM);
                if (!t) { fail(kOutOfMemory, "out of memory (tile)"); return nullptr; }
                r.raw(t, (size_t)sz);
                r.pad();
                const dtStatus st = p.kind == kSolo ? nm->nav->init(t, sz, DT_TILE_FREE_DATA)
                                                    : nm->nav->addTile(t, sz, DT_TILE_FREE_DATA, (dtTileRef)ref, nullptr);
                if (dtStatusFailed(st))
                {
                    dtFree(t);
                    fail(kInvalidData, "damaged navmesh tile (Detour refused it)");
                    return nullptr;
                }
            }
        }
        float saved_ext[3];
        std::memcpy(saved_ext, nm->ext, sizeof(saved_ext));
        if (!init_query(*nm, err)) return nullptr;
        if (saved_ext[0] > 0 && saved_ext[1] > 0) std::memcpy(nm->ext, saved_ext, sizeof(saved_ext)); // keep the saved query extents
        set_ok();
        return nm;
    }
}
