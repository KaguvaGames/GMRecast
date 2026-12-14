// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRecast_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRecast_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__recast_get_version();
GMEXPORT double __EXT_NATIVE__recast_last_error_code();
GMEXPORT char* __EXT_NATIVE__recast_last_error();
GMEXPORT double __EXT_NATIVE__recast_is_valid(double handle);
GMEXPORT double __EXT_NATIVE__recast_destroy_all();
GMEXPORT double __EXT_NATIVE__recast_set_seed(double seed);
GMEXPORT double __EXT_NATIVE__recast_geom_create();
GMEXPORT double __EXT_NATIVE__recast_geom_destroy(double geom);
GMEXPORT double __EXT_NATIVE__recast_geom_clear(double geom);
GMEXPORT double __EXT_NATIVE__recast_geom_set_axes(double geom, double axes);
GMEXPORT double __EXT_NATIVE__recast_geom_set_transform(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_geom_reset_transform(double geom);
GMEXPORT double __EXT_NATIVE__recast_geom_add_triangles(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_geom_add_triangles_2d(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_geom_add_indexed(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_geom_add_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area);
GMEXPORT double __EXT_NATIVE__recast_geom_add_rect(double geom, double a1, double b1, double a2, double b2, double height, double area);
GMEXPORT double __EXT_NATIVE__recast_geom_add_area_box(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double area);
GMEXPORT double __EXT_NATIVE__recast_geom_add_area_polygon(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_geom_add_link(double geom, double x1, double y1, double z1, double x2, double y2, double z2, double radius, double bidirectional, double area, double flags);
GMEXPORT double __EXT_NATIVE__recast_geom_remove(double geom, double part);
GMEXPORT double __EXT_NATIVE__recast_geom_set_enabled(double geom, double part, double enabled);
GMEXPORT double __EXT_NATIVE__recast_geom_set_area_flags(double geom, double area, double flags);
GMEXPORT double __EXT_NATIVE__recast_geom_get_info(double geom, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_navmesh_build(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_navmesh_build_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_navmesh_destroy(double navmesh);
GMEXPORT double __EXT_NATIVE__recast_navmesh_get_info(double navmesh, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_navmesh_rebuild_area(double navmesh, double geom, double x1, double y1, double z1, double x2, double y2, double z2);
GMEXPORT double __EXT_NATIVE__recast_navmesh_rebuild_tile(double navmesh, double geom, double tx, double ty);
GMEXPORT double __EXT_NATIVE__recast_navmesh_remove_tile(double navmesh, double tx, double ty);
GMEXPORT double __EXT_NATIVE__recast_navmesh_tile_x(double navmesh, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__recast_navmesh_tile_y(double navmesh, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__recast_navmesh_update(double navmesh, double dt);
GMEXPORT double __EXT_NATIVE__recast_navmesh_set_query_extents(double navmesh, double horizontal, double vertical);
GMEXPORT double __EXT_NATIVE__recast_navmesh_set_area_flags(double navmesh, double area, double flags);
GMEXPORT double __EXT_NATIVE__recast_navmesh_save_size(double navmesh);
GMEXPORT double __EXT_NATIVE__recast_navmesh_save(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_navmesh_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_poly_get_flags(double navmesh, double poly);
GMEXPORT double __EXT_NATIVE__recast_poly_set_flags(double navmesh, double poly, double flags);
GMEXPORT double __EXT_NATIVE__recast_poly_get_area(double navmesh, double poly);
GMEXPORT double __EXT_NATIVE__recast_poly_set_area(double navmesh, double poly, double area);
GMEXPORT double __EXT_NATIVE__recast_obstacle_add_cylinder(double navmesh, double x, double y, double z, double radius, double height);
GMEXPORT double __EXT_NATIVE__recast_obstacle_add_box(double navmesh, double x1, double y1, double z1, double x2, double y2, double z2);
GMEXPORT double __EXT_NATIVE__recast_obstacle_add_oriented_box(double navmesh, double x, double y, double z, double half_x, double half_y, double half_z, double angle);
GMEXPORT double __EXT_NATIVE__recast_obstacle_remove(double navmesh, double obstacle);
GMEXPORT double __EXT_NATIVE__recast_obstacle_remove_all(double navmesh);
GMEXPORT double __EXT_NATIVE__recast_filter_create();
GMEXPORT double __EXT_NATIVE__recast_filter_destroy(double filter);
GMEXPORT double __EXT_NATIVE__recast_filter_set_area_cost(double filter, double area, double cost);
GMEXPORT double __EXT_NATIVE__recast_filter_get_area_cost(double filter, double area);
GMEXPORT double __EXT_NATIVE__recast_filter_set_include_flags(double filter, double flags);
GMEXPORT double __EXT_NATIVE__recast_filter_set_exclude_flags(double filter, double flags);
GMEXPORT double __EXT_NATIVE__recast_filter_get_include_flags(double filter);
GMEXPORT double __EXT_NATIVE__recast_filter_get_exclude_flags(double filter);
GMEXPORT double __EXT_NATIVE__recast_find_nearest(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_find_path(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_random_point(double navmesh, double filter, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_random_point_around(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_move_along_surface(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_distance_to_wall(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_crowd_create(double navmesh, double max_agents, double max_agent_radius);
GMEXPORT double __EXT_NATIVE__recast_crowd_destroy(double crowd);
GMEXPORT double __EXT_NATIVE__recast_crowd_set_filter(double crowd, double slot, double filter);
GMEXPORT double __EXT_NATIVE__recast_crowd_set_avoidance(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_crowd_add_agent(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_crowd_remove_agent(double crowd, double agent);
GMEXPORT double __EXT_NATIVE__recast_crowd_set_agent_params(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_crowd_set_target(double crowd, double agent, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__recast_crowd_set_target_all(double crowd, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__recast_crowd_set_velocity(double crowd, double agent, double vx, double vy, double vz);
GMEXPORT double __EXT_NATIVE__recast_crowd_stop(double crowd, double agent);
GMEXPORT double __EXT_NATIVE__recast_crowd_teleport(double crowd, double agent, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__recast_crowd_update(double crowd, double dt);
GMEXPORT double __EXT_NATIVE__recast_crowd_get_agent(double crowd, double agent, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_crowd_agent_count(double crowd);
GMEXPORT double __EXT_NATIVE__recast_crowd_max_agents(double crowd);
GMEXPORT double __EXT_NATIVE__recast_crowd_read_agents(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_debug_build(double handle, double what, double flags);
GMEXPORT double __EXT_NATIVE__recast_debug_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__recast_debug_set_area_color(double area, double colour, double alpha);

