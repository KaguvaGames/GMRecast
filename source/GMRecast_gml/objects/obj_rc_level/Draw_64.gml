rc_draw_header("3D level: click to move",
    "Left click: send the agents  |  G: open / close the gate (rebuilds its tiles)  |  Arrows / right drag: orbit  |  Wheel: zoom");
var _y = 64;
rc_ui_text(16, _y, message, RC_COL_TEXT); _y += 22;
if (is_struct(info))
{
    rc_ui_text(16, _y, $"{info.tiles_x} x {info.tiles_y} tiles, {info.tiles} with polygons, {info.polys} polygons, {info.links} link(s)", RC_COL_DIM); _y += 22;
    rc_ui_text(16, _y, $"cell {info.cell_size} m, agent radius {info.agent_radius} m, height {info.agent_height} m, climb {info.agent_max_climb} m", RC_COL_DIM); _y += 22;
    rc_ui_text(16, _y, $"gate: {gate_open ? "open" : "closed"}   water costs 4x (the agents' filter)", RC_COL_DIM);
}
