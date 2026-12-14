// Top-down: the navmesh (debug triangles, z = 0 so they draw in the room as they are), pillars, obstacles, agents
if (vb_tris >= 0) vertex_submit(vb_tris, pr_trianglelist, -1);
draw_set_colour(make_colour_rgb(70, 74, 86));
for (var _k = 0; _k < array_length(pillars); _k++)
{
    var _r = pillars[_k];
    draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
}
draw_set_colour(make_colour_rgb(230, 150, 60));
for (var _k = 0; _k < array_length(obstacles); _k++) draw_circle(obstacles[_k].x, obstacles[_k].y, 30, true);
if (crowd <= 0 || buf < 0) exit;
for (var _i = 0; _i < agent_count; _i++)
{
    var _o = _i * 32;
    if (buffer_peek(buf, _o + 28, buffer_u8) == 0) continue;
    var _x = buffer_peek(buf, _o, buffer_f32), _y = buffer_peek(buf, _o + 4, buffer_f32);
    var _vx = buffer_peek(buf, _o + 12, buffer_f32), _vy = buffer_peek(buf, _o + 16, buffer_f32);
    var _col = (team[_i] == 0) ? make_colour_rgb(90, 200, 250) : make_colour_rgb(250, 110, 90);
    draw_circle_colour(_x, _y, 8, _col, _col, false);
    draw_line_colour(_x, _y, _x + _vx * 0.12, _y + _vy * 0.12, c_white, c_white);
}
