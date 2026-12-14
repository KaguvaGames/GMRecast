// GMRecast: the GML API (generated declarations in code_gen/native/GMRecastInternal_native.h) on recastnavigation.
//
// Handles: one counter for every kind of object (geometries, navmeshes, filters, crowds), so a handle of one kind is
// never mistaken for another. Objects live in shared_ptrs: a crowd keeps its navmesh alive after
// recast_navmesh_destroy, and an async build works on its own copy of the geometry.
// Every function except recast_navmesh_build_async runs on the calling (runner) thread.
#include "GMRecast_native.h"

#include "GMRecast_internal.h"

#include <DetourCommon.h>

#include <algorithm>
#include <cfloat>
#include <chrono>
#include <cstring>
#include <limits>
#include <random>
#include <thread>
#include <unordered_map>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace gmrecast
{
    // --------------------------------------------------------------------------------------------------------------
    // Last error (per thread)
    // --------------------------------------------------------------------------------------------------------------
    namespace
    {
        thread_local std::int32_t tl_err_code = kOk;
        thread_local std::string tl_err_msg;
    }
    void set_ok()
    {
        tl_err_code = kOk;
        tl_err_msg.clear();
    }
    std::int32_t fail(std::int32_t code, std::string msg)
    {
        tl_err_code = code;
        tl_err_msg = std::move(msg);
        return code;
    }
    std::int32_t last_code() { return tl_err_code; }
    const std::string& last_message() { return tl_err_msg; }
}

using namespace gmrecast;

namespace
{
    // --------------------------------------------------------------------------------------------------------------
    // Objects and handle tables
    // --------------------------------------------------------------------------------------------------------------
    struct Crowd
    {
        dtCrowd* crowd = nullptr;
        std::shared_ptr<NavMesh> nm;
        float max_radius = 0;
        ~Crowd() { dtFreeCrowd(crowd); }
    };

    struct Filter
    {
        dtQueryFilter f;
    };

    std::mutex g_mtx; // guards the tables (async builds register navmeshes from their worker thread)
    std::unordered_map<std::int32_t, std::shared_ptr<Geom>> g_geoms;
    std::unordered_map<std::int32_t, std::shared_ptr<NavMesh>> g_navs;
    std::unordered_map<std::int32_t, std::shared_ptr<Filter>> g_filters;
    std::unordered_map<std::int32_t, std::shared_ptr<Crowd>> g_crowds;
    std::int32_t g_next_id = 1;
    constexpr size_t kMaxHandles = 100000;

    std::int32_t new_id_locked()
    {
        if (g_next_id >= 0x7ffffff0) g_next_id = 1;
        return g_next_id++;
    }
    size_t handle_count_locked() { return g_geoms.size() + g_navs.size() + g_filters.size() + g_crowds.size(); }

    template <class T>
    std::shared_ptr<T> find_in(std::unordered_map<std::int32_t, std::shared_ptr<T>>& m, std::int32_t id)
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        auto it = m.find(id);
        return it == m.end() ? nullptr : it->second;
    }

    std::shared_ptr<Geom> get_geom(std::int32_t id)
    {
        auto g = find_in(g_geoms, id);
        if (!g) fail(kInvalidHandle, "invalid geometry handle " + std::to_string(id));
        return g;
    }
    std::shared_ptr<NavMesh> get_nav(std::int32_t id)
    {
        auto n = find_in(g_navs, id);
        if (!n) fail(kInvalidHandle, "invalid navmesh handle " + std::to_string(id));
        return n;
    }
    std::shared_ptr<Crowd> get_crowd(std::int32_t id)
    {
        auto c = find_in(g_crowds, id);
        if (!c) fail(kInvalidHandle, "invalid crowd handle " + std::to_string(id));
        return c;
    }
    const dtQueryFilter* get_filter(std::int32_t id, std::shared_ptr<Filter>& keep)
    {
        static const dtQueryFilter s_default;
        if (id == 0) return &s_default;
        keep = find_in(g_filters, id);
        if (!keep)
        {
            fail(kInvalidHandle, "invalid filter handle " + std::to_string(id) + " (0 = the default filter)");
            return nullptr;
        }
        return &keep->f;
    }

    bool is_num(double v) { return std::isfinite(v); }
    bool is_num3(double a, double b, double c) { return is_num(a) && is_num(b) && is_num(c); }

    // --------------------------------------------------------------------------------------------------------------
    // Random numbers (recast_random_point*)
    // --------------------------------------------------------------------------------------------------------------
    std::mt19937& rng()
    {
        static std::mt19937 r((unsigned)std::chrono::steady_clock::now().time_since_epoch().count());
        return r;
    }
    float frand()
    {
        std::uniform_real_distribution<float> d(0.0f, 1.0f);
        float v = d(rng());
        return v >= 1.0f ? 0.99999994f : v;
    }

    // --------------------------------------------------------------------------------------------------------------
    // Geometry input
    // --------------------------------------------------------------------------------------------------------------
    bool valid_area(std::int32_t area) { return area >= 0 && area < kMaxAreas; }

    // user position -> transform -> Recast
    void geom_point(const Geom& g, double x, double y, double z, float* out)
    {
        if (g.has_transform)
        {
            const double* m = g.m;
            const double tx = m[0] * x + m[4] * y + m[8] * z + m[12];
            const double ty = m[1] * x + m[5] * y + m[9] * z + m[13];
            const double tz = m[2] * x + m[6] * y + m[10] * z + m[14];
            x = tx; y = ty; z = tz;
        }
        to_rc(g.axes, x, y, z, out);
    }

    bool geom_flips(const Geom& g)
    {
        bool flip = axes_flip_winding(g.axes);
        if (g.has_transform)
        {
            const double* m = g.m;
            const double det = m[0] * (m[5] * m[10] - m[9] * m[6]) - m[4] * (m[1] * m[10] - m[9] * m[2]) +
                               m[8] * (m[1] * m[6] - m[5] * m[2]);
            if (det < 0) flip = !flip;
        }
        return flip;
    }

    std::int32_t add_part(Geom& g, Part&& p)
    {
        if (g.parts.size() >= 1000000) return fail(kLimitReached, "too many parts in the geometry");
        p.id = g.next_part++;
        if (g.next_part >= 0x7ffffff0) g.next_part = 1;
        const std::int32_t id = p.id;
        g.parts.push_back(std::move(p));
        set_ok();
        return id;
    }

    // Reads vertex_count positions (3 f32, or 2 f32 + height) from a buffer
    std::int32_t read_positions(const Geom& g, const GMBuffer& buf, std::int32_t offset, std::int32_t count,
                                std::int32_t stride, int comps, double height, std::vector<float>& out)
    {
        const std::int32_t need = comps * 4;
        if (!buf.data()) return fail(kInvalidArgument, "the buffer does not exist");
        if (offset < 0 || count < 0 || stride < need)
            return fail(kInvalidArgument, "offset and vertex_count must be >= 0 and stride >= " + std::to_string(need));
        const std::uint64_t end = count == 0 ? 0 : (std::uint64_t)offset + (std::uint64_t)(count - 1) * (std::uint64_t)stride + (std::uint64_t)need;
        if (end > buf.length())
            return fail(kBufferTooSmall, "the buffer holds " + std::to_string(buf.length()) + " bytes; " +
                                             std::to_string(count) + " vertices need " + std::to_string(end));
        out.resize((size_t)count * 3);
        const unsigned char* base = (const unsigned char*)buf.data() + offset;
        for (std::int32_t i = 0; i < count; ++i)
        {
            float f[3] = {0, 0, 0};
            std::memcpy(f, base + (size_t)i * (size_t)stride, (size_t)need);
            double x, y, z;
            if (comps == 3) { x = f[0]; y = f[1]; z = f[2]; }
            else if (g.axes == kYUp) { x = f[0]; y = height; z = f[1]; }
            else { x = f[0]; y = f[1]; z = height; }
            geom_point(g, x, y, z, &out[(size_t)i * 3]);
        }
        return kOk;
    }

    // Keeps the triangles with finite, distinct corners; flips winding when the mapping mirrors
    void finish_tris(const Geom& g, Part& p)
    {
        const bool flip = geom_flips(g);
        std::vector<int> keep;
        keep.reserve(p.tris.size());
        const int nv = (int)(p.verts.size() / 3);
        for (size_t t = 0; t + 2 < p.tris.size(); t += 3)
        {
            int a = p.tris[t], b = p.tris[t + 1], c = p.tris[t + 2];
            if (a < 0 || b < 0 || c < 0 || a >= nv || b >= nv || c >= nv) continue;
            bool ok = true;
            for (int k : {a, b, c})
                for (int d = 0; d < 3; ++d)
                    if (!std::isfinite(p.verts[(size_t)k * 3 + d])) ok = false;
            if (!ok || a == b || b == c || a == c) continue;
            if (flip) std::swap(b, c);
            keep.push_back(a);
            keep.push_back(b);
            keep.push_back(c);
        }
        p.tris.swap(keep);
    }

    // A quad (two triangles) whose normal points along `dir` (Recast coordinates)
    void push_quad(Part& p, const float* a, const float* b, const float* c, const float* d, const float* dir)
    {
        const int base = (int)(p.verts.size() / 3);
        for (const float* v : {a, b, c, d}) p.verts.insert(p.verts.end(), v, v + 3);
        float e0[3], e1[3], n[3];
        dtVsub(e0, b, a);
        dtVsub(e1, c, a);
        dtVcross(n, e0, e1);
        if (dtVdot(n, dir) >= 0)
        {
            p.tris.insert(p.tris.end(), {base, base + 1, base + 2, base, base + 2, base + 3});
        }
        else
        {
            p.tris.insert(p.tris.end(), {base, base + 2, base + 1, base, base + 3, base + 2});
        }
    }

    // --------------------------------------------------------------------------------------------------------------
    // Build settings
    // --------------------------------------------------------------------------------------------------------------
    bool resolve_params(const BuildInput& in, const std::optional<RecastConfig>& config, BuildParams& p)
    {
        RecastConfig c = config.value_or(RecastConfig{});
        std::memset(&p, 0, sizeof(p));
        p.axes = c.axes.value_or(in.axes);
        if (!valid_axes(p.axes)) { fail(kInvalidArgument, "config.axes must be a RecastAxes value"); return false; }
        if (p.axes != in.axes)
        {
            fail(kInvalidArgument, "config.axes differs from the geometry's axes (set them with recast_geom_set_axes "
                                   "before adding triangles)");
            return false;
        }
        const double radius = c.agent_radius.value_or(0.6);
        if (!(radius > 0) || !is_num(radius)) { fail(kInvalidArgument, "config.agent_radius must be > 0"); return false; }
        p.agent_radius = (float)radius;
        p.agent_height = (float)c.agent_height.value_or(radius * 10.0 / 3.0);
        p.agent_climb = (float)c.agent_max_climb.value_or(radius * 1.5);
        p.agent_slope = (float)c.agent_max_slope.value_or(45.0);
        p.cs = (float)c.cell_size.value_or(radius / 2.0);
        p.ch = (float)c.cell_height.value_or(p.cs / 2.0);
        p.region_min = (float)c.region_min_size.value_or(8.0);
        p.region_merge = (float)c.region_merge_size.value_or(20.0);
        p.edge_max_len = (float)c.edge_max_len.value_or(radius * 20.0);
        p.edge_max_error = (float)c.edge_max_error.value_or(1.3);
        p.verts_per_poly = c.verts_per_poly.value_or(6);
        p.detail_sample_dist = (float)c.detail_sample_dist.value_or(p.cs * 6.0);
        p.detail_sample_max_error = (float)c.detail_sample_max_error.value_or(p.ch);
        p.partition = c.partition.value_or(0);
        const bool obstacles = c.obstacles.value_or(false);
        p.kind = obstacles ? kObstacles : kSolo;
        p.tile_size = c.tile_size.value_or(obstacles ? 48 : 0);
        if (!obstacles && p.tile_size > 0) p.kind = kTiled;
        p.max_obstacles = c.max_obstacles.value_or(256);
        p.max_layers = c.max_layers.value_or(4);
        p.filter_low_hanging = c.filter_low_hanging_obstacles.value_or(true) ? 1 : 0;
        p.filter_ledge = c.filter_ledge_spans.value_or(true) ? 1 : 0;
        p.filter_low_height = c.filter_walkable_low_height_spans.value_or(true) ? 1 : 0;
        p.two_sided = c.two_sided.value_or(false) ? 1 : 0;
        p.max_nodes = c.max_nodes.value_or(2048);

        auto bad = [](const char* what) { fail(kInvalidArgument, std::string("config.") + what); return false; };
        if (!(p.agent_height > 0)) return bad("agent_height must be > 0");
        if (!(p.agent_climb >= 0)) return bad("agent_max_climb must be >= 0");
        if (!(p.agent_slope >= 0 && p.agent_slope <= 90)) return bad("agent_max_slope must be 0-90");
        if (!(p.cs > 0) || !std::isfinite(p.cs)) return bad("cell_size must be > 0");
        if (!(p.ch > 0) || !std::isfinite(p.ch)) return bad("cell_height must be > 0");
        if (!(p.region_min >= 0) || !(p.region_merge >= 0)) return bad("region sizes must be >= 0");
        if (!(p.edge_max_len >= 0) || !(p.edge_max_error >= 0)) return bad("edge_max_len / edge_max_error must be >= 0");
        if (p.verts_per_poly < 3 || p.verts_per_poly > DT_VERTS_PER_POLYGON) return bad("verts_per_poly must be 3-6");
        if (!(p.detail_sample_dist >= 0) || !(p.detail_sample_max_error >= 0)) return bad("detail settings must be >= 0");
        if (p.partition < 0 || p.partition > 2) return bad("partition must be a RecastPartition value");
        if (p.tile_size < 0 || (obstacles && (p.tile_size < 1 || p.tile_size > 255)) || p.tile_size > 4096)
            return bad(obstacles ? "tile_size must be 1-255 with obstacles" : "tile_size must be 0-4096");
        if (p.max_obstacles < 1 || p.max_obstacles > 65535) return bad("max_obstacles must be 1-65535");
        if (p.max_layers < 1 || p.max_layers > 32) return bad("max_layers must be 1-32");
        if (p.max_nodes < 1 || p.max_nodes > 65535) return bad("max_nodes must be 1-65535");

        const int nb = (int)c.bounds_min_x.has_value() + (int)c.bounds_min_y.has_value() + (int)c.bounds_min_z.has_value() +
                       (int)c.bounds_max_x.has_value() + (int)c.bounds_max_y.has_value() + (int)c.bounds_max_z.has_value();
        if (nb != 0 && nb != 6) return bad("bounds_*: give all six or none");
        if (nb == 6)
        {
            float a[3], b[3];
            to_rc(p.axes, *c.bounds_min_x, *c.bounds_min_y, *c.bounds_min_z, a);
            to_rc(p.axes, *c.bounds_max_x, *c.bounds_max_y, *c.bounds_max_z, b);
            for (int i = 0; i < 3; ++i)
            {
                p.bmin[i] = std::min(a[i], b[i]);
                p.bmax[i] = std::max(a[i], b[i]);
            }
            if (!(p.bmax[0] > p.bmin[0]) || !(p.bmax[2] > p.bmin[2])) return bad("bounds_* must enclose an area");
        }
        else
        {
            if (in.tris.empty()) { fail(kNoGeometry, "the geometry has no triangles"); return false; }
            dtVcopy(p.bmin, in.bmin);
            dtVcopy(p.bmax, in.bmax);
        }
        if (in.tris.empty()) { fail(kNoGeometry, "the geometry has no triangles"); return false; }
        // head room above flat (2D) levels
        if (p.bmax[1] - p.bmin[1] < p.agent_height) p.bmax[1] = p.bmin[1] + p.agent_height;
        int gw = 0, gh = 0;
        rcCalcGridSize(p.bmin, p.bmax, p.cs, &gw, &gh);
        if (p.kind == kSolo)
        {
            if ((double)gw * (double)gh > 64.0e6)
            {
                fail(kInvalidArgument, "config: cell_size is too small for a solo mesh this big (" + std::to_string(gw) +
                                           " x " + std::to_string(gh) + " cells): raise it or use tile_size");
                return false;
            }
            p.tw = p.th = 1;
        }
        else
        {
            p.tw = (gw + p.tile_size - 1) / p.tile_size;
            p.th = (gh + p.tile_size - 1) / p.tile_size;
            if ((double)p.tw * (double)p.th > 16384.0)
            {
                fail(kInvalidArgument, "config: too many tiles (" + std::to_string(p.tw) + " x " + std::to_string(p.th) +
                                           "): raise tile_size or cell_size");
                return false;
            }
        }
        return true;
    }

    // --------------------------------------------------------------------------------------------------------------
    // Async builds
    // --------------------------------------------------------------------------------------------------------------
    struct AsyncJob
    {
        std::thread thread;
        std::atomic<bool> done{false};
    };
    std::mutex g_jobs_mtx;
    std::vector<std::unique_ptr<AsyncJob>> g_jobs;
    std::atomic<bool> g_cancel{false};
    std::atomic<std::int32_t> g_next_request{1};

    void reap_jobs()
    {
        std::lock_guard<std::mutex> lk(g_jobs_mtx);
        for (auto it = g_jobs.begin(); it != g_jobs.end();)
        {
            if ((*it)->done.load())
            {
                if ((*it)->thread.joinable()) (*it)->thread.join();
                it = g_jobs.erase(it);
            }
            else ++it;
        }
    }

    // --------------------------------------------------------------------------------------------------------------
    // Queries
    // --------------------------------------------------------------------------------------------------------------
    bool nearest(const NavMesh& nm, const dtQueryFilter* f, const float* pos, dtPolyRef& ref, float* out, const float* ext = nullptr)
    {
        ref = 0;
        const dtStatus st = nm.query->findNearestPoly(pos, ext ? ext : nm.ext, f, &ref, out);
        return dtStatusSucceed(st) && ref != 0;
    }

    unsigned char poly_area(const NavMesh& nm, dtPolyRef ref)
    {
        unsigned char a = 0;
        if (ref) nm.nav->getPolyArea(ref, &a);
        return a;
    }

    RecastPoint point_result(int axes, const float* p, dtPolyRef ref, bool over, unsigned char area)
    {
        RecastPoint r{};
        r.error = kOk;
        r.found = true;
        from_rc(axes, p, r.x, r.y, r.z);
        r.poly = (double)ref;
        r.over_poly = over;
        r.area = area;
        set_ok();
        return r;
    }
    RecastPoint point_error(std::int32_t err)
    {
        RecastPoint r{};
        r.error = err;
        return r;
    }

    // Debug geometry kept between recast_debug_build and recast_debug_read
    std::vector<DebugVertex> g_debug;
}

// ======================================================================================================================
// General
// ======================================================================================================================
std::string recast_get_version()
{
    set_ok();
    return std::string("GMRecast ") + GMRECAST_VERSION + " (" + GMRECAST_RECAST_VERSION + ")";
}

std::int32_t recast_last_error_code() { return last_code(); }

std::string recast_last_error() { return last_message(); }

bool recast_is_valid(std::int32_t handle)
{
    std::lock_guard<std::mutex> lk(g_mtx);
    return g_geoms.count(handle) || g_navs.count(handle) || g_filters.count(handle) || g_crowds.count(handle);
}

void recast_destroy_all()
{
    g_cancel = true;
    std::vector<std::unique_ptr<AsyncJob>> jobs;
    {
        std::lock_guard<std::mutex> lk(g_jobs_mtx);
        jobs.swap(g_jobs);
    }
    for (auto& j : jobs)
        if (j->thread.joinable()) j->thread.join();
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        g_crowds.clear();
        g_navs.clear();
        g_geoms.clear();
        g_filters.clear();
    }
    g_debug.clear();
    g_debug.shrink_to_fit();
    g_cancel = false;
    set_ok();
}

void recast_set_seed(double seed)
{
    rng().seed((unsigned)(std::int64_t)seed);
    set_ok();
}

// ======================================================================================================================
// Geometry
// ======================================================================================================================
std::int32_t recast_geom_create()
{
    auto g = std::make_shared<Geom>();
    for (int i = 0; i < kMaxAreas; ++i) g->area_flags[i] = i == 0 ? 0 : 1;
    std::lock_guard<std::mutex> lk(g_mtx);
    if (handle_count_locked() >= kMaxHandles) return fail(kLimitReached, "too many handles");
    const std::int32_t id = new_id_locked();
    g_geoms[id] = std::move(g);
    set_ok();
    return id;
}

std::int32_t recast_geom_destroy(std::int32_t geom)
{
    std::lock_guard<std::mutex> lk(g_mtx);
    if (!g_geoms.erase(geom)) return fail(kInvalidHandle, "invalid geometry handle " + std::to_string(geom));
    set_ok();
    return kOk;
}

std::int32_t recast_geom_clear(std::int32_t geom)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    g->parts.clear();
    set_ok();
    return kOk;
}

std::int32_t recast_geom_set_axes(std::int32_t geom, std::int32_t axes)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_axes(axes)) return fail(kInvalidArgument, "axes must be a RecastAxes value");
    if (axes != g->axes && !g->parts.empty())
        return fail(kInvalidArgument, "set the axes before adding anything (or recast_geom_clear first)");
    g->axes = axes;
    set_ok();
    return kOk;
}

std::int32_t recast_geom_set_transform(std::int32_t geom, double m0, double m1, double m2, double m3, double m4, double m5,
                                       double m6, double m7, double m8, double m9, double m10, double m11, double m12,
                                       double m13, double m14, double m15)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    const double m[16] = {m0, m1, m2, m3, m4, m5, m6, m7, m8, m9, m10, m11, m12, m13, m14, m15};
    for (double v : m)
        if (!is_num(v)) return fail(kInvalidArgument, "the matrix has a NaN or infinite value");
    std::memcpy(g->m, m, sizeof(m));
    g->has_transform = true;
    set_ok();
    return kOk;
}

std::int32_t recast_geom_reset_transform(std::int32_t geom)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    g->has_transform = false;
    set_ok();
    return kOk;
}

std::int32_t recast_geom_add_triangles(std::int32_t geom, GMBuffer buffer, std::int32_t offset, std::int32_t vertex_count,
                                       std::int32_t stride, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (vertex_count % 3 != 0) return fail(kInvalidArgument, "vertex_count must be a multiple of 3 (a triangle list)");
    Part p;
    p.kind = kPartTriangles;
    p.area = (unsigned char)area;
    if (std::int32_t e = read_positions(*g, buffer, offset, vertex_count, stride, 3, 0, p.verts); e != kOk) return e;
    p.tris.resize((size_t)vertex_count);
    for (std::int32_t i = 0; i < vertex_count; ++i) p.tris[(size_t)i] = i;
    finish_tris(*g, p);
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_triangles_2d(std::int32_t geom, GMBuffer buffer, std::int32_t offset, std::int32_t vertex_count,
                                          std::int32_t stride, double height, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (vertex_count % 3 != 0) return fail(kInvalidArgument, "vertex_count must be a multiple of 3 (a triangle list)");
    if (!is_num(height)) return fail(kInvalidArgument, "height must be a number");
    Part p;
    p.kind = kPartTriangles;
    p.area = (unsigned char)area;
    if (std::int32_t e = read_positions(*g, buffer, offset, vertex_count, stride, 2, height, p.verts); e != kOk) return e;
    p.tris.resize((size_t)vertex_count);
    for (std::int32_t i = 0; i < vertex_count; ++i) p.tris[(size_t)i] = i;
    // 2D input has no reliable winding: make every triangle face up
    for (size_t t = 0; t + 2 < p.tris.size(); t += 3)
    {
        const float* a = &p.verts[(size_t)p.tris[t] * 3];
        const float* b = &p.verts[(size_t)p.tris[t + 1] * 3];
        const float* c = &p.verts[(size_t)p.tris[t + 2] * 3];
        float e0[3], e1[3], n[3];
        dtVsub(e0, b, a);
        dtVsub(e1, c, a);
        dtVcross(n, e0, e1);
        if (n[1] < 0) std::swap(p.tris[t + 1], p.tris[t + 2]);
    }
    // finish_tris would flip mirrored mappings again: only drop bad triangles here
    const bool flip = geom_flips(*g);
    finish_tris(*g, p);
    if (flip)
        for (size_t t = 0; t + 2 < p.tris.size(); t += 3) std::swap(p.tris[t + 1], p.tris[t + 2]);
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_indexed(std::int32_t geom, GMBuffer vertices, std::int32_t vertex_offset, std::int32_t vertex_count,
                                     std::int32_t stride, GMBuffer indices, std::int32_t index_offset, std::int32_t index_count,
                                     std::int32_t index_size, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (index_size != 2 && index_size != 4) return fail(kInvalidArgument, "index_size must be 2 (u16) or 4 (u32)");
    if (index_count < 0 || index_count % 3 != 0) return fail(kInvalidArgument, "index_count must be a multiple of 3");
    if (!indices.data()) return fail(kInvalidArgument, "the index buffer does not exist");
    if (index_offset < 0 || (std::uint64_t)index_offset + (std::uint64_t)index_count * (std::uint64_t)index_size > indices.length())
        return fail(kBufferTooSmall, "the index buffer is too small for index_count indices");
    Part p;
    p.kind = kPartTriangles;
    p.area = (unsigned char)area;
    if (std::int32_t e = read_positions(*g, vertices, vertex_offset, vertex_count, stride, 3, 0, p.verts); e != kOk) return e;
    p.tris.resize((size_t)index_count);
    const unsigned char* ib = (const unsigned char*)indices.data() + index_offset;
    for (std::int32_t i = 0; i < index_count; ++i)
    {
        std::uint32_t v = 0;
        if (index_size == 2)
        {
            std::uint16_t s;
            std::memcpy(&s, ib + (size_t)i * 2, 2);
            v = s;
        }
        else std::memcpy(&v, ib + (size_t)i * 4, 4);
        if (v >= (std::uint32_t)vertex_count) return fail(kInvalidArgument, "index " + std::to_string(v) + " is out of range");
        p.tris[(size_t)i] = (int)v;
    }
    finish_tris(*g, p);
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_box(std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) return fail(kInvalidArgument, "corners must be numbers");
    float c[8][3];
    for (int i = 0; i < 8; ++i)
        geom_point(*g, (i & 1) ? x2 : x1, (i & 2) ? y2 : y1, (i & 4) ? z2 : z1, c[i]);
    float center[3] = {0, 0, 0};
    for (auto& v : c) dtVadd(center, center, v);
    dtVscale(center, center, 1.0f / 8.0f);
    // faces as corner index quads (bits: x, y, z)
    static const int faces[6][4] = {{0, 2, 6, 4}, {1, 3, 7, 5}, {0, 1, 5, 4}, {2, 3, 7, 6}, {0, 1, 3, 2}, {4, 5, 7, 6}};
    Part p;
    p.kind = kPartTriangles;
    p.area = (unsigned char)area;
    for (auto& f : faces)
    {
        float fc[3] = {0, 0, 0}, dir[3];
        for (int k = 0; k < 4; ++k) dtVadd(fc, fc, c[f[k]]);
        dtVscale(fc, fc, 0.25f);
        dtVsub(dir, fc, center);
        push_quad(p, c[f[0]], c[f[1]], c[f[2]], c[f[3]], dir);
    }
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_rect(std::int32_t geom, double a1, double b1, double a2, double b2, double height, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (!is_num3(a1, b1, height) || !is_num(a2) || !is_num(b2)) return fail(kInvalidArgument, "corners must be numbers");
    float c[4][3];
    const double as[4] = {a1, a1, a2, a2}, bs[4] = {b1, b2, b2, b1};
    for (int i = 0; i < 4; ++i)
    {
        if (g->axes == kYUp) geom_point(*g, as[i], height, bs[i], c[i]);
        else geom_point(*g, as[i], bs[i], height, c[i]);
    }
    const float up[3] = {0, 1, 0};
    Part p;
    p.kind = kPartTriangles;
    p.area = (unsigned char)area;
    push_quad(p, c[0], c[1], c[2], c[3], up);
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_area_box(std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) return fail(kInvalidArgument, "corners must be numbers");
    float a[3], b[3];
    to_rc(g->axes, x1, y1, z1, a);
    to_rc(g->axes, x2, y2, z2, b);
    const float mnx = std::min(a[0], b[0]), mxx = std::max(a[0], b[0]);
    const float mnz = std::min(a[2], b[2]), mxz = std::max(a[2], b[2]);
    Part p;
    p.kind = kPartVolume;
    p.area = (unsigned char)area;
    p.hmin = std::min(a[1], b[1]);
    p.hmax = std::max(a[1], b[1]);
    p.poly = {mnx, p.hmin, mnz, mxx, p.hmin, mnz, mxx, p.hmin, mxz, mnx, p.hmin, mxz};
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_area_polygon(std::int32_t geom, GMBuffer buffer, std::int32_t offset, std::int32_t point_count,
                                          double h1, double h2, std::int32_t area)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!valid_area(area)) return fail(kInvalidArgument, "area must be 0-63");
    if (point_count < 3 || point_count > 255) return fail(kInvalidArgument, "point_count must be 3-255");
    if (!is_num(h1) || !is_num(h2)) return fail(kInvalidArgument, "heights must be numbers");
    if (!buffer.data()) return fail(kInvalidArgument, "the buffer does not exist");
    if (offset < 0 || (std::uint64_t)offset + (std::uint64_t)point_count * 8 > buffer.length())
        return fail(kBufferTooSmall, "the buffer is too small for point_count points (8 bytes each)");
    Part p;
    p.kind = kPartVolume;
    p.area = (unsigned char)area;
    const float ha = height_to_rc(g->axes, h1), hb = height_to_rc(g->axes, h2);
    p.hmin = std::min(ha, hb);
    p.hmax = std::max(ha, hb);
    const unsigned char* base = (const unsigned char*)buffer.data() + offset;
    for (std::int32_t i = 0; i < point_count; ++i)
    {
        float f[2];
        std::memcpy(f, base + (size_t)i * 8, 8);
        if (!std::isfinite(f[0]) || !std::isfinite(f[1])) return fail(kInvalidArgument, "a point is not a number");
        p.poly.insert(p.poly.end(), {f[0], p.hmin, f[1]});
    }
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_add_link(std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2, double radius,
                                  bool bidirectional, std::int32_t area, std::int32_t flags)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (area < 1 || area > 63) return fail(kInvalidArgument, "a link's area must be 1-63");
    if (flags < 0 || flags > 0xffff) return fail(kInvalidArgument, "flags must be 0-65535");
    if (!(radius > 0) || !is_num(radius)) return fail(kInvalidArgument, "radius must be > 0");
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) return fail(kInvalidArgument, "points must be numbers");
    Part p;
    p.kind = kPartLink;
    p.area = (unsigned char)area;
    p.flags = (unsigned short)flags;
    p.radius = (float)radius;
    p.bidir = bidirectional;
    to_rc(g->axes, x1, y1, z1, p.a);
    to_rc(g->axes, x2, y2, z2, p.b);
    return add_part(*g, std::move(p));
}

std::int32_t recast_geom_remove(std::int32_t geom, std::int32_t part)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    auto it = std::find_if(g->parts.begin(), g->parts.end(), [&](const Part& p) { return p.id == part; });
    if (it == g->parts.end()) return fail(kInvalidArgument, "no part " + std::to_string(part) + " in the geometry");
    g->parts.erase(it);
    set_ok();
    return kOk;
}

std::int32_t recast_geom_set_enabled(std::int32_t geom, std::int32_t part, bool enabled)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    for (Part& p : g->parts)
        if (p.id == part)
        {
            p.enabled = enabled;
            set_ok();
            return kOk;
        }
    return fail(kInvalidArgument, "no part " + std::to_string(part) + " in the geometry");
}

std::int32_t recast_geom_set_area_flags(std::int32_t geom, std::int32_t area, std::int32_t flags)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (area < 1 || area > 63) return fail(kInvalidArgument, "area must be 1-63");
    if (flags < 0 || flags > 0xffff) return fail(kInvalidArgument, "flags must be 0-65535");
    g->area_flags[area] = (unsigned short)flags;
    set_ok();
    return kOk;
}

RecastGeomInfo recast_geom_get_info(std::int32_t geom)
{
    RecastGeomInfo r{};
    auto g = get_geom(geom);
    if (!g)
    {
        r.error = kInvalidHandle;
        return r;
    }
    r.axes = g->axes;
    bool first = true;
    float mn[3]{}, mx[3]{};
    for (const Part& p : g->parts)
    {
        if (!p.enabled) continue;
        if (p.kind == kPartVolume) { ++r.volumes; continue; }
        if (p.kind == kPartLink) { ++r.links; continue; }
        ++r.parts;
        r.triangles += (std::int32_t)(p.tris.size() / 3);
        r.vertices += (std::int32_t)(p.verts.size() / 3);
        for (size_t i = 0; i + 2 < p.verts.size(); i += 3)
        {
            if (first) { dtVcopy(mn, &p.verts[i]); dtVcopy(mx, &p.verts[i]); first = false; }
            else { dtVmin(mn, &p.verts[i]); dtVmax(mx, &p.verts[i]); }
        }
    }
    if (!first)
    {
        double ax, ay, az, bx, by, bz;
        from_rc(g->axes, mn, ax, ay, az);
        from_rc(g->axes, mx, bx, by, bz);
        r.min_x = std::min(ax, bx); r.max_x = std::max(ax, bx);
        r.min_y = std::min(ay, by); r.max_y = std::max(ay, by);
        r.min_z = std::min(az, bz); r.max_z = std::max(az, bz);
    }
    set_ok();
    return r;
}

// ======================================================================================================================
// Navmeshes
// ======================================================================================================================
std::int32_t recast_navmesh_build(std::int32_t geom, const std::optional<RecastConfig>& config)
{
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    auto in = snapshot_geom(*g);
    BuildParams p;
    if (!resolve_params(*in, config, p)) return last_code();
    auto nm = build_navmesh(*in, p, nullptr);
    if (!nm) return last_code();
    std::lock_guard<std::mutex> lk(g_mtx);
    if (handle_count_locked() >= kMaxHandles) return fail(kLimitReached, "too many handles");
    const std::int32_t id = new_id_locked();
    g_navs[id] = std::move(nm);
    set_ok();
    return id;
}

std::int32_t recast_navmesh_build_async(std::int32_t geom, const std::optional<RecastConfig>& config, const GMFunction& callback)
{
    reap_jobs();
    auto g = get_geom(geom);
    if (!g) return kInvalidHandle;
    if (!callback) return fail(kInvalidArgument, "callback must be a function");
    auto in = snapshot_geom(*g);
    BuildParams p;
    if (!resolve_params(*in, config, p)) return last_code();
    const std::int32_t request = g_next_request++;
    auto job = std::make_unique<AsyncJob>();
    AsyncJob* jp = job.get();
    GMFunction cb = callback;
    {
        std::lock_guard<std::mutex> lk(g_jobs_mtx);
        if (g_jobs.size() >= 16) return fail(kBusy, "16 async builds are running already");
        job->thread = std::thread([in, p, cb, request, jp]() {
            RecastBuildResult r{};
            r.request = request;
            const double t0 = now_ms();
            auto nm = build_navmesh(*in, p, &g_cancel);
            r.build_ms = now_ms() - t0;
            if (nm)
            {
                std::lock_guard<std::mutex> lk(g_mtx);
                if (handle_count_locked() < kMaxHandles)
                {
                    r.navmesh = new_id_locked();
                    g_navs[r.navmesh] = std::move(nm);
                    r.success = true;
                    r.error = kOk;
                }
                else
                {
                    r.error = kLimitReached;
                    r.message = "too many handles";
                }
            }
            else
            {
                r.error = last_code();
                r.message = last_message();
            }
            if (!g_cancel.load()) cb.call(r);
            jp->done = true;
        });
        g_jobs.push_back(std::move(job));
    }
    set_ok();
    return request;
}

std::int32_t recast_navmesh_destroy(std::int32_t navmesh)
{
    std::shared_ptr<NavMesh> keep; // freed outside the lock
    std::lock_guard<std::mutex> lk(g_mtx);
    auto it = g_navs.find(navmesh);
    if (it == g_navs.end()) return fail(kInvalidHandle, "invalid navmesh handle " + std::to_string(navmesh));
    keep = std::move(it->second);
    g_navs.erase(it);
    set_ok();
    return kOk;
}

RecastNavMeshInfo recast_navmesh_get_info(std::int32_t navmesh)
{
    RecastNavMeshInfo r{};
    auto nm = get_nav(navmesh);
    if (!nm)
    {
        r.error = kInvalidHandle;
        return r;
    }
    const BuildParams& p = nm->p;
    r.kind = p.kind;
    r.axes = p.axes;
    r.tiles_x = p.tw;
    r.tiles_y = p.th;
    const dtNavMesh* nav = nm->nav;
    for (int i = 0; i < nav->getMaxTiles(); ++i)
    {
        const dtMeshTile* t = nav->getTile(i);
        if (!t || !t->header) continue;
        ++r.tiles;
        r.polys += t->header->polyCount - t->header->offMeshConCount;
        r.verts += t->header->vertCount;
        r.links += t->header->offMeshConCount;
        r.data_size += t->dataSize;
    }
    if (nm->tc)
    {
        for (int i = 0; i < nm->tc->getObstacleCount(); ++i)
        {
            const dtTileCacheObstacle* ob = nm->tc->getObstacle(i);
            if (ob && ob->state != DT_OBSTACLE_EMPTY) ++r.obstacles;
        }
        r.max_obstacles = p.max_obstacles;
        for (int i = 0; i < nm->tc->getTileCount(); ++i)
        {
            const dtCompressedTile* t = nm->tc->getTile(i);
            if (t && t->header) r.cache_size += t->dataSize;
        }
    }
    r.cell_size = p.cs;
    r.cell_height = p.ch;
    r.tile_size = p.tile_size;
    r.agent_radius = p.agent_radius;
    r.agent_height = p.agent_height;
    r.agent_max_climb = p.agent_climb;
    double ax, ay, az, bx, by, bz;
    from_rc(p.axes, p.bmin, ax, ay, az);
    float top[3];
    dtVcopy(top, p.bmax);
    if (p.kind != kSolo)
    {
        top[0] = p.bmin[0] + (float)(p.tw * p.tile_size) * p.cs;
        top[2] = p.bmin[2] + (float)(p.th * p.tile_size) * p.cs;
    }
    from_rc(p.axes, top, bx, by, bz);
    r.min_x = std::min(ax, bx); r.max_x = std::max(ax, bx);
    r.min_y = std::min(ay, by); r.max_y = std::max(ay, by);
    r.min_z = std::min(az, bz); r.max_z = std::max(az, bz);
    r.build_ms = nm->build_ms;
    r.input_triangles = nm->input_tris;
    r.walkable_triangles = nm->walkable_tris;
    set_ok();
    return r;
}

namespace
{
    bool tile_of(const NavMesh& nm, const float* rc, int& tx, int& ty)
    {
        const float tws = nm.p.kind == kSolo ? std::max(nm.p.bmax[0] - nm.p.bmin[0], 1e-6f) : (float)nm.p.tile_size * nm.p.cs;
        const float ths = nm.p.kind == kSolo ? std::max(nm.p.bmax[2] - nm.p.bmin[2], 1e-6f) : (float)nm.p.tile_size * nm.p.cs;
        tx = (int)std::floor((rc[0] - nm.p.bmin[0]) / tws);
        ty = (int)std::floor((rc[2] - nm.p.bmin[2]) / ths);
        return tx >= 0 && ty >= 0 && tx < nm.p.tw && ty < nm.p.th;
    }

    std::shared_ptr<BuildInput> geom_for(const NavMesh& nm, std::int32_t geom)
    {
        auto g = get_geom(geom);
        if (!g) return nullptr;
        if (g->axes != nm.p.axes)
        {
            fail(kInvalidArgument, "the geometry's axes differ from the navmesh's");
            return nullptr;
        }
        return snapshot_geom(*g);
    }
}

std::int32_t recast_navmesh_rebuild_area(std::int32_t navmesh, std::int32_t geom, double x1, double y1, double z1, double x2,
                                         double y2, double z2)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (nm->p.kind == kSolo) return fail(kNotSupported, "a solo navmesh cannot rebuild tiles (build with tile_size > 0)");
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) return fail(kInvalidArgument, "corners must be numbers");
    auto in = geom_for(*nm, geom);
    if (!in) return last_code();
    float a[3], b[3];
    to_rc(nm->p.axes, x1, y1, z1, a);
    to_rc(nm->p.axes, x2, y2, z2, b);
    const float ts = (float)nm->p.tile_size * nm->p.cs;
    // a change reaches the tiles around it through their border (the agent radius + 3 cells, as in the build)
    const float pad = ((float)std::ceil(nm->p.agent_radius / nm->p.cs) + 3.0f) * nm->p.cs;
    const int tx0 = std::max(0, (int)std::floor((std::min(a[0], b[0]) - pad - nm->p.bmin[0]) / ts));
    const int tx1 = std::min(nm->p.tw - 1, (int)std::floor((std::max(a[0], b[0]) + pad - nm->p.bmin[0]) / ts));
    const int ty0 = std::max(0, (int)std::floor((std::min(a[2], b[2]) - pad - nm->p.bmin[2]) / ts));
    const int ty1 = std::min(nm->p.th - 1, (int)std::floor((std::max(a[2], b[2]) + pad - nm->p.bmin[2]) / ts));
    const double t0 = now_ms();
    int n = 0, input = 0, walk = 0;
    for (int ty = ty0; ty <= ty1; ++ty)
        for (int tx = tx0; tx <= tx1; ++tx)
        {
            if (std::int32_t e = rebuild_tile(*nm, *in, tx, ty); e != kOk) return e;
            input += nm->input_tris;
            walk += nm->walkable_tris;
            ++n;
        }
    nm->input_tris = input;
    nm->walkable_tris = walk;
    nm->build_ms = now_ms() - t0;
    set_ok();
    return n;
}

std::int32_t recast_navmesh_rebuild_tile(std::int32_t navmesh, std::int32_t geom, std::int32_t tx, std::int32_t ty)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (nm->p.kind == kSolo) return fail(kNotSupported, "a solo navmesh cannot rebuild tiles (build with tile_size > 0)");
    auto in = geom_for(*nm, geom);
    if (!in) return last_code();
    return rebuild_tile(*nm, *in, tx, ty);
}

std::int32_t recast_navmesh_remove_tile(std::int32_t navmesh, std::int32_t tx, std::int32_t ty)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    return remove_tile(*nm, tx, ty);
}

std::int32_t recast_navmesh_tile_x(std::int32_t navmesh, double x, double y, double z)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    float rc[3];
    to_rc(nm->p.axes, x, y, z, rc);
    int tx, ty;
    set_ok();
    return tile_of(*nm, rc, tx, ty) ? tx : -1;
}

std::int32_t recast_navmesh_tile_y(std::int32_t navmesh, double x, double y, double z)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    float rc[3];
    to_rc(nm->p.axes, x, y, z, rc);
    int tx, ty;
    set_ok();
    return tile_of(*nm, rc, tx, ty) ? ty : -1;
}

std::int32_t recast_navmesh_update(std::int32_t navmesh, double dt)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    set_ok();
    if (!nm->tc) return 1;
    bool up_to_date = false;
    const dtStatus st = nm->tc->update((float)std::max(0.0, dt), nm->nav, &up_to_date);
    if (dtStatusFailed(st)) return fail(kFailed, "tile cache update failed");
    return up_to_date ? 1 : 0;
}

std::int32_t recast_navmesh_set_query_extents(std::int32_t navmesh, double horizontal, double vertical)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (!(horizontal > 0) || !(vertical > 0) || !is_num(horizontal) || !is_num(vertical))
        return fail(kInvalidArgument, "extents must be > 0");
    nm->ext[0] = nm->ext[2] = (float)horizontal;
    nm->ext[1] = (float)vertical;
    set_ok();
    return kOk;
}

std::int32_t recast_navmesh_set_area_flags(std::int32_t navmesh, std::int32_t area, std::int32_t flags)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (area < 1 || area > 63) return fail(kInvalidArgument, "area must be 1-63");
    if (flags < 0 || flags > 0xffff) return fail(kInvalidArgument, "flags must be 0-65535");
    nm->area_flags[area] = (unsigned short)flags;
    std::int32_t n = 0;
    dtNavMesh* nav = nm->nav;
    for (int i = 0; i < nav->getMaxTiles(); ++i)
    {
        const dtMeshTile* t = static_cast<const dtNavMesh*>(nav)->getTile(i);
        if (!t || !t->header) continue;
        const dtPolyRef base = nav->getPolyRefBase(t);
        for (int j = 0; j < t->header->polyCount; ++j)
        {
            if (t->polys[j].getArea() != area) continue;
            nav->setPolyFlags(base | (dtPolyRef)j, (unsigned short)flags);
            ++n;
        }
    }
    // links built later take their flags from the geometry; keep the navmesh's own copy in step for tile cache rebuilds
    for (size_t i = 0; i < nm->links.areas.size(); ++i)
        if (nm->links.areas[i] == area) nm->links.flags[i] = (unsigned short)flags;
    set_ok();
    return n;
}

std::int32_t recast_navmesh_save_size(std::int32_t navmesh)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    const std::int32_t n = save_size(*nm);
    if (n >= 0) set_ok();
    return n;
}

std::int32_t recast_navmesh_save(std::int32_t navmesh, GMBuffer buffer, std::int32_t offset)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (!buffer.data()) return fail(kInvalidArgument, "the buffer does not exist");
    if (offset < 0 || (std::uint64_t)offset > buffer.length()) return fail(kInvalidArgument, "offset is outside the buffer");
    return save_navmesh(*nm, (unsigned char*)buffer.data() + offset, (size_t)(buffer.length() - (std::uint64_t)offset));
}

std::int32_t recast_navmesh_load(GMBuffer buffer, std::int32_t offset, std::int32_t size)
{
    if (!buffer.data()) return fail(kInvalidArgument, "the buffer does not exist");
    if (offset < 0 || size <= 0 || (std::uint64_t)offset + (std::uint64_t)size > buffer.length())
        return fail(kInvalidArgument, "offset / size are outside the buffer");
    auto nm = load_navmesh((const unsigned char*)buffer.data() + offset, (size_t)size);
    if (!nm) return last_code();
    std::lock_guard<std::mutex> lk(g_mtx);
    if (handle_count_locked() >= kMaxHandles) return fail(kLimitReached, "too many handles");
    const std::int32_t id = new_id_locked();
    g_navs[id] = std::move(nm);
    set_ok();
    return id;
}

// ======================================================================================================================
// Polygons
// ======================================================================================================================
namespace
{
    bool poly_ref(const NavMesh& nm, double poly, dtPolyRef& ref)
    {
        if (!(poly >= 1) || poly > 4294967295.0 || poly != std::floor(poly))
        {
            fail(kInvalidArgument, "invalid poly ref");
            return false;
        }
        ref = (dtPolyRef)poly;
        if (!nm.nav->isValidPolyRef(ref))
        {
            fail(kInvalidArgument, "poly ref " + std::to_string((std::uint64_t)ref) + " is not on this navmesh");
            return false;
        }
        return true;
    }
}

std::int32_t recast_poly_get_flags(std::int32_t navmesh, double poly)
{
    auto nm = get_nav(navmesh);
    if (!nm) return -1;
    dtPolyRef ref;
    if (!poly_ref(*nm, poly, ref)) return -1;
    unsigned short f = 0;
    nm->nav->getPolyFlags(ref, &f);
    set_ok();
    return f;
}

std::int32_t recast_poly_set_flags(std::int32_t navmesh, double poly, std::int32_t flags)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (flags < 0 || flags > 0xffff) return fail(kInvalidArgument, "flags must be 0-65535");
    dtPolyRef ref;
    if (!poly_ref(*nm, poly, ref)) return kInvalidArgument;
    nm->nav->setPolyFlags(ref, (unsigned short)flags);
    set_ok();
    return kOk;
}

std::int32_t recast_poly_get_area(std::int32_t navmesh, double poly)
{
    auto nm = get_nav(navmesh);
    if (!nm) return -1;
    dtPolyRef ref;
    if (!poly_ref(*nm, poly, ref)) return -1;
    set_ok();
    return poly_area(*nm, ref);
}

std::int32_t recast_poly_set_area(std::int32_t navmesh, double poly, std::int32_t area)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (area < 0 || area > 63) return fail(kInvalidArgument, "area must be 0-63");
    dtPolyRef ref;
    if (!poly_ref(*nm, poly, ref)) return kInvalidArgument;
    nm->nav->setPolyArea(ref, (unsigned char)area);
    set_ok();
    return kOk;
}

// ======================================================================================================================
// Obstacles
// ======================================================================================================================
namespace
{
    std::shared_ptr<NavMesh> get_cache(std::int32_t navmesh)
    {
        auto nm = get_nav(navmesh);
        if (nm && !nm->tc)
        {
            fail(kNotSupported, "this navmesh has no tile cache: build it with config.obstacles = true");
            return nullptr;
        }
        return nm;
    }
    double obstacle_status(dtStatus st, dtObstacleRef ref)
    {
        if (dtStatusSucceed(st) && ref)
        {
            set_ok();
            return (double)ref;
        }
        if (st & DT_BUFFER_TOO_SMALL) return fail(kBusy, "too many obstacle requests at once: call recast_navmesh_update first");
        if (st & DT_OUT_OF_MEMORY) return fail(kLimitReached, "max_obstacles reached");
        return fail(kFailed, "could not add the obstacle");
    }
}

double recast_obstacle_add_cylinder(std::int32_t navmesh, double x, double y, double z, double radius, double height)
{
    auto nm = get_cache(navmesh);
    if (!nm) return last_code();
    if (!is_num3(x, y, z) || !(radius > 0) || !(height > 0) || !is_num(radius) || !is_num(height))
        return fail(kInvalidArgument, "position must be numbers, radius and height > 0");
    float p[3];
    to_rc(nm->p.axes, x, y, z, p);
    dtObstacleRef ref = 0;
    const dtStatus st = nm->tc->addObstacle(p, (float)radius, (float)height, &ref);
    return obstacle_status(st, ref);   // two statements: argument order is unspecified (MSVC reads ref first)
}

double recast_obstacle_add_box(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto nm = get_cache(navmesh);
    if (!nm) return last_code();
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) return fail(kInvalidArgument, "corners must be numbers");
    float a[3], b[3], mn[3], mx[3];
    to_rc(nm->p.axes, x1, y1, z1, a);
    to_rc(nm->p.axes, x2, y2, z2, b);
    for (int i = 0; i < 3; ++i)
    {
        mn[i] = std::min(a[i], b[i]);
        mx[i] = std::max(a[i], b[i]);
    }
    dtObstacleRef ref = 0;
    const dtStatus st = nm->tc->addBoxObstacle(mn, mx, &ref);
    return obstacle_status(st, ref);   // two statements: argument order is unspecified (MSVC reads ref first)
}

double recast_obstacle_add_oriented_box(std::int32_t navmesh, double x, double y, double z, double half_x, double half_y,
                                        double half_z, double angle)
{
    auto nm = get_cache(navmesh);
    if (!nm) return last_code();
    if (!is_num3(x, y, z) || !is_num3(half_x, half_y, half_z) || !is_num(angle) || half_x <= 0 || half_y <= 0 || half_z <= 0)
        return fail(kInvalidArgument, "position and angle must be numbers, half sizes > 0");
    float c[3], h[3];
    to_rc(nm->p.axes, x, y, z, c);
    to_rc(nm->p.axes, half_x, half_y, half_z, h);
    for (float& v : h) v = std::fabs(v);
    // Detour's box x axis is (cos a, -sin a) on Recast x/z: the direction of point_direction(a) on the ground plane
    const float rad = (float)(angle * 3.14159265358979323846 / 180.0);
    dtObstacleRef ref = 0;
    const dtStatus st = nm->tc->addBoxObstacle(c, h, rad, &ref);
    return obstacle_status(st, ref);   // two statements: argument order is unspecified (MSVC reads ref first)
}

std::int32_t recast_obstacle_remove(std::int32_t navmesh, double obstacle)
{
    auto nm = get_cache(navmesh);
    if (!nm) return last_code();
    if (!(obstacle >= 1) || obstacle > 4294967295.0) return fail(kInvalidArgument, "invalid obstacle id");
    const dtObstacleRef ref = (dtObstacleRef)obstacle;
    const dtTileCacheObstacle* ob = nm->tc->getObstacleByRef(ref);
    if (!ob || ob->state == DT_OBSTACLE_EMPTY || ob->state == DT_OBSTACLE_REMOVING)
        return fail(kInvalidArgument, "no obstacle " + std::to_string((std::uint64_t)ref));
    const dtStatus st = nm->tc->removeObstacle(ref);
    if (st & DT_BUFFER_TOO_SMALL) return fail(kBusy, "too many obstacle requests at once: call recast_navmesh_update first");
    if (dtStatusFailed(st)) return fail(kFailed, "could not remove the obstacle");
    set_ok();
    return kOk;
}

std::int32_t recast_obstacle_remove_all(std::int32_t navmesh)
{
    auto nm = get_cache(navmesh);
    if (!nm) return last_code();
    std::int32_t n = 0;
    for (int i = 0; i < nm->tc->getObstacleCount(); ++i)
    {
        const dtTileCacheObstacle* ob = nm->tc->getObstacle(i);
        if (!ob || ob->state == DT_OBSTACLE_EMPTY || ob->state == DT_OBSTACLE_REMOVING) continue;
        const dtObstacleRef ref = nm->tc->getObstacleRef(ob);
        dtStatus st = nm->tc->removeObstacle(ref);
        for (int k = 0; k < 64 && (st & DT_BUFFER_TOO_SMALL); ++k)
        {
            nm->tc->update(0, nm->nav, nullptr); // drains the request queue
            st = nm->tc->removeObstacle(ref);
        }
        if (dtStatusSucceed(st)) ++n;
    }
    set_ok();
    return n;
}

// ======================================================================================================================
// Filters
// ======================================================================================================================
std::int32_t recast_filter_create()
{
    auto f = std::make_shared<Filter>();
    std::lock_guard<std::mutex> lk(g_mtx);
    if (handle_count_locked() >= kMaxHandles) return fail(kLimitReached, "too many handles");
    const std::int32_t id = new_id_locked();
    g_filters[id] = std::move(f);
    set_ok();
    return id;
}

std::int32_t recast_filter_destroy(std::int32_t filter)
{
    std::lock_guard<std::mutex> lk(g_mtx);
    if (!g_filters.erase(filter)) return fail(kInvalidHandle, "invalid filter handle " + std::to_string(filter));
    set_ok();
    return kOk;
}

namespace
{
    std::shared_ptr<Filter> own_filter(std::int32_t filter)
    {
        if (filter == 0)
        {
            fail(kInvalidArgument, "filter 0 (the default filter) cannot be changed: make one with recast_filter_create");
            return nullptr;
        }
        auto f = find_in(g_filters, filter);
        if (!f) fail(kInvalidHandle, "invalid filter handle " + std::to_string(filter));
        return f;
    }
}

std::int32_t recast_filter_set_area_cost(std::int32_t filter, std::int32_t area, double cost)
{
    auto f = own_filter(filter);
    if (!f) return last_code();
    if (area < 0 || area > 63) return fail(kInvalidArgument, "area must be 0-63");
    if (!(cost >= 0) || !is_num(cost)) return fail(kInvalidArgument, "cost must be >= 0");
    f->f.setAreaCost(area, (float)cost);
    set_ok();
    return kOk;
}

double recast_filter_get_area_cost(std::int32_t filter, std::int32_t area)
{
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return last_code();
    if (area < 0 || area > 63) return fail(kInvalidArgument, "area must be 0-63");
    set_ok();
    return f->getAreaCost(area);
}

std::int32_t recast_filter_set_include_flags(std::int32_t filter, std::int32_t flags)
{
    auto f = own_filter(filter);
    if (!f) return last_code();
    if (flags < 0 || flags > 0xffff) return fail(kInvalidArgument, "flags must be 0-65535");
    f->f.setIncludeFlags((unsigned short)flags);
    set_ok();
    return kOk;
}

std::int32_t recast_filter_set_exclude_flags(std::int32_t filter, std::int32_t flags)
{
    auto f = own_filter(filter);
    if (!f) return last_code();
    if (flags < 0 || flags > 0xffff) return fail(kInvalidArgument, "flags must be 0-65535");
    f->f.setExcludeFlags((unsigned short)flags);
    set_ok();
    return kOk;
}

std::int32_t recast_filter_get_include_flags(std::int32_t filter)
{
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return last_code();
    set_ok();
    return f->getIncludeFlags();
}

std::int32_t recast_filter_get_exclude_flags(std::int32_t filter)
{
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return last_code();
    set_ok();
    return f->getExcludeFlags();
}

// ======================================================================================================================
// Queries
// ======================================================================================================================
RecastPoint recast_find_nearest(std::int32_t navmesh, double x, double y, double z, double horizontal, double vertical,
                                std::int32_t filter)
{
    auto nm = get_nav(navmesh);
    if (!nm) return point_error(kInvalidHandle);
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return point_error(kInvalidHandle);
    if (!is_num3(x, y, z) || !(horizontal > 0) || !(vertical > 0))
        return point_error(fail(kInvalidArgument, "position must be numbers, extents > 0"));
    float p[3], out[3];
    to_rc(nm->p.axes, x, y, z, p);
    const float ext[3] = {(float)horizontal, (float)vertical, (float)horizontal};
    dtPolyRef ref = 0;
    bool over = false;
    const dtStatus st = nm->query->findNearestPoly(p, ext, f, &ref, out, &over);
    if (dtStatusFailed(st) || !ref) return point_error(fail(kNotFound, "no navmesh polygon within the extents"));
    return point_result(nm->p.axes, out, ref, over, poly_area(*nm, ref));
}

RecastPathResult recast_find_path(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2,
                                  std::int32_t filter, GMBuffer buffer, std::int32_t offset, std::int32_t max_points,
                                  std::int32_t options)
{
    RecastPathResult r{};
    auto nm = get_nav(navmesh);
    if (!nm) { r.error = kInvalidHandle; return r; }
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) { r.error = kInvalidHandle; return r; }
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) { r.error = fail(kInvalidArgument, "points must be numbers"); return r; }
    if (options < 0 || options > 2) { r.error = fail(kInvalidArgument, "options must be a RecastPathOptions value"); return r; }
    if (max_points < 0) { r.error = fail(kInvalidArgument, "max_points must be >= 0"); return r; }
    if (max_points > 0)
    {
        if (!buffer.data()) { r.error = fail(kInvalidArgument, "the buffer does not exist"); return r; }
        if (offset < 0 || (std::uint64_t)offset + (std::uint64_t)max_points * 16 > buffer.length())
        {
            r.error = fail(kBufferTooSmall, "the buffer needs offset + max_points * 16 bytes");
            return r;
        }
    }
    const int axes = nm->p.axes;
    float a[3], b[3], sa[3], sb[3];
    to_rc(axes, x1, y1, z1, a);
    to_rc(axes, x2, y2, z2, b);
    dtPolyRef ra = 0, rb = 0;
    if (!nearest(*nm, f, a, ra, sa)) { r.error = fail(kNotFound, "the start is not near the navmesh"); return r; }
    if (!nearest(*nm, f, b, rb, sb)) { r.error = fail(kNotFound, "the end is not near the navmesh"); return r; }

    constexpr int kMaxPolys = 4096;
    static thread_local std::vector<dtPolyRef> polys(kMaxPolys);
    int npolys = 0;
    const dtStatus st = nm->query->findPath(ra, rb, sa, sb, f, polys.data(), &npolys, kMaxPolys);
    if (dtStatusFailed(st) || npolys == 0) { r.error = fail(kNotFound, "no path"); return r; }
    float end[3];
    dtVcopy(end, sb);
    r.partial = (st & DT_PARTIAL_RESULT) != 0 || polys[(size_t)npolys - 1] != rb;
    if (polys[(size_t)npolys - 1] != rb) nm->query->closestPointOnPoly(polys[(size_t)npolys - 1], sb, end, nullptr);

    constexpr int kMaxStraight = 4096;
    static thread_local std::vector<float> spath(kMaxStraight * 3);
    static thread_local std::vector<unsigned char> sflags(kMaxStraight);
    static thread_local std::vector<dtPolyRef> srefs(kMaxStraight);
    int nstraight = 0;
    const int opts = options == 1 ? DT_STRAIGHTPATH_AREA_CROSSINGS : options == 2 ? DT_STRAIGHTPATH_ALL_CROSSINGS : 0;
    nm->query->findStraightPath(sa, end, polys.data(), npolys, spath.data(), sflags.data(), srefs.data(), &nstraight,
                                kMaxStraight, opts);
    if (nstraight == 0) { r.error = fail(kNotFound, "no path"); return r; }
    r.total = nstraight;
    r.polys = npolys;
    r.count = std::min(nstraight, max_points);
    double len = 0;
    for (int i = 1; i < nstraight; ++i) len += dtVdist(&spath[(size_t)(i - 1) * 3], &spath[(size_t)i * 3]);
    r.length = len;
    unsigned char* out = max_points > 0 ? (unsigned char*)buffer.data() + offset : nullptr;
    for (int i = 0; i < r.count; ++i)
    {
        double ux, uy, uz;
        from_rc(axes, &spath[(size_t)i * 3], ux, uy, uz);
        const float v[3] = {(float)ux, (float)uy, (float)uz};
        unsigned char rec[16]{};
        std::memcpy(rec, v, 12);
        unsigned char fl = 0;
        if (sflags[(size_t)i] & DT_STRAIGHTPATH_START) fl |= 1;
        if (sflags[(size_t)i] & DT_STRAIGHTPATH_END) fl |= 2;
        if (sflags[(size_t)i] & DT_STRAIGHTPATH_OFFMESH_CONNECTION) fl |= 4;
        rec[12] = fl;
        rec[13] = poly_area(*nm, srefs[(size_t)i]);
        std::memcpy(out + (size_t)i * 16, rec, 16);
    }
    from_rc(axes, &spath[0], r.start_x, r.start_y, r.start_z);
    from_rc(axes, &spath[(size_t)(nstraight - 1) * 3], r.end_x, r.end_y, r.end_z);
    r.found = true;
    r.error = kOk;
    set_ok();
    return r;
}

RecastRaycastResult recast_raycast(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2,
                                   std::int32_t filter)
{
    RecastRaycastResult r{};
    auto nm = get_nav(navmesh);
    if (!nm) { r.error = kInvalidHandle; return r; }
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) { r.error = kInvalidHandle; return r; }
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) { r.error = fail(kInvalidArgument, "points must be numbers"); return r; }
    const int axes = nm->p.axes;
    float a[3], b[3], sa[3];
    to_rc(axes, x1, y1, z1, a);
    to_rc(axes, x2, y2, z2, b);
    dtPolyRef ra = 0;
    if (!nearest(*nm, f, a, ra, sa)) { r.error = fail(kNotFound, "the start is not near the navmesh"); return r; }
    float t = 0, n[3] = {0, 0, 0};
    dtPolyRef path[256];
    int npath = 0;
    const dtStatus st = nm->query->raycast(ra, sa, b, f, &t, n, path, &npath, 256);
    if (dtStatusFailed(st)) { r.error = fail(kFailed, "raycast failed"); return r; }
    float hit[3];
    if (t >= 1.0f || t == FLT_MAX)
    {
        r.hit = false;
        r.t = 1.0;
        dtVcopy(hit, b);
    }
    else
    {
        r.hit = true;
        r.t = t;
        dtVlerp(hit, sa, b, t);
    }
    if (npath > 0)
    {
        float h = hit[1];
        if (dtStatusSucceed(nm->query->getPolyHeight(path[npath - 1], hit, &h))) hit[1] = h;
    }
    from_rc(axes, hit, r.x, r.y, r.z);
    if (r.hit) from_rc(axes, n, r.nx, r.ny, r.nz);
    // directions: drop the translation part of the mapping (from_rc is linear)
    r.error = kOk;
    set_ok();
    return r;
}

RecastPoint recast_random_point(std::int32_t navmesh, std::int32_t filter)
{
    auto nm = get_nav(navmesh);
    if (!nm) return point_error(kInvalidHandle);
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return point_error(kInvalidHandle);
    dtPolyRef ref = 0;
    float p[3];
    if (dtStatusFailed(nm->query->findRandomPoint(f, frand, &ref, p)) || !ref)
        return point_error(fail(kNotFound, "no polygon passes the filter"));
    return point_result(nm->p.axes, p, ref, true, poly_area(*nm, ref));
}

RecastPoint recast_random_point_around(std::int32_t navmesh, double x, double y, double z, double radius, std::int32_t filter)
{
    auto nm = get_nav(navmesh);
    if (!nm) return point_error(kInvalidHandle);
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return point_error(kInvalidHandle);
    if (!is_num3(x, y, z) || !(radius > 0) || !is_num(radius)) return point_error(fail(kInvalidArgument, "position must be numbers, radius > 0"));
    float a[3], sa[3], p[3];
    to_rc(nm->p.axes, x, y, z, a);
    dtPolyRef ra = 0, ref = 0;
    if (!nearest(*nm, f, a, ra, sa)) return point_error(fail(kNotFound, "the point is not near the navmesh"));
    // findRandomPointAroundCircle picks a polygon touching the circle, then any point of it: on a large polygon
    // that point can be far outside. Keep the first point inside; otherwise pull the best one back towards the
    // centre along the surface (it stays reachable and on the navmesh)
    const float r2 = (float)(radius * radius);
    float best[3] = {0, 0, 0};
    dtPolyRef best_ref = 0;
    float best_d = FLT_MAX;
    for (int i = 0; i < 16; ++i)
    {
        if (dtStatusFailed(nm->query->findRandomPointAroundCircle(ra, sa, (float)radius, f, frand, &ref, p)) || !ref) continue;
        const float d = dtVdist2DSqr(p, sa);
        if (d <= r2) return point_result(nm->p.axes, p, ref, true, poly_area(*nm, ref));
        if (d < best_d) { best_d = d; best_ref = ref; dtVcopy(best, p); }
    }
    if (!best_ref) return point_error(fail(kNotFound, "no point found"));
    // a random point of the disc, walked to from the centre (slides along walls)
    const float ang = frand() * 6.2831853f, rr = (float)radius * dtMathSqrtf(frand());
    float goal[3] = {sa[0] + dtMathCosf(ang) * rr, sa[1], sa[2] + dtMathSinf(ang) * rr}, out[3];
    dtPolyRef visited[64];
    int nvisited = 0;
    if (dtStatusFailed(nm->query->moveAlongSurface(ra, sa, goal, f, out, visited, &nvisited, 64)) || nvisited == 0)
        return point_result(nm->p.axes, best, best_ref, true, poly_area(*nm, best_ref));
    float h = out[1];
    if (dtStatusSucceed(nm->query->getPolyHeight(visited[nvisited - 1], out, &h))) out[1] = h;
    return point_result(nm->p.axes, out, visited[nvisited - 1], true, poly_area(*nm, visited[nvisited - 1]));
}

RecastPoint recast_move_along_surface(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2,
                                      std::int32_t filter)
{
    auto nm = get_nav(navmesh);
    if (!nm) return point_error(kInvalidHandle);
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return point_error(kInvalidHandle);
    if (!is_num3(x1, y1, z1) || !is_num3(x2, y2, z2)) return point_error(fail(kInvalidArgument, "points must be numbers"));
    float a[3], b[3], sa[3], out[3];
    to_rc(nm->p.axes, x1, y1, z1, a);
    to_rc(nm->p.axes, x2, y2, z2, b);
    dtPolyRef ra = 0;
    if (!nearest(*nm, f, a, ra, sa)) return point_error(fail(kNotFound, "the start is not near the navmesh"));
    dtPolyRef visited[64];
    int nvisited = 0;
    if (dtStatusFailed(nm->query->moveAlongSurface(ra, sa, b, f, out, visited, &nvisited, 64)) || nvisited == 0)
        return point_error(fail(kFailed, "moveAlongSurface failed"));
    float h = out[1];
    if (dtStatusSucceed(nm->query->getPolyHeight(visited[nvisited - 1], out, &h))) out[1] = h;
    return point_result(nm->p.axes, out, visited[nvisited - 1], true, poly_area(*nm, visited[nvisited - 1]));
}

RecastWallResult recast_distance_to_wall(std::int32_t navmesh, double x, double y, double z, double max_radius, std::int32_t filter)
{
    RecastWallResult r{};
    auto nm = get_nav(navmesh);
    if (!nm) { r.error = kInvalidHandle; return r; }
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) { r.error = kInvalidHandle; return r; }
    if (!is_num3(x, y, z) || !(max_radius > 0) || !is_num(max_radius))
    { r.error = fail(kInvalidArgument, "position must be numbers, max_radius > 0"); return r; }
    float a[3], sa[3];
    to_rc(nm->p.axes, x, y, z, a);
    dtPolyRef ra = 0;
    if (!nearest(*nm, f, a, ra, sa)) { r.error = fail(kNotFound, "the point is not near the navmesh"); return r; }
    float dist = 0, hit[3] = {0, 0, 0}, n[3] = {0, 0, 0};
    if (dtStatusFailed(nm->query->findDistanceToWall(ra, sa, (float)max_radius, f, &dist, hit, n)))
    { r.error = fail(kFailed, "findDistanceToWall failed"); return r; }
    r.distance = dist;
    r.found = dist < (float)max_radius;
    if (r.found)
    {
        from_rc(nm->p.axes, hit, r.x, r.y, r.z);
        from_rc(nm->p.axes, n, r.nx, r.ny, r.nz);
    }
    else
    {
        from_rc(nm->p.axes, sa, r.x, r.y, r.z);
    }
    r.error = kOk;
    set_ok();
    return r;
}

// ======================================================================================================================
// Crowds
// ======================================================================================================================
namespace
{
    void default_avoidance(dtCrowd& c)
    {
        dtObstacleAvoidanceParams params;
        std::memcpy(&params, c.getObstacleAvoidanceParams(0), sizeof(params));
        params.velBias = 0.5f;
        params.adaptiveDivs = 5;
        params.adaptiveRings = 2;
        params.adaptiveDepth = 1;
        c.setObstacleAvoidanceParams(0, &params);
        params.adaptiveDepth = 2;
        c.setObstacleAvoidanceParams(1, &params);
        params.adaptiveDivs = 7;
        params.adaptiveRings = 2;
        params.adaptiveDepth = 3;
        c.setObstacleAvoidanceParams(2, &params);
        params.adaptiveDivs = 7;
        params.adaptiveRings = 3;
        params.adaptiveDepth = 3;
        c.setObstacleAvoidanceParams(3, &params);
    }

    // Applies the set fields of `in` on top of `p`. Returns false (error set) on a bad value
    bool apply_agent_params(const RecastAgentParams& in, dtCrowdAgentParams& p)
    {
        auto pos = [](const std::optional<double>& v, float& out, bool allow_zero, const char* what) {
            if (!v) return true;
            if (!is_num(*v) || *v < 0 || (!allow_zero && *v == 0))
            {
                fail(kInvalidArgument, std::string(what) + (allow_zero ? " must be >= 0" : " must be > 0"));
                return false;
            }
            out = (float)*v;
            return true;
        };
        if (!pos(in.radius, p.radius, false, "radius") || !pos(in.height, p.height, false, "height") ||
            !pos(in.max_speed, p.maxSpeed, true, "max_speed") || !pos(in.max_acceleration, p.maxAcceleration, true, "max_acceleration") ||
            !pos(in.collision_query_range, p.collisionQueryRange, false, "collision_query_range") ||
            !pos(in.path_optimization_range, p.pathOptimizationRange, false, "path_optimization_range") ||
            !pos(in.separation_weight, p.separationWeight, true, "separation_weight"))
            return false;
        auto flag = [&](const std::optional<bool>& v, unsigned char bit) {
            if (!v) return;
            if (*v) p.updateFlags |= bit;
            else p.updateFlags &= (unsigned char)~bit;
        };
        flag(in.anticipate_turns, DT_CROWD_ANTICIPATE_TURNS);
        flag(in.obstacle_avoidance, DT_CROWD_OBSTACLE_AVOIDANCE);
        flag(in.separation, DT_CROWD_SEPARATION);
        flag(in.optimize_visibility, DT_CROWD_OPTIMIZE_VIS);
        flag(in.optimize_topology, DT_CROWD_OPTIMIZE_TOPO);
        if (in.avoidance_quality)
        {
            if (*in.avoidance_quality < 0 || *in.avoidance_quality >= DT_CROWD_MAX_OBSTAVOIDANCE_PARAMS)
            { fail(kInvalidArgument, "avoidance_quality must be 0-7"); return false; }
            p.obstacleAvoidanceType = (unsigned char)*in.avoidance_quality;
        }
        if (in.filter)
        {
            if (*in.filter < 0 || *in.filter >= DT_CROWD_MAX_QUERY_FILTER_TYPE) { fail(kInvalidArgument, "filter must be 0-15"); return false; }
            p.queryFilterType = (unsigned char)*in.filter;
        }
        return true;
    }

    dtCrowdAgent* agent_of(Crowd& c, std::int32_t agent, bool must_be_active = true)
    {
        if (agent < 0 || agent >= c.crowd->getAgentCount())
        {
            fail(kInvalidArgument, "agent index " + std::to_string(agent) + " is out of range");
            return nullptr;
        }
        dtCrowdAgent* ag = c.crowd->getEditableAgent(agent);
        if (must_be_active && (!ag || !ag->active))
        {
            fail(kInvalidArgument, "agent " + std::to_string(agent) + " is not active");
            return nullptr;
        }
        return ag;
    }

    bool request_target(Crowd& c, std::int32_t idx, const dtCrowdAgent* ag, const float* pos)
    {
        const dtQueryFilter* f = c.crowd->getFilter(ag->params.queryFilterType);
        dtPolyRef ref = 0;
        float p[3];
        if (!nearest(*c.nm, f, pos, ref, p)) return false;
        return c.crowd->requestMoveTarget(idx, ref, p);
    }

    double remaining_of(const dtCrowdAgent* ag)
    {
        switch (ag->targetState)
        {
            case DT_CROWDAGENT_TARGET_VALID:
            case DT_CROWDAGENT_TARGET_REQUESTING:
            case DT_CROWDAGENT_TARGET_WAITING_FOR_QUEUE:
            case DT_CROWDAGENT_TARGET_WAITING_FOR_PATH:
                return dtVdist2D(ag->npos, ag->targetPos);
            default:
                return -1;
        }
    }
}

std::int32_t recast_crowd_create(std::int32_t navmesh, std::int32_t max_agents, double max_agent_radius)
{
    auto nm = get_nav(navmesh);
    if (!nm) return kInvalidHandle;
    if (max_agents < 1 || max_agents > 1000) return fail(kInvalidArgument, "max_agents must be 1-1000");
    if (!(max_agent_radius > 0) || !is_num(max_agent_radius)) return fail(kInvalidArgument, "max_agent_radius must be > 0");
    auto c = std::make_shared<Crowd>();
    c->nm = nm;
    c->max_radius = (float)max_agent_radius;
    c->crowd = dtAllocCrowd();
    if (!c->crowd) return fail(kOutOfMemory, "out of memory (crowd)");
    if (!c->crowd->init(max_agents, (float)max_agent_radius, nm->nav)) return fail(kFailed, "could not init the crowd");
    default_avoidance(*c->crowd);
    std::lock_guard<std::mutex> lk(g_mtx);
    if (handle_count_locked() >= kMaxHandles) return fail(kLimitReached, "too many handles");
    const std::int32_t id = new_id_locked();
    g_crowds[id] = std::move(c);
    set_ok();
    return id;
}

std::int32_t recast_crowd_destroy(std::int32_t crowd)
{
    std::shared_ptr<Crowd> keep;
    std::lock_guard<std::mutex> lk(g_mtx);
    auto it = g_crowds.find(crowd);
    if (it == g_crowds.end()) return fail(kInvalidHandle, "invalid crowd handle " + std::to_string(crowd));
    keep = std::move(it->second);
    g_crowds.erase(it);
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_set_filter(std::int32_t crowd, std::int32_t slot, std::int32_t filter)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (slot < 0 || slot >= DT_CROWD_MAX_QUERY_FILTER_TYPE) return fail(kInvalidArgument, "slot must be 0-15");
    std::shared_ptr<Filter> keep;
    const dtQueryFilter* f = get_filter(filter, keep);
    if (!f) return kInvalidHandle;
    *c->crowd->getEditableFilter(slot) = *f;
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_set_avoidance(std::int32_t crowd, std::int32_t slot, const RecastAvoidanceParams& params)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (slot < 0 || slot >= DT_CROWD_MAX_OBSTAVOIDANCE_PARAMS) return fail(kInvalidArgument, "slot must be 0-7");
    dtObstacleAvoidanceParams p;
    std::memcpy(&p, c->crowd->getObstacleAvoidanceParams(slot), sizeof(p));
    auto setf = [](const std::optional<double>& v, float& out) { if (v && is_num(*v) && *v >= 0) out = (float)*v; };
    setf(params.vel_bias, p.velBias);
    setf(params.weight_desired_velocity, p.weightDesVel);
    setf(params.weight_current_velocity, p.weightCurVel);
    setf(params.weight_side, p.weightSide);
    setf(params.weight_time_of_impact, p.weightToi);
    setf(params.horizon_time, p.horizTime);
    auto setu = [](const std::optional<std::int32_t>& v, unsigned char& out, int lo, int hi) {
        if (!v) return true;
        if (*v < lo || *v > hi) return false;
        out = (unsigned char)*v;
        return true;
    };
    if (!setu(params.grid_size, p.gridSize, 1, 255) || !setu(params.adaptive_divisions, p.adaptiveDivs, 1, DT_MAX_PATTERN_DIVS) ||
        !setu(params.adaptive_rings, p.adaptiveRings, 1, DT_MAX_PATTERN_RINGS) || !setu(params.adaptive_depth, p.adaptiveDepth, 1, 10))
        return fail(kInvalidArgument, "grid_size 1-255, adaptive_divisions 1-32, adaptive_rings 1-4, adaptive_depth 1-10");
    c->crowd->setObstacleAvoidanceParams(slot, &p);
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_add_agent(std::int32_t crowd, double x, double y, double z, const std::optional<RecastAgentParams>& params)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (!is_num3(x, y, z)) return fail(kInvalidArgument, "position must be numbers");
    const BuildParams& bp = c->nm->p;
    dtCrowdAgentParams p{};
    p.radius = bp.agent_radius;
    p.height = bp.agent_height;
    if (params && params->radius && *params->radius > 0) p.radius = (float)*params->radius;
    p.maxSpeed = p.radius * 6.0f;
    p.maxAcceleration = p.maxSpeed * 2.5f;
    p.collisionQueryRange = p.radius * 12.0f;
    p.pathOptimizationRange = p.radius * 30.0f;
    p.separationWeight = 2.0f;
    p.updateFlags = DT_CROWD_ANTICIPATE_TURNS | DT_CROWD_OBSTACLE_AVOIDANCE | DT_CROWD_OPTIMIZE_VIS | DT_CROWD_OPTIMIZE_TOPO;
    p.obstacleAvoidanceType = 3;
    p.queryFilterType = 0;
    if (params)
    {
        if (params->max_speed && !params->max_acceleration && is_num(*params->max_speed)) p.maxAcceleration = (float)*params->max_speed * 2.5f;
        if (!apply_agent_params(*params, p)) return last_code();
    }
    if (p.radius > c->max_radius * 1.0001f)
        return fail(kInvalidArgument, "radius is bigger than the crowd's max_agent_radius");
    float pos[3], np[3];
    to_rc(bp.axes, x, y, z, pos);
    dtPolyRef ref = 0;
    if (!nearest(*c->nm, c->crowd->getFilter(p.queryFilterType), pos, ref, np))
        return fail(kNotFound, "the position is not near the navmesh");
    const int idx = c->crowd->addAgent(np, &p);
    if (idx < 0) return fail(kLimitReached, "the crowd is full (max_agents)");
    set_ok();
    return idx;
}

std::int32_t recast_crowd_remove_agent(std::int32_t crowd, std::int32_t agent)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (!agent_of(*c, agent)) return last_code();
    c->crowd->removeAgent(agent);
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_set_agent_params(std::int32_t crowd, std::int32_t agent, const RecastAgentParams& params)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    const dtCrowdAgent* ag = agent_of(*c, agent);
    if (!ag) return last_code();
    dtCrowdAgentParams p = ag->params;
    if (!apply_agent_params(params, p)) return last_code();
    if (p.radius > c->max_radius * 1.0001f)
        return fail(kInvalidArgument, "radius is bigger than the crowd's max_agent_radius");
    c->crowd->updateAgentParameters(agent, &p);
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_set_target(std::int32_t crowd, std::int32_t agent, double x, double y, double z)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    const dtCrowdAgent* ag = agent_of(*c, agent);
    if (!ag) return last_code();
    if (!is_num3(x, y, z)) return fail(kInvalidArgument, "position must be numbers");
    float pos[3];
    to_rc(c->nm->p.axes, x, y, z, pos);
    if (!request_target(*c, agent, ag, pos)) return fail(kNotFound, "the target is not near the navmesh");
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_set_target_all(std::int32_t crowd, double x, double y, double z)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (!is_num3(x, y, z)) return fail(kInvalidArgument, "position must be numbers");
    float pos[3];
    to_rc(c->nm->p.axes, x, y, z, pos);
    std::int32_t n = 0;
    for (int i = 0; i < c->crowd->getAgentCount(); ++i)
    {
        const dtCrowdAgent* ag = c->crowd->getAgent(i);
        if (ag && ag->active && request_target(*c, i, ag, pos)) ++n;
    }
    set_ok();
    return n;
}

std::int32_t recast_crowd_set_velocity(std::int32_t crowd, std::int32_t agent, double vx, double vy, double vz)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (!agent_of(*c, agent)) return last_code();
    if (!is_num3(vx, vy, vz)) return fail(kInvalidArgument, "velocity must be numbers");
    float v[3];
    to_rc(c->nm->p.axes, vx, vy, vz, v);
    if (!c->crowd->requestMoveVelocity(agent, v)) return fail(kFailed, "could not set the velocity");
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_stop(std::int32_t crowd, std::int32_t agent)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (!agent_of(*c, agent)) return last_code();
    c->crowd->resetMoveTarget(agent);
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_teleport(std::int32_t crowd, std::int32_t agent, double x, double y, double z)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    dtCrowdAgent* ag = agent_of(*c, agent);
    if (!ag) return last_code();
    if (!is_num3(x, y, z)) return fail(kInvalidArgument, "position must be numbers");
    float pos[3], np[3];
    to_rc(c->nm->p.axes, x, y, z, pos);
    dtPolyRef ref = 0;
    if (!nearest(*c->nm, c->crowd->getFilter(ag->params.queryFilterType), pos, ref, np))
        return fail(kNotFound, "the position is not near the navmesh");
    // the same reset dtCrowd::addAgent does
    ag->corridor.reset(ref, np);
    ag->boundary.reset();
    ag->partial = false;
    ag->topologyOptTime = 0;
    ag->targetReplanTime = 0;
    ag->nneis = 0;
    ag->ncorners = 0;
    dtVset(ag->dvel, 0, 0, 0);
    dtVset(ag->nvel, 0, 0, 0);
    dtVset(ag->vel, 0, 0, 0);
    dtVcopy(ag->npos, np);
    ag->desiredSpeed = 0;
    ag->state = DT_CROWDAGENT_STATE_WALKING;
    ag->targetState = DT_CROWDAGENT_TARGET_NONE;
    set_ok();
    return kOk;
}

std::int32_t recast_crowd_update(std::int32_t crowd, double dt)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    if (!is_num(dt) || dt < 0) return fail(kInvalidArgument, "dt must be >= 0");
    const float d = (float)std::min(dt, 0.1);
    if (d > 0) c->crowd->update(d, nullptr);
    int n = 0;
    for (int i = 0; i < c->crowd->getAgentCount(); ++i)
        if (c->crowd->getAgent(i)->active) ++n;
    set_ok();
    return n;
}

RecastAgent recast_crowd_get_agent(std::int32_t crowd, std::int32_t agent)
{
    RecastAgent r{};
    auto c = get_crowd(crowd);
    if (!c) { r.error = kInvalidHandle; return r; }
    const dtCrowdAgent* ag = agent_of(*c, agent, false);
    if (!ag) { r.error = last_code(); return r; }
    r.error = kOk;
    r.active = ag->active;
    if (ag->active)
    {
        const int axes = c->nm->p.axes;
        r.state = ag->state;
        r.target_state = ag->targetState;
        from_rc(axes, ag->npos, r.x, r.y, r.z);
        from_rc(axes, ag->vel, r.vx, r.vy, r.vz);
        r.speed = dtVlen(ag->vel);
        if (ag->targetState != DT_CROWDAGENT_TARGET_VELOCITY && ag->targetState != DT_CROWDAGENT_TARGET_NONE)
            from_rc(axes, ag->targetPos, r.target_x, r.target_y, r.target_z);
        r.remaining = remaining_of(ag);
        r.partial = ag->partial;
        r.neighbours = ag->nneis;
        r.poly = (double)ag->corridor.getFirstPoly();
    }
    else r.remaining = -1;
    set_ok();
    return r;
}

std::int32_t recast_crowd_agent_count(std::int32_t crowd)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    int n = 0;
    for (int i = 0; i < c->crowd->getAgentCount(); ++i)
        if (c->crowd->getAgent(i)->active) ++n;
    set_ok();
    return n;
}

std::int32_t recast_crowd_max_agents(std::int32_t crowd)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    set_ok();
    return c->crowd->getAgentCount();
}

std::int32_t recast_crowd_read_agents(std::int32_t crowd, GMBuffer buffer, std::int32_t offset)
{
    auto c = get_crowd(crowd);
    if (!c) return kInvalidHandle;
    const int n = c->crowd->getAgentCount();
    if (!buffer.data()) return fail(kInvalidArgument, "the buffer does not exist");
    if (offset < 0 || (std::uint64_t)offset + (std::uint64_t)n * 32 > buffer.length())
        return fail(kBufferTooSmall, "the buffer needs offset + " + std::to_string(n * 32) + " bytes");
    unsigned char* out = (unsigned char*)buffer.data() + offset;
    const int axes = c->nm->p.axes;
    for (int i = 0; i < n; ++i)
    {
        const dtCrowdAgent* ag = c->crowd->getAgent(i);
        unsigned char rec[32]{};
        if (ag && ag->active)
        {
            double x, y, z, vx, vy, vz;
            from_rc(axes, ag->npos, x, y, z);
            from_rc(axes, ag->vel, vx, vy, vz);
            const float f[7] = {(float)x, (float)y, (float)z, (float)vx, (float)vy, (float)vz, (float)remaining_of(ag)};
            std::memcpy(rec, f, sizeof(f));
            rec[28] = 1;
            rec[29] = ag->state;
            rec[30] = ag->targetState;
            rec[31] = ag->partial ? 1 : 0;
        }
        else
        {
            const float m1 = -1.0f;
            std::memcpy(rec + 24, &m1, 4);
        }
        std::memcpy(out + (size_t)i * 32, rec, 32);
    }
    set_ok();
    return n;
}

// ======================================================================================================================
// Debug drawing
// ======================================================================================================================
std::int32_t recast_debug_build(std::int32_t handle, std::int32_t what, std::int32_t flags)
{
    g_debug.clear();
    switch (what)
    {
        case 0:
        case 1:
        {
            auto nm = get_nav(handle);
            if (!nm) return kInvalidHandle;
            if (what == 0) debug_navmesh_tris(*nm, (flags & 1) != 0, g_debug);
            else debug_navmesh_lines(*nm, flags, g_debug);
            break;
        }
        case 2:
        {
            auto g = get_geom(handle);
            if (!g) return kInvalidHandle;
            debug_geom_tris(*g, g_debug);
            break;
        }
        case 3:
        {
            auto c = get_crowd(handle);
            if (!c) return kInvalidHandle;
            debug_crowd_lines(*c->crowd, c->nm->p.axes, g_debug);
            break;
        }
        default:
            return fail(kInvalidArgument, "what must be a RecastDebugWhat value");
    }
    const size_t bytes = g_debug.size() * sizeof(DebugVertex);
    if (bytes > 0x7fffffff) { g_debug.clear(); return fail(kOutOfMemory, "debug geometry too big"); }
    set_ok();
    return (std::int32_t)bytes;
}

std::int32_t recast_debug_read(GMBuffer buffer, std::int32_t offset)
{
    if (!buffer.data()) return fail(kInvalidArgument, "the buffer does not exist");
    const size_t bytes = g_debug.size() * sizeof(DebugVertex);
    if (offset < 0 || (std::uint64_t)offset + bytes > buffer.length())
        return fail(kBufferTooSmall, "the buffer needs offset + " + std::to_string(bytes) + " bytes");
    if (bytes) std::memcpy((unsigned char*)buffer.data() + offset, g_debug.data(), bytes);
    set_ok();
    return (std::int32_t)g_debug.size();
}

std::int32_t recast_debug_set_area_color(std::int32_t area, double colour, double alpha)
{
    if (area < 0 || area > 63) return fail(kInvalidArgument, "area must be 0-63");
    if (!is_num(colour) || !is_num(alpha)) return fail(kInvalidArgument, "colour and alpha must be numbers");
    const std::uint32_t bgr = (std::uint32_t)((std::int64_t)colour & 0xffffff);
    const std::uint32_t a = (std::uint32_t)std::clamp((int)std::lround(alpha * 255.0), 0, 255);
    set_area_color(area, bgr | (a << 24));
    set_ok();
    return kOk;
}
