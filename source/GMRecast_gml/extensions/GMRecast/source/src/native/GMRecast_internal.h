// GMRecast: shared types of the hand-written implementation (GMRecast_native.cpp, GMRecast_build.cpp, GMRecast_debug.cpp).
#pragma once

#include <DetourCrowd.h>
#include <DetourNavMesh.h>
#include <DetourNavMeshBuilder.h>
#include <DetourNavMeshQuery.h>
#include <DetourTileCache.h>
#include <DetourTileCacheBuilder.h>
#include <Recast.h>

#include <atomic>
#include <cmath>
#include <cstdint>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#define GMRECAST_VERSION "1.0.0"
#define GMRECAST_RECAST_VERSION "recastnavigation 1.6.0+9f4ce64"

namespace gmrecast
{
    // Same values as the RecastError enum of spec.gmidl
    enum Err : std::int32_t
    {
        kOk = 0,
        kInvalidHandle = -1,
        kInvalidArgument = -2,
        kOutOfMemory = -3,
        kBuildFailed = -4,
        kNoGeometry = -5,
        kNotFound = -6,
        kBufferTooSmall = -7,
        kInvalidData = -8,
        kNotSupported = -9,
        kLimitReached = -10,
        kBusy = -11,
        kFailed = -12,
    };

    enum Axes : std::int32_t
    {
        kZDown = 0,
        kZUp = 1,
        kYUp = 2,
    };

    enum Kind : std::int32_t
    {
        kSolo = 0,
        kTiled = 1,
        kObstacles = 2,
    };

    constexpr int kMaxAreas = 64;

    // ------------------------------------------------------------------------------------------------------------
    // Last error (per thread: GML calls come from the runner thread, async builds keep their own)
    // ------------------------------------------------------------------------------------------------------------
    void set_ok();
    std::int32_t fail(std::int32_t code, std::string msg);
    std::int32_t last_code();
    const std::string& last_message();

    // ------------------------------------------------------------------------------------------------------------
    // Axes: user coordinates <-> Recast coordinates (y up)
    //   YUp:   identity
    //   ZUp:   (x, y, z) -> (x, z, y)   (a reflection: triangle winding flips)
    //   ZDown: (x, y, z) -> (x, -z, y)  (a rotation)
    // ------------------------------------------------------------------------------------------------------------
    inline void to_rc(int axes, double x, double y, double z, float* out)
    {
        switch (axes)
        {
            case kZUp: out[0] = (float)x; out[1] = (float)z; out[2] = (float)y; break;
            case kYUp: out[0] = (float)x; out[1] = (float)y; out[2] = (float)z; break;
            default: out[0] = (float)x; out[1] = (float)-z; out[2] = (float)y; break;
        }
    }
    inline void from_rc(int axes, const float* p, double& x, double& y, double& z)
    {
        switch (axes)
        {
            case kZUp: x = p[0]; y = p[2]; z = p[1]; break;
            case kYUp: x = p[0]; y = p[1]; z = p[2]; break;
            default: x = p[0]; y = p[2]; z = -p[1]; break;
        }
    }
    // A height along the up axis (z for ZDown/ZUp, y for YUp) as Recast y
    inline float height_to_rc(int axes, double h) { return axes == kZDown ? (float)-h : (float)h; }
    // Ground-plane coordinates (a, b) = (x, y) for ZDown/ZUp, (x, z) for YUp: both are Recast (x, z)
    inline bool axes_flip_winding(int axes) { return axes == kZUp; }
    inline bool valid_axes(int axes) { return axes >= kZDown && axes <= kYUp; }

    // ------------------------------------------------------------------------------------------------------------
    // Geometry (kept in Recast coordinates)
    // ------------------------------------------------------------------------------------------------------------
    enum PartKind : int
    {
        kPartTriangles = 0,
        kPartVolume = 1,
        kPartLink = 2,
    };

    struct Part
    {
        std::int32_t id = 0;
        int kind = kPartTriangles;
        bool enabled = true;
        unsigned char area = 1;
        // triangles
        std::vector<float> verts;
        std::vector<int> tris;
        // volume (convex polygon on the ground plane: x, hmin, z triples) / link (a, b)
        std::vector<float> poly;
        float hmin = 0, hmax = 0;
        float a[3]{}, b[3]{};
        float radius = 0;
        bool bidir = true;
        unsigned short flags = 1;
    };

    struct Geom
    {
        int axes = kZDown;
        bool has_transform = false;
        double m[16]{};
        std::vector<Part> parts;
        std::int32_t next_part = 1;
        unsigned short area_flags[kMaxAreas]{};
    };

    // A flattened copy of the enabled parts of a geometry: what a build reads (safe to hand to a worker thread)
    struct Volume
    {
        std::vector<float> verts; // x, y, z triples (y unused)
        float hmin = 0, hmax = 0;
        unsigned char area = 0;
    };

    struct Links
    {
        std::vector<float> verts; // 6 per link
        std::vector<float> rad;
        std::vector<unsigned char> dir;
        std::vector<unsigned char> areas;
        std::vector<unsigned short> flags;
        std::vector<unsigned int> ids;
        int count() const { return (int)rad.size(); }
    };

    struct BuildInput
    {
        int axes = kZDown;
        std::vector<float> verts;
        std::vector<int> tris;
        std::vector<unsigned char> tri_areas; // the part's area for each triangle (0 = never walkable)
        std::vector<Volume> volumes;
        Links links;
        unsigned short area_flags[kMaxAreas]{};
        float bmin[3]{}, bmax[3]{};
        // Grid of triangle indices on the ground plane (tiled builds)
        float grid_cell = 0;
        int grid_w = 0, grid_h = 0;
        float grid_ox = 0, grid_oz = 0;
        std::vector<std::vector<int>> grid;
        void build_grid(float cell, const float* omin, const float* omax);
        void tris_in_rect(float minx, float minz, float maxx, float maxz, std::vector<int>& out, std::vector<int>& stamp,
                          int& stamp_id) const;
    };

    std::shared_ptr<BuildInput> snapshot_geom(const Geom& g);

    // ------------------------------------------------------------------------------------------------------------
    // Navmesh
    // ------------------------------------------------------------------------------------------------------------

    // The resolved build settings (saved with the navmesh: plain data, fixed layout)
    struct BuildParams
    {
        std::int32_t axes;
        std::int32_t kind;
        float cs, ch;
        float agent_height, agent_radius, agent_climb, agent_slope;
        float region_min, region_merge;
        float edge_max_len, edge_max_error;
        std::int32_t verts_per_poly;
        float detail_sample_dist, detail_sample_max_error;
        std::int32_t partition;
        std::int32_t tile_size;
        std::int32_t max_obstacles, max_layers;
        std::int32_t filter_low_hanging, filter_ledge, filter_low_height, two_sided;
        float bmin[3], bmax[3];
        std::int32_t max_nodes;
        std::int32_t tw, th;
    };

    struct FastLZCompressor;
    struct LinearAllocator;
    struct MeshProcess;

    struct NavMesh
    {
        BuildParams p{};
        dtNavMesh* nav = nullptr;
        dtNavMeshQuery* query = nullptr;
        dtTileCache* tc = nullptr;
        LinearAllocator* talloc = nullptr;
        FastLZCompressor* tcomp = nullptr;
        MeshProcess* tproc = nullptr;
        unsigned short area_flags[kMaxAreas]{};
        Links links; // off-mesh links of the last (re)build: tile cache tiles read them when rebuilt
        float ext[3]{};
        double build_ms = 0;
        int input_tris = 0, walkable_tris = 0;
        ~NavMesh();
    };

    // Builds a navmesh. Returns nullptr and sets the error (fail()) when it cannot
    std::shared_ptr<NavMesh> build_navmesh(const BuildInput& in, const BuildParams& p, const std::atomic<bool>* cancel);
    // Rebuilds one tile of a tiled / obstacle mesh from the input. Returns kOk or an error (set)
    std::int32_t rebuild_tile(NavMesh& nm, const BuildInput& in, int tx, int ty);
    std::int32_t remove_tile(NavMesh& nm, int tx, int ty);
    std::int32_t save_size(const NavMesh& nm);
    std::int32_t save_navmesh(const NavMesh& nm, unsigned char* out, std::size_t cap);
    std::shared_ptr<NavMesh> load_navmesh(const unsigned char* data, std::size_t size);
    double now_ms();

    // ------------------------------------------------------------------------------------------------------------
    // Debug drawing (GMRecast_debug.cpp): 16-byte vertices (x, y, z f32, colour u32 ABGR)
    // ------------------------------------------------------------------------------------------------------------
    struct DebugVertex
    {
        float x, y, z;
        std::uint32_t col;
    };
    void set_area_color(int area, std::uint32_t abgr);
    void debug_navmesh_tris(const NavMesh& nm, bool color_tiles, std::vector<DebugVertex>& out);
    void debug_navmesh_lines(const NavMesh& nm, int flags, std::vector<DebugVertex>& out);
    void debug_geom_tris(const Geom& g, std::vector<DebugVertex>& out);
    void debug_crowd_lines(dtCrowd& crowd, int axes, std::vector<DebugVertex>& out);
}
