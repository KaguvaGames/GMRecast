rc_draw_header("2D top-down", "Click: walk there  |  WASD / arrows: walk (stays on the navmesh)  |  M: mud cost  |  L: lock the door  |  line: sight to the mouse");
if (nav <= 0) exit;
rc_ui_text(16, 60, $"built in {string_format(build_ms, 0, 1)} ms  |  mud {mud_costly ? "costs 6x" : "costs 1x"}  |  door {door_locked ? "locked (flag excluded)" : "open"}  |  path: {path_info}", RC_COL_DIM);
