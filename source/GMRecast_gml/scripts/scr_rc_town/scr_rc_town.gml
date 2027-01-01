// The page "Lantern town": a town at night, made from a seed. Its streets become a navmesh with a tile cache, and hundreds of people with lanterns
// cross it in two streams. Close a bridge (1, 2, 3) and the crowd finds another way. All the walking is done by one crowd.

#macro TOWN_X 60 // the town reaches from -60 to 60
#macro TOWN_Y 45
#macro TOWN_DOTS 8 // pixels of the light map for a metre
#macro TOWN_BATCH 50 // people in one draw

function town_vertex(_b, _x, _y, _z, _nx, _ny, _nz, _colour, _shine, _kind)
{
    vertex_position_3d(_b, _x, _y, _z);
    vertex_normal(_b, _nx, _ny, _nz);
    vertex_colour(_b, _colour, 1);
    vertex_texcoord(_b, _shine, _kind);
}

/// Four corners in order. The normal comes from the corners
function town_quad(_b, _p, _colour, _shine, _kind)
{
    var _ux = _p[3] - _p[0], _uy = _p[4] - _p[1], _uz = _p[5] - _p[2], _vx = _p[9] - _p[0], _vy = _p[10] - _p[1], _vz = _p[11] - _p[2];
    var _nx = _uy * _vz - _uz * _vy, _ny = _uz * _vx - _ux * _vz, _nz = _ux * _vy - _uy * _vx, _l = max(0.0001, point_distance_3d(0, 0, 0, _nx, _ny, _nz));
    _nx /= _l; _ny /= _l; _nz /= _l;
    static _order = [0, 3, 6, 0, 6, 9];
    for (var _i = 0; _i < 6; _i++) { var _k = _order[_i]; town_vertex(_b, _p[_k], _p[_k + 1], _p[_k + 2], _nx, _ny, _nz, _colour, _shine, _kind); }
}

/// A box without a bottom. _kind_top is what its top is made of
function town_box(_b, _x1, _y1, _z1, _x2, _y2, _z2, _colour, _kind = 0, _kind_top = 0)
{
    town_quad(_b, [_x1, _y1, _z2, _x2, _y1, _z2, _x2, _y2, _z2, _x1, _y2, _z2], _colour, 0, _kind_top);
    town_quad(_b, [_x1, _y1, _z1, _x2, _y1, _z1, _x2, _y1, _z2, _x1, _y1, _z2], _colour, 0, _kind);
    town_quad(_b, [_x2, _y2, _z1, _x1, _y2, _z1, _x1, _y2, _z2, _x2, _y2, _z2], _colour, 0, _kind);
    town_quad(_b, [_x1, _y2, _z1, _x1, _y1, _z1, _x1, _y1, _z2, _x1, _y2, _z2], _colour, 0, _kind);
    town_quad(_b, [_x2, _y1, _z1, _x2, _y2, _z1, _x2, _y2, _z2, _x2, _y1, _z2], _colour, 0, _kind);
}

/// _chase: one thief and fifty guards instead of the two streams of people
function LanternTown(_film, _chase = false) constructor
{
    film = _film;
    chase = _chase;
    small = os_type == os_android || os_type == os_ios;
    people = chase ? 51 : (small ? 200 : 600);
    caught = 0;
    ticks = 0;
    time = 0;
    update_ms = 0;
    crossed = 0;
    lamps = [];
    bridges = [{ y: -26, half: 3, gate: 0, open: true, up: 0 }, { y: 0, half: 4, gate: 0, open: true, up: 0 }, { y: 26, half: 3, gate: 0, open: true, up: 0 }];
    heights = array_create(480 * 360, 0); // how high the town is, 4 places a metre: for the moon's shadows
    moon = [-0.52, 0.46, 0.72];
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    format = vertex_format_end();
    geom = recast_geom_create();
    recast_geom_set_axes(geom, RecastAxes.ZUp);
    surfaces = array_create(6, -1); // light, trails, picture, two for the glow, shadows
    var _seed = random_get_seed();
    random_set_seed(41);

    /// What stands here throws a shadow
    static high = function(_x1, _y1, _x2, _y2, _z)
    {
        for (var _y = max(0, floor((_y1 + TOWN_Y) * 4)); _y < min(360, (_y2 + TOWN_Y) * 4); _y++)
            for (var _x = max(0, floor((_x1 + TOWN_X) * 4)); _x < min(480, (_x2 + TOWN_X) * 4); _x++) heights[_y * 480 + _x] = max(heights[_y * 480 + _x], _z);
    };

    static house = function(_b, _x1, _y1, _x2, _y2)
    {
        var _walls = [ #b9a387, #c4b49a, #a98672, #9d9a92, #b3917c, #8e9aa0, #c9b27f];
        var _roofs = [ #7d4334, #8a4f3a, #6b3a35, #4d5560, #5b4a48];
        var _wall = _walls[irandom(6)], _roof = _roofs[irandom(4)], _floors = choose(2, 2, 3, 3, 4), _h = _floors * 2.6 + 0.6, _w = _x2 - _x1, _d = _y2 - _y1, _top = _h + min(_w, _d) * 0.42;
        town_box(_b, _x1, _y1, 0, _x2, _y2, _h, _wall);
        var _o = 0.35, _ax = _x1 - _o, _ay = _y1 - _o, _bx = _x2 + _o, _by = _y2 + _o, _e = _h - 0.2;
        if (_w > _d)
        {
            var _m = (_y1 + _y2) / 2;
            town_quad(_b, [_ax, _ay, _e, _bx, _ay, _e, _bx, _m, _top, _ax, _m, _top], _roof, 0, 2);
            town_quad(_b, [_bx, _by, _e, _ax, _by, _e, _ax, _m, _top, _bx, _m, _top], _roof, 0, 2);
            town_quad(_b, [_x1, _y2, _h, _x1, _y1, _h, _x1, _m, _top - 0.15, _x1, _m, _top - 0.15], _wall, 0, 0);
            town_quad(_b, [_x2, _y1, _h, _x2, _y2, _h, _x2, _m, _top - 0.15, _x2, _m, _top - 0.15], _wall, 0, 0);
        }
        else
        {
            var _m = (_x1 + _x2) / 2;
            town_quad(_b, [_bx, _ay, _e, _bx, _by, _e, _m, _by, _top, _m, _ay, _top], _roof, 0, 2);
            town_quad(_b, [_ax, _by, _e, _ax, _ay, _e, _m, _ay, _top, _m, _by, _top], _roof, 0, 2);
            town_quad(_b, [_x1, _y1, _h, _x2, _y1, _h, _m, _y1, _top - 0.15, _m, _y1, _top - 0.15], _wall, 0, 0);
            town_quad(_b, [_x2, _y2, _h, _x1, _y2, _h, _m, _y2, _top - 0.15, _m, _y2, _top - 0.15], _wall, 0, 0);
        }
        var _cx = lerp(_x1, _x2, random_range(0.25, 0.75)), _cy = lerp(_y1, _y2, random_range(0.25, 0.75));
        town_box(_b, _cx - 0.45, _cy - 0.45, _h, _cx + 0.45, _cy + 0.45, _top + 0.7, #6d5a50);
        // windows and doors on the four sides
        for (var _s = 0; _s < 4; _s++)
        {
            var _long = _s < 2 ? _w : _d, _n = max(1, floor(_long / 1.9));
            for (var _f = 0; _f < _floors; _f++) for (var _i = 0; _i < _n; _i++)
            {
                var _p = (_i + 0.5) * _long / _n, _door = _f == 0 && _i == _n div 2, _z1 = _door ? 0 : _f * 2.6 + 1.0, _z2 = _door ? 2.1 : _z1 + 1.25, _hw = _door ? 0.5 : 0.42, _g = 0.03;
                var _shine = !_door && random(1) < 0.42 ? random_range(0.35, 1) : 0, _c = _door ? #3d2a20 : (_shine > 0 ? merge_colour(#ff8a2a, #ffb45c, random(1)) : #1c2433);
                switch (_s)
                {
                    case 0: town_quad(_b, [_x1 + _p - _hw, _y1 - _g, _z1, _x1 + _p + _hw, _y1 - _g, _z1, _x1 + _p + _hw, _y1 - _g, _z2, _x1 + _p - _hw, _y1 - _g, _z2], _c, _shine, 5); break;
                    case 1: town_quad(_b, [_x1 + _p + _hw, _y2 + _g, _z1, _x1 + _p - _hw, _y2 + _g, _z1, _x1 + _p - _hw, _y2 + _g, _z2, _x1 + _p + _hw, _y2 + _g, _z2], _c, _shine, 5); break;
                    case 2: town_quad(_b, [_x1 - _g, _y1 + _p + _hw, _z1, _x1 - _g, _y1 + _p - _hw, _z1, _x1 - _g, _y1 + _p - _hw, _z2, _x1 - _g, _y1 + _p + _hw, _z2], _c, _shine, 5); break;
                    default: town_quad(_b, [_x2 + _g, _y1 + _p - _hw, _z1, _x2 + _g, _y1 + _p + _hw, _z1, _x2 + _g, _y1 + _p + _hw, _z2, _x2 + _g, _y1 + _p - _hw, _z2], _c, _shine, 5); break;
                }
            }
        }
        high(_x1, _y1, _x2, _y2, _h + 0.8);
        if (_w > _d) high(_x1, lerp(_y1, _y2, 0.3), _x2, lerp(_y1, _y2, 0.7), _top - 0.3); else high(lerp(_x1, _x2, 0.3), _y1, lerp(_x1, _x2, 0.7), _y2, _top - 0.3);
        recast_geom_add_box(geom, _x1, _y1, 0, _x2, _y2, _h, 0);
    };

    /// Houses side by side, one or two rows
    static block = function(_b, _x1, _y1, _x2, _y2)
    {
        var _wide = _x2 - _x1 >= _y2 - _y1, _long = _wide ? _x2 - _x1 : _y2 - _y1, _deep = _wide ? _y2 - _y1 : _x2 - _x1, _rows = _deep > 10.5 ? 2 : 1;
        for (var _r = 0; _r < _rows; _r++)
        {
            var _n = max(1, round(_long / random_range(5, 6.5))), _at = 0;
            for (var _i = 0; _i < _n; _i++)
            {
                var _to = _i == _n - 1 ? _long : (_i + 1) * _long / _n + random_range(-0.7, 0.7), _q1 = _r * _deep / _rows, _q2 = (_r + 1) * _deep / _rows - (_rows == 2 && _r == 0 ? 0.02 : 0);
                if (_wide) house(_b, _x1 + _at, _y1 + _q1, _x1 + _to, _y1 + _q2); else house(_b, _x1 + _q1, _y1 + _at, _x1 + _q2, _y1 + _to);
                _at = _to;
            }
        }
    };

    static tree = function(_b, _x, _y)
    {
        town_box(_b, _x - 0.18, _y - 0.18, 0, _x + 0.18, _y + 0.18, 2.2, #4a3526);
        var _z = 1.7, _r = random_range(1.4, 1.9);
        for (var _k = 0; _k < 3; _k++)
        {
            for (var _i = 0; _i < 8; _i++)
            {
                var _a = _i * 45 + _k * 20, _c = _a + 45, _q = _r * (1 - _k * 0.25);
                town_quad(_b, [_x + lengthdir_x(_q, _c), _y + lengthdir_y(_q, _c), _z, _x + lengthdir_x(_q, _a), _y + lengthdir_y(_q, _a), _z, _x, _y, _z + 2, _x, _y, _z + 2], merge_colour(#2f5a35, #4c7a3c, random(1)), 0, 4);
            }
            _z += 1.0;
        }
        high(_x - 1, _y - 1, _x + 1, _y + 1, 3.4);
        recast_geom_add_box(geom, _x - 0.4, _y - 0.4, 0, _x + 0.4, _y + 0.4, 3, 0);
    };

    static build = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, format);
        // ground: two banks and the country around, the river between
        var _stone = #77716a;
        for (var _s = -1; _s <= 1; _s += 2)
        {
            var _x1 = _s < 0 ? -TOWN_X : 7, _x2 = _s < 0 ? -7 : TOWN_X;
            town_quad(_b, [_x1, -TOWN_Y, 0, _x2, -TOWN_Y, 0, _x2, TOWN_Y, 0, _x1, TOWN_Y, 0], _stone, 0, 1);
            var _f1 = _s < 0 ? -400 : TOWN_X, _f2 = _s < 0 ? -TOWN_X : 400, _q1 = _s < 0 ? -400 : 7, _q2 = _s < 0 ? -7 : 400;
            town_quad(_b, [_f1, -TOWN_Y, 0, _f2, -TOWN_Y, 0, _f2, TOWN_Y, 0, _f1, TOWN_Y, 0], #26342a, 0, 4);
            town_quad(_b, [_q1, TOWN_Y, 0, _q2, TOWN_Y, 0, _q2, 400, 0, _q1, 400, 0], #26342a, 0, 4);
            town_quad(_b, [_q1, -400, 0, _q2, -400, 0, _q2, -TOWN_Y, 0, _q1, -TOWN_Y, 0], #26342a, 0, 4);
            var _w = _s * 7;
            town_quad(_b, _s < 0 ? [_w, -400, -2.4, _w, 400, -2.4, _w, 400, 0, _w, -400, 0] : [_w, 400, -2.4, _w, -400, -2.4, _w, -400, 0, _w, 400, 0], #6a645c, 0, 0);
            recast_geom_add_box(geom, _x1, -TOWN_Y, -1, _x2, TOWN_Y, 0, RC_AREA_GROUND);
            // a low wall along the river, open at the bridges
            var _edges = [-TOWN_Y, -29, -23, -4, 4, 23, 29, TOWN_Y];
            for (var _i = 0; _i < 8; _i += 2)
            {
                var _wx = _s * 7.25;
                town_box(_b, _wx - 0.25, _edges[_i], 0, _wx + 0.25, _edges[_i + 1], 0.9, #8a8378);
                recast_geom_add_box(geom, _wx - 0.25, _edges[_i], 0, _wx + 0.25, _edges[_i + 1], 2, 0);
                for (var _y = _edges[_i] + 3; _y < _edges[_i + 1]; _y += 7) lamp(_b, _s * 8, _y);
            }
        }
        town_quad(_b, [-7, -400, -2, 7, -400, -2, 7, 400, -2, -7, 400, -2], #0c1a2c, 0, 3);
        for (var _i = 0; _i < 3; _i++)
        {
            var _g = bridges[_i], _y = _g.y, _h = _g.half;
            town_box(_b, -7.6, _y - _h, -0.7, 7.6, _y + _h, 0.02, #857c70, 0, 1);
            recast_geom_add_box(geom, -7.6, _y - _h, -0.7, 7.6, _y + _h, 0, RC_AREA_GROUND);
            for (var _s = -1; _s <= 1; _s += 2)
            {
                var _e = _y + _s * (_h + 0.05);
                town_box(_b, -7.6, _e - 0.2, -0.7, 7.6, _e + 0.2, 0.95, #948b7e);
                recast_geom_add_box(geom, -7.6, _e - 0.2, 0, 7.6, _e + 0.2, 2, 0);
                for (var _x = -4.5; _x <= 4.5; _x += 9) town_box(_b, _x - 0.7, _y - _h + 0.1, -3, _x + 0.7, _y + _h - 0.1, -0.6, #6f685f);
                lamp(_b, -7.4, _e); lamp(_b, 7.4, _e);
            }
        }
        // houses
        for (var _s = -1; _s <= 1; _s += 2)
        {
            var _cols = [[12, 25], [30, 42], [47, 58.5]], _rows = [[-43.5, -29.5], [-22.5, -4.5], [4.5, 22.5], [29.5, 43.5]];
            for (var _c = 0; _c < 3; _c++) for (var _r = 0; _r < 4; _r++)
            {
                var _x1 = _s * _cols[_c][_s < 0 ? 1 : 0], _x2 = _s * _cols[_c][_s < 0 ? 0 : 1], _y1 = _rows[_r][0], _y2 = _rows[_r][1];
                if (_c == 1 && _r == (_s < 0 ? 1 : 2)) { square(_b, _x1, _y1, _x2, _y2, _s < 0); continue; }
                if (_r == 1 || _r == 2)
                {
                    var _cut = lerp(_y1, _y2, random_range(0.42, 0.58)), _lane = random_range(1.3, 1.6);
                    block(_b, _x1, _y1, _x2, _cut - _lane);
                    block(_b, _x1, _cut + _lane, _x2, _y2);
                }
                else block(_b, _x1, _y1, _x2, _y2);
            }
            for (var _y = -38; _y < 40; _y += 9.5) { lamp(_b, _s * 27.5, _y); lamp(_b, _s * 44.5, _y + 4); }
        }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };

    /// A square with trees, and a church or a fountain
    static square = function(_b, _x1, _y1, _x2, _y2, _church)
    {
        var _mx = (_x1 + _x2) / 2, _my = (_y1 + _y2) / 2;
        for (var _i = 0; _i < 4; _i++) tree(_b, _i & 1 ? _x1 + 1.5 : _x2 - 1.5, _i & 2 ? _y1 + 2 : _y2 - 2);
        lamp(_b, _x1 + 1.5, _my); lamp(_b, _x2 - 1.5, _my);
        if (_church)
        {
            house(_b, _mx - 3, _my - 2, _mx + 3, _my + 6);
            town_box(_b, _mx - 2, _my - 6, 0, _mx + 2, _my - 2, 17, #a99c88);
            for (var _i = 0; _i < 4; _i++)
            {
                var _a = 45 + _i * 90, _c = _a + 90, _q = 3.1;
                town_quad(_b, [_mx + lengthdir_x(_q, _c), _my - 4 + lengthdir_y(_q, _c), 17, _mx + lengthdir_x(_q, _a), _my - 4 + lengthdir_y(_q, _a), 17, _mx, _my - 4, 26, _mx, _my - 4, 26], #3f4c58, 0, 2);
            }
            var _z = 13;
            town_quad(_b, [_mx - 0.6, _my - 6.03, _z, _mx + 0.6, _my - 6.03, _z, _mx + 0.6, _my - 6.03, _z + 2.4, _mx - 0.6, _my - 6.03, _z + 2.4], #ffc45e, 0.9, 5);
            town_quad(_b, [_mx + 2.03, _my - 4.6, _z, _mx + 2.03, _my - 3.4, _z, _mx + 2.03, _my - 3.4, _z + 2.4, _mx + 2.03, _my - 4.6, _z + 2.4], #ffc45e, 0.9, 5);
            town_quad(_b, [_mx - 2.03, _my - 3.4, _z, _mx - 2.03, _my - 4.6, _z, _mx - 2.03, _my - 4.6, _z + 2.4, _mx - 2.03, _my - 3.4, _z + 2.4], #ffc45e, 0.9, 5);
            high(_mx - 2, _my - 6, _mx + 2, _my - 2, 19);
            recast_geom_add_box(geom, _mx - 2, _my - 6, 0, _mx + 2, _my - 2, 17, 0);
        }
        else
        {
            for (var _k = 0; _k < 3; _k++)
            {
                var _r = [2.6, 1.3, 0.4][_k], _z = [0.6, 1.4, 2.4][_k];
                for (var _i = 0; _i < 12; _i++)
                {
                    var _a = _i * 30, _c = _a + 30, _ax = _mx + lengthdir_x(_r, _a), _ay = _my + lengthdir_y(_r, _a), _cx = _mx + lengthdir_x(_r, _c), _cy = _my + lengthdir_y(_r, _c);
                    town_quad(_b, [_cx, _cy, 0, _ax, _ay, 0, _ax, _ay, _z, _cx, _cy, _z], #9a948a, 0, 0);
                    town_quad(_b, [_cx, _cy, _z - 0.1, _ax, _ay, _z - 0.1, _mx, _my, _z - 0.1, _mx, _my, _z - 0.1], #24506e, 0, 0);
                }
            }
            recast_geom_add_box(geom, _mx - 2.5, _my - 2.5, 0, _mx + 2.5, _my + 2.5, 2, 0);
            array_push(lamps, [_mx, _my, 5, #3aa0ff]);
        }
    };

    static lamp = function(_b, _x, _y)
    {
        town_box(_b, _x - 0.06, _y - 0.06, 0, _x + 0.06, _y + 0.06, 2.9, #23262c);
        for (var _i = 0; _i < 4; _i++)
        {
            var _a = 45 + _i * 90, _c = _a + 90, _q = 0.26;
            town_quad(_b, [_x + lengthdir_x(_q, _c), _y + lengthdir_y(_q, _c), 2.9, _x + lengthdir_x(_q, _a), _y + lengthdir_y(_q, _a), 2.9, _x + lengthdir_x(_q, _a), _y + lengthdir_y(_q, _a), 3.4, _x + lengthdir_x(_q, _c), _y + lengthdir_y(_q, _c), 3.4], #ffd08a, 1.6, 5);
        }
        array_push(lamps, [_x, _y, 4.6, #ff9a45]);
    };

    /// Shadows of the moon (red: how high they reach) and how high the town is around a place (green)
    static shades = function()
    {
        var _w = 480, _h = 360, _shade = array_create(_w * _h, -100), _out = buffer_create(_w * _h * 4, buffer_fixed, 1);
        var _way = sign(moon[0]), _shift = moon[1] / abs(moon[0]), _drop = 0.25 * moon[2] / abs(moon[0]);
        for (var _k = 1; _k < _w; _k++)
        {
            var _x = _way > 0 ? _w - 1 - _k : _k, _q = _x + _way;
            for (var _y = 0; _y < _h; _y++)
            {
                var _from = _y + _shift, _j = floor(_from), _t = _from - _j;
                if (_j < 0 || _j >= _h - 1) continue;
                var _p = _j * _w + _q;
                _shade[_y * _w + _x] = max(lerp(heights[_p], heights[_p + _w], _t), lerp(_shade[_p], _shade[_p + _w], _t)) - _drop;
            }
        }
        // the mean height around, first along x, then along y
        var _r = 10, _a = array_create(_w * _h), _c = array_create(_w * _h);
        for (var _y = 0; _y < _h; _y++)
        {
            var _sum = 0;
            for (var _x = -_r; _x < _w; _x++)
            {
                if (_x + _r < _w) _sum += heights[_y * _w + _x + _r];
                if (_x - _r - 1 >= 0) _sum -= heights[_y * _w + _x - _r - 1];
                if (_x >= 0) _a[_y * _w + _x] = _sum / (2 * _r + 1);
            }
        }
        for (var _x = 0; _x < _w; _x++)
        {
            var _sum = 0;
            for (var _y = -_r; _y < _h; _y++)
            {
                if (_y + _r < _h) _sum += _a[(_y + _r) * _w + _x];
                if (_y - _r - 1 >= 0) _sum -= _a[(_y - _r - 1) * _w + _x];
                if (_y >= 0) _c[_y * _w + _x] = _sum / (2 * _r + 1);
            }
        }
        for (var _i = 0; _i < _w * _h; _i++)
        {
            buffer_write(_out, buffer_u8, clamp((_shade[_i] + 4) * 8, 0, 255));
            buffer_write(_out, buffer_u8, clamp(_c[_i] * 8, 0, 255));
            buffer_write(_out, buffer_u16, 65280);
        }
        return _out;
    };

    /// Fifty people in one vertex buffer. Red of the colour: which one; green: cloth, skin or lantern
    static folk = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, format);
        for (var _n = 0; _n < TOWN_BATCH; _n++)
        {
            // rings: height, radius, part
            var _rings = [[0.05, 0.36, 0], [0.9, 0.25, 0], [1.35, 0.23, 0], [1.42, 0.08, 1], [1.5, 0.16, 1], [1.68, 0.17, 1], [1.8, 0.02, 1]];
            for (var _r = 0; _r < 6; _r++) ring(_b, 0, 0, _rings[_r], _rings[_r + 1], _n);
            var _l = [[0.92, 0.02, 2], [1.0, 0.13, 2], [1.2, 0.13, 2], [1.28, 0.02, 2]];
            for (var _r = 0; _r < 3; _r++) ring(_b, 0.5, 0.2, _l[_r], _l[_r + 1], _n);
        }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };
    static ring = function(_b, _x, _y, _low, _up, _n)
    {
        var _colour = make_colour_rgb(_n, _low[2] * 100, 0);
        for (var _i = 0; _i < 7; _i++)
        {
            var _a = _i * 360 / 7, _c = _a + 360 / 7;
            var _ax = dcos(_a), _ay = dsin(_a), _cx = dcos(_c), _cy = dsin(_c);
            town_vertex(_b, _x + _ax * _low[1], _y + _ay * _low[1], _low[0], _ax, _ay, 0.2, _colour, 0, 0);
            town_vertex(_b, _x + _cx * _low[1], _y + _cy * _low[1], _low[0], _cx, _cy, 0.2, _colour, 0, 0);
            town_vertex(_b, _x + _cx * _up[1], _y + _cy * _up[1], _up[0], _cx, _cy, 0.4, _colour, 0, 0);
            town_vertex(_b, _x + _ax * _low[1], _y + _ay * _low[1], _low[0], _ax, _ay, 0.2, _colour, 0, 0);
            town_vertex(_b, _x + _cx * _up[1], _y + _cy * _up[1], _up[0], _cx, _cy, 0.4, _colour, 0, 0);
            town_vertex(_b, _x + _ax * _up[1], _y + _ay * _up[1], _up[0], _ax, _ay, 0.4, _colour, 0, 0);
        }
    };
    /// A closed gate: posts and bars
    static gate = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, format);
        for (var _y = -4; _y <= 4; _y += 0.5) town_box(_b, -0.08, _y - 0.08, 0, 0.08, _y + 0.08, 2.5, #2a2320);
        town_box(_b, -0.12, -4, 2.2, 0.12, 4, 2.4, #2a2320); town_box(_b, -0.12, -4, 0.6, 0.12, 4, 0.8, #2a2320);
        for (var _y = -3; _y <= 3; _y += 2) town_box(_b, -0.2, _y - 0.2, 2.45, 0.2, _y + 0.2, 2.8, #ff2a1a, 6, 6);
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };

    /// A place in the streets of one side of the river
    static place = function(_side)
    {
        if (random(1) < 0.55) return [_side * random_range(10, 58), choose(-26, 0, 0, 26) + random_range(-1.8, 1.8)];
        return [_side * (choose(9.7, 27.5, 44.5) + random_range(-1, 1)), random_range(-40, 40)];
    };
    static send = function(_i, _side)
    {
        var _p = place(_side);
        goals[_i] = _p;
        recast_crowd_set_target(crowd, _i, _p[0], _p[1], 0);
    };
    static toggle = function(_i)
    {
        var _b = bridges[_i];
        _b.open = !_b.open;
        if (_b.open) { recast_obstacle_remove(nav, _b.gate); _b.gate = 0; }
        else _b.gate = recast_obstacle_add_box(nav, -0.6, _b.y - _b.half - 0.5, -0.5, 0.6, _b.y + _b.half + 0.5, 3);
    };

    /// The thief runs to the corner that the guards are farthest from; each guard runs to where the thief will be soon
    static hunt = function()
    {
        var _x = buffer_peek(agents, 0, buffer_f32), _y = buffer_peek(agents, 4, buffer_f32), _vx = buffer_peek(agents, 12, buffer_f32), _vy = buffer_peek(agents, 16, buffer_f32);
        if (ticks mod 40 == 0 || point_distance(_x, _y, goals[0][0], goals[0][1]) < 3)
        {
            var _best = -infinity, _to = goals[0];
            for (var _k = 0; _k < 24; _k++)
            {
                var _p = place(_k & 1 ? 1 : -1), _near = 60, _far = point_distance(_x, _y, _p[0], _p[1]);
                if (_far < 12) continue;
                for (var _i = 1; _i < people; _i++)
                {
                    var _gx = buffer_peek(agents, _i * 32, buffer_f32), _gy = buffer_peek(agents, _i * 32 + 4, buffer_f32);
                    _near = min(_near, point_distance(_gx, _gy, _p[0], _p[1]), 1.6 * point_distance(_gx, _gy, lerp(_x, _p[0], 0.3), lerp(_y, _p[1], 0.3)));
                }
                var _score = _near - _far * 0.15 + 6 * dot_product(_vx, _vy, _p[0] - _x, _p[1] - _y) / max(1, _far * 5);
                if (_score > _best) { _best = _score; _to = _p; }
            }
            goals[0] = _to;
            recast_crowd_set_target(crowd, 0, _to[0], _to[1], 0);
        }
        for (var _i = 1 + ticks mod 10; _i < people; _i += 10)
        {
            var _gx = buffer_peek(agents, _i * 32, buffer_f32), _gy = buffer_peek(agents, _i * 32 + 4, buffer_f32), _d = point_distance(_gx, _gy, _x, _y), _ahead = min(_d / 6, 2.5) * (_i mod 3) * 0.5;
            goals[_i] = [clamp(_x + _vx * _ahead, -58, 58), clamp(_y + _vy * _ahead, -43, 43)];
            recast_crowd_set_target(crowd, _i, goals[_i][0], goals[_i][1], 0);
            if (_d < 1.3) caught++;
        }
        ticks++;
    };

    static walk = function(_dt)
    {
        if (chase) hunt();
        for (var _i = 0; _i < 8; _i++) if (recast_navmesh_update(nav, _dt) == 1) break;
        var _start = get_timer();
        recast_crowd_update(crowd, _dt);
        update_ms = lerp(update_ms, (get_timer() - _start) / 1000, 0.05);
        recast_crowd_read_agents(crowd, agents, 0);
        for (var _i = 0; _i < people; _i++)
        {
            var _o = _i * 32, _x = buffer_peek(agents, _o, buffer_f32), _y = buffer_peek(agents, _o + 4, buffer_f32), _vx = buffer_peek(agents, _o + 12, buffer_f32), _vy = buffer_peek(agents, _o + 16, buffer_f32);
            if (_vx * _vx + _vy * _vy > 0.2) angles[_i] -= angle_difference(angles[_i], darctan2(_vy, _vx)) * min(1, _dt * 9);
            var _g = goals[_i];
            if (!chase && point_distance(_x, _y, _g[0], _g[1]) < 3.5) { crossed++; send(_i, -sign(_g[0])); }
            var _group = groups[_i div TOWN_BATCH], _k = (_i mod TOWN_BATCH) * 4;
            _group[@ _k] = _x;
            _group[@ _k + 1] = _y;
            _group[@ _k + 2] = degtorad(angles[_i]);
            _group[@ _k + 3] = (chase ? (_i == 0 ? 2 : 1) : (_i & 1)) + (_i * 0.618034 mod 1) * 0.98;
        }
    };

    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05);
        time += _dt;
        walk(_dt);
        for (var _i = 0; _i < 3; _i++) bridges[_i].up = clamp(bridges[_i].up + (bridges[_i].open ? -_dt : _dt) * 2.5, 0, 1);
    };

    /// How many are on a bridge now
    static apart = function()
    {
        var _n = 0;
        for (var _i = 0; _i < people; _i++) _n += abs(buffer_peek(agents, _i * 32, buffer_f32)) < 7;
        return _n;
    };

    static canvas = function(_i, _w, _h)
    {
        if (surface_exists(surfaces[_i]) && surface_get_width(surfaces[_i]) != _w) surface_free(surfaces[_i]);
        if (!surface_exists(surfaces[_i]))
        {
            surfaces[_i] = surface_create(_w, _h, _i < 2 && surface_format_is_supported(surface_rgba16float) ? surface_rgba16float : surface_rgba8unorm);
            if (_i == 5) buffer_set_surface(shade, surfaces[5], 0);
            else { surface_set_target(surfaces[_i]); draw_clear(c_black); surface_reset_target(); }
        }
        return surfaces[_i];
    };

    static bind = function(_shader, _name, _surface)
    {
        var _s = shader_get_sampler_index(_shader, _name);
        texture_set_stage(_s, surface_get_texture(_surface));
        gpu_set_texfilter_ext(_s, true);
        gpu_set_texrepeat_ext(_s, false);
    };

    static light = function(_shader)
    {
        shader_set(_shader);
        bind(_shader, "u_lamps", surfaces[0]);
        bind(_shader, "u_trails", surfaces[1]);
        bind(_shader, "u_shade", surfaces[5]);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_eye"), eye[0], eye[1], eye[2]);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_area"), TOWN_X, TOWN_Y, 0.5 / TOWN_X, 0.5 / TOWN_Y);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_moon"), moon[0], moon[1], moon[2]);
        shader_set_uniform_f(shader_get_uniform(_shader, "u_time"), time);
    };

    /// Draws the town from _eye towards _to into a picture of _w x _h, and shows it
    static draw = function(_eye, _to, _fov, _w, _h, _show_w, _show_h)
    {
        eye = _eye;
        var _lw = TOWN_X * 2 * TOWN_DOTS, _lh = TOWN_Y * 2 * TOWN_DOTS;
        canvas(0, _lw, _lh); canvas(1, _lw, _lh); canvas(5, 480, 360);
        draw_set_circle_precision(24);
        // light on the ground, seen from above: lamps and lanterns
        surface_set_target(surfaces[0]);
        draw_clear(c_black);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < array_length(lamps); _i++)
        {
            var _l = lamps[_i];
            draw_circle_colour((_l[0] + TOWN_X) * TOWN_DOTS, (_l[1] + TOWN_Y) * TOWN_DOTS, _l[2] * TOWN_DOTS, merge_colour(c_black, _l[3], 0.62), c_black, false);
        }
        for (var _i = 0; _i < 3; _i++) if (bridges[_i].up > 0) draw_circle_colour(TOWN_X * TOWN_DOTS, (bridges[_i].y + TOWN_Y) * TOWN_DOTS, 8 * TOWN_DOTS, merge_colour(c_black, #ff2010, bridges[_i].up * 0.7), c_black, false);
        for (var _i = 0; _i < people; _i++)
        {
            var _o = _i * 32, _x = (buffer_peek(agents, _o, buffer_f32) + TOWN_X) * TOWN_DOTS, _y = (buffer_peek(agents, _o + 4, buffer_f32) + TOWN_Y) * TOWN_DOTS;
            if (!chase) { draw_circle_colour(_x, _y, 3.0 * TOWN_DOTS, _i & 1 ? #0c2430 : #301c0a, c_black, false); continue; }
            draw_circle_colour(_x, _y, (_i == 0 ? 4.5 : 2.5) * TOWN_DOTS, _i == 0 ? #8a5a14 : #183048, c_black, false);
            if (_i == 0) continue;
            // a torch throws its light forwards
            var _a = angles[_i], _l = 11 * TOWN_DOTS;
            draw_primitive_begin(pr_trianglefan);
            draw_vertex_colour(_x, _y, #9fb4c8, 1);
            for (var _k = -4; _k <= 4; _k++) draw_vertex_colour(_x + dcos(_a + _k * 4.5) * _l, _y + dsin(_a + _k * 4.5) * _l, c_black, 1);
            draw_primitive_end();
        }
        surface_reset_target();
        // where the lanterns have been
        surface_set_target(surfaces[1]);
        gpu_set_blendmode_ext_sepalpha(bm_zero, bm_inv_src_colour, bm_zero, bm_one);
        draw_rectangle_colour(0, 0, _lw, _lh, #050505, #050505, #050505, #050505, false);
        gpu_set_blendmode(bm_subtract);
        draw_rectangle_colour(0, 0, _lw, _lh, #010101, #010101, #010101, #010101, false);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < people; _i++)
        {
            var _o = _i * 32, _x = (buffer_peek(agents, _o, buffer_f32) + TOWN_X) * TOWN_DOTS, _y = (buffer_peek(agents, _o + 4, buffer_f32) + TOWN_Y) * TOWN_DOTS;
            draw_circle_colour(_x, _y, chase && _i == 0 ? 7 : 3, chase ? (_i == 0 ? #6a4410 : #02080c) : (_i & 1 ? #04121a : #1a0e04), c_black, false);
        }
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        // the picture
        surface_set_target(canvas(2, _w, _h));
        draw_clear_alpha(#0a1024, 1);
        var _old = [matrix_get(matrix_view), matrix_get(matrix_projection)];
        var _up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1; // Direct3D and OpenGL draw surfaces the other way round
        matrix_set(matrix_view, matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(_up * _fov, _up * _w / _h, 0.5, 900));
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_blendenable(false);
        gpu_set_cullmode(cull_noculling);
        light(shd_rc_town);
        vertex_submit(buildings, pr_trianglelist, -1);
        for (var _i = 0; _i < 3; _i++) if (bridges[_i].up > 0)
        {
            matrix_set(matrix_world, matrix_build(0, bridges[_i].y, -2.9 + 2.9 * bridges[_i].up, 0, 0, 0, 1, bridges[_i].half / 4, 1));
            vertex_submit(gates, pr_trianglelist, -1);
        }
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        light(shd_rc_folk);
        var _u = shader_get_uniform(shd_rc_folk, "u_people");
        for (var _i = 0; _i < array_length(groups); _i++)
        {
            shader_set_uniform_f_array(_u, groups[_i]);
            vertex_submit(persons, pr_trianglelist, -1);
        }
        shader_reset();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        surface_reset_target();
        // what shines glows
        var _step = shader_get_uniform(shd_rc_glow, "u_step"), _gw = _w div 4, _gh = _h div 4;
        gpu_set_texfilter(true);
        for (var _i = 0; _i < 2; _i++)
        {
            surface_set_target(canvas(3 + _i, _gw, _gh));
            shader_set(shd_rc_glow);
            shader_set_uniform_f(_step, _i ? 0 : 1 / _gw, _i ? 1 / _gh : 0, _i ? 0 : 1);
            draw_surface_stretched(_i ? surfaces[3] : surfaces[2], 0, 0, _gw, _gh);
            shader_reset();
            surface_reset_target();
        }
        draw_surface_stretched(surfaces[2], 0, 0, _show_w, _show_h);
        gpu_set_blendenable(true);
        gpu_set_blendmode(bm_add);
        draw_surface_stretched_ext(surfaces[4], 0, 0, _show_w, _show_h, c_white, 0.75);
        gpu_set_blendmode(bm_normal);
        gpu_set_texfilter(false);
        draw_set_circle_precision(24);
    };

    static clean = function()
    {
        recast_crowd_destroy(crowd); recast_navmesh_destroy(nav); recast_geom_destroy(geom);
        vertex_delete_buffer(buildings); vertex_delete_buffer(persons); vertex_delete_buffer(gates); vertex_format_delete(format);
        buffer_delete(shade); buffer_delete(agents);
        for (var _i = 0; _i < 6; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };

    // the town, its navmesh and its people. After every static function: GameMaker makes those in the order of the text
    var _t = get_timer();
    buildings = build();
    persons = folk();
    gates = gate();
    shade = shades();
    town_ms = (get_timer() - _t) / 1000;
    var _c = new RecastConfig();
    _c.axes = RecastAxes.ZUp;
    _c.agent_radius = 0.45;
    _c.agent_height = 1.8;
    _c.agent_max_climb = 0.3;
    _c.cell_size = 0.2;
    _c.cell_height = 0.1;
    _c.obstacles = true;
    _c.tile_size = 48;
    _c.max_obstacles = 16;
    _t = get_timer();
    nav = recast_navmesh_build(geom, _c);
    if (nav <= 0) show_debug_message("[GMRecast demo] " + recast_last_error());
    build_ms = (get_timer() - _t) / 1000;
    rc_check(nav, "navmesh_build");
    crowd = rc_check(recast_crowd_create(nav, people, 0.6), "crowd_create");
    show_debug_message($"[GMRecast demo] town {nav} {crowd} {recast_last_error()} {build_ms} ms, town {town_ms} ms");
    agents = buffer_create(people * 32, buffer_fixed, 1);
    angles = array_create(people, 0);
    goals = array_create(people);
    groups = [];
    for (var _i = 0; _i < people; _i += TOWN_BATCH) array_push(groups, array_create(TOWN_BATCH * 4, 9999)); // who is not in the crowd stands far outside the picture

    var _p = new RecastAgentParams();
    _p.radius = 0.4;
    _p.height = 1.8;
    _p.max_acceleration = 14;
    _p.separation = true;
    _p.separation_weight = 1.2;
    _p.avoidance_quality = 1;
    for (var _i = 0; _i < people; _i++)
    {
        var _side = _i & 1 ? 1 : -1, _at = place(random(1) < 0.8 ? _side : -_side);
        _p.max_speed = chase ? (_i == 0 ? 7.4 : random_range(5.4, 6.9)) : random_range(2.8, 4.2);
        if (chase) { _at = _i == 0 ? [-9.7, -12] : place(_side); 
            // most guards begin behind the thief, the others far away
            if (_i > 0) for (var _try = 0; _try < 60; _try++)
            {
                var _far = point_distance(_at[0], _at[1], -9.7, -12);
                if (_i mod 5 == 0 ? _far > 40 : (_at[0] < 0 && _far > 8 && _far < 30 && _at[1] < -12)) break;
                _at = place(_i mod 5 == 0 ? _side : -1);
            }
        }
        recast_crowd_add_agent(crowd, _at[0], _at[1], 0, _p);
        send(_i, -_side);
    }
    random_set_seed(_seed);
}
