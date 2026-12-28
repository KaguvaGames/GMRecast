if (town == undefined) exit;
town.step();
for (var _i = 0; _i < 3; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) town.toggle(_i);
if (global.rc_autotest)
{
    if (town.time > 2 && town.bridges[1].open) town.toggle(1);
    if (town.time > 5 && !checked)
    {
        checked = true;
        var _off = 0, _shut = 0, _apart = town.apart();
        for (var _i = 0; _i < town.people; _i++)
        {
            var _x = buffer_peek(town.agents, _i * 32, buffer_f32), _y = buffer_peek(town.agents, _i * 32 + 4, buffer_f32);
            if (abs(_x) < 6.8 && abs(_y) > 3.8 && abs(abs(_y) - 26) > 2.8) _off++; // in the river
            if (abs(_x) < 0.5 && abs(_y) < 4) _shut++; // in the closed gate
        }
        global.rc_autotest_check("town: nobody walks on the river or through the closed gate", _off == 0 && _shut == 0 && town.nav > 0, $"river={_off} gate={_shut} update={string_format(town.update_ms, 1, 2)} ms, {_apart} on the bridges");
    }
}
if (show != "")
{
    film_frames++;
    if (film_frames == 250) town.toggle(1);
    if (film_frames > 60 * 15) game_end();
}
