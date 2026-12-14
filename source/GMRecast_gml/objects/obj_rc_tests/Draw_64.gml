rc_draw_header("Self-test", "Every check of scr_rc_demo_checks (failures first). R runs it again, the wheel scrolls.");
var _all = passed == array_length(results);
rc_ui_text(24, 62, string(passed) + " / " + string(array_length(results)) + " passed", _all ? RC_COL_OK : RC_COL_BAD);

var _list = [];
for (var _i = 0; _i < array_length(results); _i++) if (!results[_i].pass) array_push(_list, results[_i]);
for (var _i = 0; _i < array_length(results); _i++) if (results[_i].pass) array_push(_list, results[_i]);

var _col_w = 616, _per_col = 26;
for (var _i = scroll; _i < min(array_length(_list), scroll + _per_col * 2); _i++)
{
    var _k = _i - scroll;
    var _x = 24 + (_k div _per_col) * (_col_w + 16);
    var _y = 90 + (_k mod _per_col) * 22;
    var _c = _list[_i];
    rc_ui_text(_x, _y, _c.pass ? "PASS" : "FAIL", _c.pass ? RC_COL_OK : RC_COL_BAD);
    var _t = _c.name;
    if (!_c.pass || _c.detail != "") _t += "   " + _c.detail;
    rc_ui_text(_x + 56, _y, string_copy(_t, 1, 72), _c.pass ? RC_COL_TEXT : RC_COL_BAD);
}
