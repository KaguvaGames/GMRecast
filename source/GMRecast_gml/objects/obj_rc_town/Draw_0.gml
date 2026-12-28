if (town == undefined) exit;
if (show != "")
{
    if (show == "quick" && film_frames > 0 && film_frames mod 90 != 0 && film_frames mod 90 < 60) exit;
    var _p = place(max(0, film_frames) / 900 * (array_length(way) - 1));
    town.draw([_p[0], _p[1], _p[2]], [_p[3], _p[4], _p[5]], 46, 1920, 1080, room_width, room_height);
}
else
{
    turn += delta_time / 1000000 * 4;
    var _k = town.small ? 1 : 1.5;
    town.draw([lengthdir_x(62, -110 + turn), -4 + lengthdir_y(62, 110 - turn), 40], [0, -3, 0], 50, 1280 * _k, 720 * _k, room_width, room_height);
}
