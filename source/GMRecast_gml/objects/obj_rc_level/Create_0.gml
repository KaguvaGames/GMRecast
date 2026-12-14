/// 3D level: the navmesh is built on a worker thread (recast_navmesh_build_async); click to send the agents.
cam = new RcCamera(4, 4, -1, 30);
lv = rc_build_level_geom();
gate_open = false;
nav = 0;
crowd = 0;
agents = [];
target = undefined;
path = [];            // agent 0's path to the target (drawn)
vb_geom = -1; vb_tris = -1; vb_lines = -1; vb_crowd = -1; vb_path = -1;
vb_agent = [rc_make_agent_vb(make_colour_rgb(250, 120, 80)), rc_make_agent_vb(make_colour_rgb(250, 210, 80)),
            rc_make_agent_vb(make_colour_rgb(200, 120, 250)), rc_make_agent_vb(make_colour_rgb(120, 230, 120))];
info = undefined;
filter = recast_filter_create();
recast_filter_set_area_cost(filter, RC_AREA_WATER, 4);   // wading is slow: walk around the pond when it is shorter
frame = 0;
ready_frame = -1;
message = "building the navmesh on a worker thread...";

// The callback arrives on a later frame. The job struct outlives this instance, so a late callback (the room was
// left meanwhile) only frees the navmesh.
job = { alive: true, owner: id };
request = recast_navmesh_build_async(lv.geom, rc_level_config(), method(job, function(_r)
{
    if (!alive) { if (_r.success) recast_navmesh_destroy(_r.navmesh); return; }
    owner.on_built(_r);
}));
if (request < 0) message = "build_async failed: " + recast_last_error();

/// The navmesh arrived: make the crowd and the debug drawing
on_built = function(_r)
{
    if (!_r.success) { message = "build failed: " + _r.message; global.rc_last_message = message; return; }
    nav = _r.navmesh;
    info = recast_navmesh_get_info(nav);
    message = $"built in {string_format(_r.build_ms, 0, 1)} ms on a worker thread";
    crowd = recast_crowd_create(nav, 16, 0.5);
    recast_crowd_set_filter(crowd, 0, filter);
    for (var _i = 0; _i < 4; _i++)
    {
        var _p = new RecastAgentParams();
        _p.radius = 0.4;
        _p.height = 2;
        _p.max_speed = 3.5;
        var _a = recast_crowd_add_agent(crowd, 11 + (_i mod 2) * 1.5, (_i div 2) * 1.5, 0, _p);
        if (rc_check(_a, "add agent") >= 0) array_push(agents, _a);
    }
    refresh_debug();
    ready_frame = frame;
};

/// (Re)builds the debug vertex buffers after the navmesh changed
refresh_debug = function()
{
    vb_geom = rc_vb_free(vb_geom); vb_tris = rc_vb_free(vb_tris); vb_lines = rc_vb_free(vb_lines);
    vb_geom = recast_debug_vertex_buffer(lv.geom, RecastDebugWhat.GeomTriangles);
    vb_tris = recast_debug_vertex_buffer(nav, RecastDebugWhat.NavMeshTriangles);
    vb_lines = recast_debug_vertex_buffer(nav, RecastDebugWhat.NavMeshLines);
};

/// Sends every agent to a point and keeps agent 0's path for drawing
send_to = function(_x, _y, _z)
{
    target = [_x, _y, _z];
    recast_crowd_set_target_all(crowd, _x, _y, _z);
    var _a = recast_crowd_get_agent(crowd, agents[0]);
    path = recast_find_path_array(nav, _a.x, _a.y, _a.z, _x, _y, _z, filter);
    vb_path = rc_vb_free(vb_path);
    if (array_length(path) < 2) return;
    vb_path = vertex_create_buffer();
    vertex_begin(vb_path, recast_debug_format());
    for (var _i = 0; _i < array_length(path); _i++)
    {
        vertex_position_3d(vb_path, path[_i].x, path[_i].y, path[_i].z - 0.15);
        vertex_colour(vb_path, c_yellow, 1);
    }
    vertex_end(vb_path);
};

/// G: opens / closes the gate and rebuilds only the tiles it touches
toggle_gate = function()
{
    gate_open = !gate_open;
    recast_geom_set_enabled(lv.geom, lv.gate, !gate_open);
    var _t = get_timer();
    var _n = rc_check(recast_navmesh_rebuild_area(nav, lv.geom, 2, -2, -3, 5, -1, 0), "rebuild_area");
    message = $"gate {gate_open ? "open" : "closed"}: {_n} tiles rebuilt in {string_format((get_timer() - _t) / 1000, 0, 2)} ms";
    info = recast_navmesh_get_info(nav);
    refresh_debug();
    return _n;
};
