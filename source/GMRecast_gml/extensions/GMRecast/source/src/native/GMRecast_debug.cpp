// GMRecast: debug geometry (triangle and line lists) for drawing navmeshes, input geometry and crowds in GameMaker.
// Vertices are converted back to the user's axes; colours are u32 ABGR (duRGBA), what vertex_format_add_colour reads.
#include "GMRecast_internal.h"

#include <DebugDraw.h>
#include <DetourCommon.h>
#include <DetourDebugDraw.h>

#include <cmath>
#include <mutex>

namespace gmrecast
{
    namespace
    {
        std::mutex g_color_mtx;
        std::uint32_t g_area_colors[kMaxAreas];
        bool g_colors_init = false;

        std::uint32_t area_color(int area)
        {
            std::lock_guard<std::mutex> lk(g_color_mtx);
            if (!g_colors_init)
            {
                g_area_colors[0] = duRGBA(0, 0, 0, 0);
                g_area_colors[1] = duRGBA(0, 160, 255, 128); // ground: blue
                g_area_colors[2] = duRGBA(0, 80, 255, 160);  // a palette for the rest (2 = water-ish)
                g_area_colors[3] = duRGBA(160, 110, 40, 128);
                g_area_colors[4] = duRGBA(80, 200, 60, 128);
                g_area_colors[5] = duRGBA(255, 200, 0, 140);
                g_area_colors[6] = duRGBA(255, 80, 60, 140);
                for (int i = 7; i < kMaxAreas; ++i) g_area_colors[i] = duIntToCol(i, 128);
                g_colors_init = true;
            }
            return g_area_colors[area >= 0 && area < kMaxAreas ? area : 1];
        }

        // duDebugDraw that keeps triangles (TRIS and QUADS) and lines (LINES) apart; points are dropped
        struct Collector : duDebugDraw
        {
            int axes = kZDown;
            std::vector<DebugVertex>* tris = nullptr;
            std::vector<DebugVertex>* lines = nullptr;
            duDebugDrawPrimitives prim = DU_DRAW_POINTS;
            DebugVertex quad[4]{};
            int nquad = 0;

            void depthMask(bool) override {}
            void texture(bool) override {}
            void begin(duDebugDrawPrimitives p, float) override { prim = p; nquad = 0; }
            void end() override { nquad = 0; }
            void vertex(const float* pos, unsigned int color) override { put(pos, color); }
            void vertex(const float x, const float y, const float z, unsigned int color) override
            {
                const float p[3] = {x, y, z};
                put(p, color);
            }
            void vertex(const float* pos, unsigned int color, const float*) override { put(pos, color); }
            void vertex(const float x, const float y, const float z, unsigned int color, const float, const float) override
            {
                const float p[3] = {x, y, z};
                put(p, color);
            }
            unsigned int areaToCol(unsigned int area) override { return area_color((int)area); }

            void put(const float* pos, unsigned int color)
            {
                DebugVertex v;
                double x, y, z;
                from_rc(axes, pos, x, y, z);
                v.x = (float)x;
                v.y = (float)y;
                v.z = (float)z;
                v.col = color;
                switch (prim)
                {
                    case DU_DRAW_TRIS:
                        if (tris) tris->push_back(v);
                        break;
                    case DU_DRAW_QUADS:
                        quad[nquad++] = v;
                        if (nquad == 4)
                        {
                            if (tris)
                            {
                                tris->push_back(quad[0]); tris->push_back(quad[1]); tris->push_back(quad[2]);
                                tris->push_back(quad[0]); tris->push_back(quad[2]); tris->push_back(quad[3]);
                            }
                            nquad = 0;
                        }
                        break;
                    case DU_DRAW_LINES:
                        if (lines) lines->push_back(v);
                        break;
                    default:
                        break;
                }
            }
        };
    }

    void set_area_color(int area, std::uint32_t abgr)
    {
        area_color(0); // fill the defaults first
        std::lock_guard<std::mutex> lk(g_color_mtx);
        if (area >= 0 && area < kMaxAreas) g_area_colors[area] = abgr;
    }

    void debug_navmesh_tris(const NavMesh& nm, bool color_tiles, std::vector<DebugVertex>& out)
    {
        Collector c;
        c.axes = nm.p.axes;
        c.tris = &out;
        const dtNavMesh& mesh = *nm.nav;
        c.begin(DU_DRAW_TRIS, 1.0f);
        for (int i = 0; i < mesh.getMaxTiles(); ++i)
        {
            const dtMeshTile* tile = mesh.getTile(i);
            if (!tile || !tile->header) continue;
            const std::uint32_t tile_col = duIntToCol(i, 128);
            for (int j = 0; j < tile->header->polyCount; ++j)
            {
                const dtPoly* p = &tile->polys[j];
                if (p->getType() == DT_POLYTYPE_OFFMESH_CONNECTION) continue;
                const std::uint32_t col = color_tiles ? tile_col : area_color(p->getArea());
                const dtPolyDetail* pd = &tile->detailMeshes[j];
                for (int k = 0; k < pd->triCount; ++k)
                {
                    const unsigned char* t = &tile->detailTris[(pd->triBase + k) * 4];
                    for (int m = 0; m < 3; ++m)
                    {
                        const float* v = t[m] < p->vertCount ? &tile->verts[p->verts[t[m]] * 3]
                                                             : &tile->detailVerts[(pd->vertBase + t[m] - p->vertCount) * 3];
                        c.vertex(v, col);
                    }
                }
            }
        }
        c.end();
    }

    void debug_navmesh_lines(const NavMesh& nm, int flags, std::vector<DebugVertex>& out)
    {
        Collector c;
        c.axes = nm.p.axes;
        c.lines = &out;
        const dtNavMesh& mesh = *nm.nav;
        // polygon edges: Detour's own boundary drawing (its triangles and points are dropped)
        if (!(flags & 4)) duDebugDrawNavMesh(&c, mesh, 0);
        if (!(flags & 2))
        {
            c.begin(DU_DRAW_LINES, 2.0f);
            for (int i = 0; i < mesh.getMaxTiles(); ++i)
            {
                const dtMeshTile* tile = mesh.getTile(i);
                if (!tile || !tile->header) continue;
                for (int j = 0; j < tile->header->polyCount; ++j)
                {
                    const dtPoly* p = &tile->polys[j];
                    if (p->getType() != DT_POLYTYPE_OFFMESH_CONNECTION) continue;
                    const dtOffMeshConnection* con = &tile->offMeshCons[j - tile->header->offMeshBase];
                    const float* va = &tile->verts[p->verts[0] * 3];
                    const float* vb = &tile->verts[p->verts[1] * 3];
                    const std::uint32_t col = duRGBA(255, 196, 0, 255);
                    const bool bidir = (con->flags & DT_OFFMESH_CON_BIDIR) != 0;
                    duAppendArc(&c, va[0], va[1], va[2], vb[0], vb[1], vb[2], 0.25f, bidir ? 0.6f : 0.0f, 0.6f, col);
                    duAppendCircle(&c, va[0], va[1] + 0.1f, va[2], con->rad, duRGBA(0, 48, 64, 196));
                    duAppendCircle(&c, vb[0], vb[1] + 0.1f, vb[2], con->rad, duRGBA(0, 48, 64, 196));
                }
            }
            c.end();
        }
        if (flags & 8)
        {
            c.begin(DU_DRAW_LINES, 1.0f);
            for (int i = 0; i < mesh.getMaxTiles(); ++i)
            {
                const dtMeshTile* tile = mesh.getTile(i);
                if (!tile || !tile->header) continue;
                const float* a = tile->header->bmin;
                const float* b = tile->header->bmax;
                duAppendBoxWire(&c, a[0], a[1], a[2], b[0], b[1], b[2], duRGBA(255, 255, 255, 96));
            }
            c.end();
        }
        if (!(flags & 16) && nm.tc)
        {
            c.begin(DU_DRAW_LINES, 2.0f);
            for (int i = 0; i < nm.tc->getObstacleCount(); ++i)
            {
                const dtTileCacheObstacle* ob = nm.tc->getObstacle(i);
                if (!ob || ob->state == DT_OBSTACLE_EMPTY) continue;
                const std::uint32_t col = ob->state == DT_OBSTACLE_PROCESSED ? duRGBA(255, 64, 32, 255) : duRGBA(255, 192, 0, 255);
                if (ob->type == DT_OBSTACLE_CYLINDER)
                {
                    const float* p = ob->cylinder.pos;
                    const float r = ob->cylinder.radius;
                    duAppendCylinderWire(&c, p[0] - r, p[1], p[2] - r, p[0] + r, p[1] + ob->cylinder.height, p[2] + r, col);
                }
                else if (ob->type == DT_OBSTACLE_BOX)
                {
                    const float* a = ob->box.bmin;
                    const float* b = ob->box.bmax;
                    duAppendBoxWire(&c, a[0], a[1], a[2], b[0], b[1], b[2], col);
                }
                else
                {
                    // oriented box: the same rotation the tile cache uses (rotAux = 0.5 sin / cos of -angle)
                    const float* ce = ob->orientedBox.center;
                    const float* he = ob->orientedBox.halfExtents;
                    const float s = -2.0f * ob->orientedBox.rotAux[0];          // sin(angle)
                    const float co = 2.0f * ob->orientedBox.rotAux[1];          // cos(angle)
                    float pts[4][2];
                    const float lx[4] = {-he[0], he[0], he[0], -he[0]};
                    const float lz[4] = {-he[2], -he[2], he[2], he[2]};
                    for (int k = 0; k < 4; ++k)
                    {
                        // local (x along (cos, -sin), z along (sin, cos))
                        pts[k][0] = ce[0] + lx[k] * co + lz[k] * s;
                        pts[k][1] = ce[2] - lx[k] * s + lz[k] * co;
                    }
                    for (int k = 0; k < 4; ++k)
                    {
                        const int n = (k + 1) & 3;
                        for (int h = 0; h < 2; ++h)
                        {
                            const float y = ce[1] + (h ? he[1] : -he[1]);
                            c.vertex(pts[k][0], y, pts[k][1], col);
                            c.vertex(pts[n][0], y, pts[n][1], col);
                        }
                        c.vertex(pts[k][0], ce[1] - he[1], pts[k][1], col);
                        c.vertex(pts[k][0], ce[1] + he[1], pts[k][1], col);
                    }
                }
            }
            c.end();
        }
    }

    void debug_geom_tris(const Geom& g, std::vector<DebugVertex>& out)
    {
        Collector c;
        c.axes = g.axes;
        c.tris = &out;
        const float thr = std::cos(45.0f / 180.0f * 3.14159265f);
        c.begin(DU_DRAW_TRIS, 1.0f);
        for (const Part& p : g.parts)
        {
            if (!p.enabled || p.kind != kPartTriangles) continue;
            for (size_t t = 0; t + 2 < p.tris.size(); t += 3)
            {
                const float* v0 = &p.verts[(size_t)p.tris[t] * 3];
                const float* v1 = &p.verts[(size_t)p.tris[t + 1] * 3];
                const float* v2 = &p.verts[(size_t)p.tris[t + 2] * 3];
                float e0[3], e1[3], n[3];
                dtVsub(e0, v1, v0);
                dtVsub(e1, v2, v0);
                dtVcross(n, e0, e1);
                const float len = dtVlen(n);
                const float ny = len > 1e-12f ? n[1] / len : 0.0f;
                const float shade = 0.55f + 0.45f * std::fabs(ny);
                const bool walk = p.area != 0 && ny > thr;
                const int r = walk ? 90 : 160, gg = walk ? 200 : 160, b = walk ? 100 : 160;
                const std::uint32_t col = duRGBA((int)(r * shade), (int)(gg * shade), (int)(b * shade), 255);
                c.vertex(v0, col);
                c.vertex(v1, col);
                c.vertex(v2, col);
            }
        }
        c.end();
    }

    void debug_crowd_lines(dtCrowd& crowd, int axes, std::vector<DebugVertex>& out)
    {
        Collector c;
        c.axes = axes;
        c.lines = &out;
        c.begin(DU_DRAW_LINES, 2.0f);
        for (int i = 0; i < crowd.getAgentCount(); ++i)
        {
            const dtCrowdAgent* ag = crowd.getAgent(i);
            if (!ag || !ag->active) continue;
            const float* p = ag->npos;
            const float r = ag->params.radius;
            const float y = p[1] + 0.05f * ag->params.height;
            duAppendCircle(&c, p[0], y, p[2], r, duRGBA(0, 0, 0, 200));
            // velocity
            c.vertex(p[0], y, p[2], duRGBA(0, 192, 255, 255));
            c.vertex(p[0] + ag->vel[0], y + ag->vel[1], p[2] + ag->vel[2], duRGBA(0, 192, 255, 255));
            // path corners
            const float* prev = p;
            for (int k = 0; k < ag->ncorners; ++k)
            {
                const float* v = &ag->cornerVerts[k * 3];
                c.vertex(prev[0], prev[1] + 0.1f * ag->params.height, prev[2], duRGBA(128, 0, 0, 192));
                c.vertex(v[0], v[1] + 0.1f * ag->params.height, v[2], duRGBA(128, 0, 0, 192));
                prev = v;
            }
            if (ag->targetState == DT_CROWDAGENT_TARGET_VALID)
                duAppendCross(&c, ag->targetPos[0], ag->targetPos[1] + 0.1f, ag->targetPos[2], r, duRGBA(255, 255, 255, 192));
        }
        c.end();
    }
}
