frame++;
if (crowd <= 0) exit;
var _dt = min(delta_time / 1000000, 0.1);

if (!rc_mouse_on_ui())
{
    if (mouse_check_button_pressed(mb_left)) recast_crowd_set_target_all(crowd, mouse_x, mouse_y, 0);
    if (mouse_check_button_pressed(mb_right)) { toggle_obstacle(mouse_x, mouse_y); dirty = true; }
}
if (global.rc_autotest && frame == 2) { toggle_obstacle(640, 380); dirty = true; }

// obstacles change the tiles over a few steps; redraw the navmesh once they are done
if (recast_navmesh_update(nav, _dt) == 1 && dirty)
{
    dirty = false;
    vb_tris = rc_vb_free(vb_tris);
    vb_tris = recast_debug_vertex_buffer(nav, RecastDebugWhat.NavMeshTriangles);
}

var _t = get_timer();
recast_crowd_update(crowd, _dt);
update_ms = lerp(update_ms, (get_timer() - _t) / 1000, 0.1);

// one call reads every agent; agents that reached their goal turn round
recast_crowd_read_agents(crowd, buf, 0);
for (var _i = 0; _i < agent_count; _i++)
{
    var _o = _i * 32;
    if (buffer_peek(buf, _o + 28, buffer_u8) == 0) continue;
    var _x = buffer_peek(buf, _o, buffer_f32);
    if (abs(_x - goal[_i]) < 40)
    {
        arrived++;
        goal[_i] = (goal[_i] > 640) ? random_range(60, 220) : random_range(1060, 1220);
        recast_crowd_set_target(crowd, _i, goal[_i], random_range(y1 + 20, y2 - 20), 0);
    }
}

if (global.rc_autotest && frame == 560)
{
    var _active = 0, _inside = 0;
    for (var _i = 0; _i < agent_count; _i++)
    {
        var _o = _i * 32;
        if (buffer_peek(buf, _o + 28, buffer_u8) == 0) continue;
        _active++;
        var _x = buffer_peek(buf, _o, buffer_f32), _y = buffer_peek(buf, _o + 4, buffer_f32);
        if (point_distance(_x, _y, 640, 380) < 30 - 8 - 2) _inside++;
        for (var _k = 0; _k < array_length(pillars); _k++)
        {
            var _r = pillars[_k];
            if (_x > _r[0] + 2 && _x < _r[2] - 2 && _y > _r[1] + 2 && _y < _r[3] - 2) _inside++;
        }
    }
    global.rc_autotest_check("crowd: 150 agents walk, none inside a pillar or the obstacle", _active == agent_count && _inside == 0,
        $"active={_active} inside={_inside} update={string_format(update_ms, 0, 2)} ms");
    global.rc_autotest_check("crowd: agents reach their goals", arrived > 0, $"arrived={arrived}");
}
