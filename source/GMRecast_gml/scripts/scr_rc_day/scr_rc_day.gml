// The day scenes of the demo (castle, stadium, meadow): their common stage. It draws what is built, the people of a crowd fifty at a time,
// the shadow of the sun, and the navmesh as light on the ground. Axes: RecastAxes.ZUp, one unit is a metre.

#macro DAY_BATCH 50

function day_ease(_t) { _t = clamp(_t, 0, 1); return _t * _t * (3 - 2 * _t); }

/// A smooth way through points that are arrays of numbers. _t from 0 to the number of points - 1
function day_path(_way, _t)
{
    var _n = array_length(_way), _i = clamp(floor(_t), 0, _n - 2), _f = clamp(_t - _i, 0, 1), _out = [];
    for (var _k = 0; _k < array_length(_way[0]); _k++)
    {
        var _a = _way[max(0, _i - 1)][_k], _b = _way[_i][_k], _c = _way[_i + 1][_k], _d = _way[min(_n - 1, _i + 2)][_k];
        _out[_k] = 0.5 * (2 * _b + (_c - _a) * _f + (2 * _a - 5 * _b + 4 * _c - _d) * _f * _f + (3 * _b - _a - 3 * _c + _d) * _f * _f * _f);
    }
    return _out;
}

// ------------------------------------------------------------------------------------------------------------------- shapes
/// A round thing: _rings is an array of [height, radius]
function day_lathe(_b, _x, _y, _rings, _sides, _colour, _kind = 0, _shine = 0)
{
    for (var _r = 0; _r < array_length(_rings) - 1; _r++)
    {
        var _z1 = _rings[_r][0], _r1 = _rings[_r][1], _z2 = _rings[_r + 1][0], _r2 = _rings[_r + 1][1], _nz = (_r1 - _r2) / max(0.001, abs(_z2 - _z1));
        for (var _i = 0; _i < _sides; _i++)
        {
            var _a = _i * 360 / _sides, _c = _a + 360 / _sides, _ax = dcos(_a), _ay = dsin(_a), _cx = dcos(_c), _cy = dsin(_c);
            town_vertex(_b, _x + _ax * _r1, _y + _ay * _r1, _z1, _ax, _ay, _nz, _colour, _shine, _kind);
            town_vertex(_b, _x + _cx * _r1, _y + _cy * _r1, _z1, _cx, _cy, _nz, _colour, _shine, _kind);
            town_vertex(_b, _x + _cx * _r2, _y + _cy * _r2, _z2, _cx, _cy, _nz, _colour, _shine, _kind);
            town_vertex(_b, _x + _ax * _r1, _y + _ay * _r1, _z1, _ax, _ay, _nz, _colour, _shine, _kind);
            town_vertex(_b, _x + _cx * _r2, _y + _cy * _r2, _z2, _cx, _cy, _nz, _colour, _shine, _kind);
            town_vertex(_b, _x + _ax * _r2, _y + _ay * _r2, _z2, _ax, _ay, _nz, _colour, _shine, _kind);
        }
    }
}
/// A ball, a little uneven
function day_ball(_b, _x, _y, _z, _rx, _ry, _rz, _sides, _rough, _colour, _kind = 0)
{
    var _n = _sides div 2, _p = [];
    for (var _j = 0; _j <= _n; _j++) for (var _i = 0; _i < _sides; _i++)
    {
        var _a = _i * 360 / _sides, _c = -90 + _j * 180 / _n, _l = 1 + _rough * (_j == 0 || _j == _n ? 0 : random_range(-1, 1)), _dx = dcos(_a) * dcos(_c), _dy = dsin(_a) * dcos(_c), _dz = dsin(_c);
        _p[_j * _sides + _i] = [_x + _dx * _rx * _l, _y + _dy * _ry * _l, _z + _dz * _rz * _l, _dx, _dy, _dz];
    }
    static _order = [0, 1, 2, 0, 2, 3];
    for (var _j = 0; _j < _n; _j++) for (var _i = 0; _i < _sides; _i++)
    {
        var _k = (_i + 1) mod _sides, _q = [_p[_j * _sides + _i], _p[_j * _sides + _k], _p[(_j + 1) * _sides + _k], _p[(_j + 1) * _sides + _i]];
        for (var _m = 0; _m < 6; _m++) { var _v = _q[_order[_m]]; town_vertex(_b, _v[0], _v[1], _v[2], _v[3], _v[4], _v[5], _colour, 0, _kind); }
    }
}
function day_tree(_b, _x, _y, _z, _size)
{
    if (random(1) < 0.45)
    {
        day_lathe(_b, _x, _y, [[_z - 0.5, 0.22 * _size], [_z + 1.6 * _size, 0.16 * _size]], 6, #5a4230, 6);
        for (var _k = 0; _k < 5; _k++) day_lathe(_b, _x, _y, [[_z + (0.9 + _k * 0.95) * _size, (1.75 - _k * 0.33) * _size], [_z + (2.5 + _k * 0.92) * _size, 0.12 * _size]], 9, merge_colour(#2c5230, #4d7a3c, _k / 4), 11);
    }
    else
    {
        day_lathe(_b, _x, _y, [[_z - 0.5, 0.30 * _size], [_z + 1.2 * _size, 0.2 * _size], [_z + 2.6 * _size, 0.14 * _size]], 7, #66503a, 6);
        for (var _k = 0; _k < 5; _k++) { var _a = _k * 77 + random(40), _r = _k == 0 ? 0 : 0.95 * _size; day_ball(_b, _x + lengthdir_x(_r, _a), _y + lengthdir_y(_r, _a), _z + (3.1 + random_range(-0.4, 0.5)) * _size, 1.35 * _size, 1.35 * _size, 1.15 * _size, 10, 0.10, merge_colour(#4a7a30, #7d9a3e, random(1)), 11); }
    }
}
/// A house with a gable roof. _geom: it is in the way
function day_house(_b, _geom, _x1, _y1, _x2, _y2, _z, _h, _wall, _roof)
{
    var _w = _x2 - _x1, _d = _y2 - _y1, _top = _z + _h, _ridge = _top + min(_w, _d) * 0.48, _o = 0.35, _e = _top - 0.25;
    town_box(_b, _x1, _y1, _z - 1, _x2, _y2, _top, _wall, 0);
    town_box(_b, _x1 - 0.06, _y1 - 0.06, _z - 1, _x2 + 0.06, _y2 + 0.06, _z + 0.7, #8f877a, 10, 10);
    var _ax = _x1 - _o, _ay = _y1 - _o, _bx = _x2 + _o, _by = _y2 + _o;
    if (_w > _d)
    {
        var _m = (_y1 + _y2) / 2;
        town_quad(_b, [_ax, _ay, _e, _bx, _ay, _e, _bx, _m, _ridge, _ax, _m, _ridge], _roof, 0, 2);
        town_quad(_b, [_bx, _by, _e, _ax, _by, _e, _ax, _m, _ridge, _bx, _m, _ridge], _roof, 0, 2);
        town_quad(_b, [_x1, _y2, _top, _x1, _y1, _top, _x1, _m, _ridge - 0.2, _x1, _m, _ridge - 0.2], _wall, 0, 0);
        town_quad(_b, [_x2, _y1, _top, _x2, _y2, _top, _x2, _m, _ridge - 0.2, _x2, _m, _ridge - 0.2], _wall, 0, 0);
    }
    else
    {
        var _m = (_x1 + _x2) / 2;
        town_quad(_b, [_bx, _ay, _e, _bx, _by, _e, _m, _by, _ridge, _m, _ay, _ridge], _roof, 0, 2);
        town_quad(_b, [_ax, _by, _e, _ax, _ay, _e, _m, _ay, _ridge, _m, _by, _ridge], _roof, 0, 2);
        town_quad(_b, [_x1, _y1, _top, _x2, _y1, _top, _m, _y1, _ridge - 0.2, _m, _y1, _ridge - 0.2], _wall, 0, 0);
        town_quad(_b, [_x2, _y2, _top, _x1, _y2, _top, _m, _y2, _ridge - 0.2, _m, _y2, _ridge - 0.2], _wall, 0, 0);
    }
    town_box(_b, lerp(_x1, _x2, 0.28) - 0.4, lerp(_y1, _y2, 0.3) - 0.4, _top, lerp(_x1, _x2, 0.28) + 0.4, lerp(_y1, _y2, 0.3) + 0.4, _ridge + 0.6, #8a6a58, 10);
    // beams, windows with shutters and doors on the four sides
    var _floors = max(1, floor(_h / 2.7));
    for (var _s = 0; _s < 4; _s++)
    {
        var _long = _s < 2 ? _w : _d, _n = max(1, floor(_long / 2.2));
        for (var _f = 0; _f < _floors; _f++)
        {
            for (var _i = 0; _i < _n; _i++)
            {
                var _p = (_i + 0.5) * _long / _n, _door = _f == 0 && _i == _n div 2, _z1 = _z + (_door ? 0 : _f * 2.7 + 1.05), _z2 = _z + (_door ? 2.1 : _f * 2.7 + 2.2), _hw = _door ? 0.5 : 0.4;
                day_patch(_b, _s, _x1, _y1, _x2, _y2, _p - _hw - 0.12, _p + _hw + 0.12, _z1 - 0.1, _z2 + 0.12, 0.05, #5d4431, 6);
                day_patch(_b, _s, _x1, _y1, _x2, _y2, _p - _hw, _p + _hw, _z1, _z2, 0.08, _door ? #4a3020 : #25303c, _door ? 6 : 0);
                if (!_door) { day_patch(_b, _s, _x1, _y1, _x2, _y2, _p - _hw - 0.5, _p - _hw - 0.06, _z1, _z2, 0.10, merge_colour(_roof, #3f6e6a, 0.7), 6); day_patch(_b, _s, _x1, _y1, _x2, _y2, _p + _hw + 0.06, _p + _hw + 0.5, _z1, _z2, 0.10, merge_colour(_roof, #3f6e6a, 0.7), 6); }
            }
            if (_f > 0) day_patch(_b, _s, _x1, _y1, _x2, _y2, 0, _long, _z + _f * 2.7 - 0.1, _z + _f * 2.7 + 0.12, 0.05, #5d4431, 6);
        }
    }
    if (_geom != undefined) recast_geom_add_box(_geom, _x1, _y1, _z - 1, _x2, _y2, _top, 0);
}
/// A flat piece on one side of a box: 0 and 1 along x (front, back), 2 and 3 along y
function day_patch(_b, _s, _x1, _y1, _x2, _y2, _a, _c, _z1, _z2, _out, _colour, _kind)
{
    switch (_s)
    {
        case 0: town_quad(_b, [_x1 + _a, _y1 - _out, _z1, _x1 + _c, _y1 - _out, _z1, _x1 + _c, _y1 - _out, _z2, _x1 + _a, _y1 - _out, _z2], _colour, 0, _kind); break;
        case 1: town_quad(_b, [_x1 + _c, _y2 + _out, _z1, _x1 + _a, _y2 + _out, _z1, _x1 + _a, _y2 + _out, _z2, _x1 + _c, _y2 + _out, _z2], _colour, 0, _kind); break;
        case 2: town_quad(_b, [_x1 - _out, _y1 + _c, _z1, _x1 - _out, _y1 + _a, _z1, _x1 - _out, _y1 + _a, _z2, _x1 - _out, _y1 + _c, _z2], _colour, 0, _kind); break;
        default: town_quad(_b, [_x2 + _out, _y1 + _a, _z1, _x2 + _out, _y1 + _c, _z1, _x2 + _out, _y1 + _c, _z2, _x2 + _out, _y1 + _a, _z2], _colour, 0, _kind); break;
    }
}
/// Hills all around, far away
function day_hills(_b, _from, _colour_low, _colour_high)
{
    var _n = 72, _rows = 7, _h = [];
    for (var _r = 0; _r < _rows; _r++) for (var _i = 0; _i < _n; _i++) _h[_r * _n + _i] = _r == 0 ? -1 : (14 * _r + 10 * sin(_i * 0.35 + _r) + 13 * sin(_i * 0.17453 * 3 + _r * 0.5) + random(9)) * (0.3 + _r * 0.16);
    for (var _r = 0; _r < _rows - 1; _r++) for (var _i = 0; _i < _n; _i++)
    {
        var _k = (_i + 1) mod _n, _d1 = _from + _r * 62, _d2 = _d1 + 62, _a = _i * 360 / _n, _c = (_i + 1) * 360 / _n;
        town_quad(_b, [_d1 * dcos(_c), _d1 * dsin(_c), _h[_r * _n + _k], _d1 * dcos(_a), _d1 * dsin(_a), _h[_r * _n + _i], _d2 * dcos(_a), _d2 * dsin(_a), _h[(_r + 1) * _n + _i], _d2 * dcos(_c), _d2 * dsin(_c), _h[(_r + 1) * _n + _k]], merge_colour(_colour_low, _colour_high, _r / _rows), 0, 4);
    }
}

// ------------------------------------------------------------------------------------------------------------------- people and animals
/// A limb or a body: rings of [height, radius forwards, radius sideways, x, what it is made of], around (_x, _y)
function day_limb(_b, _who, _limb, _pivot_z, _pivot_x, _y, _rings, _sides = 7)
{
    for (var _r = 0; _r < array_length(_rings) - 1; _r++)
    {
        var _p = _rings[_r], _q = _rings[_r + 1], _colour = make_colour_rgb(_who, _limb * 25.5, _q[4] * 25.5), _nz = (_p[1] - _q[1]) / max(0.02, abs(_q[0] - _p[0])) * sign(_q[0] - _p[0] + 0.0001);
        _nz = clamp(_nz, -2, 2);
        for (var _i = 0; _i < _sides; _i++)
        {
            var _a = _i * 360 / _sides, _c = _a + 360 / _sides, _ax = dcos(_a), _ay = dsin(_a), _cx = dcos(_c), _cy = dsin(_c), _l = sqrt(1 + _nz * _nz);
            static _put = function(_b, _ring, _dx, _dy, _nz, _l, _y, _colour, _pz, _px) { town_vertex(_b, _ring[3] + _dx * _ring[1], _y + _dy * _ring[2], _ring[0], _dx / _l, _dy / _l, _nz / _l, _colour, _pz, _px); };
            _put(_b, _p, _ax, _ay, _nz, _l, _y, _colour, _pivot_z, _pivot_x); _put(_b, _p, _cx, _cy, _nz, _l, _y, _colour, _pivot_z, _pivot_x); _put(_b, _q, _cx, _cy, _nz, _l, _y, _colour, _pivot_z, _pivot_x);
            _put(_b, _p, _ax, _ay, _nz, _l, _y, _colour, _pivot_z, _pivot_x); _put(_b, _q, _cx, _cy, _nz, _l, _y, _colour, _pivot_z, _pivot_x); _put(_b, _q, _ax, _ay, _nz, _l, _y, _colour, _pivot_z, _pivot_x);
        }
    }
}
/// Fifty of a kind in one vertex buffer: 0 people, 1 sheep, 2 a dog. They look along x
function day_folk(_format, _kind, _count = DAY_BATCH)
{
    var _b = vertex_create_buffer();
    vertex_begin(_b, _format);
    for (var _n = 0; _n < _count; _n++)
    {
        if (_kind == 0)
        {
            day_limb(_b, _n, 0, 0, 0, 0, [[0.78, 0.05, 0.05, 0, 2], [0.80, 0.16, 0.20, 0, 2], [0.92, 0.17, 0.21, 0, 2], [0.94, 0.18, 0.22, 0, 0], [1.25, 0.19, 0.25, 0, 0], [1.42, 0.14, 0.22, 0, 0], [1.50, 0.06, 0.08, 0, 0]], 8);
            day_limb(_b, _n, 5, 1.5, 0, 0, [[1.46, 0.07, 0.07, 0, 1], [1.55, 0.13, 0.13, 0.02, 1], [1.68, 0.17, 0.165, 0.02, 1], [1.72, 0.175, 0.17, 0, 1], [1.74, 0.195, 0.19, -0.02, 3], [1.86, 0.15, 0.15, -0.03, 3], [1.92, 0.01, 0.01, -0.03, 3]], 8);
            for (var _s = -1; _s <= 1; _s += 2)
            {
                day_limb(_b, _n, _s < 0 ? 1 : 2, 1.40, 0, _s * 0.29, [[1.44, 0.03, 0.03, 0, 0], [1.40, 0.075, 0.07, 0, 0], [1.05, 0.06, 0.06, 0, 0], [1.03, 0.05, 0.05, 0, 1], [0.84, 0.055, 0.05, 0.02, 1], [0.80, 0.01, 0.01, 0.02, 1]], 6);
                day_limb(_b, _n, _s < 0 ? 3 : 4, 0.86, 0, _s * 0.11, [[0.90, 0.10, 0.09, 0, 2], [0.45, 0.08, 0.075, 0, 2], [0.10, 0.065, 0.065, 0, 2], [0.09, 0.12, 0.07, 0.04, 5], [0.0, 0.13, 0.075, 0.05, 5]], 6);
            }
        }
        else if (_kind == 1)
        {
            day_limb(_b, _n, 0, 0, 0, 0, [[0.36, 0.05, 0.05, 0, 4], [0.42, 0.44, 0.24, 0, 4], [0.58, 0.58, 0.33, 0, 4], [0.74, 0.60, 0.35, 0, 4], [0.90, 0.52, 0.30, -0.01, 4], [1.0, 0.34, 0.18, -0.02, 4], [1.03, 0.02, 0.02, -0.02, 4]], 10);
            day_limb(_b, _n, 5, 0.85, 0.45, 0, [[0.68, 0.05, 0.05, 0.80, 5], [0.74, 0.11, 0.08, 0.77, 5], [0.90, 0.15, 0.10, 0.68, 5], [1.00, 0.13, 0.12, 0.62, 5], [1.02, 0.15, 0.13, 0.58, 4], [1.10, 0.10, 0.10, 0.56, 4], [1.13, 0.01, 0.01, 0.56, 4]], 8);
            for (var _s = -1; _s <= 1; _s += 2) { day_limb(_b, _n, _s < 0 ? 1 : 2, 0.5, 0.34, _s * 0.17, [[0.5, 0.06, 0.06, 0.34, 5], [0.0, 0.045, 0.045, 0.34, 5]], 5); day_limb(_b, _n, _s < 0 ? 4 : 3, 0.5, -0.34, _s * 0.17, [[0.5, 0.06, 0.06, -0.34, 5], [0.0, 0.045, 0.045, -0.34, 5]], 5); }
        }
        else
        {
            day_limb(_b, _n, 0, 0, 0, 0, [[0.40, 0.03, 0.03, 0, 4], [0.44, 0.38, 0.12, 0, 4], [0.56, 0.48, 0.16, 0, 5], [0.68, 0.44, 0.14, 0, 5], [0.74, 0.30, 0.07, 0, 5], [0.75, 0.02, 0.02, 0, 5]], 9);
            day_limb(_b, _n, 0, 0, 0, 0, [[0.52, 0.07, 0.10, 0.42, 4], [0.66, 0.11, 0.11, 0.48, 4], [0.80, 0.09, 0.09, 0.56, 5]], 7);
            day_limb(_b, _n, 5, 0.8, 0.5, 0, [[0.76, 0.06, 0.05, 0.84, 4], [0.80, 0.16, 0.08, 0.74, 4], [0.90, 0.13, 0.11, 0.62, 5], [0.98, 0.08, 0.10, 0.58, 5], [1.08, 0.02, 0.10, 0.54, 5]], 8);
            day_limb(_b, _n, 0, 0, 0, 0, [[0.66, 0.05, 0.05, -0.45, 5], [0.72, 0.07, 0.06, -0.62, 5], [0.84, 0.06, 0.05, -0.80, 5], [0.94, 0.02, 0.02, -0.90, 4]], 6);
            for (var _s = -1; _s <= 1; _s += 2) { day_limb(_b, _n, _s < 0 ? 1 : 2, 0.5, 0.34, _s * 0.10, [[0.55, 0.06, 0.05, 0.34, 5], [0.2, 0.035, 0.035, 0.34, 4], [0.0, 0.045, 0.035, 0.36, 4]], 5); day_limb(_b, _n, _s < 0 ? 4 : 3, 0.5, -0.34, _s * 0.10, [[0.55, 0.08, 0.05, -0.34, 5], [0.2, 0.035, 0.035, -0.38, 5], [0.0, 0.045, 0.035, -0.34, 4]], 5); }
        }
    }
    vertex_end(_b);
    vertex_freeze(_b);
    return _b;
}

/// A crowd as the stage draws it: where everyone is, how they step, what they wear
function DayFolk(_stage, _kind, _count) constructor
{
    count = _count;
    model = day_folk(_stage.format, _kind, _kind == 2 ? 1 : DAY_BATCH);
    who = []; how = []; look = [];
    for (var _i = 0; _i < ceil(_count / DAY_BATCH); _i++) { array_push(who, array_create(DAY_BATCH * 4, 0)); array_push(how, array_create(DAY_BATCH * 4, 0)); array_push(look, array_create(DAY_BATCH * 4, 0)); }
    angle = array_create(_count, 0);
    pace = array_create(_count, 0);  // how far along its step
    swing = array_create(_count, 0);
    size = array_create(_count, 1);
    arms = array_create(_count, 0);
    stride = _kind == 0 ? 3.4 : 5.0;
    for (var _i = 0; _i < _count; _i++) { angle[_i] = random(360); pace[_i] = random(6.28); size[_i] = random_range(0.92, 1.08); }

    static wear = function(_i, _colour)
    {
        var _l = look[_i div DAY_BATCH], _k = (_i mod DAY_BATCH) * 4;
        _l[@ _k] = power(colour_get_red(_colour) / 255, 2.2);
        _l[@ _k + 1] = power(colour_get_green(_colour) / 255, 2.2);
        _l[@ _k + 2] = power(colour_get_blue(_colour) / 255, 2.2);
        _l[@ _k + 3] = frac(_i * 0.618034);
    };
    /// One of them stands at x, y, z and moves with this velocity
    static put = function(_i, _x, _y, _z, _vx, _vy, _dt)
    {
        var _v = sqrt(_vx * _vx + _vy * _vy), _w = who[_i div DAY_BATCH], _h = how[_i div DAY_BATCH], _k = (_i mod DAY_BATCH) * 4;
        if (_v > 0.35) angle[_i] += angle_difference(darctan2(_vy, _vx), angle[_i]) * (1 - exp(-9 * _dt));
        pace[_i] += _v * _dt * stride / size[_i];
        swing[_i] = lerp(swing[_i], clamp(_v * 0.26, 0, 0.85), 1 - exp(-8 * _dt));
        _w[@ _k] = _x; _w[@ _k + 1] = _y; _w[@ _k + 2] = _z; _w[@ _k + 3] = degtorad(angle[_i]);
        _h[@ _k] = pace[_i]; _h[@ _k + 1] = swing[_i]; _h[@ _k + 2] = size[_i]; _h[@ _k + 3] = arms[_i];
    };
    static draw = function(_shader)
    {
        var _a = shader_get_uniform(_shader, "u_who"), _h = shader_get_uniform(_shader, "u_how"), _l = shader_get_uniform(_shader, "u_look");
        for (var _i = 0; _i < array_length(who); _i++)
        {
            shader_set_uniform_f_array(_a, who[_i]); shader_set_uniform_f_array(_h, how[_i]); shader_set_uniform_f_array(_l, look[_i]);
            vertex_submit(model, pr_trianglelist, -1);
        }
    };
}

// ------------------------------------------------------------------------------------------------------------------- the stage
function DayStage() constructor
{
    small = os_type == os_android || os_type == os_ios;
    time = 0;
    sun_way = 140; sun_up = 38;
    sun_colour = [3.3, 2.85, 2.2];
    ambient = [0.34, 0.44, 0.62];
    fog = [0.66, 0.76, 0.86];
    air = [90, 0.0026];
    middle = [0, 0, 0]; reach = 70;     // what the picture of the shadows covers
    stripes = [1, 0];
    dim = 1;
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    format = vertex_format_end();
    things = [];   // { vb, matrix, shown, shadow }
    crowds = [];
    mesh = { areas: -1, lines: -1, line_format: -1, areas_shine: 0, lines_shine: 0, wave: [0, 0, 999, 1], polygons: 0 };
    surfaces = array_create(4, -1); // shadows, picture, two for the glow
    eye = [0, 0, 10];
    var _sky = vertex_create_buffer();
    vertex_begin(_sky, format);
    for (var _s = -1; _s <= 1; _s += 2)
    {
        town_quad(_sky, [-1, -1, _s, 1, -1, _s, 1, 1, _s, -1, 1, _s], c_white, 0, 9);
        town_quad(_sky, [-1, _s, -1, 1, _s, -1, 1, _s, 1, -1, _s, 1], c_white, 0, 9);
        town_quad(_sky, [_s, -1, -1, _s, 1, -1, _s, 1, 1, _s, -1, 1], c_white, 0, 9);
    }
    vertex_end(_sky);
    vertex_freeze(_sky);
    sky = _sky;
    fixed = -1;

    static thing = function(_vb, _matrix = matrix_build_identity())
    {
        var _t = { vb: _vb, matrix: _matrix, shown: true };
        array_push(things, _t);
        return _t;
    };
    static folk = function(_kind, _count) { var _f = new DayFolk(self, _kind, _count); array_push(crowds, _f); return _f; };

    /// Reads the navmesh from the extension (recast_debug_build) and makes light of it: its polygons, and their edges as thin strips
    static read_mesh = function(_nav, _wide = 0.09)
    {
        if (mesh.areas != -1) { vertex_delete_buffer(mesh.areas); mesh.areas = -1; }
        if (mesh.lines != -1) { vertex_delete_buffer(mesh.lines); mesh.lines = -1; }
        mesh.areas = recast_debug_vertex_buffer(_nav, RecastDebugWhat.NavMeshTriangles, RecastDebugFlags.Default);
        var _bytes = recast_debug_build(_nav, RecastDebugWhat.NavMeshLines, RecastDebugFlags.NoObstacles);
        if (_bytes <= 0) return;
        var _in = buffer_create(_bytes, buffer_fixed, 1), _n = recast_debug_read(_in, 0), _b = vertex_create_buffer();
        mesh.polygons = recast_navmesh_get_info(_nav).polys;
        vertex_begin(_b, recast_debug_format());
        for (var _i = 0; _i < _n; _i += 2)
        {
            var _o = _i * 16, _x1 = buffer_peek(_in, _o, buffer_f32), _y1 = buffer_peek(_in, _o + 4, buffer_f32), _z1 = buffer_peek(_in, _o + 8, buffer_f32), _x2 = buffer_peek(_in, _o + 16, buffer_f32), _y2 = buffer_peek(_in, _o + 20, buffer_f32), _z2 = buffer_peek(_in, _o + 24, buffer_f32);
            var _l = max(0.001, point_distance(_x1, _y1, _x2, _y2)), _px = -(_y2 - _y1) / _l * _wide, _py = (_x2 - _x1) / _l * _wide;
            static _put = function(_b, _x, _y, _z) { vertex_position_3d(_b, _x, _y, _z); vertex_colour(_b, #7af0ff, 1); };
            _put(_b, _x1 - _px, _y1 - _py, _z1); _put(_b, _x2 - _px, _y2 - _py, _z2); _put(_b, _x2 + _px, _y2 + _py, _z2);
            _put(_b, _x1 - _px, _y1 - _py, _z1); _put(_b, _x2 + _px, _y2 + _py, _z2); _put(_b, _x1 + _px, _y1 + _py, _z1);
        }
        vertex_end(_b);
        buffer_delete(_in);
        mesh.lines = _b;
    };

    static canvas = function(_i, _w, _h, _format = surface_rgba8unorm)
    {
        if (surface_exists(surfaces[_i]) && (surface_get_width(surfaces[_i]) != _w || surface_get_height(surfaces[_i]) != _h)) surface_free(surfaces[_i]);
        if (!surface_exists(surfaces[_i])) surfaces[_i] = surface_create(_w, _h, _format);
        return surfaces[_i];
    };
    static three = function(_shader, _name, _v) { shader_set_uniform_f(shader_get_uniform(_shader, _name), _v[0], _v[1], _v[2]); };
    /// Where the sun's picture is
    static sun_view = function(_shader)
    {
        var _dx = dcos(sun_way) * dcos(sun_up), _dy = dsin(sun_way) * dcos(sun_up), _dz = dsin(sun_up), _ax = -dsin(sun_way), _ay = dcos(sun_way);
        var _bx = _dy * 0 - _dz * _ay, _by = _dz * _ax - _dx * 0, _bz = _dx * _ay - _dy * _ax, _s = 0.5 / reach, _f = 0.5 / 220;
        var _m = middle;
        shader_set_uniform_f(shader_get_uniform(_shader, "u_sx"), _ax * _s, _ay * _s, 0, 0.5 - (_ax * _m[0] + _ay * _m[1]) * _s);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_sy"), _bx * _s, _by * _s, _bz * _s, 0.5 - (_bx * _m[0] + _by * _m[1] + _bz * _m[2]) * _s);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_sz"), -_dx * _f, -_dy * _f, -_dz * _f, 0.5 + (_dx * _m[0] + _dy * _m[1] + _dz * _m[2]) * _f);
    };
    static light = function(_shader, _size, _up)
    {
        shader_set(_shader);
        sun_view(_shader);
        three(_shader, "u_eye", eye);
        three(_shader, "u_sun", [dcos(sun_way) * dcos(sun_up), dsin(sun_way) * dcos(sun_up), dsin(sun_up)]);
        three(_shader, "u_sun_colour", sun_colour); three(_shader, "u_ambient", ambient); three(_shader, "u_fog", fog);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_air"), air[0], air[1]);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_time"), time);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_dim"), dim);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_map"), 1 / _size, -_up);
        var _s = shader_get_sampler_index(_shader, "u_shadow");
        texture_set_stage(_s, surface_get_texture(surfaces[0]));
        gpu_set_texfilter_ext(_s, false);
        gpu_set_texrepeat_ext(_s, false);
    };
    /// Draws the scene from _eye towards _to in a picture of _w x _h, and shows that
    static draw = function(_eye, _to, _fov, _w, _h, _show_w, _show_h)
    {
        eye = _eye;
        var _up = os_type == os_windows ? 1 : -1; // Direct3D and OpenGL draw surfaces the other way round
        var _size = small ? 1024 : (_w > 2000 ? 4096 : 2048), _one = matrix_build_identity();
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_blendenable(false);
        gpu_set_cullmode(cull_noculling);
        surface_set_target(canvas(0, _size, _size, surface_r32float));
        draw_clear(c_white);
        shader_set(shd_rc_day_sun);
        sun_view(shd_rc_day_sun);
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].shown) { matrix_set(matrix_world, things[_i].matrix); vertex_submit(things[_i].vb, pr_trianglelist, -1); }
        matrix_set(matrix_world, _one);
        shader_reset();
        shader_set(shd_rc_walk_sun);
        sun_view(shd_rc_walk_sun);
        for (var _i = 0; _i < array_length(crowds); _i++) crowds[_i].draw(shd_rc_walk_sun);
        shader_reset();
        surface_reset_target();

        surface_set_target(canvas(1, _w, _h));
        draw_clear_alpha(c_black, 1);
        var _old = [matrix_get(matrix_view), matrix_get(matrix_projection)];
        matrix_set(matrix_view, matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(_up * _fov, _up * _w / _h, 0.5, 1600));
        light(shd_rc_day, _size, _up);
        var _stripes = shader_get_uniform(shd_rc_day, "u_stripes");
        shader_set_uniform_f(_stripes, 1, 0, 0, 0);
        gpu_set_zwriteenable(false);
        matrix_set(matrix_world, matrix_build(_eye[0], _eye[1], _eye[2], 0, 0, 0, 500, 500, 500));
        vertex_submit(sky, pr_trianglelist, -1);
        gpu_set_zwriteenable(true);
        shader_set_uniform_f(_stripes, stripes[0], stripes[1], 0, 0);
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].shown) { matrix_set(matrix_world, things[_i].matrix); vertex_submit(things[_i].vb, pr_trianglelist, -1); }
        matrix_set(matrix_world, _one);
        shader_reset();
        light(shd_rc_walk, _size, _up);
        for (var _i = 0; _i < array_length(crowds); _i++) crowds[_i].draw(shd_rc_walk);
        shader_reset();
        if (mesh.areas != -1 && mesh.areas_shine + mesh.lines_shine > 0)
        {
            gpu_set_zwriteenable(false);
            gpu_set_blendenable(true);
            gpu_set_blendmode(bm_add);
            shader_set(shd_rc_mesh);
            var _v = mesh.wave, _shine = shader_get_uniform(shd_rc_mesh, "u_shine"), _lift = shader_get_uniform(shd_rc_mesh, "u_lift");
            shader_set_uniform_f(shader_get_uniform(shd_rc_mesh, "u_wave"), _v[0], _v[1], _v[2], _v[3]);
            shader_set_uniform_f(_shine, mesh.areas_shine, 0, time); shader_set_uniform_f(_lift, 0.10);
            vertex_submit(mesh.areas, pr_trianglelist, -1);
            shader_set_uniform_f(_shine, mesh.lines_shine, 1, time); shader_set_uniform_f(_lift, 0.14);
            if (mesh.lines != -1) vertex_submit(mesh.lines, pr_trianglelist, -1);
            shader_reset();
            gpu_set_blendmode(bm_normal);
            gpu_set_blendenable(false);
        }
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        surface_reset_target();

        var _step = shader_get_uniform(shd_rc_glow, "u_step"), _gw = _w div 4, _gh = _h div 4;
        gpu_set_texfilter(true);
        for (var _i = 0; _i < 2; _i++)
        {
            surface_set_target(canvas(2 + _i, _gw, _gh));
            shader_set(shd_rc_glow);
            shader_set_uniform_f(_step, _i ? 0 : 1 / _gw, _i ? 1 / _gh : 0, _i ? 0 : 1);
            draw_surface_stretched(_i ? surfaces[2] : surfaces[1], 0, 0, _gw, _gh);
            shader_reset();
            surface_reset_target();
        }
        draw_surface_stretched(surfaces[1], 0, 0, _show_w, _show_h);
        gpu_set_blendenable(true);
        gpu_set_blendmode(bm_add);
        draw_surface_stretched_ext(surfaces[3], 0, 0, _show_w, _show_h, c_white, 0.22);
        gpu_set_blendmode(bm_normal);
        gpu_set_texfilter(false);
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].vb != -1) { var _vb = things[_i].vb; for (var _k = _i; _k < array_length(things); _k++) if (things[_k].vb == _vb) things[_k].vb = -1; vertex_delete_buffer(_vb); }
        for (var _i = 0; _i < array_length(crowds); _i++) vertex_delete_buffer(crowds[_i].model);
        if (mesh.areas != -1) vertex_delete_buffer(mesh.areas);
        if (mesh.lines != -1) vertex_delete_buffer(mesh.lines);
        vertex_delete_buffer(sky);
        vertex_format_delete(format);
        for (var _i = 0; _i < 4; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };
}

/// A camera around a point for the day scenes: arrows or the right button (two fingers) turn it, the wheel goes nearer
function DayOrbit(_x, _y, _z, _away, _yaw, _pitch) constructor
{
    x = _x; y = _y; z = _z; away = _away; yaw = _yaw; pitch = _pitch;
    old_x = 0; old_y = 0; held = false;
    static step = function(_dt)
    {
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _hold = mouse_check_button(mb_right) || device_mouse_check_button(1, mb_left);
        if (_hold && held) { yaw -= (_mx - old_x) * 0.3; pitch = clamp(pitch + (_my - old_y) * 0.3, 8, 80); }
        held = _hold; old_x = _mx; old_y = _my;
        yaw += (keyboard_check(vk_right) - keyboard_check(vk_left)) * 60 * _dt + 1.2 * _dt;
        pitch = clamp(pitch + (keyboard_check(vk_up) - keyboard_check(vk_down)) * 40 * _dt, 8, 80);
        if (mouse_wheel_up()) away = max(12, away * 0.9);
        if (mouse_wheel_down()) away = min(160, away * 1.1);
    };
    static eye = function() { return [x + dcos(yaw) * dcos(pitch) * away, y + dsin(yaw) * dcos(pitch) * away, z + dsin(pitch) * away]; };
    /// Where a click meets the height _z: [x, y], or undefined
    static ground = function(_z, _fov)
    {
        var _e = eye(), _w = display_get_gui_width(), _h = display_get_gui_height(), _sx = device_mouse_x_to_gui(0) / _w * 2 - 1, _sy = 1 - device_mouse_y_to_gui(0) / _h * 2;
        var _f = [x - _e[0], y - _e[1], z - _e[2]], _l = point_distance_3d(0, 0, 0, _f[0], _f[1], _f[2]), _t = dtan(_fov / 2);
        _f[0] /= _l; _f[1] /= _l; _f[2] /= _l;
        // right = forwards x up. matrix_build_lookat makes a left-handed view, so on the screen it points to the left
        var _rl = max(0.001, point_distance(0, 0, _f[0], _f[1])), _rx = -_f[1] / _rl, _ry = _f[0] / _rl, _ux = -_f[2] * _f[0] / _rl, _uy = -_f[2] * _f[1] / _rl, _uz = _rl;
        var _a = _sx * _t * _w / _h, _b = _sy * _t, _dx = _f[0] + _rx * _a + _ux * _b, _dy = _f[1] + _ry * _a + _uy * _b, _dz = _f[2] + _uz * _b;
        if (_dz > -0.001) return undefined;
        var _k = (_z - _e[2]) / _dz;
        return [_e[0] + _dx * _k, _e[1] + _dy * _k];
    };
}
