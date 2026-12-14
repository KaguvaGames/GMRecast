/// 2D top-down: a navmesh built from a flat rect and wall boxes in room pixels (ZDown, ground z = 0).
/// The hero follows paths (click) or walks with WASD, kept on the navmesh by recast_move_along_surface.
x1 = 40; y1 = 70; x2 = 1240; y2 = 680;
map = rc_build_topdown_geom(x1, y1, x2, y2);
var _t = get_timer();
nav = rc_check(recast_navmesh_build(map.geom, rc_topdown_config()), "navmesh_build");
build_ms = (get_timer() - _t) / 1000;
vb_tris = -1; vb_lines = -1;
if (nav > 0)
{
    vb_tris = recast_debug_vertex_buffer(nav, RecastDebugWhat.NavMeshTriangles);
    vb_lines = recast_debug_vertex_buffer(nav, RecastDebugWhat.NavMeshLines);
}

// the hero's filter: mud costs 6x (M toggles), the door's flag can be excluded (L locks it)
filter = recast_filter_create();
mud_costly = true;
door_locked = false;
recast_filter_set_area_cost(filter, RC_AREA_MUD, 6);

hx = x1 + 100; hy = y1 + 300;
path = [];
path_next = 0;
path_info = "";
speed_px = 220;
frame = 0;

/// Finds a path for the hero (with the current filter) and starts following it
go_to = function(_x, _y)
{
    var _pb = buffer_create(256 * 16, buffer_fixed, 1);
    var _r = recast_find_path(nav, hx, hy, 0, _x, _y, 0, filter, _pb, 0, 256, RecastPathOptions.None);
    path = (_r.found && _r.count > 0) ? recast_path_buffer_read(_pb, 0, _r.count) : [];
    buffer_delete(_pb);
    path_next = 1;
    path_info = _r.found ? $"{_r.count} points, {string_format(_r.length, 0, 0)} px{_r.partial ? " (partial: the target cannot be reached)" : ""}" : "no path: " + recast_last_error();
    return _r;
};
