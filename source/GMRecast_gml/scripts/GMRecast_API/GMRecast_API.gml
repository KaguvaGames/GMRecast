// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum RecastError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BuildFailed = -4,
    NoGeometry = -5,
    NotFound = -6,
    BufferTooSmall = -7,
    InvalidData = -8,
    NotSupported = -9,
    LimitReached = -10,
    Busy = -11,
    Failed = -12
}

enum RecastAxes
{
    ZDown = 0,
    ZUp = 1,
    YUp = 2
}

enum RecastPartition
{
    Watershed = 0,
    Monotone = 1,
    Layers = 2
}

enum RecastMeshKind
{
    Solo = 0,
    Tiled = 1,
    Obstacles = 2
}

enum RecastPointFlags
{
    Start = 1,
    End = 2,
    Link = 4
}

enum RecastPathOptions
{
    None = 0,
    AreaCrossings = 1,
    AllCrossings = 2
}

enum RecastDebugWhat
{
    NavMeshTriangles = 0,
    NavMeshLines = 1,
    GeomTriangles = 2,
    CrowdLines = 3
}

enum RecastDebugFlags
{
    Default = 0,
    ColorTiles = 1,
    NoLinks = 2,
    NoPolyEdges = 4,
    TileBorders = 8,
    NoObstacles = 16
}

enum RecastAgentState
{
    Invalid = 0,
    Walking = 1,
    OffMesh = 2
}

enum RecastTargetState
{
    None = 0,
    Failed = 1,
    Valid = 2,
    Requesting = 3,
    WaitingForQueue = 4,
    WaitingForPath = 5,
    Velocity = 6
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.RecastConfig}
 */
function RecastConfig() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1083740909;

    self.axes = undefined;
    self.agent_radius = undefined;
    self.agent_height = undefined;
    self.agent_max_climb = undefined;
    self.agent_max_slope = undefined;
    self.cell_size = undefined;
    self.cell_height = undefined;
    self.region_min_size = undefined;
    self.region_merge_size = undefined;
    self.edge_max_len = undefined;
    self.edge_max_error = undefined;
    self.verts_per_poly = undefined;
    self.detail_sample_dist = undefined;
    self.detail_sample_max_error = undefined;
    self.partition = undefined;
    self.tile_size = undefined;
    self.obstacles = undefined;
    self.max_obstacles = undefined;
    self.max_layers = undefined;
    self.filter_low_hanging_obstacles = undefined;
    self.filter_ledge_spans = undefined;
    self.filter_walkable_low_height_spans = undefined;
    self.two_sided = undefined;
    self.bounds_min_x = undefined;
    self.bounds_min_y = undefined;
    self.bounds_min_z = undefined;
    self.bounds_max_x = undefined;
    self.bounds_max_y = undefined;
    self.bounds_max_z = undefined;
    self.max_nodes = undefined;

}

/**
 * @returns {Struct.RecastGeomInfo}
 */
function RecastGeomInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 998378091;

    self.error = undefined;
    self.axes = undefined;
    self.parts = undefined;
    self.triangles = undefined;
    self.vertices = undefined;
    self.volumes = undefined;
    self.links = undefined;
    self.min_x = undefined;
    self.min_y = undefined;
    self.min_z = undefined;
    self.max_x = undefined;
    self.max_y = undefined;
    self.max_z = undefined;

}

/**
 * @returns {Struct.RecastNavMeshInfo}
 */
function RecastNavMeshInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1017673413;

    self.error = undefined;
    self.kind = undefined;
    self.axes = undefined;
    self.tiles = undefined;
    self.tiles_x = undefined;
    self.tiles_y = undefined;
    self.polys = undefined;
    self.verts = undefined;
    self.links = undefined;
    self.obstacles = undefined;
    self.max_obstacles = undefined;
    self.cell_size = undefined;
    self.cell_height = undefined;
    self.tile_size = undefined;
    self.agent_radius = undefined;
    self.agent_height = undefined;
    self.agent_max_climb = undefined;
    self.min_x = undefined;
    self.min_y = undefined;
    self.min_z = undefined;
    self.max_x = undefined;
    self.max_y = undefined;
    self.max_z = undefined;
    self.data_size = undefined;
    self.cache_size = undefined;
    self.build_ms = undefined;
    self.input_triangles = undefined;
    self.walkable_triangles = undefined;

}

/**
 * @returns {Struct.RecastBuildResult}
 */
function RecastBuildResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3829854932;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.request = undefined;
    self.navmesh = undefined;
    self.build_ms = undefined;

}

/**
 * @returns {Struct.RecastPoint}
 */
function RecastPoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3528125463;

    self.error = undefined;
    self.found = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.poly = undefined;
    self.over_poly = undefined;
    self.area = undefined;

}

/**
 * @returns {Struct.RecastPathResult}
 */
function RecastPathResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4008541825;

    self.error = undefined;
    self.found = undefined;
    self.partial = undefined;
    self.count = undefined;
    self.total = undefined;
    self.length = undefined;
    self.polys = undefined;
    self.start_x = undefined;
    self.start_y = undefined;
    self.start_z = undefined;
    self.end_x = undefined;
    self.end_y = undefined;
    self.end_z = undefined;

}

/**
 * @returns {Struct.RecastRaycastResult}
 */
function RecastRaycastResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3445337467;

    self.error = undefined;
    self.hit = undefined;
    self.t = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.nx = undefined;
    self.ny = undefined;
    self.nz = undefined;

}

/**
 * @returns {Struct.RecastWallResult}
 */
function RecastWallResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1940008594;

    self.error = undefined;
    self.found = undefined;
    self.distance = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.nx = undefined;
    self.ny = undefined;
    self.nz = undefined;

}

/**
 * @returns {Struct.RecastAgentParams}
 */
function RecastAgentParams() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1417047106;

    self.radius = undefined;
    self.height = undefined;
    self.max_speed = undefined;
    self.max_acceleration = undefined;
    self.collision_query_range = undefined;
    self.path_optimization_range = undefined;
    self.separation_weight = undefined;
    self.anticipate_turns = undefined;
    self.obstacle_avoidance = undefined;
    self.separation = undefined;
    self.optimize_visibility = undefined;
    self.optimize_topology = undefined;
    self.avoidance_quality = undefined;
    self.filter = undefined;

}

/**
 * @returns {Struct.RecastAvoidanceParams}
 */
function RecastAvoidanceParams() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2520176269;

    self.vel_bias = undefined;
    self.weight_desired_velocity = undefined;
    self.weight_current_velocity = undefined;
    self.weight_side = undefined;
    self.weight_time_of_impact = undefined;
    self.horizon_time = undefined;
    self.grid_size = undefined;
    self.adaptive_divisions = undefined;
    self.adaptive_rings = undefined;
    self.adaptive_depth = undefined;

}

/**
 * @returns {Struct.RecastAgent}
 */
function RecastAgent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2777779908;

    self.error = undefined;
    self.active = undefined;
    self.state = undefined;
    self.target_state = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.vx = undefined;
    self.vy = undefined;
    self.vz = undefined;
    self.speed = undefined;
    self.target_x = undefined;
    self.target_y = undefined;
    self.target_z = undefined;
    self.remaining = undefined;
    self.partial = undefined;
    self.neighbours = undefined;
    self.poly = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __RecastConfig_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastConfig} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastConfig_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: axes, type: optional<Int32>
        if (is_undefined(self.axes))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.axes)) show_error($"{_where} :: self.axes expected number", true);
            buffer_write(_buffer, buffer_s32, self.axes);
        }

        // field: agent_radius, type: optional<Float64>
        if (is_undefined(self.agent_radius))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.agent_radius)) show_error($"{_where} :: self.agent_radius expected number", true);
            buffer_write(_buffer, buffer_f64, self.agent_radius);
        }

        // field: agent_height, type: optional<Float64>
        if (is_undefined(self.agent_height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.agent_height)) show_error($"{_where} :: self.agent_height expected number", true);
            buffer_write(_buffer, buffer_f64, self.agent_height);
        }

        // field: agent_max_climb, type: optional<Float64>
        if (is_undefined(self.agent_max_climb))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.agent_max_climb)) show_error($"{_where} :: self.agent_max_climb expected number", true);
            buffer_write(_buffer, buffer_f64, self.agent_max_climb);
        }

        // field: agent_max_slope, type: optional<Float64>
        if (is_undefined(self.agent_max_slope))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.agent_max_slope)) show_error($"{_where} :: self.agent_max_slope expected number", true);
            buffer_write(_buffer, buffer_f64, self.agent_max_slope);
        }

        // field: cell_size, type: optional<Float64>
        if (is_undefined(self.cell_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.cell_size)) show_error($"{_where} :: self.cell_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.cell_size);
        }

        // field: cell_height, type: optional<Float64>
        if (is_undefined(self.cell_height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.cell_height)) show_error($"{_where} :: self.cell_height expected number", true);
            buffer_write(_buffer, buffer_f64, self.cell_height);
        }

        // field: region_min_size, type: optional<Float64>
        if (is_undefined(self.region_min_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.region_min_size)) show_error($"{_where} :: self.region_min_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.region_min_size);
        }

        // field: region_merge_size, type: optional<Float64>
        if (is_undefined(self.region_merge_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.region_merge_size)) show_error($"{_where} :: self.region_merge_size expected number", true);
            buffer_write(_buffer, buffer_f64, self.region_merge_size);
        }

        // field: edge_max_len, type: optional<Float64>
        if (is_undefined(self.edge_max_len))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.edge_max_len)) show_error($"{_where} :: self.edge_max_len expected number", true);
            buffer_write(_buffer, buffer_f64, self.edge_max_len);
        }

        // field: edge_max_error, type: optional<Float64>
        if (is_undefined(self.edge_max_error))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.edge_max_error)) show_error($"{_where} :: self.edge_max_error expected number", true);
            buffer_write(_buffer, buffer_f64, self.edge_max_error);
        }

        // field: verts_per_poly, type: optional<Int32>
        if (is_undefined(self.verts_per_poly))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.verts_per_poly)) show_error($"{_where} :: self.verts_per_poly expected number", true);
            buffer_write(_buffer, buffer_s32, self.verts_per_poly);
        }

        // field: detail_sample_dist, type: optional<Float64>
        if (is_undefined(self.detail_sample_dist))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.detail_sample_dist)) show_error($"{_where} :: self.detail_sample_dist expected number", true);
            buffer_write(_buffer, buffer_f64, self.detail_sample_dist);
        }

        // field: detail_sample_max_error, type: optional<Float64>
        if (is_undefined(self.detail_sample_max_error))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.detail_sample_max_error)) show_error($"{_where} :: self.detail_sample_max_error expected number", true);
            buffer_write(_buffer, buffer_f64, self.detail_sample_max_error);
        }

        // field: partition, type: optional<Int32>
        if (is_undefined(self.partition))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.partition)) show_error($"{_where} :: self.partition expected number", true);
            buffer_write(_buffer, buffer_s32, self.partition);
        }

        // field: tile_size, type: optional<Int32>
        if (is_undefined(self.tile_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tile_size)) show_error($"{_where} :: self.tile_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.tile_size);
        }

        // field: obstacles, type: optional<Bool>
        if (is_undefined(self.obstacles))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.obstacles)) show_error($"{_where} :: self.obstacles expected bool", true);
            buffer_write(_buffer, buffer_bool, self.obstacles);
        }

        // field: max_obstacles, type: optional<Int32>
        if (is_undefined(self.max_obstacles))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_obstacles)) show_error($"{_where} :: self.max_obstacles expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_obstacles);
        }

        // field: max_layers, type: optional<Int32>
        if (is_undefined(self.max_layers))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_layers)) show_error($"{_where} :: self.max_layers expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_layers);
        }

        // field: filter_low_hanging_obstacles, type: optional<Bool>
        if (is_undefined(self.filter_low_hanging_obstacles))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.filter_low_hanging_obstacles)) show_error($"{_where} :: self.filter_low_hanging_obstacles expected bool", true);
            buffer_write(_buffer, buffer_bool, self.filter_low_hanging_obstacles);
        }

        // field: filter_ledge_spans, type: optional<Bool>
        if (is_undefined(self.filter_ledge_spans))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.filter_ledge_spans)) show_error($"{_where} :: self.filter_ledge_spans expected bool", true);
            buffer_write(_buffer, buffer_bool, self.filter_ledge_spans);
        }

        // field: filter_walkable_low_height_spans, type: optional<Bool>
        if (is_undefined(self.filter_walkable_low_height_spans))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.filter_walkable_low_height_spans)) show_error($"{_where} :: self.filter_walkable_low_height_spans expected bool", true);
            buffer_write(_buffer, buffer_bool, self.filter_walkable_low_height_spans);
        }

        // field: two_sided, type: optional<Bool>
        if (is_undefined(self.two_sided))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.two_sided)) show_error($"{_where} :: self.two_sided expected bool", true);
            buffer_write(_buffer, buffer_bool, self.two_sided);
        }

        // field: bounds_min_x, type: optional<Float64>
        if (is_undefined(self.bounds_min_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounds_min_x)) show_error($"{_where} :: self.bounds_min_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds_min_x);
        }

        // field: bounds_min_y, type: optional<Float64>
        if (is_undefined(self.bounds_min_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounds_min_y)) show_error($"{_where} :: self.bounds_min_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds_min_y);
        }

        // field: bounds_min_z, type: optional<Float64>
        if (is_undefined(self.bounds_min_z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounds_min_z)) show_error($"{_where} :: self.bounds_min_z expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds_min_z);
        }

        // field: bounds_max_x, type: optional<Float64>
        if (is_undefined(self.bounds_max_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounds_max_x)) show_error($"{_where} :: self.bounds_max_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds_max_x);
        }

        // field: bounds_max_y, type: optional<Float64>
        if (is_undefined(self.bounds_max_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounds_max_y)) show_error($"{_where} :: self.bounds_max_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds_max_y);
        }

        // field: bounds_max_z, type: optional<Float64>
        if (is_undefined(self.bounds_max_z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounds_max_z)) show_error($"{_where} :: self.bounds_max_z expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds_max_z);
        }

        // field: max_nodes, type: optional<Int32>
        if (is_undefined(self.max_nodes))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_nodes)) show_error($"{_where} :: self.max_nodes expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_nodes);
        }

    }
}

/**
 * @func __RecastConfig_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastConfig}
 * @ignore
 */
function __RecastConfig_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastConfig();
    with (_inst)
    {
        // field: axes, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.axes = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.axes = undefined;
        }

        // field: agent_radius, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.agent_radius = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.agent_radius = undefined;
        }

        // field: agent_height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.agent_height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.agent_height = undefined;
        }

        // field: agent_max_climb, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.agent_max_climb = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.agent_max_climb = undefined;
        }

        // field: agent_max_slope, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.agent_max_slope = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.agent_max_slope = undefined;
        }

        // field: cell_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.cell_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.cell_size = undefined;
        }

        // field: cell_height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.cell_height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.cell_height = undefined;
        }

        // field: region_min_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.region_min_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.region_min_size = undefined;
        }

        // field: region_merge_size, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.region_merge_size = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.region_merge_size = undefined;
        }

        // field: edge_max_len, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.edge_max_len = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.edge_max_len = undefined;
        }

        // field: edge_max_error, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.edge_max_error = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.edge_max_error = undefined;
        }

        // field: verts_per_poly, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.verts_per_poly = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.verts_per_poly = undefined;
        }

        // field: detail_sample_dist, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.detail_sample_dist = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.detail_sample_dist = undefined;
        }

        // field: detail_sample_max_error, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.detail_sample_max_error = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.detail_sample_max_error = undefined;
        }

        // field: partition, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.partition = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.partition = undefined;
        }

        // field: tile_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tile_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.tile_size = undefined;
        }

        // field: obstacles, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.obstacles = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.obstacles = undefined;
        }

        // field: max_obstacles, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_obstacles = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_obstacles = undefined;
        }

        // field: max_layers, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_layers = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_layers = undefined;
        }

        // field: filter_low_hanging_obstacles, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.filter_low_hanging_obstacles = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.filter_low_hanging_obstacles = undefined;
        }

        // field: filter_ledge_spans, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.filter_ledge_spans = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.filter_ledge_spans = undefined;
        }

        // field: filter_walkable_low_height_spans, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.filter_walkable_low_height_spans = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.filter_walkable_low_height_spans = undefined;
        }

        // field: two_sided, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.two_sided = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.two_sided = undefined;
        }

        // field: bounds_min_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounds_min_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounds_min_x = undefined;
        }

        // field: bounds_min_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounds_min_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounds_min_y = undefined;
        }

        // field: bounds_min_z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounds_min_z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounds_min_z = undefined;
        }

        // field: bounds_max_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounds_max_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounds_max_x = undefined;
        }

        // field: bounds_max_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounds_max_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounds_max_y = undefined;
        }

        // field: bounds_max_z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounds_max_z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounds_max_z = undefined;
        }

        // field: max_nodes, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_nodes = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_nodes = undefined;
        }

    }

    return _inst;
}

/**
 * @func __RecastGeomInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastGeomInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastGeomInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: axes, type: Int32
        if (!is_numeric(self.axes)) show_error($"{_where} :: self.axes expected number", true);
        buffer_write(_buffer, buffer_s32, self.axes);

        // field: parts, type: Int32
        if (!is_numeric(self.parts)) show_error($"{_where} :: self.parts expected number", true);
        buffer_write(_buffer, buffer_s32, self.parts);

        // field: triangles, type: Int32
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_s32, self.triangles);

        // field: vertices, type: Int32
        if (!is_numeric(self.vertices)) show_error($"{_where} :: self.vertices expected number", true);
        buffer_write(_buffer, buffer_s32, self.vertices);

        // field: volumes, type: Int32
        if (!is_numeric(self.volumes)) show_error($"{_where} :: self.volumes expected number", true);
        buffer_write(_buffer, buffer_s32, self.volumes);

        // field: links, type: Int32
        if (!is_numeric(self.links)) show_error($"{_where} :: self.links expected number", true);
        buffer_write(_buffer, buffer_s32, self.links);

        // field: min_x, type: Float64
        if (!is_numeric(self.min_x)) show_error($"{_where} :: self.min_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.min_x);

        // field: min_y, type: Float64
        if (!is_numeric(self.min_y)) show_error($"{_where} :: self.min_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.min_y);

        // field: min_z, type: Float64
        if (!is_numeric(self.min_z)) show_error($"{_where} :: self.min_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.min_z);

        // field: max_x, type: Float64
        if (!is_numeric(self.max_x)) show_error($"{_where} :: self.max_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.max_x);

        // field: max_y, type: Float64
        if (!is_numeric(self.max_y)) show_error($"{_where} :: self.max_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.max_y);

        // field: max_z, type: Float64
        if (!is_numeric(self.max_z)) show_error($"{_where} :: self.max_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.max_z);

    }
}

/**
 * @func __RecastGeomInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastGeomInfo}
 * @ignore
 */
function __RecastGeomInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastGeomInfo();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: axes, type: Int32
        self.axes = buffer_read(_buffer, buffer_s32);

        // field: parts, type: Int32
        self.parts = buffer_read(_buffer, buffer_s32);

        // field: triangles, type: Int32
        self.triangles = buffer_read(_buffer, buffer_s32);

        // field: vertices, type: Int32
        self.vertices = buffer_read(_buffer, buffer_s32);

        // field: volumes, type: Int32
        self.volumes = buffer_read(_buffer, buffer_s32);

        // field: links, type: Int32
        self.links = buffer_read(_buffer, buffer_s32);

        // field: min_x, type: Float64
        self.min_x = buffer_read(_buffer, buffer_f64);

        // field: min_y, type: Float64
        self.min_y = buffer_read(_buffer, buffer_f64);

        // field: min_z, type: Float64
        self.min_z = buffer_read(_buffer, buffer_f64);

        // field: max_x, type: Float64
        self.max_x = buffer_read(_buffer, buffer_f64);

        // field: max_y, type: Float64
        self.max_y = buffer_read(_buffer, buffer_f64);

        // field: max_z, type: Float64
        self.max_z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __RecastNavMeshInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastNavMeshInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastNavMeshInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: axes, type: Int32
        if (!is_numeric(self.axes)) show_error($"{_where} :: self.axes expected number", true);
        buffer_write(_buffer, buffer_s32, self.axes);

        // field: tiles, type: Int32
        if (!is_numeric(self.tiles)) show_error($"{_where} :: self.tiles expected number", true);
        buffer_write(_buffer, buffer_s32, self.tiles);

        // field: tiles_x, type: Int32
        if (!is_numeric(self.tiles_x)) show_error($"{_where} :: self.tiles_x expected number", true);
        buffer_write(_buffer, buffer_s32, self.tiles_x);

        // field: tiles_y, type: Int32
        if (!is_numeric(self.tiles_y)) show_error($"{_where} :: self.tiles_y expected number", true);
        buffer_write(_buffer, buffer_s32, self.tiles_y);

        // field: polys, type: Int32
        if (!is_numeric(self.polys)) show_error($"{_where} :: self.polys expected number", true);
        buffer_write(_buffer, buffer_s32, self.polys);

        // field: verts, type: Int32
        if (!is_numeric(self.verts)) show_error($"{_where} :: self.verts expected number", true);
        buffer_write(_buffer, buffer_s32, self.verts);

        // field: links, type: Int32
        if (!is_numeric(self.links)) show_error($"{_where} :: self.links expected number", true);
        buffer_write(_buffer, buffer_s32, self.links);

        // field: obstacles, type: Int32
        if (!is_numeric(self.obstacles)) show_error($"{_where} :: self.obstacles expected number", true);
        buffer_write(_buffer, buffer_s32, self.obstacles);

        // field: max_obstacles, type: Int32
        if (!is_numeric(self.max_obstacles)) show_error($"{_where} :: self.max_obstacles expected number", true);
        buffer_write(_buffer, buffer_s32, self.max_obstacles);

        // field: cell_size, type: Float64
        if (!is_numeric(self.cell_size)) show_error($"{_where} :: self.cell_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.cell_size);

        // field: cell_height, type: Float64
        if (!is_numeric(self.cell_height)) show_error($"{_where} :: self.cell_height expected number", true);
        buffer_write(_buffer, buffer_f64, self.cell_height);

        // field: tile_size, type: Int32
        if (!is_numeric(self.tile_size)) show_error($"{_where} :: self.tile_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.tile_size);

        // field: agent_radius, type: Float64
        if (!is_numeric(self.agent_radius)) show_error($"{_where} :: self.agent_radius expected number", true);
        buffer_write(_buffer, buffer_f64, self.agent_radius);

        // field: agent_height, type: Float64
        if (!is_numeric(self.agent_height)) show_error($"{_where} :: self.agent_height expected number", true);
        buffer_write(_buffer, buffer_f64, self.agent_height);

        // field: agent_max_climb, type: Float64
        if (!is_numeric(self.agent_max_climb)) show_error($"{_where} :: self.agent_max_climb expected number", true);
        buffer_write(_buffer, buffer_f64, self.agent_max_climb);

        // field: min_x, type: Float64
        if (!is_numeric(self.min_x)) show_error($"{_where} :: self.min_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.min_x);

        // field: min_y, type: Float64
        if (!is_numeric(self.min_y)) show_error($"{_where} :: self.min_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.min_y);

        // field: min_z, type: Float64
        if (!is_numeric(self.min_z)) show_error($"{_where} :: self.min_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.min_z);

        // field: max_x, type: Float64
        if (!is_numeric(self.max_x)) show_error($"{_where} :: self.max_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.max_x);

        // field: max_y, type: Float64
        if (!is_numeric(self.max_y)) show_error($"{_where} :: self.max_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.max_y);

        // field: max_z, type: Float64
        if (!is_numeric(self.max_z)) show_error($"{_where} :: self.max_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.max_z);

        // field: data_size, type: Float64
        if (!is_numeric(self.data_size)) show_error($"{_where} :: self.data_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.data_size);

        // field: cache_size, type: Float64
        if (!is_numeric(self.cache_size)) show_error($"{_where} :: self.cache_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.cache_size);

        // field: build_ms, type: Float64
        if (!is_numeric(self.build_ms)) show_error($"{_where} :: self.build_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.build_ms);

        // field: input_triangles, type: Int32
        if (!is_numeric(self.input_triangles)) show_error($"{_where} :: self.input_triangles expected number", true);
        buffer_write(_buffer, buffer_s32, self.input_triangles);

        // field: walkable_triangles, type: Int32
        if (!is_numeric(self.walkable_triangles)) show_error($"{_where} :: self.walkable_triangles expected number", true);
        buffer_write(_buffer, buffer_s32, self.walkable_triangles);

    }
}

/**
 * @func __RecastNavMeshInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastNavMeshInfo}
 * @ignore
 */
function __RecastNavMeshInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastNavMeshInfo();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: axes, type: Int32
        self.axes = buffer_read(_buffer, buffer_s32);

        // field: tiles, type: Int32
        self.tiles = buffer_read(_buffer, buffer_s32);

        // field: tiles_x, type: Int32
        self.tiles_x = buffer_read(_buffer, buffer_s32);

        // field: tiles_y, type: Int32
        self.tiles_y = buffer_read(_buffer, buffer_s32);

        // field: polys, type: Int32
        self.polys = buffer_read(_buffer, buffer_s32);

        // field: verts, type: Int32
        self.verts = buffer_read(_buffer, buffer_s32);

        // field: links, type: Int32
        self.links = buffer_read(_buffer, buffer_s32);

        // field: obstacles, type: Int32
        self.obstacles = buffer_read(_buffer, buffer_s32);

        // field: max_obstacles, type: Int32
        self.max_obstacles = buffer_read(_buffer, buffer_s32);

        // field: cell_size, type: Float64
        self.cell_size = buffer_read(_buffer, buffer_f64);

        // field: cell_height, type: Float64
        self.cell_height = buffer_read(_buffer, buffer_f64);

        // field: tile_size, type: Int32
        self.tile_size = buffer_read(_buffer, buffer_s32);

        // field: agent_radius, type: Float64
        self.agent_radius = buffer_read(_buffer, buffer_f64);

        // field: agent_height, type: Float64
        self.agent_height = buffer_read(_buffer, buffer_f64);

        // field: agent_max_climb, type: Float64
        self.agent_max_climb = buffer_read(_buffer, buffer_f64);

        // field: min_x, type: Float64
        self.min_x = buffer_read(_buffer, buffer_f64);

        // field: min_y, type: Float64
        self.min_y = buffer_read(_buffer, buffer_f64);

        // field: min_z, type: Float64
        self.min_z = buffer_read(_buffer, buffer_f64);

        // field: max_x, type: Float64
        self.max_x = buffer_read(_buffer, buffer_f64);

        // field: max_y, type: Float64
        self.max_y = buffer_read(_buffer, buffer_f64);

        // field: max_z, type: Float64
        self.max_z = buffer_read(_buffer, buffer_f64);

        // field: data_size, type: Float64
        self.data_size = buffer_read(_buffer, buffer_f64);

        // field: cache_size, type: Float64
        self.cache_size = buffer_read(_buffer, buffer_f64);

        // field: build_ms, type: Float64
        self.build_ms = buffer_read(_buffer, buffer_f64);

        // field: input_triangles, type: Int32
        self.input_triangles = buffer_read(_buffer, buffer_s32);

        // field: walkable_triangles, type: Int32
        self.walkable_triangles = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __RecastBuildResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastBuildResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastBuildResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: navmesh, type: Int32
        if (!is_numeric(self.navmesh)) show_error($"{_where} :: self.navmesh expected number", true);
        buffer_write(_buffer, buffer_s32, self.navmesh);

        // field: build_ms, type: Float64
        if (!is_numeric(self.build_ms)) show_error($"{_where} :: self.build_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.build_ms);

    }
}

/**
 * @func __RecastBuildResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastBuildResult}
 * @ignore
 */
function __RecastBuildResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastBuildResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: navmesh, type: Int32
        self.navmesh = buffer_read(_buffer, buffer_s32);

        // field: build_ms, type: Float64
        self.build_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __RecastPoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastPoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastPoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: found, type: Bool
        if (!is_bool(self.found)) show_error($"{_where} :: self.found expected bool", true);
        buffer_write(_buffer, buffer_bool, self.found);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: poly, type: Float64
        if (!is_numeric(self.poly)) show_error($"{_where} :: self.poly expected number", true);
        buffer_write(_buffer, buffer_f64, self.poly);

        // field: over_poly, type: Bool
        if (!is_bool(self.over_poly)) show_error($"{_where} :: self.over_poly expected bool", true);
        buffer_write(_buffer, buffer_bool, self.over_poly);

        // field: area, type: Int32
        if (!is_numeric(self.area)) show_error($"{_where} :: self.area expected number", true);
        buffer_write(_buffer, buffer_s32, self.area);

    }
}

/**
 * @func __RecastPoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastPoint}
 * @ignore
 */
function __RecastPoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastPoint();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: found, type: Bool
        self.found = bool(buffer_read(_buffer, buffer_bool));

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: poly, type: Float64
        self.poly = buffer_read(_buffer, buffer_f64);

        // field: over_poly, type: Bool
        self.over_poly = bool(buffer_read(_buffer, buffer_bool));

        // field: area, type: Int32
        self.area = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __RecastPathResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastPathResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastPathResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: found, type: Bool
        if (!is_bool(self.found)) show_error($"{_where} :: self.found expected bool", true);
        buffer_write(_buffer, buffer_bool, self.found);

        // field: partial, type: Bool
        if (!is_bool(self.partial)) show_error($"{_where} :: self.partial expected bool", true);
        buffer_write(_buffer, buffer_bool, self.partial);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: total, type: Int32
        if (!is_numeric(self.total)) show_error($"{_where} :: self.total expected number", true);
        buffer_write(_buffer, buffer_s32, self.total);

        // field: length, type: Float64
        if (!is_numeric(self.length)) show_error($"{_where} :: self.length expected number", true);
        buffer_write(_buffer, buffer_f64, self.length);

        // field: polys, type: Int32
        if (!is_numeric(self.polys)) show_error($"{_where} :: self.polys expected number", true);
        buffer_write(_buffer, buffer_s32, self.polys);

        // field: start_x, type: Float64
        if (!is_numeric(self.start_x)) show_error($"{_where} :: self.start_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.start_x);

        // field: start_y, type: Float64
        if (!is_numeric(self.start_y)) show_error($"{_where} :: self.start_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.start_y);

        // field: start_z, type: Float64
        if (!is_numeric(self.start_z)) show_error($"{_where} :: self.start_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.start_z);

        // field: end_x, type: Float64
        if (!is_numeric(self.end_x)) show_error($"{_where} :: self.end_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.end_x);

        // field: end_y, type: Float64
        if (!is_numeric(self.end_y)) show_error($"{_where} :: self.end_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.end_y);

        // field: end_z, type: Float64
        if (!is_numeric(self.end_z)) show_error($"{_where} :: self.end_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.end_z);

    }
}

/**
 * @func __RecastPathResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastPathResult}
 * @ignore
 */
function __RecastPathResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastPathResult();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: found, type: Bool
        self.found = bool(buffer_read(_buffer, buffer_bool));

        // field: partial, type: Bool
        self.partial = bool(buffer_read(_buffer, buffer_bool));

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: total, type: Int32
        self.total = buffer_read(_buffer, buffer_s32);

        // field: length, type: Float64
        self.length = buffer_read(_buffer, buffer_f64);

        // field: polys, type: Int32
        self.polys = buffer_read(_buffer, buffer_s32);

        // field: start_x, type: Float64
        self.start_x = buffer_read(_buffer, buffer_f64);

        // field: start_y, type: Float64
        self.start_y = buffer_read(_buffer, buffer_f64);

        // field: start_z, type: Float64
        self.start_z = buffer_read(_buffer, buffer_f64);

        // field: end_x, type: Float64
        self.end_x = buffer_read(_buffer, buffer_f64);

        // field: end_y, type: Float64
        self.end_y = buffer_read(_buffer, buffer_f64);

        // field: end_z, type: Float64
        self.end_z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __RecastRaycastResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastRaycastResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastRaycastResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: hit, type: Bool
        if (!is_bool(self.hit)) show_error($"{_where} :: self.hit expected bool", true);
        buffer_write(_buffer, buffer_bool, self.hit);

        // field: t, type: Float64
        if (!is_numeric(self.t)) show_error($"{_where} :: self.t expected number", true);
        buffer_write(_buffer, buffer_f64, self.t);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: nx, type: Float64
        if (!is_numeric(self.nx)) show_error($"{_where} :: self.nx expected number", true);
        buffer_write(_buffer, buffer_f64, self.nx);

        // field: ny, type: Float64
        if (!is_numeric(self.ny)) show_error($"{_where} :: self.ny expected number", true);
        buffer_write(_buffer, buffer_f64, self.ny);

        // field: nz, type: Float64
        if (!is_numeric(self.nz)) show_error($"{_where} :: self.nz expected number", true);
        buffer_write(_buffer, buffer_f64, self.nz);

    }
}

/**
 * @func __RecastRaycastResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastRaycastResult}
 * @ignore
 */
function __RecastRaycastResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastRaycastResult();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: hit, type: Bool
        self.hit = bool(buffer_read(_buffer, buffer_bool));

        // field: t, type: Float64
        self.t = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: nx, type: Float64
        self.nx = buffer_read(_buffer, buffer_f64);

        // field: ny, type: Float64
        self.ny = buffer_read(_buffer, buffer_f64);

        // field: nz, type: Float64
        self.nz = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __RecastWallResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastWallResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastWallResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: found, type: Bool
        if (!is_bool(self.found)) show_error($"{_where} :: self.found expected bool", true);
        buffer_write(_buffer, buffer_bool, self.found);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: nx, type: Float64
        if (!is_numeric(self.nx)) show_error($"{_where} :: self.nx expected number", true);
        buffer_write(_buffer, buffer_f64, self.nx);

        // field: ny, type: Float64
        if (!is_numeric(self.ny)) show_error($"{_where} :: self.ny expected number", true);
        buffer_write(_buffer, buffer_f64, self.ny);

        // field: nz, type: Float64
        if (!is_numeric(self.nz)) show_error($"{_where} :: self.nz expected number", true);
        buffer_write(_buffer, buffer_f64, self.nz);

    }
}

/**
 * @func __RecastWallResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastWallResult}
 * @ignore
 */
function __RecastWallResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastWallResult();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: found, type: Bool
        self.found = bool(buffer_read(_buffer, buffer_bool));

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: nx, type: Float64
        self.nx = buffer_read(_buffer, buffer_f64);

        // field: ny, type: Float64
        self.ny = buffer_read(_buffer, buffer_f64);

        // field: nz, type: Float64
        self.nz = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __RecastAgentParams_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastAgentParams} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastAgentParams_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: radius, type: optional<Float64>
        if (is_undefined(self.radius))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.radius)) show_error($"{_where} :: self.radius expected number", true);
            buffer_write(_buffer, buffer_f64, self.radius);
        }

        // field: height, type: optional<Float64>
        if (is_undefined(self.height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
            buffer_write(_buffer, buffer_f64, self.height);
        }

        // field: max_speed, type: optional<Float64>
        if (is_undefined(self.max_speed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_speed)) show_error($"{_where} :: self.max_speed expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_speed);
        }

        // field: max_acceleration, type: optional<Float64>
        if (is_undefined(self.max_acceleration))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_acceleration)) show_error($"{_where} :: self.max_acceleration expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_acceleration);
        }

        // field: collision_query_range, type: optional<Float64>
        if (is_undefined(self.collision_query_range))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.collision_query_range)) show_error($"{_where} :: self.collision_query_range expected number", true);
            buffer_write(_buffer, buffer_f64, self.collision_query_range);
        }

        // field: path_optimization_range, type: optional<Float64>
        if (is_undefined(self.path_optimization_range))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.path_optimization_range)) show_error($"{_where} :: self.path_optimization_range expected number", true);
            buffer_write(_buffer, buffer_f64, self.path_optimization_range);
        }

        // field: separation_weight, type: optional<Float64>
        if (is_undefined(self.separation_weight))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.separation_weight)) show_error($"{_where} :: self.separation_weight expected number", true);
            buffer_write(_buffer, buffer_f64, self.separation_weight);
        }

        // field: anticipate_turns, type: optional<Bool>
        if (is_undefined(self.anticipate_turns))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.anticipate_turns)) show_error($"{_where} :: self.anticipate_turns expected bool", true);
            buffer_write(_buffer, buffer_bool, self.anticipate_turns);
        }

        // field: obstacle_avoidance, type: optional<Bool>
        if (is_undefined(self.obstacle_avoidance))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.obstacle_avoidance)) show_error($"{_where} :: self.obstacle_avoidance expected bool", true);
            buffer_write(_buffer, buffer_bool, self.obstacle_avoidance);
        }

        // field: separation, type: optional<Bool>
        if (is_undefined(self.separation))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.separation)) show_error($"{_where} :: self.separation expected bool", true);
            buffer_write(_buffer, buffer_bool, self.separation);
        }

        // field: optimize_visibility, type: optional<Bool>
        if (is_undefined(self.optimize_visibility))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.optimize_visibility)) show_error($"{_where} :: self.optimize_visibility expected bool", true);
            buffer_write(_buffer, buffer_bool, self.optimize_visibility);
        }

        // field: optimize_topology, type: optional<Bool>
        if (is_undefined(self.optimize_topology))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.optimize_topology)) show_error($"{_where} :: self.optimize_topology expected bool", true);
            buffer_write(_buffer, buffer_bool, self.optimize_topology);
        }

        // field: avoidance_quality, type: optional<Int32>
        if (is_undefined(self.avoidance_quality))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.avoidance_quality)) show_error($"{_where} :: self.avoidance_quality expected number", true);
            buffer_write(_buffer, buffer_s32, self.avoidance_quality);
        }

        // field: filter, type: optional<Int32>
        if (is_undefined(self.filter))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.filter)) show_error($"{_where} :: self.filter expected number", true);
            buffer_write(_buffer, buffer_s32, self.filter);
        }

    }
}

/**
 * @func __RecastAgentParams_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastAgentParams}
 * @ignore
 */
function __RecastAgentParams_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastAgentParams();
    with (_inst)
    {
        // field: radius, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.radius = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.radius = undefined;
        }

        // field: height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.height = undefined;
        }

        // field: max_speed, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_speed = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_speed = undefined;
        }

        // field: max_acceleration, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_acceleration = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_acceleration = undefined;
        }

        // field: collision_query_range, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.collision_query_range = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.collision_query_range = undefined;
        }

        // field: path_optimization_range, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.path_optimization_range = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.path_optimization_range = undefined;
        }

        // field: separation_weight, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.separation_weight = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.separation_weight = undefined;
        }

        // field: anticipate_turns, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.anticipate_turns = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.anticipate_turns = undefined;
        }

        // field: obstacle_avoidance, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.obstacle_avoidance = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.obstacle_avoidance = undefined;
        }

        // field: separation, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.separation = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.separation = undefined;
        }

        // field: optimize_visibility, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.optimize_visibility = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.optimize_visibility = undefined;
        }

        // field: optimize_topology, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.optimize_topology = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.optimize_topology = undefined;
        }

        // field: avoidance_quality, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.avoidance_quality = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.avoidance_quality = undefined;
        }

        // field: filter, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.filter = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.filter = undefined;
        }

    }

    return _inst;
}

/**
 * @func __RecastAvoidanceParams_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastAvoidanceParams} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastAvoidanceParams_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: vel_bias, type: optional<Float64>
        if (is_undefined(self.vel_bias))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.vel_bias)) show_error($"{_where} :: self.vel_bias expected number", true);
            buffer_write(_buffer, buffer_f64, self.vel_bias);
        }

        // field: weight_desired_velocity, type: optional<Float64>
        if (is_undefined(self.weight_desired_velocity))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.weight_desired_velocity)) show_error($"{_where} :: self.weight_desired_velocity expected number", true);
            buffer_write(_buffer, buffer_f64, self.weight_desired_velocity);
        }

        // field: weight_current_velocity, type: optional<Float64>
        if (is_undefined(self.weight_current_velocity))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.weight_current_velocity)) show_error($"{_where} :: self.weight_current_velocity expected number", true);
            buffer_write(_buffer, buffer_f64, self.weight_current_velocity);
        }

        // field: weight_side, type: optional<Float64>
        if (is_undefined(self.weight_side))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.weight_side)) show_error($"{_where} :: self.weight_side expected number", true);
            buffer_write(_buffer, buffer_f64, self.weight_side);
        }

        // field: weight_time_of_impact, type: optional<Float64>
        if (is_undefined(self.weight_time_of_impact))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.weight_time_of_impact)) show_error($"{_where} :: self.weight_time_of_impact expected number", true);
            buffer_write(_buffer, buffer_f64, self.weight_time_of_impact);
        }

        // field: horizon_time, type: optional<Float64>
        if (is_undefined(self.horizon_time))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.horizon_time)) show_error($"{_where} :: self.horizon_time expected number", true);
            buffer_write(_buffer, buffer_f64, self.horizon_time);
        }

        // field: grid_size, type: optional<Int32>
        if (is_undefined(self.grid_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.grid_size)) show_error($"{_where} :: self.grid_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.grid_size);
        }

        // field: adaptive_divisions, type: optional<Int32>
        if (is_undefined(self.adaptive_divisions))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.adaptive_divisions)) show_error($"{_where} :: self.adaptive_divisions expected number", true);
            buffer_write(_buffer, buffer_s32, self.adaptive_divisions);
        }

        // field: adaptive_rings, type: optional<Int32>
        if (is_undefined(self.adaptive_rings))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.adaptive_rings)) show_error($"{_where} :: self.adaptive_rings expected number", true);
            buffer_write(_buffer, buffer_s32, self.adaptive_rings);
        }

        // field: adaptive_depth, type: optional<Int32>
        if (is_undefined(self.adaptive_depth))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.adaptive_depth)) show_error($"{_where} :: self.adaptive_depth expected number", true);
            buffer_write(_buffer, buffer_s32, self.adaptive_depth);
        }

    }
}

/**
 * @func __RecastAvoidanceParams_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastAvoidanceParams}
 * @ignore
 */
function __RecastAvoidanceParams_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastAvoidanceParams();
    with (_inst)
    {
        // field: vel_bias, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.vel_bias = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.vel_bias = undefined;
        }

        // field: weight_desired_velocity, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.weight_desired_velocity = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.weight_desired_velocity = undefined;
        }

        // field: weight_current_velocity, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.weight_current_velocity = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.weight_current_velocity = undefined;
        }

        // field: weight_side, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.weight_side = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.weight_side = undefined;
        }

        // field: weight_time_of_impact, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.weight_time_of_impact = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.weight_time_of_impact = undefined;
        }

        // field: horizon_time, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.horizon_time = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.horizon_time = undefined;
        }

        // field: grid_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.grid_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.grid_size = undefined;
        }

        // field: adaptive_divisions, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.adaptive_divisions = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.adaptive_divisions = undefined;
        }

        // field: adaptive_rings, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.adaptive_rings = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.adaptive_rings = undefined;
        }

        // field: adaptive_depth, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.adaptive_depth = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.adaptive_depth = undefined;
        }

    }

    return _inst;
}

/**
 * @func __RecastAgent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RecastAgent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RecastAgent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: active, type: Bool
        if (!is_bool(self.active)) show_error($"{_where} :: self.active expected bool", true);
        buffer_write(_buffer, buffer_bool, self.active);

        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: target_state, type: Int32
        if (!is_numeric(self.target_state)) show_error($"{_where} :: self.target_state expected number", true);
        buffer_write(_buffer, buffer_s32, self.target_state);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: vx, type: Float64
        if (!is_numeric(self.vx)) show_error($"{_where} :: self.vx expected number", true);
        buffer_write(_buffer, buffer_f64, self.vx);

        // field: vy, type: Float64
        if (!is_numeric(self.vy)) show_error($"{_where} :: self.vy expected number", true);
        buffer_write(_buffer, buffer_f64, self.vy);

        // field: vz, type: Float64
        if (!is_numeric(self.vz)) show_error($"{_where} :: self.vz expected number", true);
        buffer_write(_buffer, buffer_f64, self.vz);

        // field: speed, type: Float64
        if (!is_numeric(self.speed)) show_error($"{_where} :: self.speed expected number", true);
        buffer_write(_buffer, buffer_f64, self.speed);

        // field: target_x, type: Float64
        if (!is_numeric(self.target_x)) show_error($"{_where} :: self.target_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.target_x);

        // field: target_y, type: Float64
        if (!is_numeric(self.target_y)) show_error($"{_where} :: self.target_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.target_y);

        // field: target_z, type: Float64
        if (!is_numeric(self.target_z)) show_error($"{_where} :: self.target_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.target_z);

        // field: remaining, type: Float64
        if (!is_numeric(self.remaining)) show_error($"{_where} :: self.remaining expected number", true);
        buffer_write(_buffer, buffer_f64, self.remaining);

        // field: partial, type: Bool
        if (!is_bool(self.partial)) show_error($"{_where} :: self.partial expected bool", true);
        buffer_write(_buffer, buffer_bool, self.partial);

        // field: neighbours, type: Int32
        if (!is_numeric(self.neighbours)) show_error($"{_where} :: self.neighbours expected number", true);
        buffer_write(_buffer, buffer_s32, self.neighbours);

        // field: poly, type: Float64
        if (!is_numeric(self.poly)) show_error($"{_where} :: self.poly expected number", true);
        buffer_write(_buffer, buffer_f64, self.poly);

    }
}

/**
 * @func __RecastAgent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RecastAgent}
 * @ignore
 */
function __RecastAgent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RecastAgent();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: active, type: Bool
        self.active = bool(buffer_read(_buffer, buffer_bool));

        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: target_state, type: Int32
        self.target_state = buffer_read(_buffer, buffer_s32);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: vx, type: Float64
        self.vx = buffer_read(_buffer, buffer_f64);

        // field: vy, type: Float64
        self.vy = buffer_read(_buffer, buffer_f64);

        // field: vz, type: Float64
        self.vz = buffer_read(_buffer, buffer_f64);

        // field: speed, type: Float64
        self.speed = buffer_read(_buffer, buffer_f64);

        // field: target_x, type: Float64
        self.target_x = buffer_read(_buffer, buffer_f64);

        // field: target_y, type: Float64
        self.target_y = buffer_read(_buffer, buffer_f64);

        // field: target_z, type: Float64
        self.target_z = buffer_read(_buffer, buffer_f64);

        // field: remaining, type: Float64
        self.remaining = buffer_read(_buffer, buffer_f64);

        // field: partial, type: Bool
        self.partial = bool(buffer_read(_buffer, buffer_bool));

        // field: neighbours, type: Int32
        self.neighbours = buffer_read(_buffer, buffer_s32);

        // field: poly, type: Float64
        self.poly = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function recast_get_version (no wrapper is required)


// Skipping function recast_last_error_code (no wrapper is required)


// Skipping function recast_last_error (no wrapper is required)


// Skipping function recast_is_valid (no wrapper is required)


// Skipping function recast_destroy_all (no wrapper is required)


// Skipping function recast_set_seed (no wrapper is required)


// Skipping function recast_geom_create (no wrapper is required)


// Skipping function recast_geom_destroy (no wrapper is required)


// Skipping function recast_geom_clear (no wrapper is required)


// Skipping function recast_geom_set_axes (no wrapper is required)


/**
 * @param {Real} _geom
 * @param {Real} _m0
 * @param {Real} _m1
 * @param {Real} _m2
 * @param {Real} _m3
 * @param {Real} _m4
 * @param {Real} _m5
 * @param {Real} _m6
 * @param {Real} _m7
 * @param {Real} _m8
 * @param {Real} _m9
 * @param {Real} _m10
 * @param {Real} _m11
 * @param {Real} _m12
 * @param {Real} _m13
 * @param {Real} _m14
 * @param {Real} _m15
 * @returns {Real}
 */
function recast_geom_set_transform(_geom, _m0, _m1, _m2, _m3, _m4, _m5, _m6, _m7, _m8, _m9, _m10, _m11, _m12, _m13, _m14, _m15)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _m0, type: Float64
    if (!is_numeric(_m0)) show_error($"{_GMFUNCTION_} :: _m0 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m0);

    // param: _m1, type: Float64
    if (!is_numeric(_m1)) show_error($"{_GMFUNCTION_} :: _m1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m1);

    // param: _m2, type: Float64
    if (!is_numeric(_m2)) show_error($"{_GMFUNCTION_} :: _m2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m2);

    // param: _m3, type: Float64
    if (!is_numeric(_m3)) show_error($"{_GMFUNCTION_} :: _m3 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m3);

    // param: _m4, type: Float64
    if (!is_numeric(_m4)) show_error($"{_GMFUNCTION_} :: _m4 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m4);

    // param: _m5, type: Float64
    if (!is_numeric(_m5)) show_error($"{_GMFUNCTION_} :: _m5 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m5);

    // param: _m6, type: Float64
    if (!is_numeric(_m6)) show_error($"{_GMFUNCTION_} :: _m6 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m6);

    // param: _m7, type: Float64
    if (!is_numeric(_m7)) show_error($"{_GMFUNCTION_} :: _m7 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m7);

    // param: _m8, type: Float64
    if (!is_numeric(_m8)) show_error($"{_GMFUNCTION_} :: _m8 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m8);

    // param: _m9, type: Float64
    if (!is_numeric(_m9)) show_error($"{_GMFUNCTION_} :: _m9 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m9);

    // param: _m10, type: Float64
    if (!is_numeric(_m10)) show_error($"{_GMFUNCTION_} :: _m10 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m10);

    // param: _m11, type: Float64
    if (!is_numeric(_m11)) show_error($"{_GMFUNCTION_} :: _m11 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m11);

    // param: _m12, type: Float64
    if (!is_numeric(_m12)) show_error($"{_GMFUNCTION_} :: _m12 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m12);

    // param: _m13, type: Float64
    if (!is_numeric(_m13)) show_error($"{_GMFUNCTION_} :: _m13 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m13);

    // param: _m14, type: Float64
    if (!is_numeric(_m14)) show_error($"{_GMFUNCTION_} :: _m14 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m14);

    // param: _m15, type: Float64
    if (!is_numeric(_m15)) show_error($"{_GMFUNCTION_} :: _m15 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _m15);

    var __return_value__ = __recast_geom_set_transform(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_geom_reset_transform (no wrapper is required)


/**
 * @param {Real} _geom
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _vertex_count
 * @param {Real} _stride
 * @param {Real} _area
 * @returns {Real}
 */
function recast_geom_add_triangles(_geom, _buffer, _offset, _vertex_count, _stride, _area)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _vertex_count, type: Int32
    if (!is_numeric(_vertex_count)) show_error($"{_GMFUNCTION_} :: _vertex_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_count);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _area, type: Int32
    if (!is_numeric(_area)) show_error($"{_GMFUNCTION_} :: _area expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _area);

    var __return_value__ = __recast_geom_add_triangles(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _geom
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _vertex_count
 * @param {Real} _stride
 * @param {Real} _height
 * @param {Real} _area
 * @returns {Real}
 */
function recast_geom_add_triangles_2d(_geom, _buffer, _offset, _vertex_count, _stride, _height, _area)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _vertex_count, type: Int32
    if (!is_numeric(_vertex_count)) show_error($"{_GMFUNCTION_} :: _vertex_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_count);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _area, type: Int32
    if (!is_numeric(_area)) show_error($"{_GMFUNCTION_} :: _area expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _area);

    var __return_value__ = __recast_geom_add_triangles_2d(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _geom
 * @param {Id.Buffer} _vertices
 * @param {Real} _vertex_offset
 * @param {Real} _vertex_count
 * @param {Real} _stride
 * @param {Id.Buffer} _indices
 * @param {Real} _index_offset
 * @param {Real} _index_count
 * @param {Real} _index_size
 * @param {Real} _area
 * @returns {Real}
 */
function recast_geom_add_indexed(_geom, _vertices, _vertex_offset, _vertex_count, _stride, _indices, _index_offset, _index_count, _index_size, _area)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));

    // param: _vertex_offset, type: Int32
    if (!is_numeric(_vertex_offset)) show_error($"{_GMFUNCTION_} :: _vertex_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_offset);

    // param: _vertex_count, type: Int32
    if (!is_numeric(_vertex_count)) show_error($"{_GMFUNCTION_} :: _vertex_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_count);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _indices, type: Buffer
    if (!buffer_exists(_indices)) show_error($"{_GMFUNCTION_} :: _indices expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_indices), buffer_get_size(_indices));

    // param: _index_offset, type: Int32
    if (!is_numeric(_index_offset)) show_error($"{_GMFUNCTION_} :: _index_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_offset);

    // param: _index_count, type: Int32
    if (!is_numeric(_index_count)) show_error($"{_GMFUNCTION_} :: _index_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_count);

    // param: _index_size, type: Int32
    if (!is_numeric(_index_size)) show_error($"{_GMFUNCTION_} :: _index_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_size);

    // param: _area, type: Int32
    if (!is_numeric(_area)) show_error($"{_GMFUNCTION_} :: _area expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _area);

    var __return_value__ = __recast_geom_add_indexed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_geom_add_box (no wrapper is required)


// Skipping function recast_geom_add_rect (no wrapper is required)


// Skipping function recast_geom_add_area_box (no wrapper is required)


/**
 * @param {Real} _geom
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _point_count
 * @param {Real} _h1
 * @param {Real} _h2
 * @param {Real} _area
 * @returns {Real}
 */
function recast_geom_add_area_polygon(_geom, _buffer, _offset, _point_count, _h1, _h2, _area)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _point_count, type: Int32
    if (!is_numeric(_point_count)) show_error($"{_GMFUNCTION_} :: _point_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point_count);

    // param: _h1, type: Float64
    if (!is_numeric(_h1)) show_error($"{_GMFUNCTION_} :: _h1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _h1);

    // param: _h2, type: Float64
    if (!is_numeric(_h2)) show_error($"{_GMFUNCTION_} :: _h2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _h2);

    // param: _area, type: Int32
    if (!is_numeric(_area)) show_error($"{_GMFUNCTION_} :: _area expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _area);

    var __return_value__ = __recast_geom_add_area_polygon(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_geom_add_link (no wrapper is required)


// Skipping function recast_geom_remove (no wrapper is required)


// Skipping function recast_geom_set_enabled (no wrapper is required)


// Skipping function recast_geom_set_area_flags (no wrapper is required)


/**
 * @param {Real} _geom
 * @returns {Struct.RecastGeomInfo}
 */
function recast_geom_get_info(_geom)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_geom_get_info(_geom, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastGeomInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _geom
 * @param {Struct.RecastConfig} _config
 * @returns {Real}
 */
function recast_navmesh_build(_geom, _config)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _config, type: optional<struct RecastConfig>
    if (is_undefined(_config))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_config.__uid != 1083740909) show_error($"{_GMFUNCTION_} :: _config expected RecastConfig", true);
        __RecastConfig_encode(_config, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __recast_navmesh_build(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _geom
 * @param {Struct.RecastConfig} _config
 * @param {Function} _callback
 * @returns {Real}
 */
function recast_navmesh_build_async(_geom, _config, _callback)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRecast_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _geom, type: Int32
    if (!is_numeric(_geom)) show_error($"{_GMFUNCTION_} :: _geom expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _geom);

    // param: _config, type: optional<struct RecastConfig>
    if (is_undefined(_config))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_config.__uid != 1083740909) show_error($"{_GMFUNCTION_} :: _config expected RecastConfig", true);
        __RecastConfig_encode(_config, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __recast_navmesh_build_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_navmesh_destroy (no wrapper is required)


/**
 * @param {Real} _navmesh
 * @returns {Struct.RecastNavMeshInfo}
 */
function recast_navmesh_get_info(_navmesh)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_navmesh_get_info(_navmesh, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastNavMeshInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function recast_navmesh_rebuild_area (no wrapper is required)


// Skipping function recast_navmesh_rebuild_tile (no wrapper is required)


// Skipping function recast_navmesh_remove_tile (no wrapper is required)


// Skipping function recast_navmesh_tile_x (no wrapper is required)


// Skipping function recast_navmesh_tile_y (no wrapper is required)


// Skipping function recast_navmesh_update (no wrapper is required)


// Skipping function recast_navmesh_set_query_extents (no wrapper is required)


// Skipping function recast_navmesh_set_area_flags (no wrapper is required)


// Skipping function recast_navmesh_save_size (no wrapper is required)


/**
 * @param {Real} _navmesh
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function recast_navmesh_save(_navmesh, _buffer, _offset)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __recast_navmesh_save(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function recast_navmesh_load(_buffer, _offset, _size)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __recast_navmesh_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_poly_get_flags (no wrapper is required)


// Skipping function recast_poly_set_flags (no wrapper is required)


// Skipping function recast_poly_get_area (no wrapper is required)


// Skipping function recast_poly_set_area (no wrapper is required)


// Skipping function recast_obstacle_add_cylinder (no wrapper is required)


// Skipping function recast_obstacle_add_box (no wrapper is required)


// Skipping function recast_obstacle_add_oriented_box (no wrapper is required)


// Skipping function recast_obstacle_remove (no wrapper is required)


// Skipping function recast_obstacle_remove_all (no wrapper is required)


// Skipping function recast_filter_create (no wrapper is required)


// Skipping function recast_filter_destroy (no wrapper is required)


// Skipping function recast_filter_set_area_cost (no wrapper is required)


// Skipping function recast_filter_get_area_cost (no wrapper is required)


// Skipping function recast_filter_set_include_flags (no wrapper is required)


// Skipping function recast_filter_set_exclude_flags (no wrapper is required)


// Skipping function recast_filter_get_include_flags (no wrapper is required)


// Skipping function recast_filter_get_exclude_flags (no wrapper is required)


/**
 * @param {Real} _navmesh
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _horizontal
 * @param {Real} _vertical
 * @param {Real} _filter
 * @returns {Struct.RecastPoint}
 */
function recast_find_nearest(_navmesh, _x, _y, _z, _horizontal, _vertical, _filter)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _horizontal, type: Float64
    if (!is_numeric(_horizontal)) show_error($"{_GMFUNCTION_} :: _horizontal expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _horizontal);

    // param: _vertical, type: Float64
    if (!is_numeric(_vertical)) show_error($"{_GMFUNCTION_} :: _vertical expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _vertical);

    // param: _filter, type: Int32
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _filter);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_find_nearest(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _navmesh
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _z1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Real} _z2
 * @param {Real} _filter
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _max_points
 * @param {Real} _options
 * @returns {Struct.RecastPathResult}
 */
function recast_find_path(_navmesh, _x1, _y1, _z1, _x2, _y2, _z2, _filter, _buffer, _offset, _max_points, _options)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _z1, type: Float64
    if (!is_numeric(_z1)) show_error($"{_GMFUNCTION_} :: _z1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _z2, type: Float64
    if (!is_numeric(_z2)) show_error($"{_GMFUNCTION_} :: _z2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z2);

    // param: _filter, type: Int32
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _filter);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _max_points, type: Int32
    if (!is_numeric(_max_points)) show_error($"{_GMFUNCTION_} :: _max_points expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_points);

    // param: _options, type: Int32
    if (!is_numeric(_options)) show_error($"{_GMFUNCTION_} :: _options expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _options);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_find_path(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastPathResult_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _navmesh
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _z1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Real} _z2
 * @param {Real} _filter
 * @returns {Struct.RecastRaycastResult}
 */
function recast_raycast(_navmesh, _x1, _y1, _z1, _x2, _y2, _z2, _filter)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _z1, type: Float64
    if (!is_numeric(_z1)) show_error($"{_GMFUNCTION_} :: _z1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _z2, type: Float64
    if (!is_numeric(_z2)) show_error($"{_GMFUNCTION_} :: _z2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z2);

    // param: _filter, type: Int32
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _filter);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_raycast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastRaycastResult_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _navmesh
 * @param {Real} _filter
 * @returns {Struct.RecastPoint}
 */
function recast_random_point(_navmesh, _filter)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_random_point(_navmesh, _filter, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _navmesh
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _radius
 * @param {Real} _filter
 * @returns {Struct.RecastPoint}
 */
function recast_random_point_around(_navmesh, _x, _y, _z, _radius, _filter)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _radius, type: Float64
    if (!is_numeric(_radius)) show_error($"{_GMFUNCTION_} :: _radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius);

    // param: _filter, type: Int32
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _filter);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_random_point_around(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _navmesh
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _z1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Real} _z2
 * @param {Real} _filter
 * @returns {Struct.RecastPoint}
 */
function recast_move_along_surface(_navmesh, _x1, _y1, _z1, _x2, _y2, _z2, _filter)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _z1, type: Float64
    if (!is_numeric(_z1)) show_error($"{_GMFUNCTION_} :: _z1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _z2, type: Float64
    if (!is_numeric(_z2)) show_error($"{_GMFUNCTION_} :: _z2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z2);

    // param: _filter, type: Int32
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _filter);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_move_along_surface(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _navmesh
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _max_radius
 * @param {Real} _filter
 * @returns {Struct.RecastWallResult}
 */
function recast_distance_to_wall(_navmesh, _x, _y, _z, _max_radius, _filter)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _navmesh, type: Int32
    if (!is_numeric(_navmesh)) show_error($"{_GMFUNCTION_} :: _navmesh expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _navmesh);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _max_radius, type: Float64
    if (!is_numeric(_max_radius)) show_error($"{_GMFUNCTION_} :: _max_radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _max_radius);

    // param: _filter, type: Int32
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _filter);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_distance_to_wall(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastWallResult_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function recast_crowd_create (no wrapper is required)


// Skipping function recast_crowd_destroy (no wrapper is required)


// Skipping function recast_crowd_set_filter (no wrapper is required)


/**
 * @param {Real} _crowd
 * @param {Real} _slot
 * @param {Struct.RecastAvoidanceParams} _params
 * @returns {Real}
 */
function recast_crowd_set_avoidance(_crowd, _slot, _params)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _crowd, type: Int32
    if (!is_numeric(_crowd)) show_error($"{_GMFUNCTION_} :: _crowd expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _crowd);

    // param: _slot, type: Int32
    if (!is_numeric(_slot)) show_error($"{_GMFUNCTION_} :: _slot expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _slot);

    // param: _params, type: struct RecastAvoidanceParams
    if (_params.__uid != 2520176269) show_error($"{_GMFUNCTION_} :: _params expected RecastAvoidanceParams", true);
    __RecastAvoidanceParams_encode(_params, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __recast_crowd_set_avoidance(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _crowd
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Struct.RecastAgentParams} _params
 * @returns {Real}
 */
function recast_crowd_add_agent(_crowd, _x, _y, _z, _params)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _crowd, type: Int32
    if (!is_numeric(_crowd)) show_error($"{_GMFUNCTION_} :: _crowd expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _crowd);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _params, type: optional<struct RecastAgentParams>
    if (is_undefined(_params))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_params.__uid != 1417047106) show_error($"{_GMFUNCTION_} :: _params expected RecastAgentParams", true);
        __RecastAgentParams_encode(_params, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __recast_crowd_add_agent(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_crowd_remove_agent (no wrapper is required)


/**
 * @param {Real} _crowd
 * @param {Real} _agent
 * @param {Struct.RecastAgentParams} _params
 * @returns {Real}
 */
function recast_crowd_set_agent_params(_crowd, _agent, _params)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _crowd, type: Int32
    if (!is_numeric(_crowd)) show_error($"{_GMFUNCTION_} :: _crowd expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _crowd);

    // param: _agent, type: Int32
    if (!is_numeric(_agent)) show_error($"{_GMFUNCTION_} :: _agent expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _agent);

    // param: _params, type: struct RecastAgentParams
    if (_params.__uid != 1417047106) show_error($"{_GMFUNCTION_} :: _params expected RecastAgentParams", true);
    __RecastAgentParams_encode(_params, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __recast_crowd_set_agent_params(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_crowd_set_target (no wrapper is required)


// Skipping function recast_crowd_set_target_all (no wrapper is required)


// Skipping function recast_crowd_set_velocity (no wrapper is required)


// Skipping function recast_crowd_stop (no wrapper is required)


// Skipping function recast_crowd_teleport (no wrapper is required)


// Skipping function recast_crowd_update (no wrapper is required)


/**
 * @param {Real} _crowd
 * @param {Real} _agent
 * @returns {Struct.RecastAgent}
 */
function recast_crowd_get_agent(_crowd, _agent)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __recast_crowd_get_agent(_crowd, _agent, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __RecastAgent_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function recast_crowd_agent_count (no wrapper is required)


// Skipping function recast_crowd_max_agents (no wrapper is required)


/**
 * @param {Real} _crowd
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function recast_crowd_read_agents(_crowd, _buffer, _offset)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _crowd, type: Int32
    if (!is_numeric(_crowd)) show_error($"{_GMFUNCTION_} :: _crowd expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _crowd);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __recast_crowd_read_agents(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_debug_build (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function recast_debug_read(_buffer, _offset)
{
    var __available__ = __GMRecast_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMRecast_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __recast_debug_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function recast_debug_set_area_color (no wrapper is required)


/// @ignore
function __GMRecast_get_decoders()
{
    static __decoders__ = [
        __RecastConfig_decode,
        __RecastGeomInfo_decode,
        __RecastNavMeshInfo_decode,
        __RecastBuildResult_decode,
        __RecastPoint_decode,
        __RecastPathResult_decode,
        __RecastRaycastResult_decode,
        __RecastWallResult_decode,
        __RecastAgentParams_decode,
        __RecastAvoidanceParams_decode,
        __RecastAgent_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMRecast_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMRecast_invocation_handler, __GMRecast_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMRecast_is_available()
{
    static __available__ = extension_exists("GMRecast");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export RecastError, RecastAxes, RecastPartition, RecastMeshKind, RecastPointFlags, RecastPathOptions, RecastDebugWhat, RecastDebugFlags, RecastAgentState, RecastTargetState, RecastConfig, RecastGeomInfo, RecastNavMeshInfo, RecastBuildResult, RecastPoint, RecastPathResult, RecastRaycastResult, RecastWallResult, RecastAgentParams, RecastAvoidanceParams, RecastAgent, recast_geom_set_transform, recast_geom_add_triangles, recast_geom_add_triangles_2d, recast_geom_add_indexed, recast_geom_add_area_polygon, recast_geom_get_info, recast_navmesh_build, recast_navmesh_build_async, recast_navmesh_get_info, recast_navmesh_save, recast_navmesh_load, recast_find_nearest, recast_find_path, recast_raycast, recast_random_point, recast_random_point_around, recast_move_along_surface, recast_distance_to_wall, recast_crowd_set_avoidance, recast_crowd_add_agent, recast_crowd_set_agent_params, recast_crowd_get_agent, recast_crowd_read_agents, recast_debug_read
