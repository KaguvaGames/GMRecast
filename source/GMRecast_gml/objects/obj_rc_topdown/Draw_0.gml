// The navmesh, the walls (the map's own drawing), the hero's path, line of sight to the mouse, the hero
if (vb_tris >= 0) vertex_submit(vb_tris, pr_trianglelist, -1);
if (vb_lines >= 0) vertex_submit(vb_lines, pr_linelist, -1);
draw_set_colour(make_colour_rgb(70, 74, 86));
for (var _i = 0; _i < array_length(map.walls); _i++)
{
    var _w = map.walls[_i];
    draw_rectangle(_w[0], _w[1], _w[2] - 1, _w[3] - 1, false);
}
if (nav <= 0) exit;

for (var _i = max(1, path_next); _i < array_length(path); _i++)
    draw_line_width_colour(path[_i - 1].x, path[_i - 1].y, path[_i].x, path[_i].y, 2, c_yellow, c_yellow);
if (path_next < array_length(path)) draw_line_width_colour(hx, hy, path[path_next].x, path[path_next].y, 2, c_yellow, c_yellow);

// line of sight along the ground (recast_raycast): green until the first wall, red after it
if (!rc_mouse_on_ui())
{
    var _r = recast_raycast(nav, hx, hy, 0, mouse_x, mouse_y, 0, filter);
    if (_r.error == RecastError.Ok)
    {
        draw_line_colour(hx, hy, _r.x, _r.y, c_lime, c_lime);
        if (_r.hit)
        {
            draw_line_colour(_r.x, _r.y, mouse_x, mouse_y, c_red, c_red);
            draw_circle_colour(_r.x, _r.y, 4, c_red, c_red, false);
        }
    }
}
draw_circle_colour(hx, hy, 10, c_white, make_colour_rgb(90, 200, 160), false);
