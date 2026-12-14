rc_draw_header("Crowd: 150 agents", "Left click: send everyone there  |  Right click: add / remove an obstacle (tile cache)");
if (nav <= 0) exit;
var _info = recast_navmesh_get_info(nav);
rc_ui_text(16, 60, $"built in {string_format(build_ms, 0, 1)} ms  |  {_info.tiles_x} x {_info.tiles_y} tiles  |  obstacles {_info.obstacles} / {_info.max_obstacles}  |  crowd update {string_format(update_ms, 0, 2)} ms  |  goals reached {arrived}", RC_COL_DIM);
