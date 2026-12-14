// Footer: version, the last error
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.rc_ok) rc_ui_text(12, _h - 25, recast_get_version() + "  |  " + string(fps) + " fps", RC_COL_DIM);
if (global.rc_last_message != "") rc_ui_text(_w - 12, _h - 25, string_copy(global.rc_last_message, 1, 110), RC_COL_BAD, fa_right);
