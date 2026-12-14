frame++;
if (nav <= 0) exit;
var _dt = min(delta_time / 1000000, 0.1);

if (mouse_check_button_pressed(mb_left) && !rc_mouse_on_ui()) go_to(mouse_x, mouse_y);
if (keyboard_check_pressed(ord("M")))
{
    mud_costly = !mud_costly;
    recast_filter_set_area_cost(filter, RC_AREA_MUD, mud_costly ? 6 : 1);
}
if (keyboard_check_pressed(ord("L")))
{
    door_locked = !door_locked;
    recast_filter_set_exclude_flags(filter, door_locked ? RC_FLAG_DOOR : 0);
}

// WASD: walk, sliding along walls, never off the navmesh
var _kx = keyboard_check(vk_right) - keyboard_check(vk_left) + keyboard_check(ord("D")) - keyboard_check(ord("A"));
var _ky = keyboard_check(vk_down) - keyboard_check(vk_up) + keyboard_check(ord("S")) - keyboard_check(ord("W"));
if (_kx != 0 || _ky != 0)
{
    var _d = speed_px * _dt / point_distance(0, 0, _kx, _ky);
    var _p = recast_move_along_surface(nav, hx, hy, 0, hx + _kx * _d, hy + _ky * _d, 0, filter);
    if (_p.found) { hx = _p.x; hy = _p.y; }
    path = [];
}
else if (path_next < array_length(path))
{
    var _p = path[path_next];
    var _step = speed_px * _dt;
    var _dist = point_distance(hx, hy, _p.x, _p.y);
    if (_dist <= _step) { hx = _p.x; hy = _p.y; path_next++; }
    else { hx += (_p.x - hx) / _dist * _step; hy += (_p.y - hy) / _dist * _step; }
}

// ---- autotest: mud costs, the door's flag ----------------------------------------------------------------------
if (global.rc_autotest && frame == 20)
{
    var _sx = hx, _sy = hy;
    hx = x1 + 340; hy = y1 + 180;
    var _costly = go_to(x1 + 610, y1 + 180);
    recast_filter_set_area_cost(filter, RC_AREA_MUD, 1);
    var _plain = go_to(x1 + 610, y1 + 180);
    recast_filter_set_area_cost(filter, RC_AREA_MUD, 6);
    global.rc_autotest_check("2D: costly mud is walked around", _costly.found && _plain.found && _costly.length > _plain.length + 40,
        $"costly={_costly.length} plain={_plain.length}");
    hx = _sx; hy = _sy;
    var _open = go_to(x1 + 760, y1 + 320);
    recast_filter_set_exclude_flags(filter, RC_FLAG_DOOR);
    var _locked = go_to(x1 + 760, y1 + 320);
    recast_filter_set_exclude_flags(filter, 0);
    global.rc_autotest_check("2D: the door opens and locks by flag", _open.found && !_open.partial && (!_locked.found || _locked.partial),
        $"open={_open.found}/{_open.partial} {_open.length}  locked={_locked.found}/{_locked.partial}");
    go_to(x1 + 760, y1 + 320);   // the screenshot shows the hero on the way in
}
