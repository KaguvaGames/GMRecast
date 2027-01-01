// The page "Meadow": sheep, a dog and a fold. The sheep are a crowd on hilly land: when the dog is near they want to be in the fold, and the
// navmesh leads them through the gate. What frightens them is a few lines of this demo. Takes of the film: "sheep"

function MeadowScene(_film = "") constructor
{
    film = _film;
    title = "Meadow";
    help = "Hold the left button: the dog runs there   Right button, wheel: camera";
    seconds = 12;
    fov = 44;
    var _seed = random_get_seed();
    random_set_seed(21);
    stage = new DayStage();
    stage.sun_way = 205; stage.sun_up = 27;
    stage.sun_colour = [3.7, 2.9, 1.95];
    stage.ambient = [0.33, 0.42, 0.60];
    stage.fog = [0.80, 0.78, 0.74];
    stage.air = [70, 0.0030];
    stage.middle = [0, 0, 0]; stage.reach = 66;
    sheep = stage.small ? 90 : 220;
    update_ms = 0;
    home = 0;
    geom = recast_geom_create();
    recast_geom_set_axes(geom, RecastAxes.ZUp);

    static high = function(_x, _y) { return 1.5 * sin(_x * 0.075 + 1) * cos(_y * 0.06) + 0.8 * sin(_x * 0.05 - _y * 0.11) + 0.35 * sin(_x * 0.23 + 2) * sin(_y * 0.19); };
    /// A wall of field stones
    static wall = function(_b, _x1, _y1, _x2, _y2)
    {
        var _n = ceil(point_distance(_x1, _y1, _x2, _y2) / 0.85);
        for (var _i = 0; _i < _n; _i++)
        {
            var _t = (_i + 0.5) / _n, _x = lerp(_x1, _x2, _t), _y = lerp(_y1, _y2, _t), _z = high(_x, _y);
            for (var _k = 0; _k < 3; _k++) day_ball(_b, _x + random_range(-0.1, 0.1), _y + random_range(-0.1, 0.1), _z + 0.15 + _k * 0.38, 0.56, 0.52, 0.27, 7, 0.14, merge_colour(#8f8a7e, #b8b0a0, random(1)), 7);
            recast_geom_add_box(geom, _x - 0.5, _y - 0.5, _z - 1, _x + 0.5, _y + 0.5, _z + 1.6, 0);
        }
    };
    static build = function()
    {
        var _b = vertex_create_buffer(), _land = buffer_create(64, buffer_grow, 1), _count = 0;
        vertex_begin(_b, stage.format);
        static _put = function(_b, _x, _y, _z, _nx, _ny) { var _l = sqrt(_nx * _nx + _ny * _ny + 1); town_vertex(_b, _x, _y, _z, _nx / _l, _ny / _l, 1 / _l, #7fa548, 0, 4); };
        var _s = 2;
        for (var _y = -130; _y < 130; _y += _s) for (var _x = -130; _x < 130; _x += _s)
        {
            var _c = [[_x, _y], [_x + _s, _y], [_x + _s, _y + _s], [_x, _y], [_x + _s, _y + _s], [_x, _y + _s]], _in = abs(_x) < 56 && abs(_y) < 46;
            for (var _i = 0; _i < 6; _i++)
            {
                var _px = _c[_i][0], _py = _c[_i][1], _z = high(_px, _py);
                _put(_b, _px, _py, _z, (high(_px - 0.5, _py) - high(_px + 0.5, _py)), (high(_px, _py - 0.5) - high(_px, _py + 0.5)));
                if (_in) { buffer_write(_land, buffer_f32, _px); buffer_write(_land, buffer_f32, _py); buffer_write(_land, buffer_f32, _z); _count++; }
            }
        }
        recast_geom_add_triangles(geom, _land, 0, _count, 12, RC_AREA_GROUND);
        buffer_delete(_land);
        // the fold: walls with a gate towards the meadow
        wall(_b, 20, -15, 48, -15); wall(_b, 20, 15, 48, 15); wall(_b, 48, -15, 48, 15);
        wall(_b, 20, -15, 20, -7.5); wall(_b, 20, 7.5, 20, 15);
        for (var _k = -1; _k <= 1; _k += 2)
        {
            var _y = _k * 7.2, _z = high(20, _y);
            town_box(_b, 19.8, _y - 0.2, _z - 0.5, 20.2, _y + 0.2, _z + 2.1, #6b513a, 6, 6);
            // the two halves of the gate stand open
            for (var _q = 0; _q < 4; _q++) town_box(_b, 15.6, _k * 7.4 - 0.06, _z + 0.25 + _q * 0.36, 19.9, _k * 7.4 + 0.06, _z + 0.37 + _q * 0.36, #8a6a4a, 6, 6);
            town_box(_b, 15.6, _k * 7.4 - 0.1, _z - 0.1, 15.8, _k * 7.4 + 0.1, _z + 1.6, #7a5c40, 6, 6);
            recast_geom_add_box(geom, 15.5, _k * 7.4 - 0.2, _z - 1, 20, _k * 7.4 + 0.2, _z + 2, 0);
        }
        // long walls across the country, a farm, trees, stones, haystacks
        wall(_b, -52, 34, -20, 30); wall(_b, -20, 30, 8, 33); wall(_b, 8, 33, 48, 30);
        day_house(_b, undefined, 30, 40, 44, 48, high(37, 44), 5.6, #e6dcc4, #8a4a38);
        day_house(_b, undefined, 49, 38, 56, 50, high(52, 44), 4.2, #b9a585, #6c5a48);
        var _hay = [[12, 24], [26, 23], [33, 24.5], [-14, 24]];
        for (var _i = 0; _i < 4; _i++) { var _h = _hay[_i], _z = high(_h[0], _h[1]); day_lathe(_b, _h[0], _h[1], [[_z - 0.3, 1.5], [_z + 1.0, 1.75], [_z + 2.2, 1.2], [_z + 3.0, 0.1]], 12, #d8b45a, 11); recast_geom_add_box(geom, _h[0] - 1.4, _h[1] - 1.4, _z - 1, _h[0] + 1.4, _h[1] + 1.4, _z + 2.5, 0); }
        for (var _i = 0; _i < 330; _i++)
        {
            var _x = random_range(-128, 128), _y = random_range(-60, 128), _near = abs(_x) < 58 && _y < 50;
            if (_near && !((_y > 37 && _x < 24) || (_x < -46))) continue;
            day_tree(_b, _x, _y, high(_x, _y), random_range(1.2, 2.2));
        }
        var _tree = [[-6, 12], [-34, -22], [-30, -3], [-33, 17], [9, -13.5]];
        for (var _i = 0; _i < 5; _i++) { var _x = _tree[_i][0], _y = _tree[_i][1], _z = high(_x, _y); if (_i < 4) day_tree(_b, _x, _y, _z, 1.7); else for (var _k = 0; _k < 4; _k++) day_ball(_b, _x + random_range(-1, 1), _y + random_range(-1, 1), _z + 0.3, random_range(0.6, 1.2), random_range(0.6, 1.1), random_range(0.5, 0.9), 8, 0.12, #9a9488, 7); recast_geom_add_box(geom, _x - 0.9, _y - 0.9, _z - 1, _x + 0.9, _y + 0.9, _z + 3, 0); }
        // tufts and flowers
        for (var _i = 0; _i < 2600; _i++)
        {
            var _x = random_range(-58, 58), _y = random_range(-50, 50), _z = high(_x, _y), _f = random(1) < 0.3, _c = _f ? choose(#f2ead8, #f0c23c, #d86a8a) : merge_colour(#6f9a3c, #9ab858, random(1)), _q = _f ? 0.09 : 0.13;
            for (var _k = 0; _k < 2; _k++) { var _a = random(180), _dx = dcos(_a) * _q, _dy = dsin(_a) * _q, _u = _f ? 0.30 : random_range(0.2, 0.42); town_quad(_b, [_x - _dx, _y - _dy, _z + (_f ? 0.16 : 0), _x + _dx, _y + _dy, _z + (_f ? 0.16 : 0), _x + _dx * 0.4, _y + _dy * 0.4, _z + _u, _x - _dx * 0.4, _y - _dy * 0.4, _z + _u], _c, 0, 11); }
        }
        day_hills(_b, 125, #7f9a50, #9aa8a0);
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };
    static walk = function(_dt)
    {
        // the dog: behind the sheep that are still out, from one side to the other
        var _mx = 0, _my = 0, _out = 0, _dx = buffer_peek(agents, sheep * 32, buffer_f32), _dy = buffer_peek(agents, sheep * 32 + 4, buffer_f32);
        for (var _i = 0; _i < sheep; _i++) if (!inside[_i]) { _mx += buffer_peek(agents, _i * 32, buffer_f32); _my += buffer_peek(agents, _i * 32 + 4, buffer_f32); _out++; }
        home = sheep - _out;
        if (_out > 0) { _mx /= _out; _my /= _out; }
        if (dog_to == undefined)
        {
            var _l = max(1, point_distance(_mx, _my, 20, 0)), _bx = (_mx - 20) / _l, _by = _my / _l, _wide = 4 + 0.95 * sqrt(_out), _s = sin(clock * 1.5) * _wide;
            if (_out == 0) { _mx = 14; _my = 0; _bx = -1; _by = 0; _s = 0; _wide = 1; }
            var _tx = clamp(_mx + _bx * (3 + _wide * 0.8) - _by * _s, -50, 50), _ty = clamp(_my + _by * (3 + _wide * 0.8) + _bx * _s, -28, 28);
            if ((ticks mod 6) == 0) recast_crowd_set_target(crowd, sheep, _tx, _ty, high(_tx, _ty));
        }
        else if ((ticks mod 6) == 0) recast_crowd_set_target(crowd, sheep, dog_to[0], dog_to[1], high(dog_to[0], dog_to[1]));
        // the sheep
        for (var _i = ticks mod 3; _i < sheep; _i += 3)
        {
            var _x = buffer_peek(agents, _i * 32, buffer_f32), _y = buffer_peek(agents, _i * 32 + 4, buffer_f32), _d = point_distance(_x, _y, _dx, _dy);
            inside[_i] = _x > 21.5 && abs(_y) < 15;
            fear[_i] = max(fear[_i] - _dt * 0.3, clamp((17 - _d) / 7, 0, 1), 0);
            if (!inside[_i] && fear[_i] > 0.25) { if (mood[_i] != 1) { mood[_i] = 1; var _gx = random_range(27, 46), _gy = random_range(-12, 12); recast_crowd_set_target(crowd, _i, _gx, _gy, high(_gx, _gy)); } }
            else if (!inside[_i] && mood[_i] == 1 && fear[_i] <= 0) { mood[_i] = 0; recast_crowd_stop(crowd, _i); }
        }
        var _start = get_timer();
        recast_crowd_update(crowd, _dt);
        update_ms = lerp(update_ms, (get_timer() - _start) / 1000, 0.05);
        recast_crowd_read_agents(crowd, agents, 0);
        for (var _i = 0; _i < sheep; _i++)
        {
            var _o = _i * 32, _x = buffer_peek(agents, _o, buffer_f32), _y = buffer_peek(agents, _o + 4, buffer_f32), _vx = buffer_peek(agents, _o + 12, buffer_f32), _vy = buffer_peek(agents, _o + 16, buffer_f32);
            flock.put(_i, _x, _y, high(_x, _y), _vx, _vy, _dt);
        }
        var _o = sheep * 32, _x = buffer_peek(agents, _o, buffer_f32), _y = buffer_peek(agents, _o + 4, buffer_f32);
        dog.put(0, _x, _y, high(_x, _y), buffer_peek(agents, _o + 12, buffer_f32), buffer_peek(agents, _o + 16, buffer_f32), _dt);
        ticks++;
        clock += _dt;
    };
    static step = function(_dt)
    {
        stage.time += _dt;
        walk(_dt);
        if (film != "") return;
        orbit.step(_dt);
        dog_to = undefined;
        if (mouse_check_button(mb_left) && !rc_mouse_on_ui())
        {
            var _g = orbit.ground(0, fov);
            if (_g != undefined) dog_to = [clamp(_g[0], -52, 50), clamp(_g[1], -42, 42)];
        }
    };
    static draw = function(_w, _h, _show_w, _show_h)
    {
        var _v;
        if (film != "") _v = day_path([[-20, -26, 9, -7, -2, 0], [-6, -29, 11, 1, -1, 0], [12, -31, 14, 13, 0, 0], [30, -32, 19, 24, 0, 0]], stage.time / seconds * 3);
        else { var _e = orbit.eye(); _v = [_e[0], _e[1], max(_e[2], high(_e[0], _e[1]) + 2), orbit.x, orbit.y, orbit.z]; }
        stage.draw([_v[0], _v[1], _v[2]], [_v[3], _v[4], _v[5]], fov, _w, _h, _show_w, _show_h);
    };
    static gui = function()
    {
        rc_ui_text(16, 62, $"{sheep} sheep and a dog, one crowd: {string_format(update_ms, 1, 2)} ms a step   {home} in the fold", RC_COL_TEXT);
    };
    static test = function(_time)
    {
        if (_time == 20) home_before = home;
        if (_time == 380) global.rc_autotest_check("meadow: the dog brings sheep into the fold", home > home_before, $"{home_before} before, {home} of {sheep} now, {string_format(update_ms, 1, 2)} ms");
    };
    static clean = function()
    {
        recast_crowd_destroy(crowd); recast_navmesh_destroy(nav); recast_geom_destroy(geom);
        buffer_delete(agents);
        stage.clean();
    };

    stage.thing(build());
    var _c = new RecastConfig();
    _c.axes = RecastAxes.ZUp;
    _c.agent_radius = 0.5; _c.agent_height = 1.4; _c.agent_max_climb = 0.4; _c.cell_size = 0.25; _c.cell_height = 0.1; _c.tile_size = 64;
    nav = rc_check(recast_navmesh_build(geom, _c), "navmesh_build");
    crowd = rc_check(recast_crowd_create(nav, sheep + 1, 0.7), "crowd_create");
    agents = buffer_create((sheep + 1) * 32, buffer_fixed, 1);
    buffer_fill(agents, 0, buffer_u8, 0, (sheep + 1) * 32);
    inside = array_create(sheep, false);
    fear = array_create(sheep, 0);
    mood = array_create(sheep, 0);
    ticks = 0; clock = 0; home_before = 0; dog_to = undefined;
    flock = stage.folk(1, sheep);
    dog = stage.folk(2, 1);
    dog.wear(0, c_white);
    dog.size[0] = 1.5;
    var _p = new RecastAgentParams();
    _p.radius = 0.55; _p.height = 1.2; _p.max_acceleration = 9; _p.avoidance_quality = 1; _p.separation = true; _p.separation_weight = 0.9;
    for (var _i = 0; _i < sheep; _i++)
    {
        var _a = random(360), _r = sqrt(random(1)), _x = -7 + lengthdir_x(_r * 16, _a), _y = lengthdir_y(_r * 13, _a);
        _p.max_speed = random_range(3.8, 5.2);
        recast_crowd_add_agent(crowd, _x, _y, high(_x, _y), _p);
        flock.wear(_i, #e8e2d4);
        flock.size[_i] = random_range(0.85, 1.2);
    }
    _p.radius = 0.4; _p.max_speed = 11; _p.max_acceleration = 30; _p.separation = false;
    recast_crowd_add_agent(crowd, -38, -14, high(-38, -14), _p);
    orbit = new DayOrbit(2, 0, 0, 52, 240, 26);
    for (var _i = 0; _i < (film == "" ? 1 : 70); _i++) walk(1 / 30);
    random_set_seed(_seed);
}
