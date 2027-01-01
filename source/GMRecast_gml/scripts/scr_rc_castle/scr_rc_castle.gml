// The page "Castle": a town on terraces behind a river, three bridges, and hundreds of people on their way. Break the wooden bridge and
// everyone on the way to it finds another one. Drop a crate and the navmesh has a hole there. M shows the navmesh.
// Takes of the film: "bridge", "mesh", "crates"

function CastleScene(_film = "") constructor
{
    film = _film;
    title = "Castle";
    help = "Click: drop a crate   B: break or mend the wooden bridge   M: the navmesh   Right button, wheel: camera";
    seconds = film == "bridge" ? 11 : 10;
    fov = 46;
    var _seed = random_get_seed();
    random_set_seed(12);
    stage = new DayStage();
    stage.sun_way = 236; stage.sun_up = 35;
    stage.middle = [12, 0, 0]; stage.reach = 78;
    people = stage.small ? 150 : 450;
    geom = recast_geom_create();
    recast_geom_set_axes(geom, RecastAxes.ZUp);
    update_ms = 0;
    rerouted = 0;
    broken = false;
    falls = -1;          // seconds since the bridge broke
    show_mesh = false;
    crates = [];
    fired = 0;

    /// Is a place free of houses? They are kept in `taken`
    taken = [];
    static free = function(_x1, _y1, _x2, _y2)
    {
        for (var _i = 0; _i < array_length(taken); _i++) { var _t = taken[_i]; if (_x1 < _t[2] && _x2 > _t[0] && _y1 < _t[3] && _y2 > _t[1]) return false; }
        return true;
    };
    static house = function(_b, _x1, _y1, _x2, _y2, _z, _h)
    {
        static _walls = [ #e6d9bd, #dcc49a, #e9e3d3, #d6b58c, #cfd2c8, #e3c9a8];
        static _roofs = [ #a8503a, #b4623f, #96463a, #a8503a, #6c5a58];
        day_house(_b, geom, _x1, _y1, _x2, _y2, _z, _h, _walls[irandom(5)], _roofs[irandom(4)]);
        array_push(taken, [_x1, _y1, _x2, _y2]);
    };
    /// Steps up along x from _x1 to _x2 (or back), between two heights
    static stairs = function(_b, _x1, _x2, _y1, _y2, _z1, _z2)
    {
        var _n = round((_z2 - _z1) / 0.3), _d = (_x2 - _x1) / _n;
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = _x1 + _i * _d, _z = _z1 + (_i + 1) * (_z2 - _z1) / _n;
            town_box(_b, min(_a, _x2), _y1, _z1, max(_a, _x2), _y2, _z, merge_colour(#b3a68f, #c6baa2, _i & 1), 0, 1);
            recast_geom_add_box(geom, min(_a, _x2), _y1, _z1 - 0.5, max(_a, _x2), _y2, _z, RC_AREA_GROUND);
        }
        for (var _s = 0; _s < 2; _s++)
        {
            var _y = _s ? _y2 : _y1, _f = _s ? 0.5 : -0.5;
            town_box(_b, min(_x1, _x2), min(_y, _y + _f), _z1, max(_x1, _x2), max(_y, _y + _f), _z2 + 0.25, #9c917e, 10, 0);
            recast_geom_add_box(geom, min(_x1, _x2), min(_y, _y + _f), _z1 - 0.5, max(_x1, _x2), max(_y, _y + _f), _z2 + 1.4, 0);
        }
    };
    /// A raised square with walls of stone and battlements, open where the stairs are: _gaps are pairs of y on its west side
    static terrace = function(_b, _x1, _y1, _x2, _y2, _z1, _z2, _gaps)
    {
        town_box(_b, _x1, _y1, _z1 - 0.5, _x2, _y2, _z2, #a89c86, 10, 1);
        recast_geom_add_box(geom, _x1, _y1, _z1 - 0.5, _x2, _y2, _z2, RC_AREA_GROUND);
        edge(_b, _x1, _y1, _x2, _y1, _z2); edge(_b, _x1, _y2, _x2, _y2, _z2); edge(_b, _x2, _y1, _x2, _y2, _z2);
        var _from = _y1;
        for (var _i = 0; _i < array_length(_gaps); _i += 2) { edge(_b, _x1, _from, _x1, _gaps[_i], _z2); _from = _gaps[_i + 1]; }
        edge(_b, _x1, _from, _x1, _y2, _z2);
    };
    static edge = function(_b, _x1, _y1, _x2, _y2, _z)
    {
        var _w = 0.3, _long = max(_x2 - _x1, _y2 - _y1), _along = _x2 - _x1 > _y2 - _y1, _n = floor(_long / 1.5);
        town_box(_b, _x1 - _w, _y1 - _w, _z - 0.1, _x2 + _w, _y2 + _w, _z + 0.75, #b5aa94, 10, 0);
        for (var _i = 0; _i < _n; _i++) { var _p = (_i + 0.5) * _long / _n, _x = _along ? _x1 + _p : _x1, _y = _along ? _y1 : _y1 + _p; town_box(_b, _x - (_along ? 0.45 : _w), _y - (_along ? _w : 0.45), _z + 0.7, _x + (_along ? 0.45 : _w), _y + (_along ? _w : 0.45), _z + 1.25, #b5aa94, 10, 0); }
        recast_geom_add_box(geom, _x1 - _w, _y1 - _w, _z - 0.4, _x2 + _w, _y2 + _w, _z + 1.6, 0);
    };
    static tower = function(_b, _x, _y, _z, _r, _h, _roof)
    {
        day_lathe(_b, _x, _y, [[_z - 1, _r * 1.12], [_z + 1.5, _r], [_z + _h, _r * 0.96], [_z + _h + 0.4, _r * 1.2], [_z + _h + 1.6, _r * 1.2], [_z + _h + 1.6, _r * 1.02]], 14, #b9ae98, 10);
        day_lathe(_b, _x, _y, [[_z + _h + 1.5, _r * 1.32], [_z + _h + 1.5 + _r * 2.5, 0.05]], 14, _roof, 2);
        town_box(_b, _x - 0.05, _y - 0.05, _z + _h + _r * 2.4, _x + 0.05, _y + 0.05, _z + _h + _r * 2.4 + 3, #40352c);
        town_quad(_b, [_x, _y, _z + _h + _r * 2.4 + 1.9, _x + 2.0, _y + 0.5, _z + _h + _r * 2.4 + 2.0, _x + 2.0, _y + 0.5, _z + _h + _r * 2.4 + 2.8, _x, _y, _z + _h + _r * 2.4 + 2.9], #c8322a, 0, 0);
        for (var _i = 0; _i < 6; _i++) { var _a = _i * 60 + 20, _q = _r * 1.0, _zz = _z + 3 + (_i mod 3) * _h * 0.25; town_quad(_b, [_x + lengthdir_x(_q, _a + 7), _y + lengthdir_y(_q, _a + 7), _zz, _x + lengthdir_x(_q, _a - 7), _y + lengthdir_y(_q, _a - 7), _zz, _x + lengthdir_x(_q, _a - 7), _y + lengthdir_y(_q, _a - 7), _zz + 1.5, _x + lengthdir_x(_q, _a + 7), _y + lengthdir_y(_q, _a + 7), _zz + 1.5], #20262e, 0, 0); }
        recast_geom_add_box(geom, _x - _r, _y - _r, _z - 0.5, _x + _r, _y + _r, _z + _h, 0);
    };
    /// A wall of rock down to the river. _s: -1 on the west side
    static cliff = function(_b, _s)
    {
        var _n = 220, _rows = 7, _p = [];
        for (var _r = 0; _r <= _rows; _r++) for (var _i = 0; _i <= _n; _i++)
        {
            var _y = -330 + _i * 3, _k = _r / _rows, _in = _r == 0 ? 0 : (2.6 * _k + random_range(-0.6, 0.6) * (0.4 + _k) + 1.2 * sin(_y * 0.21 + _r));
            _p[_r * (_n + 1) + _i] = [_s * (13 - _in), _y, -17 * _k + (_r == 0 ? 0.02 : random_range(-0.5, 0.5))];
        }
        for (var _r = 0; _r < _rows; _r++) for (var _i = 0; _i < _n; _i++)
        {
            var _a = _p[_r * (_n + 1) + _i], _c = _p[_r * (_n + 1) + _i + 1], _d = _p[(_r + 1) * (_n + 1) + _i], _e = _p[(_r + 1) * (_n + 1) + _i + 1], _t = merge_colour(#94826a, #6d6258, _r / _rows);
            if (_s < 0) town_quad(_b, [_d[0], _d[1], _d[2], _e[0], _e[1], _e[2], _c[0], _c[1], _c[2], _a[0], _a[1], _a[2]], _t, 0, 7);
            else town_quad(_b, [_e[0], _e[1], _e[2], _d[0], _d[1], _d[2], _a[0], _a[1], _a[2], _c[0], _c[1], _c[2]], _t, 0, 7);
        }
    };
    static build = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, stage.format);
        // the two banks, and the country around
        town_quad(_b, [-360, -360, 0, -13, -360, 0, -13, 360, 0, -360, 360, 0], #6f9a44, 0, 4);
        town_quad(_b, [13, -360, 0, 360, -360, 0, 360, 360, 0, 13, 360, 0], #6f9a44, 0, 4);
        cliff(_b, -1); cliff(_b, 1);
        town_quad(_b, [-14, -360, -16, 14, -360, -16, 14, 360, -16, -14, 360, -16], #1d4a55, 1, 3);
        day_hills(_b, 230, #5d8a42, #7c95a0);
        recast_geom_add_box(geom, -78, -52, -1, -13, 52, 0, RC_AREA_GROUND);
        recast_geom_add_box(geom, 13, -52, -1, 72, 52, 0, RC_AREA_GROUND);
        // paths and streets
        for (var _i = 0; _i < 3; _i++)
        {
            var _y = [-30, 0, 30][_i], _w = [2.8, 3.4, 2.8][_i];
            for (var _x = -78; _x < -13; _x += 2) { var _o = 1.4 * sin(_x * 0.13 + _i * 2) * clamp((-13 - _x) / 12, 0, 1), _o2 = 1.4 * sin((_x + 2) * 0.13 + _i * 2) * clamp((-15 - _x) / 12, 0, 1); town_quad(_b, [_x, _y + _o - _w, 0.03, _x + 2, _y + _o2 - _w, 0.03, _x + 2, _y + _o2 + _w, 0.03, _x, _y + _o + _w, 0.03], #b49a70, 0, 8); }
        }
        town_quad(_b, [13, -50, 0.03, 72, -50, 0.03, 72, 50, 0.03, 13, 50, 0.03], #a59a86, 0, 1);
        // parapets along the river, open at the bridges
        for (var _s = -1; _s <= 1; _s += 2)
        {
            var _e = [-52, -33.2, -26.8, -3.7, 3.7, 26.8, 33.2, 52];
            for (var _i = 0; _i < 8; _i += 2)
            {
                if (_s > 0) town_box(_b, 13, _e[_i], -0.2, 13.5, _e[_i + 1], 0.95, #b5aa94, 10, 0);
                else for (var _y = _e[_i] + 0.5; _y < _e[_i + 1]; _y += 2.4) { town_box(_b, -13.7, _y - 0.1, 0, -13.5, _y + 0.1, 1.1, #6b513a, 6, 6); if (_y + 2.4 < _e[_i + 1]) { town_box(_b, -13.66, _y, 0.85, -13.56, _y + 2.4, 0.97, #7a5e43, 6, 6); town_box(_b, -13.66, _y, 0.45, -13.56, _y + 2.4, 0.55, #7a5e43, 6, 6); } }
                recast_geom_add_box(geom, _s * 13.3 - 0.4, _e[_i], -0.5, _s * 13.3 + 0.4, _e[_i + 1], 1.5, 0);
            }
        }
        // two bridges of stone
        for (var _i = -1; _i <= 1; _i += 2)
        {
            var _y = 30 * _i, _w = 3;
            town_box(_b, -13.5, _y - _w - 0.4, -1.1, 13.5, _y + _w + 0.4, 0.04, #b0a48d, 10, 1);
            recast_geom_add_box(geom, -13.6, _y - _w, -1, 13.6, _y + _w, 0.04, RC_AREA_GROUND);
            for (var _s = -1; _s <= 1; _s += 2) { var _q = _y + _s * (_w + 0.15); town_box(_b, -13.5, _q - 0.25, 0, 13.5, _q + 0.25, 0.95, #bcb19b, 10, 0); recast_geom_add_box(geom, -13.6, _q - 0.25, -0.5, 13.6, _q + 0.25, 1.5, 0); }
            // two arches on a pillar in the river
            town_box(_b, -1.6, _y - _w - 0.2, -17, 1.6, _y + _w + 0.2, -1, #a09480, 10, 0);
            for (var _s = -1; _s <= 1; _s += 2) for (var _k = 0; _k < 14; _k++)
            {
                var _x1 = _s * lerp(1.6, 12.6, _k / 14), _x2 = _s * lerp(1.6, 12.6, (_k + 1) / 14), _m = _s * 7.1, _z = -1 - 7.5 * (1 - sqrt(max(0, 1 - sqr(((_x1 + _x2) / 2 - _m) / 5.7))));
                town_box(_b, min(_x1, _x2), _y - _w - 0.2, _z, max(_x1, _x2), _y + _w + 0.2, -1, #a89c86, 10, 0);
            }
        }
        // the town: two terraces, stairs, the castle
        terrace(_b, 28, -34, 72, 34, 0, 3, [-20, -12, 12, 20]);
        stairs(_b, 21, 28, -20, -12, 0, 3);
        stairs(_b, 21, 28, 12, 20, 0, 3);
        terrace(_b, 48, -22, 72, 22, 3, 6, [-4.5, 4.5]);
        stairs(_b, 41, 48, -4.5, 4.5, 3, 6);
        tower(_b, 50, -20, 6, 2.6, 10, #55708a); tower(_b, 50, 20, 6, 2.6, 10, #55708a);
        tower(_b, 69, -19, 6, 3.0, 13, #55708a); tower(_b, 69, 19, 6, 3.0, 13, #55708a);
        town_box(_b, 61, -11, 5.5, 71, 11, 15, #bdb29c, 10, 1);
        recast_geom_add_box(geom, 61, -11, 5.5, 71, 11, 15, 0);
        for (var _y = -10; _y < 11; _y += 2) town_box(_b, 60.9, _y - 0.5, 15, 61.5, _y + 0.5, 15.9, #bdb29c, 10, 0);
        day_patch(_b, 2, 61, -11, 71, 11, 9.3, 12.7, 6, 9.6, 0.1, #4a3322, 6);
        for (var _y = -8; _y <= 8; _y += 4) if (abs(_y) > 1) day_patch(_b, 2, 61, -11, 71, 11, _y + 10.5, _y + 11.5, 10.6, 12.8, 0.1, #20262e, 0);
        tower(_b, 66, 0, 15, 3.2, 9, #a8503a);
        // houses
        house(_b, 30, -32.5, 38, -25.5, 3, 5.6); house(_b, 39.5, -32.5, 46, -25.5, 3, 6.4); house(_b, 48.5, -32.8, 57, -25.6, 3, 5.6); house(_b, 59.5, -32.8, 69, -25.4, 3, 6.6);
        house(_b, 30, 25.5, 37, 32.5, 3, 6.4); house(_b, 39, 25.5, 47, 32.5, 3, 5.6); house(_b, 49, 25.6, 56.5, 32.8, 3, 7.0); house(_b, 59, 25.4, 69, 32.8, 3, 5.6);
        for (var _s = -1; _s <= 1; _s += 2) for (var _i = 0; _i < 5; _i++) { var _x = 18 + _i * 11, _w = random_range(7, 8.4); var _a = _s * 38.5, _c = _s * 47.5; house(_b, _x, min(_a, _c), _x + _w, max(_a, _c) - random(1.5), 0, choose(5.6, 6.4, 8.3)); }
        house(_b, 17.5, -9, 22.5, -4.5, 0, 5.6); house(_b, 17.5, 4.5, 22.5, 9, 0, 5.6);
        // market stalls with striped roofs
        for (var _i = 0; _i < 6; _i++)
        {
            var _x = 33 + (_i mod 3) * 3.6, _y = _i < 3 ? -9.5 : 9.5, _z = 3, _c = [ #c43d30, #2f6c96, #d99a2b][_i mod 3];
            town_box(_b, _x - 1.1, _y - 0.7, _z, _x + 1.1, _y + 0.7, _z + 0.95, #8a6a4a, 6, 6);
            for (var _k = 0; _k < 4; _k++) town_box(_b, _x + ((_k & 1) ? 1.15 : -1.15) - 0.05, _y + ((_k & 2) ? 0.95 : -0.95) - 0.05, _z, _x + ((_k & 1) ? 1.15 : -1.15) + 0.05, _y + ((_k & 2) ? 0.95 : -0.95) + 0.05, _z + 2.3, #6b513a, 6, 6);
            for (var _k = 0; _k < 6; _k++) town_quad(_b, [_x - 1.4 + _k * 0.467, _y - 1.2, _z + 2.1, _x - 1.4 + (_k + 1) * 0.467, _y - 1.2, _z + 2.1, _x - 1.4 + (_k + 1) * 0.467, _y + 1.2, _z + 2.7, _x - 1.4 + _k * 0.467, _y + 1.2, _z + 2.7], (_k & 1) ? #f0e6d2 : _c, 0, 0);
            recast_geom_add_box(geom, _x - 1.2, _y - 1, _z - 0.5, _x + 1.2, _y + 1, _z + 2.5, 0);
        }
        // trees
        for (var _i = 0; _i < 420; _i++)
        {
            var _x = random_range(-150, 170), _y = random_range(-150, 150), _in = abs(_y) < 54 && _x < 74;
            if (abs(_x) < 17 || (_x > 13 && _in)) continue;
            if (_x < 0 && _in && (min(abs(_y), abs(_y - 30), abs(_y + 30)) < 6.5 || (_x > -34 && random(1) < 0.5))) continue;
            if (!free(_x - 1.5, _y - 1.5, _x + 1.5, _y + 1.5)) continue;
            array_push(taken, [_x - 1.5, _y - 1.5, _x + 1.5, _y + 1.5]);
            day_tree(_b, _x, _y, 0, random_range(1.1, 1.9));
            if (_in) recast_geom_add_box(geom, _x - 0.4, _y - 0.4, -0.5, _x + 0.4, _y + 0.4, 3, 0);
        }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };
    /// The wooden bridge: 27 pieces of it, each can fall
    static wood = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, stage.format);
        for (var _k = 0; _k < 2; _k++) town_box(_b, -0.47 + _k * 0.48, -3.5, -0.22, -0.02 + _k * 0.48, 3.5, 0.04, merge_colour(#8a6442, #a87d54, _k), 6, 6);
        for (var _s = -1; _s <= 1; _s += 2)
        {
            town_box(_b, -0.5, _s * 2.6 - 0.18, -0.62, 0.5, _s * 2.6 + 0.18, -0.2, #6b4c32, 6, 6);
            town_box(_b, -0.09, _s * 3.4 - 0.09, -0.3, 0.09, _s * 3.4 + 0.09, 1.15, #6b4c32, 6, 6);
            town_box(_b, -0.5, _s * 3.4 - 0.06, 0.92, 0.5, _s * 3.4 + 0.06, 1.06, #7d5b3d, 6, 6);
            town_box(_b, -0.5, _s * 3.4 - 0.05, 0.45, 0.5, _s * 3.4 + 0.05, 0.56, #7d5b3d, 6, 6);
        }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };
    static box = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, stage.format);
        town_box(_b, -1.1, -1.1, 0, 1.1, 1.1, 2.2, #b88a55, 6, 6);
        for (var _s = 0; _s < 4; _s++) { day_patch(_b, _s, -1.1, -1.1, 1.1, 1.1, 0, 2.2, 0, 0.25, 0.06, #7d5836, 6); day_patch(_b, _s, -1.1, -1.1, 1.1, 1.1, 0, 2.2, 1.95, 2.2, 0.06, #7d5836, 6); day_patch(_b, _s, -1.1, -1.1, 1.1, 1.1, 0, 0.25, 0, 2.2, 0.06, #7d5836, 6); day_patch(_b, _s, -1.1, -1.1, 1.1, 1.1, 1.95, 2.2, 0, 2.2, 0.06, #7d5836, 6); }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };
    static snap = function(_side)
    {
        for (var _i = 0; _i < 12; _i++)
        {
            var _x = _side < 0 ? random_range(-74, -16) : random_range(16, 68), _y = _side < 0 ? random_range(-45, 45) : choose(random_range(-34, 34), random_range(-10, 10)), _p = recast_find_nearest(nav, _x, _y, _side < 0 ? 0 : (_x > 48 && abs(_y) < 22 ? 6 : (_x > 28 && abs(_y) < 34 ? 3 : 0)), 2, 1.5, 0);
            if (_p.found) return [_p.x, _p.y, _p.z];
        }
        return [_side * 20, 0, 0];
    };
    static send = function(_i, _side)
    {
        var _p = snap(_side);
        goals[_i] = _p;
        recast_crowd_set_target(crowd, _i, _p[0], _p[1], _p[2]);
    };
    /// The wooden bridge breaks: its piece of the navmesh closes, and everyone whose way went over it gets a new way
    static snap_bridge = function()
    {
        broken = true;
        falls = 0;
        on_before = 0; // for the self-test
        gate = [recast_obstacle_add_box(nav, -1.5, -4, -0.5, 0.5, 4, 2)]; // the middle is gone: who stands on a half runs back to its bank
    };
    static mend = function()
    {
        broken = false;
        for (var _i = 0; _i < array_length(gate); _i++) recast_obstacle_remove(nav, gate[_i]);
        for (var _i = 0; _i < 27; _i++) { planks[_i].matrix = matrix_build(_i - 13, 0, 0, 0, 0, 0, 1, 1, 1); planks[_i].shown = true; loose[_i] = undefined; }
    };
    static crate = function(_x, _y, _z, _turn)
    {
        var _o = recast_obstacle_add_oriented_box(nav, _x, _y, _z + 1, 1.15, 1.15, 1.6, _turn);
        if (_o <= 0) return;
        array_push(crates, { x: _x, y: _y, z: _z, turn: _turn, high: 22, speed: 0, tilt: random_range(-25, 25), obstacle: _o, thing: stage.thing(crate_model) });
        if (array_length(crates) > 30) { var _c = crates[0]; recast_obstacle_remove(nav, _c.obstacle); _c.thing.shown = false; array_delete(crates, 0, 1); }
        changed = true;
    };

    static walk = function(_dt)
    {
        var _busy = false;
        for (var _i = 0; _i < 8; _i++) { if (recast_navmesh_update(nav, _dt) == 1) break; _busy = true; }
        if (changed && !_busy) { changed = false; if (mesh_on()) stage.read_mesh(nav); }
        var _start = get_timer();
        recast_crowd_update(crowd, _dt);
        update_ms = lerp(update_ms, (get_timer() - _start) / 1000, 0.05);
        recast_crowd_read_agents(crowd, agents, 0);
        for (var _i = 0; _i < people; _i++)
        {
            var _o = _i * 32, _x = buffer_peek(agents, _o, buffer_f32), _y = buffer_peek(agents, _o + 4, buffer_f32), _z = buffer_peek(agents, _o + 8, buffer_f32), _g = goals[_i];
            folk.put(_i, _x, _y, _z, buffer_peek(agents, _o + 12, buffer_f32), buffer_peek(agents, _o + 16, buffer_f32), _dt);
            if (point_distance(_x, _y, _g[0], _g[1]) < 2.2) send(_i, -sign(_g[0]));
        }
    };
    static mesh_on = function() { return show_mesh || film == "mesh" || film == "crates"; };
    static step = function(_dt)
    {
        stage.time += _dt;
        var _t = stage.time;
        walk(_dt);
        // the pieces fall from the middle outwards, each when nobody needs it any more
        if (broken)
        {
            falls += _dt;
            var _on = 0;
            for (var _k = 0; _k < people; _k++) _on += abs(buffer_peek(agents, _k * 32, buffer_f32)) < 13 && abs(buffer_peek(agents, _k * 32 + 4, buffer_f32)) < 4;
            if (array_length(gate) == 1 && _on == 0) array_push(gate, recast_obstacle_add_box(nav, -13, -4, -0.5, 13, 4, 2)); // empty: closed from end to end
            for (var _i = 0; _i < 27; _i++)
            {
                var _x = _i - 13, _l = loose[_i];
                if (_l == undefined)
                {
                    if (falls < 0.15 + abs(_x + 1) * 0.11) continue;
                    var _free = true;
                    // nobody on it, and nobody between it and the gap, who would have to walk over it
                    for (var _k = 0; _k < people && _free; _k++)
                    {
                        var _px = buffer_peek(agents, _k * 32, buffer_f32);
                        if (abs(buffer_peek(agents, _k * 32 + 4, buffer_f32)) < 4) _free = _x < -0.5 ? (_px < _x - 0.9 || _px > -0.5) : (_px > _x + 0.9 || _px < -0.5);
                    }
                    if (_free) loose[_i] = { z: 0, v: random_range(-1.5, 0.5), a: 0, b: 0, va: random_range(-110, 110), vb: random_range(-70, 70), y: 0, vy: random_range(-1, 1) };
                    continue;
                }
                _l.v -= 9.8 * _dt; _l.z += _l.v * _dt; _l.a += _l.va * _dt; _l.b += _l.vb * _dt; _l.y += _l.vy * _dt;
                planks[_i].matrix = matrix_build(_x, _l.y, _l.z, _l.a * 0.4, _l.b, 0, 1, 1, 1);
                if (_l.z < -18) planks[_i].shown = false;
            }
        }
        for (var _i = 0; _i < array_length(crates); _i++)
        {
            var _c = crates[_i];
            if (_c.high > 0 || _c.speed != 0)
            {
                _c.speed -= 24 * _dt; _c.high += _c.speed * _dt;
                if (_c.high <= 0) { _c.high = 0; _c.speed = _c.speed < -4 ? -_c.speed * 0.22 : 0; }
            }
            var _k = clamp(_c.high / 22, 0, 1);
            _c.thing.matrix = matrix_build(_c.x, _c.y, _c.z + _c.high, _c.tilt * _k, _c.tilt * _k, _c.turn, 1, 1, 1);
        }
        var _m = stage.mesh;
        switch (film)
        {
            case "bridge": if (_t > 0.9 && fired == 0) { fired = 1; snap_bridge(); } break;
            case "mesh":
                _m.wave = [38, 0, (_t - 0.3) * 24, 1];
                if (_t > 6.4) _m.wave = [38, 0, (_t - 6.4) * 30, -1];
                _m.areas_shine = 0.5; _m.lines_shine = 1.0;
                stage.dim = lerp(1, 0.20, day_ease(_t / 0.9) * (1 - day_ease((_t - 7.6) / 1.2)));
                break;
            case "crates":
                _m.wave = [0, 0, 999, 1]; _m.areas_shine = 0.20; _m.lines_shine = 0.9; stage.dim = 0.42;
                var _plan = [[1.0, 31.5, -2], [1.7, 36, 3.5], [2.3, 33, -15.5], [2.9, 38.5, -2.5], [3.5, 31.5, 6], [4.1, 36.5, -6.2], [4.7, 42, -12], [5.3, 34, 1], [5.9, 41.5, 12], [6.5, 31.2, -7], [7.1, 38.5, 6.3], [7.6, 36, -19]];
                if (fired < array_length(_plan) && _t > _plan[fired][0]) { var _p = _plan[fired]; crate(_p[1], _p[2], 3, fired * 37); fired++; }
                break;
            default:
                _m.wave = [0, 0, 999, 1]; _m.areas_shine = lerp(_m.areas_shine, show_mesh ? 0.3 : 0, 0.1); _m.lines_shine = lerp(_m.lines_shine, show_mesh ? 0.9 : 0, 0.1); stage.dim = lerp(stage.dim, show_mesh ? 0.35 : 1, 0.1);
                orbit.step(_dt);
                if (keyboard_check_pressed(ord("M"))) turn_mesh();
                if (keyboard_check_pressed(ord("B"))) { if (broken) mend(); else snap_bridge(); }
                if (mouse_check_button_pressed(mb_left) && !rc_mouse_on_ui() && device_mouse_x_to_gui(0) > 170)
                {
                    // the highest floor that the click meets
                    for (var _z = 6; _z >= 0; _z -= 3)
                    {
                        var _g = orbit.ground(_z, fov);
                        if (_g == undefined) continue;
                        var _p = recast_find_nearest(nav, _g[0], _g[1], _z, 0.6, 0.5, 0);
                        if (_p.found) { crate(_p.x, _p.y, _z, random(90)); break; }
                    }
                }
        }
    };
    static turn_mesh = function() { show_mesh = !show_mesh; if (show_mesh) stage.read_mesh(nav); };
    static draw = function(_w, _h, _show_w, _show_h)
    {
        var _t = stage.time, _v = undefined;
        switch (film)
        {
            case "bridge": _v = day_path([[-27, -25, 9, 3, 2, -1], [-22, -31, 12, 3, 0, -1], [-15, -41, 19, 6, 2, -2], [-4, -56, 30, 12, 0, 0]], _t / seconds * 3); break;
            case "mesh": _v = day_path([[-16, -58, 40, 34, -2, 2], [2, -60, 41, 36, 0, 2], [20, -58, 38, 40, 2, 3], [34, -50, 31, 43, 3, 4]], _t / seconds * 3); break;
            case "crates": _v = day_path([[13, -19, 18, 36, -1, 3], [14, -14, 17, 36, 0, 3], [16, -8, 17, 37, 0, 3], [17, -2, 18, 37, 1, 3]], _t / seconds * 3); break;
            default: var _e = orbit.eye(); _v = [_e[0], _e[1], _e[2], orbit.x, orbit.y, orbit.z];
        }
        stage.draw([_v[0], _v[1], _v[2]], [_v[3], _v[4], _v[5]], fov, _w, _h, _show_w, _show_h);
    };
    static gui = function()
    {
        rc_ui_text(16, 62, $"{people} people, one crowd: {string_format(update_ms, 1, 2)} ms a step", RC_COL_TEXT);
        rc_ui_text(16, 84, $"navmesh: {string_format(build_ms, 1, 1)} ms, {array_length(crates)} crates on it", RC_COL_DIM);
        if (rc_ui_button(16, 112, 150, 36, broken ? "Mend the bridge" : "Break the bridge")) { if (broken) mend(); else snap_bridge(); }
        if (rc_ui_button(16, 154, 150, 36, show_mesh ? "Hide the navmesh" : "Show the navmesh")) turn_mesh();
    };
    /// What the self-test looks at after a few seconds: nobody walks on air, and the broken bridge empties
    static test = function(_time)
    {
        if (_time == 1) for (var _i = 0; _i < 420; _i++) walk(1 / 30); // until the bridge is full
        if (_time == 60) { snap_bridge(); crate(36, 0, 3, 20); show_mesh = true; }
        if (_time != 61 && _time != 300) return;
        if (_time == 300) for (var _i = 0; _i < 300; _i++) step(1 / 60); // nine seconds after the break in all
        var _air = 0, _in = 0, _on = 0;
        for (var _i = 0; _i < people; _i++)
        {
            var _x = buffer_peek(agents, _i * 32, buffer_f32), _y = buffer_peek(agents, _i * 32 + 4, buffer_f32);
            if (point_distance(_x, _y, 36, 0) < 1.1) _in++;
            if (abs(_x) >= 11 || abs(abs(_y) - 30) <= 3.6) continue; // on a bank, or on a stone bridge
            if (abs(_y) < 4) { _on++; if (loose[round(_x) + 13] != undefined) _air++; } else _air++;
        }
        if (_time == 61) { on_before = _on; return; }
        global.rc_autotest_check("castle: nobody walks on air, the broken bridge empties, and all walk around the crate", _air == 0 && _in == 0 && on_before > 0 && _on < on_before / 4 && nav > 0 && stage.mesh.lines != -1, $"on air={_air}, on the bridge {on_before} before and {_on} now, in the crate={_in}, {stage.mesh.polygons} polygons, {string_format(update_ms, 1, 2)} ms");
    };
    static clean = function()
    {
        recast_crowd_destroy(crowd); recast_navmesh_destroy(nav); recast_geom_destroy(geom);
        buffer_delete(agents);
        if (array_length(crates) == 0) vertex_delete_buffer(crate_model);
        stage.clean();
    };

    // after every static function: GameMaker makes those in the order of the text
    stage.thing(build());
    var _wood = wood();
    planks = []; loose = array_create(27, undefined);
    for (var _i = 0; _i < 27; _i++) array_push(planks, stage.thing(_wood, matrix_build(_i - 13, 0, 0, 0, 0, 0, 1, 1, 1)));
    recast_geom_add_box(geom, -13.6, -3.1, -1, 13.6, 3.1, 0.04, RC_AREA_GROUND);
    for (var _s = -1; _s <= 1; _s += 2) recast_geom_add_box(geom, -13.6, _s * 3.4 - 0.25, -0.5, 13.6, _s * 3.4 + 0.25, 1.5, 0);
    crate_model = box();
    var _c = new RecastConfig();
    _c.axes = RecastAxes.ZUp;
    _c.agent_radius = 0.45; _c.agent_height = 1.8; _c.agent_max_climb = 0.45;
    _c.cell_size = 0.2; _c.cell_height = 0.1;
    _c.obstacles = true; _c.tile_size = 48; _c.max_obstacles = 64;
    var _start = get_timer();
    nav = rc_check(recast_navmesh_build(geom, _c), "navmesh_build");
    build_ms = (get_timer() - _start) / 1000;
    crowd = rc_check(recast_crowd_create(nav, people, 0.6), "crowd_create");
    agents = buffer_create(people * 32, buffer_fixed, 1);
    buffer_fill(agents, 0, buffer_u8, 0, people * 32);
    goals = array_create(people);
    gate = [];
    changed = true;
    folk = stage.folk(0, people);
    var _p = new RecastAgentParams();
    _p.radius = 0.38; _p.height = 1.8; _p.max_acceleration = 14;
    _p.separation = true; _p.separation_weight = 1.0; _p.avoidance_quality = 2;
    var _clothes = [ #b8402f, #2f5f8f, #d9a441, #e8e0d0, #4f7a4a, #7a4a72, #c9743a, #3f7f82, #a8323f, #8f8a7a];
    for (var _i = 0; _i < people; _i++)
    {
        var _side = (_i mod 5) < 3 ? -1 : 1, _at = snap(random(1) < 0.75 ? _side : -_side);
        _p.max_speed = random_range(2.4, 3.6);
        recast_crowd_add_agent(crowd, _at[0], _at[1], _at[2], _p);
        send(_i, -_side);
        folk.wear(_i, _clothes[irandom(9)]);
    }
    orbit = new DayOrbit(20, 0, 2, 66, 236, 34);
    if (film == "crates") orbit.away = 40;
    if (film != "") for (var _i = 0; _i < 420; _i++) walk(1 / 30); // they are on their way already
    random_set_seed(_seed);
}
