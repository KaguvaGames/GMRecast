/**
 * @function_partial recast_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial recast_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial recast_is_valid
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial recast_destroy_all
 * @function_end
 */

/**
 * @function_partial recast_set_seed
 * @param {Real} seed
 * @function_end
 */

/**
 * @function_partial recast_geom_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_destroy
 * @param {Real} geom
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_clear
 * @param {Real} geom
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_set_axes
 * @param {Real} geom
 * @param {Real} axes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_set_transform
 * @param {Real} geom
 * @param {Real} m0
 * @param {Real} m1
 * @param {Real} m2
 * @param {Real} m3
 * @param {Real} m4
 * @param {Real} m5
 * @param {Real} m6
 * @param {Real} m7
 * @param {Real} m8
 * @param {Real} m9
 * @param {Real} m10
 * @param {Real} m11
 * @param {Real} m12
 * @param {Real} m13
 * @param {Real} m14
 * @param {Real} m15
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_reset_transform
 * @param {Real} geom
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_triangles
 * @param {Real} geom
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} vertex_count
 * @param {Real} stride
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_triangles_2d
 * @param {Real} geom
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} vertex_count
 * @param {Real} stride
 * @param {Real} height
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_indexed
 * @param {Real} geom
 * @param {Buffer} vertices
 * @param {Real} vertex_offset
 * @param {Real} vertex_count
 * @param {Real} stride
 * @param {Buffer} indices
 * @param {Real} index_offset
 * @param {Real} index_count
 * @param {Real} index_size
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_box
 * @param {Real} geom
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_rect
 * @param {Real} geom
 * @param {Real} a1
 * @param {Real} b1
 * @param {Real} a2
 * @param {Real} b2
 * @param {Real} height
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_area_box
 * @param {Real} geom
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_area_polygon
 * @param {Real} geom
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} point_count
 * @param {Real} h1
 * @param {Real} h2
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_add_link
 * @param {Real} geom
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} radius
 * @param {Bool} bidirectional
 * @param {Real} area
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_remove
 * @param {Real} geom
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_set_enabled
 * @param {Real} geom
 * @param {Real} part
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_set_area_flags
 * @param {Real} geom
 * @param {Real} area
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_geom_get_info
 * @param {Real} geom
 * @returns {Struct.RecastGeomInfo}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_build
 * @param {Real} geom
 * @param {Struct.RecastConfig} [config]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_build_async
 * @param {Real} geom
 * @param {Struct.RecastConfig} [config]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_destroy
 * @param {Real} navmesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_get_info
 * @param {Real} navmesh
 * @returns {Struct.RecastNavMeshInfo}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_rebuild_area
 * @param {Real} navmesh
 * @param {Real} geom
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_rebuild_tile
 * @param {Real} navmesh
 * @param {Real} geom
 * @param {Real} tx
 * @param {Real} ty
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_remove_tile
 * @param {Real} navmesh
 * @param {Real} tx
 * @param {Real} ty
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_tile_x
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_tile_y
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_update
 * @param {Real} navmesh
 * @param {Real} dt
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_set_query_extents
 * @param {Real} navmesh
 * @param {Real} horizontal
 * @param {Real} vertical
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_set_area_flags
 * @param {Real} navmesh
 * @param {Real} area
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_save_size
 * @param {Real} navmesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_save
 * @param {Real} navmesh
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_navmesh_load
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_poly_get_flags
 * @param {Real} navmesh
 * @param {Real} poly
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_poly_set_flags
 * @param {Real} navmesh
 * @param {Real} poly
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_poly_get_area
 * @param {Real} navmesh
 * @param {Real} poly
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_poly_set_area
 * @param {Real} navmesh
 * @param {Real} poly
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_obstacle_add_cylinder
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_obstacle_add_box
 * @param {Real} navmesh
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_obstacle_add_oriented_box
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} half_x
 * @param {Real} half_y
 * @param {Real} half_z
 * @param {Real} angle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_obstacle_remove
 * @param {Real} navmesh
 * @param {Real} obstacle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_obstacle_remove_all
 * @param {Real} navmesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_destroy
 * @param {Real} filter
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_set_area_cost
 * @param {Real} filter
 * @param {Real} area
 * @param {Real} cost
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_get_area_cost
 * @param {Real} filter
 * @param {Real} area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_set_include_flags
 * @param {Real} filter
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_set_exclude_flags
 * @param {Real} filter
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_get_include_flags
 * @param {Real} filter
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_filter_get_exclude_flags
 * @param {Real} filter
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_find_nearest
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} horizontal
 * @param {Real} vertical
 * @param {Real} filter
 * @returns {Struct.RecastPoint}
 * @function_end
 */

/**
 * @function_partial recast_find_path
 * @param {Real} navmesh
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} filter
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} max_points
 * @param {Real} options
 * @returns {Struct.RecastPathResult}
 * @function_end
 */

/**
 * @function_partial recast_raycast
 * @param {Real} navmesh
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} filter
 * @returns {Struct.RecastRaycastResult}
 * @function_end
 */

/**
 * @function_partial recast_random_point
 * @param {Real} navmesh
 * @param {Real} filter
 * @returns {Struct.RecastPoint}
 * @function_end
 */

/**
 * @function_partial recast_random_point_around
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Real} filter
 * @returns {Struct.RecastPoint}
 * @function_end
 */

/**
 * @function_partial recast_move_along_surface
 * @param {Real} navmesh
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} filter
 * @returns {Struct.RecastPoint}
 * @function_end
 */

/**
 * @function_partial recast_distance_to_wall
 * @param {Real} navmesh
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} max_radius
 * @param {Real} filter
 * @returns {Struct.RecastWallResult}
 * @function_end
 */

/**
 * @function_partial recast_crowd_create
 * @param {Real} navmesh
 * @param {Real} max_agents
 * @param {Real} max_agent_radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_destroy
 * @param {Real} crowd
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_set_filter
 * @param {Real} crowd
 * @param {Real} slot
 * @param {Real} filter
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_set_avoidance
 * @param {Real} crowd
 * @param {Real} slot
 * @param {Struct.RecastAvoidanceParams} params
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_add_agent
 * @param {Real} crowd
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Struct.RecastAgentParams} [params]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_remove_agent
 * @param {Real} crowd
 * @param {Real} agent
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_set_agent_params
 * @param {Real} crowd
 * @param {Real} agent
 * @param {Struct.RecastAgentParams} params
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_set_target
 * @param {Real} crowd
 * @param {Real} agent
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_set_target_all
 * @param {Real} crowd
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_set_velocity
 * @param {Real} crowd
 * @param {Real} agent
 * @param {Real} vx
 * @param {Real} vy
 * @param {Real} vz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_stop
 * @param {Real} crowd
 * @param {Real} agent
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_teleport
 * @param {Real} crowd
 * @param {Real} agent
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_update
 * @param {Real} crowd
 * @param {Real} dt
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_get_agent
 * @param {Real} crowd
 * @param {Real} agent
 * @returns {Struct.RecastAgent}
 * @function_end
 */

/**
 * @function_partial recast_crowd_agent_count
 * @param {Real} crowd
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_max_agents
 * @param {Real} crowd
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_crowd_read_agents
 * @param {Real} crowd
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_debug_build
 * @param {Real} handle
 * @param {Real} what
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_debug_read
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial recast_debug_set_area_color
 * @param {Real} area
 * @param {Real} colour
 * @param {Real} alpha
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial RecastConfig
 * @member {Real} [axes]
 * @member {Real} [agent_radius]
 * @member {Real} [agent_height]
 * @member {Real} [agent_max_climb]
 * @member {Real} [agent_max_slope]
 * @member {Real} [cell_size]
 * @member {Real} [cell_height]
 * @member {Real} [region_min_size]
 * @member {Real} [region_merge_size]
 * @member {Real} [edge_max_len]
 * @member {Real} [edge_max_error]
 * @member {Real} [verts_per_poly]
 * @member {Real} [detail_sample_dist]
 * @member {Real} [detail_sample_max_error]
 * @member {Real} [partition]
 * @member {Real} [tile_size]
 * @member {Bool} [obstacles]
 * @member {Real} [max_obstacles]
 * @member {Real} [max_layers]
 * @member {Bool} [filter_low_hanging_obstacles]
 * @member {Bool} [filter_ledge_spans]
 * @member {Bool} [filter_walkable_low_height_spans]
 * @member {Bool} [two_sided]
 * @member {Real} [bounds_min_x]
 * @member {Real} [bounds_min_y]
 * @member {Real} [bounds_min_z]
 * @member {Real} [bounds_max_x]
 * @member {Real} [bounds_max_y]
 * @member {Real} [bounds_max_z]
 * @member {Real} [max_nodes]
 * @struct_end
 */

/**
 * @struct_partial RecastGeomInfo
 * @member {Real} error
 * @member {Real} axes
 * @member {Real} parts
 * @member {Real} triangles
 * @member {Real} vertices
 * @member {Real} volumes
 * @member {Real} links
 * @member {Real} min_x
 * @member {Real} min_y
 * @member {Real} min_z
 * @member {Real} max_x
 * @member {Real} max_y
 * @member {Real} max_z
 * @struct_end
 */

/**
 * @struct_partial RecastNavMeshInfo
 * @member {Real} error
 * @member {Real} kind
 * @member {Real} axes
 * @member {Real} tiles
 * @member {Real} tiles_x
 * @member {Real} tiles_y
 * @member {Real} polys
 * @member {Real} verts
 * @member {Real} links
 * @member {Real} obstacles
 * @member {Real} max_obstacles
 * @member {Real} cell_size
 * @member {Real} cell_height
 * @member {Real} tile_size
 * @member {Real} agent_radius
 * @member {Real} agent_height
 * @member {Real} agent_max_climb
 * @member {Real} min_x
 * @member {Real} min_y
 * @member {Real} min_z
 * @member {Real} max_x
 * @member {Real} max_y
 * @member {Real} max_z
 * @member {Real} data_size
 * @member {Real} cache_size
 * @member {Real} build_ms
 * @member {Real} input_triangles
 * @member {Real} walkable_triangles
 * @struct_end
 */

/**
 * @struct_partial RecastBuildResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} request
 * @member {Real} navmesh
 * @member {Real} build_ms
 * @struct_end
 */

/**
 * @struct_partial RecastPoint
 * @member {Real} error
 * @member {Bool} found
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} poly
 * @member {Bool} over_poly
 * @member {Real} area
 * @struct_end
 */

/**
 * @struct_partial RecastPathResult
 * @member {Real} error
 * @member {Bool} found
 * @member {Bool} partial
 * @member {Real} count
 * @member {Real} total
 * @member {Real} length
 * @member {Real} polys
 * @member {Real} start_x
 * @member {Real} start_y
 * @member {Real} start_z
 * @member {Real} end_x
 * @member {Real} end_y
 * @member {Real} end_z
 * @struct_end
 */

/**
 * @struct_partial RecastRaycastResult
 * @member {Real} error
 * @member {Bool} hit
 * @member {Real} t
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} nx
 * @member {Real} ny
 * @member {Real} nz
 * @struct_end
 */

/**
 * @struct_partial RecastWallResult
 * @member {Real} error
 * @member {Bool} found
 * @member {Real} distance
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} nx
 * @member {Real} ny
 * @member {Real} nz
 * @struct_end
 */

/**
 * @struct_partial RecastAgentParams
 * @member {Real} [radius]
 * @member {Real} [height]
 * @member {Real} [max_speed]
 * @member {Real} [max_acceleration]
 * @member {Real} [collision_query_range]
 * @member {Real} [path_optimization_range]
 * @member {Real} [separation_weight]
 * @member {Bool} [anticipate_turns]
 * @member {Bool} [obstacle_avoidance]
 * @member {Bool} [separation]
 * @member {Bool} [optimize_visibility]
 * @member {Bool} [optimize_topology]
 * @member {Real} [avoidance_quality]
 * @member {Real} [filter]
 * @struct_end
 */

/**
 * @struct_partial RecastAvoidanceParams
 * @member {Real} [vel_bias]
 * @member {Real} [weight_desired_velocity]
 * @member {Real} [weight_current_velocity]
 * @member {Real} [weight_side]
 * @member {Real} [weight_time_of_impact]
 * @member {Real} [horizon_time]
 * @member {Real} [grid_size]
 * @member {Real} [adaptive_divisions]
 * @member {Real} [adaptive_rings]
 * @member {Real} [adaptive_depth]
 * @struct_end
 */

/**
 * @struct_partial RecastAgent
 * @member {Real} error
 * @member {Bool} active
 * @member {Real} state
 * @member {Real} target_state
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} vx
 * @member {Real} vy
 * @member {Real} vz
 * @member {Real} speed
 * @member {Real} target_x
 * @member {Real} target_y
 * @member {Real} target_z
 * @member {Real} remaining
 * @member {Bool} partial
 * @member {Real} neighbours
 * @member {Real} poly
 * @struct_end
 */

/**
 * @enum_partial RecastError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BuildFailed
 * @member NoGeometry
 * @member NotFound
 * @member BufferTooSmall
 * @member InvalidData
 * @member NotSupported
 * @member LimitReached
 * @member Busy
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial RecastAxes
 * @member ZDown
 * @member ZUp
 * @member YUp
 * @enum_end
 */

/**
 * @enum_partial RecastPartition
 * @member Watershed
 * @member Monotone
 * @member Layers
 * @enum_end
 */

/**
 * @enum_partial RecastMeshKind
 * @member Solo
 * @member Tiled
 * @member Obstacles
 * @enum_end
 */

/**
 * @enum_partial RecastPointFlags
 * @member Start
 * @member End
 * @member Link
 * @enum_end
 */

/**
 * @enum_partial RecastPathOptions
 * @member None
 * @member AreaCrossings
 * @member AllCrossings
 * @enum_end
 */

/**
 * @enum_partial RecastDebugWhat
 * @member NavMeshTriangles
 * @member NavMeshLines
 * @member GeomTriangles
 * @member CrowdLines
 * @enum_end
 */

/**
 * @enum_partial RecastDebugFlags
 * @member Default
 * @member ColorTiles
 * @member NoLinks
 * @member NoPolyEdges
 * @member TileBorders
 * @member NoObstacles
 * @enum_end
 */

/**
 * @enum_partial RecastAgentState
 * @member Invalid
 * @member Walking
 * @member OffMesh
 * @enum_end
 */

/**
 * @enum_partial RecastTargetState
 * @member None
 * @member Failed
 * @member Valid
 * @member Requesting
 * @member WaitingForQueue
 * @member WaitingForPath
 * @member Velocity
 * @enum_end
 */

