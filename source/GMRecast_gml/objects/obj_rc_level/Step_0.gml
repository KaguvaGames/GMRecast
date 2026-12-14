frame++;
cam.update();
if (nav <= 0) exit;

recast_crowd_update(crowd, min(delta_time / 1000000, 0.1));

if (mouse_check_button_pressed(mb_left) && !rc_mouse_on_ui())
{
    cam.build();
    var _p = rc_pick_navmesh(nav, cam, window_mouse_get_x(), window_mouse_get_y());
    if (_p.found) send_to(_p.x, _p.y, _p.z);
}
if (keyboard_check_pressed(ord("G"))) toggle_gate();

// ---- autotest: the agents climb the ramp, the gate shortens a path, picking finds a projected point ----------
if (global.rc_autotest && ready_frame >= 0)
{
    var _t = frame - ready_frame;
    if (_t == 1)
    {
        global.rc_autotest_check("level: async build + crowd", crowd > 0 && array_length(agents) == 4, message);
        send_to(12, 12, -2);
    }
    if (_t == 300)
    {
        var _up = 0, _txt = "";
        for (var _i = 0; _i < array_length(agents); _i++)
        {
            var _a = recast_crowd_get_agent(crowd, agents[_i]);
            if (_a.z < -1.6 && point_distance(_a.x, _a.y, 12, 12) < 3) _up++;
            _txt += $"({string_format(_a.x, 0, 1)},{string_format(_a.y, 0, 1)},{string_format(_a.z, 0, 1)}) ";
        }
        global.rc_autotest_check("level: agents walked up the ramp onto the platform", _up == array_length(agents), _txt);

        var _closed = recast_find_path_array(nav, 3.5, -5, 0, 3.5, 3, 0);
        var _len_closed = 0;
        for (var _i = 1; _i < array_length(_closed); _i++) _len_closed += point_distance(_closed[_i - 1].x, _closed[_i - 1].y, _closed[_i].x, _closed[_i].y);
        var _n = toggle_gate();
        var _open = recast_find_path_array(nav, 3.5, -5, 0, 3.5, 3, 0);
        var _len_open = 0;
        for (var _i = 1; _i < array_length(_open); _i++) _len_open += point_distance(_open[_i - 1].x, _open[_i - 1].y, _open[_i].x, _open[_i].y);
        global.rc_autotest_check("level: opening the gate rebuilds tiles and shortens the path", _n > 0 && _len_open > 7 && _len_open < 9 && _len_closed > 20,
            $"tiles={_n} closed={_len_closed} open={_len_open}");

        cam.build();
        var _s = cam.project(12, 12, -2);
        var _pk = is_array(_s) ? rc_pick_navmesh(nav, cam, _s[0], _s[1]) : new RecastPoint();
        global.rc_autotest_check("level: mouse picking finds a projected point", _pk.found && point_distance_3d(_pk.x, _pk.y, _pk.z, 12, 12, -2) < 0.6,
            is_array(_s) ? $"screen={_s[0]},{_s[1]} picked={_pk.x},{_pk.y},{_pk.z}" : "behind the camera");
        // the jump: from the platform to the floor east of it, through the one-way link
        var _r = recast_find_path_array(nav, 12, 12, -2, 19, 12, 0);
        var _link = false;
        for (var _i = 0; _i < array_length(_r); _i++) if (_r[_i].flags & RecastPointFlags.Link) _link = true;
        global.rc_autotest_check("level: path down uses the jump link", _link, $"points={array_length(_r)}");
        send_to(3.5, 3, 0);
    }
}
