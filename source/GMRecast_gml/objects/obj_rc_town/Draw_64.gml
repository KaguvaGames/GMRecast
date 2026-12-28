if (show != "" || town == undefined) exit;
rc_draw_header("Lantern town", "1, 2, 3: close or open a bridge");
rc_ui_text(16, 74, $"{town.people} people, one crowd: {string_format(town.update_ms, 1, 2)} ms a step   {town.crossed} arrived", RC_COL_TEXT);
for (var _i = 0; _i < 3; _i++) if (rc_ui_button(16 + _i * 150, 124, 140, 36, (town.bridges[_i].open ? "Close" : "Open") + $" bridge {_i + 1}")) town.toggle(_i);
rc_ui_text(16, 96, $"navmesh of the town: {string_format(town.build_ms, 1, 1)} ms", RC_COL_DIM);
