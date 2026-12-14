package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMRecastBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMRecast");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMRecast_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMRecast_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__recast_get_version();
    public static native double __EXT_JNI__recast_last_error_code();
    public static native String __EXT_JNI__recast_last_error();
    public static native double __EXT_JNI__recast_is_valid(double handle);
    public static native double __EXT_JNI__recast_destroy_all();
    public static native double __EXT_JNI__recast_set_seed(double seed);
    public static native double __EXT_JNI__recast_geom_create();
    public static native double __EXT_JNI__recast_geom_destroy(double geom);
    public static native double __EXT_JNI__recast_geom_clear(double geom);
    public static native double __EXT_JNI__recast_geom_set_axes(double geom, double axes);
    public static native double __EXT_JNI__recast_geom_set_transform(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_geom_reset_transform(double geom);
    public static native double __EXT_JNI__recast_geom_add_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_geom_add_triangles_2d(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_geom_add_indexed(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_geom_add_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area);
    public static native double __EXT_JNI__recast_geom_add_rect(double geom, double a1, double b1, double a2, double b2, double height, double area);
    public static native double __EXT_JNI__recast_geom_add_area_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area);
    public static native double __EXT_JNI__recast_geom_add_area_polygon(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_geom_add_link(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double radius, double bidirectional, double area, double flags);
    public static native double __EXT_JNI__recast_geom_remove(double geom, double part);
    public static native double __EXT_JNI__recast_geom_set_enabled(double geom, double part, double enabled);
    public static native double __EXT_JNI__recast_geom_set_area_flags(double geom, double area, double flags);
    public static native double __EXT_JNI__recast_geom_get_info(double geom, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_navmesh_build(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_navmesh_build_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_navmesh_destroy(double navmesh);
    public static native double __EXT_JNI__recast_navmesh_get_info(double navmesh, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_navmesh_rebuild_area(double navmesh, double geom, double x1, double y1, double z1, double x2, double y2, double z2);
    public static native double __EXT_JNI__recast_navmesh_rebuild_tile(double navmesh, double geom, double tx, double ty);
    public static native double __EXT_JNI__recast_navmesh_remove_tile(double navmesh, double tx, double ty);
    public static native double __EXT_JNI__recast_navmesh_tile_x(double navmesh, double x, double y, double z);
    public static native double __EXT_JNI__recast_navmesh_tile_y(double navmesh, double x, double y, double z);
    public static native double __EXT_JNI__recast_navmesh_update(double navmesh, double dt);
    public static native double __EXT_JNI__recast_navmesh_set_query_extents(double navmesh, double horizontal, double vertical);
    public static native double __EXT_JNI__recast_navmesh_set_area_flags(double navmesh, double area, double flags);
    public static native double __EXT_JNI__recast_navmesh_save_size(double navmesh);
    public static native double __EXT_JNI__recast_navmesh_save(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_navmesh_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_poly_get_flags(double navmesh, double poly);
    public static native double __EXT_JNI__recast_poly_set_flags(double navmesh, double poly, double flags);
    public static native double __EXT_JNI__recast_poly_get_area(double navmesh, double poly);
    public static native double __EXT_JNI__recast_poly_set_area(double navmesh, double poly, double area);
    public static native double __EXT_JNI__recast_obstacle_add_cylinder(double navmesh, double x, double y, double z, double radius, double height);
    public static native double __EXT_JNI__recast_obstacle_add_box(double navmesh, double x1, double y1, double z1, double x2, double y2, double z2);
    public static native double __EXT_JNI__recast_obstacle_add_oriented_box(double navmesh, double x, double y, double z, double half_x, double half_y, double half_z, double angle);
    public static native double __EXT_JNI__recast_obstacle_remove(double navmesh, double obstacle);
    public static native double __EXT_JNI__recast_obstacle_remove_all(double navmesh);
    public static native double __EXT_JNI__recast_filter_create();
    public static native double __EXT_JNI__recast_filter_destroy(double filter);
    public static native double __EXT_JNI__recast_filter_set_area_cost(double filter, double area, double cost);
    public static native double __EXT_JNI__recast_filter_get_area_cost(double filter, double area);
    public static native double __EXT_JNI__recast_filter_set_include_flags(double filter, double flags);
    public static native double __EXT_JNI__recast_filter_set_exclude_flags(double filter, double flags);
    public static native double __EXT_JNI__recast_filter_get_include_flags(double filter);
    public static native double __EXT_JNI__recast_filter_get_exclude_flags(double filter);
    public static native double __EXT_JNI__recast_find_nearest(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_find_path(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_random_point(double navmesh, double filter, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_random_point_around(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_move_along_surface(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_distance_to_wall(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_crowd_create(double navmesh, double max_agents, double max_agent_radius);
    public static native double __EXT_JNI__recast_crowd_destroy(double crowd);
    public static native double __EXT_JNI__recast_crowd_set_filter(double crowd, double slot, double filter);
    public static native double __EXT_JNI__recast_crowd_set_avoidance(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_crowd_add_agent(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_crowd_remove_agent(double crowd, double agent);
    public static native double __EXT_JNI__recast_crowd_set_agent_params(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_crowd_set_target(double crowd, double agent, double x, double y, double z);
    public static native double __EXT_JNI__recast_crowd_set_target_all(double crowd, double x, double y, double z);
    public static native double __EXT_JNI__recast_crowd_set_velocity(double crowd, double agent, double vx, double vy, double vz);
    public static native double __EXT_JNI__recast_crowd_stop(double crowd, double agent);
    public static native double __EXT_JNI__recast_crowd_teleport(double crowd, double agent, double x, double y, double z);
    public static native double __EXT_JNI__recast_crowd_update(double crowd, double dt);
    public static native double __EXT_JNI__recast_crowd_get_agent(double crowd, double agent, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__recast_crowd_agent_count(double crowd);
    public static native double __EXT_JNI__recast_crowd_max_agents(double crowd);
    public static native double __EXT_JNI__recast_crowd_read_agents(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_debug_build(double handle, double what, double flags);
    public static native double __EXT_JNI__recast_debug_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__recast_debug_set_area_color(double area, double colour, double alpha);
}