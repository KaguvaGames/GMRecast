/// Lantern town: scr_rc_town has all of it; here are the camera and the film
show = environment_get_variable("GMRECAST_SHOW"); // the film: pictures in the folder show
film_frames = -240;
town = undefined;
if (global.rc_ok) town = new LanternTown(show != "");
turn = 0;
checked = false;
if (show != "")
{
    surface_resize(application_surface, 1920, 1080);
    for (var _i = 0; _i < 500; _i++) town.walk(1 / 30);
}
/// Where the camera is at a time of the film: eye, target
way = [[-30, -86, 52, -6, -6, 0], [-14, -66, 32, -3, -6, 0], [-3, -40, 14, 0, -4, 0], [3.5, -17, 5.2, -1, 4, 1.4], [4.5, -15, 6.5, -2, 4, 1], [3, -34, 19, 0, -10, 0], [16, -64, 42, 0, -8, 0]];
place = function(_t)
{
    var _n = array_length(way), _i = clamp(floor(_t), 0, _n - 2), _f = clamp(_t - _i, 0, 1), _out = [];
    for (var _k = 0; _k < 6; _k++)
    {
        var _a = way[max(0, _i - 1)][_k], _b = way[_i][_k], _c = way[_i + 1][_k], _d = way[min(_n - 1, _i + 2)][_k];
        _out[_k] = 0.5 * (2 * _b + (_c - _a) * _f + (2 * _a - 5 * _b + 4 * _c - _d) * _f * _f + (3 * _b - _a - 3 * _c + _d) * _f * _f * _f);
    }
    return _out;
};
