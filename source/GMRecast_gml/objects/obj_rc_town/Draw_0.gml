if (town == undefined) exit;
turn += delta_time / 1000000 * 4;
var _k = town.small ? 1 : 1.5;
town.draw([lengthdir_x(62, -110 + turn), -4 + lengthdir_y(62, 110 - turn), 40], [0, -3, 0], 50, 1280 * _k, 720 * _k, room_width, room_height);
