package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMRecastBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMRecastInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMRecast_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMRecast_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMRecast_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMRecast_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__recast_get_version()
    {
        return __EXT_JNI__recast_get_version();
    }
    public double __EXT_NATIVE__recast_last_error_code()
    {
        return __EXT_JNI__recast_last_error_code();
    }
    public String __EXT_NATIVE__recast_last_error()
    {
        return __EXT_JNI__recast_last_error();
    }
    public double __EXT_NATIVE__recast_is_valid(double handle)
    {
        return __EXT_JNI__recast_is_valid(handle);
    }
    public double __EXT_NATIVE__recast_destroy_all()
    {
        return __EXT_JNI__recast_destroy_all();
    }
    public double __EXT_NATIVE__recast_set_seed(double seed)
    {
        return __EXT_JNI__recast_set_seed(seed);
    }
    public double __EXT_NATIVE__recast_geom_create()
    {
        return __EXT_JNI__recast_geom_create();
    }
    public double __EXT_NATIVE__recast_geom_destroy(double geom)
    {
        return __EXT_JNI__recast_geom_destroy(geom);
    }
    public double __EXT_NATIVE__recast_geom_clear(double geom)
    {
        return __EXT_JNI__recast_geom_clear(geom);
    }
    public double __EXT_NATIVE__recast_geom_set_axes(double geom, double axes)
    {
        return __EXT_JNI__recast_geom_set_axes(geom, axes);
    }
    public double __EXT_NATIVE__recast_geom_set_transform(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_geom_set_transform(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_geom_reset_transform(double geom)
    {
        return __EXT_JNI__recast_geom_reset_transform(geom);
    }
    public double __EXT_NATIVE__recast_geom_add_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_geom_add_triangles(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_geom_add_triangles_2d(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_geom_add_triangles_2d(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_geom_add_indexed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_geom_add_indexed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_geom_add_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area)
    {
        return __EXT_JNI__recast_geom_add_box(geom, x1, y1, z1, x2, y2, z2, area);
    }
    public double __EXT_NATIVE__recast_geom_add_rect(double geom, double a1, double b1, double a2, double b2, double height, double area)
    {
        return __EXT_JNI__recast_geom_add_rect(geom, a1, b1, a2, b2, height, area);
    }
    public double __EXT_NATIVE__recast_geom_add_area_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area)
    {
        return __EXT_JNI__recast_geom_add_area_box(geom, x1, y1, z1, x2, y2, z2, area);
    }
    public double __EXT_NATIVE__recast_geom_add_area_polygon(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_geom_add_area_polygon(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_geom_add_link(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double radius, double bidirectional, double area, double flags)
    {
        return __EXT_JNI__recast_geom_add_link(geom, x1, y1, z1, x2, y2, z2, radius, bidirectional, area, flags);
    }
    public double __EXT_NATIVE__recast_geom_remove(double geom, double part)
    {
        return __EXT_JNI__recast_geom_remove(geom, part);
    }
    public double __EXT_NATIVE__recast_geom_set_enabled(double geom, double part, double enabled)
    {
        return __EXT_JNI__recast_geom_set_enabled(geom, part, enabled);
    }
    public double __EXT_NATIVE__recast_geom_set_area_flags(double geom, double area, double flags)
    {
        return __EXT_JNI__recast_geom_set_area_flags(geom, area, flags);
    }
    public double __EXT_NATIVE__recast_geom_get_info(double geom, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_geom_get_info(geom, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_navmesh_build(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_navmesh_build(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_navmesh_build_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_navmesh_build_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_navmesh_destroy(double navmesh)
    {
        return __EXT_JNI__recast_navmesh_destroy(navmesh);
    }
    public double __EXT_NATIVE__recast_navmesh_get_info(double navmesh, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_navmesh_get_info(navmesh, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_navmesh_rebuild_area(double navmesh, double geom, double x1, double y1, double z1, double x2, double y2, double z2)
    {
        return __EXT_JNI__recast_navmesh_rebuild_area(navmesh, geom, x1, y1, z1, x2, y2, z2);
    }
    public double __EXT_NATIVE__recast_navmesh_rebuild_tile(double navmesh, double geom, double tx, double ty)
    {
        return __EXT_JNI__recast_navmesh_rebuild_tile(navmesh, geom, tx, ty);
    }
    public double __EXT_NATIVE__recast_navmesh_remove_tile(double navmesh, double tx, double ty)
    {
        return __EXT_JNI__recast_navmesh_remove_tile(navmesh, tx, ty);
    }
    public double __EXT_NATIVE__recast_navmesh_tile_x(double navmesh, double x, double y, double z)
    {
        return __EXT_JNI__recast_navmesh_tile_x(navmesh, x, y, z);
    }
    public double __EXT_NATIVE__recast_navmesh_tile_y(double navmesh, double x, double y, double z)
    {
        return __EXT_JNI__recast_navmesh_tile_y(navmesh, x, y, z);
    }
    public double __EXT_NATIVE__recast_navmesh_update(double navmesh, double dt)
    {
        return __EXT_JNI__recast_navmesh_update(navmesh, dt);
    }
    public double __EXT_NATIVE__recast_navmesh_set_query_extents(double navmesh, double horizontal, double vertical)
    {
        return __EXT_JNI__recast_navmesh_set_query_extents(navmesh, horizontal, vertical);
    }
    public double __EXT_NATIVE__recast_navmesh_set_area_flags(double navmesh, double area, double flags)
    {
        return __EXT_JNI__recast_navmesh_set_area_flags(navmesh, area, flags);
    }
    public double __EXT_NATIVE__recast_navmesh_save_size(double navmesh)
    {
        return __EXT_JNI__recast_navmesh_save_size(navmesh);
    }
    public double __EXT_NATIVE__recast_navmesh_save(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_navmesh_save(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_navmesh_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_navmesh_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_poly_get_flags(double navmesh, double poly)
    {
        return __EXT_JNI__recast_poly_get_flags(navmesh, poly);
    }
    public double __EXT_NATIVE__recast_poly_set_flags(double navmesh, double poly, double flags)
    {
        return __EXT_JNI__recast_poly_set_flags(navmesh, poly, flags);
    }
    public double __EXT_NATIVE__recast_poly_get_area(double navmesh, double poly)
    {
        return __EXT_JNI__recast_poly_get_area(navmesh, poly);
    }
    public double __EXT_NATIVE__recast_poly_set_area(double navmesh, double poly, double area)
    {
        return __EXT_JNI__recast_poly_set_area(navmesh, poly, area);
    }
    public double __EXT_NATIVE__recast_obstacle_add_cylinder(double navmesh, double x, double y, double z, double radius, double height)
    {
        return __EXT_JNI__recast_obstacle_add_cylinder(navmesh, x, y, z, radius, height);
    }
    public double __EXT_NATIVE__recast_obstacle_add_box(double navmesh, double x1, double y1, double z1, double x2, double y2, double z2)
    {
        return __EXT_JNI__recast_obstacle_add_box(navmesh, x1, y1, z1, x2, y2, z2);
    }
    public double __EXT_NATIVE__recast_obstacle_add_oriented_box(double navmesh, double x, double y, double z, double half_x, double half_y, double half_z, double angle)
    {
        return __EXT_JNI__recast_obstacle_add_oriented_box(navmesh, x, y, z, half_x, half_y, half_z, angle);
    }
    public double __EXT_NATIVE__recast_obstacle_remove(double navmesh, double obstacle)
    {
        return __EXT_JNI__recast_obstacle_remove(navmesh, obstacle);
    }
    public double __EXT_NATIVE__recast_obstacle_remove_all(double navmesh)
    {
        return __EXT_JNI__recast_obstacle_remove_all(navmesh);
    }
    public double __EXT_NATIVE__recast_filter_create()
    {
        return __EXT_JNI__recast_filter_create();
    }
    public double __EXT_NATIVE__recast_filter_destroy(double filter)
    {
        return __EXT_JNI__recast_filter_destroy(filter);
    }
    public double __EXT_NATIVE__recast_filter_set_area_cost(double filter, double area, double cost)
    {
        return __EXT_JNI__recast_filter_set_area_cost(filter, area, cost);
    }
    public double __EXT_NATIVE__recast_filter_get_area_cost(double filter, double area)
    {
        return __EXT_JNI__recast_filter_get_area_cost(filter, area);
    }
    public double __EXT_NATIVE__recast_filter_set_include_flags(double filter, double flags)
    {
        return __EXT_JNI__recast_filter_set_include_flags(filter, flags);
    }
    public double __EXT_NATIVE__recast_filter_set_exclude_flags(double filter, double flags)
    {
        return __EXT_JNI__recast_filter_set_exclude_flags(filter, flags);
    }
    public double __EXT_NATIVE__recast_filter_get_include_flags(double filter)
    {
        return __EXT_JNI__recast_filter_get_include_flags(filter);
    }
    public double __EXT_NATIVE__recast_filter_get_exclude_flags(double filter)
    {
        return __EXT_JNI__recast_filter_get_exclude_flags(filter);
    }
    public double __EXT_NATIVE__recast_find_nearest(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_find_nearest(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_find_path(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_find_path(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_random_point(double navmesh, double filter, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_random_point(navmesh, filter, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_random_point_around(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_random_point_around(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_move_along_surface(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_move_along_surface(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_distance_to_wall(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_distance_to_wall(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_crowd_create(double navmesh, double max_agents, double max_agent_radius)
    {
        return __EXT_JNI__recast_crowd_create(navmesh, max_agents, max_agent_radius);
    }
    public double __EXT_NATIVE__recast_crowd_destroy(double crowd)
    {
        return __EXT_JNI__recast_crowd_destroy(crowd);
    }
    public double __EXT_NATIVE__recast_crowd_set_filter(double crowd, double slot, double filter)
    {
        return __EXT_JNI__recast_crowd_set_filter(crowd, slot, filter);
    }
    public double __EXT_NATIVE__recast_crowd_set_avoidance(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_crowd_set_avoidance(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_crowd_add_agent(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_crowd_add_agent(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_crowd_remove_agent(double crowd, double agent)
    {
        return __EXT_JNI__recast_crowd_remove_agent(crowd, agent);
    }
    public double __EXT_NATIVE__recast_crowd_set_agent_params(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_crowd_set_agent_params(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_crowd_set_target(double crowd, double agent, double x, double y, double z)
    {
        return __EXT_JNI__recast_crowd_set_target(crowd, agent, x, y, z);
    }
    public double __EXT_NATIVE__recast_crowd_set_target_all(double crowd, double x, double y, double z)
    {
        return __EXT_JNI__recast_crowd_set_target_all(crowd, x, y, z);
    }
    public double __EXT_NATIVE__recast_crowd_set_velocity(double crowd, double agent, double vx, double vy, double vz)
    {
        return __EXT_JNI__recast_crowd_set_velocity(crowd, agent, vx, vy, vz);
    }
    public double __EXT_NATIVE__recast_crowd_stop(double crowd, double agent)
    {
        return __EXT_JNI__recast_crowd_stop(crowd, agent);
    }
    public double __EXT_NATIVE__recast_crowd_teleport(double crowd, double agent, double x, double y, double z)
    {
        return __EXT_JNI__recast_crowd_teleport(crowd, agent, x, y, z);
    }
    public double __EXT_NATIVE__recast_crowd_update(double crowd, double dt)
    {
        return __EXT_JNI__recast_crowd_update(crowd, dt);
    }
    public double __EXT_NATIVE__recast_crowd_get_agent(double crowd, double agent, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__recast_crowd_get_agent(crowd, agent, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__recast_crowd_agent_count(double crowd)
    {
        return __EXT_JNI__recast_crowd_agent_count(crowd);
    }
    public double __EXT_NATIVE__recast_crowd_max_agents(double crowd)
    {
        return __EXT_JNI__recast_crowd_max_agents(crowd);
    }
    public double __EXT_NATIVE__recast_crowd_read_agents(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_crowd_read_agents(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_debug_build(double handle, double what, double flags)
    {
        return __EXT_JNI__recast_debug_build(handle, what, flags);
    }
    public double __EXT_NATIVE__recast_debug_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__recast_debug_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__recast_debug_set_area_color(double area, double colour, double alpha)
    {
        return __EXT_JNI__recast_debug_set_area_color(area, colour, alpha);
    }
}