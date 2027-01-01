// The page "Chase": the lantern town again, now with one thief and fifty guards. Every guard has its own target, near the thief, set six times
// a second. Takes of the film: "chase", and "town" for the two streams of people of the page "Lantern town"

function TownScene(_film = "") constructor
{
    film = _film;
    title = "Chase";
    help = "1, 2, 3: close or open a bridge   Right button, wheel: camera";
    seconds = film == "town" ? 12 : 10;
    town = new LanternTown(film != "", film != "town");
    stage = town; // it knows if this is a phone
    look_x = -9.7; look_y = -12;
    orbit = new DayOrbit(0, 0, 0, 38, 262, 56);
    if (film != "") for (var _i = 0; _i < (film == "town" ? 500 : 15); _i++) town.walk(1 / 30);

    static step = function(_dt)
    {
        town.step();
        var _ease = 1 - exp(-1.8 * _dt);
        // between the thief and the guards that are close
        var _tx = buffer_peek(town.agents, 0, buffer_f32), _ty = buffer_peek(town.agents, 4, buffer_f32), _gx = _tx, _gy = _ty, _n = 1;
        for (var _i = 1; _i < town.people; _i++)
        {
            var _x = buffer_peek(town.agents, _i * 32, buffer_f32), _y = buffer_peek(town.agents, _i * 32 + 4, buffer_f32);
            if (point_distance(_x, _y, _tx, _ty) < 22) { _gx += _x; _gy += _y; _n++; }
        }
        look_x = lerp(look_x, lerp(_tx, _gx / _n, 0.4), _ease);
        look_y = lerp(look_y, lerp(_ty, _gy / _n, 0.4), _ease);
        for (var _i = 0; _i < 3; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) town.toggle(_i);
        if (film == "town" && town.time > 4 && town.bridges[1].open) town.toggle(1);
        if (film == "") orbit.step(_dt);
    };
    static draw = function(_w, _h, _show_w, _show_h)
    {
        var _e, _to = [look_x, look_y, 0], _fov = 46, _t = town.time;
        if (film == "town")
        {
            var _v = day_path([[3.5, -17, 5.2, -1, 4, 1.4], [5, -20, 8, -1, 3, 0.6], [3, -34, 20, 0, -8, 0], [-8, -58, 40, 0, -7, 0]], _t / seconds * 3);
            _e = [_v[0], _v[1], _v[2]]; _to = [_v[3], _v[4], _v[5]];
        }
        else if (film == "chase") { var _a = 250 + _t * 3; _e = [look_x + dcos(_a) * 7, look_y + dsin(_a) * 7, 29]; }
        else { orbit.x = look_x; orbit.y = look_y; _e = orbit.eye(); }
        town.draw(_e, _to, _fov, _w, _h, _show_w, _show_h);
    };
    static gui = function()
    {
        rc_ui_text(16, 62, $"one thief, {town.people - 1} guards: {string_format(town.update_ms, 1, 2)} ms a step", RC_COL_TEXT);
        for (var _i = 0; _i < 3; _i++) if (rc_ui_button(16 + _i * 150, 88, 140, 36, (town.bridges[_i].open ? "Close" : "Open") + $" bridge {_i + 1}")) town.toggle(_i);
    };
    static test = function(_time)
    {
        if (_time != 380) return;
        // the thief is faster than the guards, so they need not catch him: they must keep running after him, on the streets and the bridges only
        var _river = 0, _run = 0, _after = 0, _n = 0, _tx = buffer_peek(town.agents, 0, buffer_f32), _ty = buffer_peek(town.agents, 4, buffer_f32);
        for (var _i = 0; _i < town.people; _i++)
        {
            var _o = _i * 32, _x = buffer_peek(town.agents, _o, buffer_f32), _y = buffer_peek(town.agents, _o + 4, buffer_f32);
            if (abs(_x) < 6.8 && abs(_y) > 3.8 && abs(abs(_y) - 26) > 2.8) _river++;
            if (_i == 0 || point_distance(_x, _y, _tx, _ty) < 4) continue;
            _n++;
            _run += point_distance(0, 0, buffer_peek(town.agents, _o + 12, buffer_f32), buffer_peek(town.agents, _o + 16, buffer_f32));
            _after += point_distance(town.goals[_i][0], town.goals[_i][1], _tx, _ty) < 22;
        }
        global.rc_autotest_check("chase: every guard runs after the thief, nobody through the river", _river == 0 && _after == _n && (_n == 0 || _run / _n > 2), $"river={_river}, {_after} of {_n} guards on his track, mean speed {string_format(_run / max(1, _n), 1, 1)}, {string_format(town.update_ms, 1, 2)} ms");
    };
    static clean = function() { town.clean(); };
}
