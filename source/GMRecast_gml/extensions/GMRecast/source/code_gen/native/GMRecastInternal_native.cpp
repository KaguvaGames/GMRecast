// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMRecastInternal_native.h"
#include "GMRecastInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRecast_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRecast_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__recast_get_version()
{
    static std::string __result;
    __result = recast_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__recast_last_error_code()
{
    auto&& __result = recast_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__recast_last_error()
{
    static std::string __result;
    __result = recast_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__recast_is_valid(double handle)
{
    auto&& __result = recast_is_valid(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_destroy_all()
{
    recast_destroy_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_set_seed(double seed)
{
    recast_set_seed(static_cast<double>(seed));
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_geom_create()
{
    auto&& __result = recast_geom_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_destroy(double geom)
{
    auto&& __result = recast_geom_destroy(static_cast<std::int32_t>(geom));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_clear(double geom)
{
    auto&& __result = recast_geom_clear(static_cast<std::int32_t>(geom));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_set_axes(double geom, double axes)
{
    auto&& __result = recast_geom_set_axes(static_cast<std::int32_t>(geom), static_cast<std::int32_t>(axes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_set_transform(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: m0, type: Float64
    double m0 = gm::wire::codec::readValue<double>(__br);

    // field: m1, type: Float64
    double m1 = gm::wire::codec::readValue<double>(__br);

    // field: m2, type: Float64
    double m2 = gm::wire::codec::readValue<double>(__br);

    // field: m3, type: Float64
    double m3 = gm::wire::codec::readValue<double>(__br);

    // field: m4, type: Float64
    double m4 = gm::wire::codec::readValue<double>(__br);

    // field: m5, type: Float64
    double m5 = gm::wire::codec::readValue<double>(__br);

    // field: m6, type: Float64
    double m6 = gm::wire::codec::readValue<double>(__br);

    // field: m7, type: Float64
    double m7 = gm::wire::codec::readValue<double>(__br);

    // field: m8, type: Float64
    double m8 = gm::wire::codec::readValue<double>(__br);

    // field: m9, type: Float64
    double m9 = gm::wire::codec::readValue<double>(__br);

    // field: m10, type: Float64
    double m10 = gm::wire::codec::readValue<double>(__br);

    // field: m11, type: Float64
    double m11 = gm::wire::codec::readValue<double>(__br);

    // field: m12, type: Float64
    double m12 = gm::wire::codec::readValue<double>(__br);

    // field: m13, type: Float64
    double m13 = gm::wire::codec::readValue<double>(__br);

    // field: m14, type: Float64
    double m14 = gm::wire::codec::readValue<double>(__br);

    // field: m15, type: Float64
    double m15 = gm::wire::codec::readValue<double>(__br);

    auto&& __result = recast_geom_set_transform(geom, m0, m1, m2, m3, m4, m5, m6, m7, m8, m9, m10, m11, m12, m13, m14, m15);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_reset_transform(double geom)
{
    auto&& __result = recast_geom_reset_transform(static_cast<std::int32_t>(geom));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_triangles(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertex_count, type: Int32
    std::int32_t vertex_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: area, type: Int32
    std::int32_t area = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_geom_add_triangles(geom, buffer, offset, vertex_count, stride, area);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_triangles_2d(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertex_count, type: Int32
    std::int32_t vertex_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: area, type: Int32
    std::int32_t area = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_geom_add_triangles_2d(geom, buffer, offset, vertex_count, stride, height, area);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_indexed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: vertex_offset, type: Int32
    std::int32_t vertex_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertex_count, type: Int32
    std::int32_t vertex_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: indices, type: Buffer
    gm::wire::GMBuffer indices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: index_offset, type: Int32
    std::int32_t index_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_count, type: Int32
    std::int32_t index_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_size, type: Int32
    std::int32_t index_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: area, type: Int32
    std::int32_t area = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_geom_add_indexed(geom, vertices, vertex_offset, vertex_count, stride, indices, index_offset, index_count, index_size, area);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area)
{
    auto&& __result = recast_geom_add_box(static_cast<std::int32_t>(geom), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<std::int32_t>(area));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_rect(double geom, double a1, double b1, double a2, double b2, double height, double area)
{
    auto&& __result = recast_geom_add_rect(static_cast<std::int32_t>(geom), static_cast<double>(a1), static_cast<double>(b1), static_cast<double>(a2), static_cast<double>(b2), static_cast<double>(height), static_cast<std::int32_t>(area));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_area_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area)
{
    auto&& __result = recast_geom_add_area_box(static_cast<std::int32_t>(geom), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<std::int32_t>(area));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_area_polygon(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: point_count, type: Int32
    std::int32_t point_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: h1, type: Float64
    double h1 = gm::wire::codec::readValue<double>(__br);

    // field: h2, type: Float64
    double h2 = gm::wire::codec::readValue<double>(__br);

    // field: area, type: Int32
    std::int32_t area = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_geom_add_area_polygon(geom, buffer, offset, point_count, h1, h2, area);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_add_link(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double radius, double bidirectional, double area, double flags)
{
    auto&& __result = recast_geom_add_link(static_cast<std::int32_t>(geom), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(radius), static_cast<bool>(bidirectional), static_cast<std::int32_t>(area), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_remove(double geom, double part)
{
    auto&& __result = recast_geom_remove(static_cast<std::int32_t>(geom), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_set_enabled(double geom, double part, double enabled)
{
    auto&& __result = recast_geom_set_enabled(static_cast<std::int32_t>(geom), static_cast<std::int32_t>(part), static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_set_area_flags(double geom, double area, double flags)
{
    auto&& __result = recast_geom_set_area_flags(static_cast<std::int32_t>(geom), static_cast<std::int32_t>(area), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_geom_get_info(double geom, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = recast_geom_get_info(static_cast<std::int32_t>(geom));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastGeomInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_build(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: config, type: optional<struct RecastConfig>
    std::optional<gm_structs::RecastConfig> config = gm::wire::codec::readOptional<gm_structs::RecastConfig>(__br);

    auto&& __result = recast_navmesh_build(geom, config);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_build_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: geom, type: Int32
    std::int32_t geom = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: config, type: optional<struct RecastConfig>
    std::optional<gm_structs::RecastConfig> config = gm::wire::codec::readOptional<gm_structs::RecastConfig>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = recast_navmesh_build_async(geom, config, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_destroy(double navmesh)
{
    auto&& __result = recast_navmesh_destroy(static_cast<std::int32_t>(navmesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_get_info(double navmesh, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = recast_navmesh_get_info(static_cast<std::int32_t>(navmesh));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastNavMeshInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_rebuild_area(double navmesh, double geom, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto&& __result = recast_navmesh_rebuild_area(static_cast<std::int32_t>(navmesh), static_cast<std::int32_t>(geom), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_rebuild_tile(double navmesh, double geom, double tx, double ty)
{
    auto&& __result = recast_navmesh_rebuild_tile(static_cast<std::int32_t>(navmesh), static_cast<std::int32_t>(geom), static_cast<std::int32_t>(tx), static_cast<std::int32_t>(ty));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_remove_tile(double navmesh, double tx, double ty)
{
    auto&& __result = recast_navmesh_remove_tile(static_cast<std::int32_t>(navmesh), static_cast<std::int32_t>(tx), static_cast<std::int32_t>(ty));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_tile_x(double navmesh, double x, double y, double z)
{
    auto&& __result = recast_navmesh_tile_x(static_cast<std::int32_t>(navmesh), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_tile_y(double navmesh, double x, double y, double z)
{
    auto&& __result = recast_navmesh_tile_y(static_cast<std::int32_t>(navmesh), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_update(double navmesh, double dt)
{
    auto&& __result = recast_navmesh_update(static_cast<std::int32_t>(navmesh), static_cast<double>(dt));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_set_query_extents(double navmesh, double horizontal, double vertical)
{
    auto&& __result = recast_navmesh_set_query_extents(static_cast<std::int32_t>(navmesh), static_cast<double>(horizontal), static_cast<double>(vertical));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_set_area_flags(double navmesh, double area, double flags)
{
    auto&& __result = recast_navmesh_set_area_flags(static_cast<std::int32_t>(navmesh), static_cast<std::int32_t>(area), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_save_size(double navmesh)
{
    auto&& __result = recast_navmesh_save_size(static_cast<std::int32_t>(navmesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_save(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_navmesh_save(navmesh, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_navmesh_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_navmesh_load(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_poly_get_flags(double navmesh, double poly)
{
    auto&& __result = recast_poly_get_flags(static_cast<std::int32_t>(navmesh), static_cast<double>(poly));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_poly_set_flags(double navmesh, double poly, double flags)
{
    auto&& __result = recast_poly_set_flags(static_cast<std::int32_t>(navmesh), static_cast<double>(poly), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_poly_get_area(double navmesh, double poly)
{
    auto&& __result = recast_poly_get_area(static_cast<std::int32_t>(navmesh), static_cast<double>(poly));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_poly_set_area(double navmesh, double poly, double area)
{
    auto&& __result = recast_poly_set_area(static_cast<std::int32_t>(navmesh), static_cast<double>(poly), static_cast<std::int32_t>(area));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_obstacle_add_cylinder(double navmesh, double x, double y, double z, double radius, double height)
{
    auto&& __result = recast_obstacle_add_cylinder(static_cast<std::int32_t>(navmesh), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_obstacle_add_box(double navmesh, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto&& __result = recast_obstacle_add_box(static_cast<std::int32_t>(navmesh), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_obstacle_add_oriented_box(double navmesh, double x, double y, double z, double half_x, double half_y, double half_z, double angle)
{
    auto&& __result = recast_obstacle_add_oriented_box(static_cast<std::int32_t>(navmesh), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(half_x), static_cast<double>(half_y), static_cast<double>(half_z), static_cast<double>(angle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_obstacle_remove(double navmesh, double obstacle)
{
    auto&& __result = recast_obstacle_remove(static_cast<std::int32_t>(navmesh), static_cast<double>(obstacle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_obstacle_remove_all(double navmesh)
{
    auto&& __result = recast_obstacle_remove_all(static_cast<std::int32_t>(navmesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_create()
{
    auto&& __result = recast_filter_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_destroy(double filter)
{
    auto&& __result = recast_filter_destroy(static_cast<std::int32_t>(filter));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_set_area_cost(double filter, double area, double cost)
{
    auto&& __result = recast_filter_set_area_cost(static_cast<std::int32_t>(filter), static_cast<std::int32_t>(area), static_cast<double>(cost));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_get_area_cost(double filter, double area)
{
    auto&& __result = recast_filter_get_area_cost(static_cast<std::int32_t>(filter), static_cast<std::int32_t>(area));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_set_include_flags(double filter, double flags)
{
    auto&& __result = recast_filter_set_include_flags(static_cast<std::int32_t>(filter), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_set_exclude_flags(double filter, double flags)
{
    auto&& __result = recast_filter_set_exclude_flags(static_cast<std::int32_t>(filter), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_get_include_flags(double filter)
{
    auto&& __result = recast_filter_get_include_flags(static_cast<std::int32_t>(filter));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_filter_get_exclude_flags(double filter)
{
    auto&& __result = recast_filter_get_exclude_flags(static_cast<std::int32_t>(filter));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_find_nearest(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: horizontal, type: Float64
    double horizontal = gm::wire::codec::readValue<double>(__br);

    // field: vertical, type: Float64
    double vertical = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Int32
    std::int32_t filter = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_find_nearest(navmesh, x, y, z, horizontal, vertical, filter);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_find_path(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: z1, type: Float64
    double z1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: z2, type: Float64
    double z2 = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Int32
    std::int32_t filter = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: max_points, type: Int32
    std::int32_t max_points = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: Int32
    std::int32_t options = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_find_path(navmesh, x1, y1, z1, x2, y2, z2, filter, buffer, offset, max_points, options);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastPathResult
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: z1, type: Float64
    double z1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: z2, type: Float64
    double z2 = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Int32
    std::int32_t filter = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_raycast(navmesh, x1, y1, z1, x2, y2, z2, filter);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastRaycastResult
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_random_point(double navmesh, double filter, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = recast_random_point(static_cast<std::int32_t>(navmesh), static_cast<std::int32_t>(filter));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_random_point_around(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: radius, type: Float64
    double radius = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Int32
    std::int32_t filter = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_random_point_around(navmesh, x, y, z, radius, filter);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_move_along_surface(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: z1, type: Float64
    double z1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: z2, type: Float64
    double z2 = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Int32
    std::int32_t filter = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_move_along_surface(navmesh, x1, y1, z1, x2, y2, z2, filter);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_distance_to_wall(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: navmesh, type: Int32
    std::int32_t navmesh = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: max_radius, type: Float64
    double max_radius = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Int32
    std::int32_t filter = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_distance_to_wall(navmesh, x, y, z, max_radius, filter);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastWallResult
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_crowd_create(double navmesh, double max_agents, double max_agent_radius)
{
    auto&& __result = recast_crowd_create(static_cast<std::int32_t>(navmesh), static_cast<std::int32_t>(max_agents), static_cast<double>(max_agent_radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_destroy(double crowd)
{
    auto&& __result = recast_crowd_destroy(static_cast<std::int32_t>(crowd));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_set_filter(double crowd, double slot, double filter)
{
    auto&& __result = recast_crowd_set_filter(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(slot), static_cast<std::int32_t>(filter));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_set_avoidance(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: crowd, type: Int32
    std::int32_t crowd = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: slot, type: Int32
    std::int32_t slot = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: params, type: struct RecastAvoidanceParams
    gm_structs::RecastAvoidanceParams params = gm::wire::codec::readValue<gm_structs::RecastAvoidanceParams>(__br);

    auto&& __result = recast_crowd_set_avoidance(crowd, slot, params);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_add_agent(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: crowd, type: Int32
    std::int32_t crowd = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: params, type: optional<struct RecastAgentParams>
    std::optional<gm_structs::RecastAgentParams> params = gm::wire::codec::readOptional<gm_structs::RecastAgentParams>(__br);

    auto&& __result = recast_crowd_add_agent(crowd, x, y, z, params);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_remove_agent(double crowd, double agent)
{
    auto&& __result = recast_crowd_remove_agent(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(agent));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_set_agent_params(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: crowd, type: Int32
    std::int32_t crowd = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: agent, type: Int32
    std::int32_t agent = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: params, type: struct RecastAgentParams
    gm_structs::RecastAgentParams params = gm::wire::codec::readValue<gm_structs::RecastAgentParams>(__br);

    auto&& __result = recast_crowd_set_agent_params(crowd, agent, params);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_set_target(double crowd, double agent, double x, double y, double z)
{
    auto&& __result = recast_crowd_set_target(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(agent), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_set_target_all(double crowd, double x, double y, double z)
{
    auto&& __result = recast_crowd_set_target_all(static_cast<std::int32_t>(crowd), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_set_velocity(double crowd, double agent, double vx, double vy, double vz)
{
    auto&& __result = recast_crowd_set_velocity(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(agent), static_cast<double>(vx), static_cast<double>(vy), static_cast<double>(vz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_stop(double crowd, double agent)
{
    auto&& __result = recast_crowd_stop(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(agent));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_teleport(double crowd, double agent, double x, double y, double z)
{
    auto&& __result = recast_crowd_teleport(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(agent), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_update(double crowd, double dt)
{
    auto&& __result = recast_crowd_update(static_cast<std::int32_t>(crowd), static_cast<double>(dt));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_get_agent(double crowd, double agent, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = recast_crowd_get_agent(static_cast<std::int32_t>(crowd), static_cast<std::int32_t>(agent));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct RecastAgent
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__recast_crowd_agent_count(double crowd)
{
    auto&& __result = recast_crowd_agent_count(static_cast<std::int32_t>(crowd));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_max_agents(double crowd)
{
    auto&& __result = recast_crowd_max_agents(static_cast<std::int32_t>(crowd));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_crowd_read_agents(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: crowd, type: Int32
    std::int32_t crowd = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_crowd_read_agents(crowd, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_debug_build(double handle, double what, double flags)
{
    auto&& __result = recast_debug_build(static_cast<std::int32_t>(handle), static_cast<std::int32_t>(what), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_debug_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = recast_debug_read(buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__recast_debug_set_area_color(double area, double colour, double alpha)
{
    auto&& __result = recast_debug_set_area_color(static_cast<std::int32_t>(area), static_cast<double>(colour), static_cast<double>(alpha));
    return static_cast<double>(__result);
}

