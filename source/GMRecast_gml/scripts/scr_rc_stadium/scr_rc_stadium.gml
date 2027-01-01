// The page "Stadium": hundreds of people on a lawn form pictures. Each gets the nearest free place, one crowd brings them there and nobody
// bumps into anybody. Takes of the film: "shapes"

function StadiumScene(_film = "") constructor
{
    film = _film;
    title = "Stadium";
    help = "1 heart   2 star   3 smile   4 arrow   5 run around   Right button, wheel: camera";
    seconds = 12;
    fov = 44;
    var _seed = random_get_seed();
    random_set_seed(5);
    stage = new DayStage();
    stage.sun_way = 214; stage.sun_up = 42;
    stage.middle = [0, 0, 0]; stage.reach = 64;
    stage.stripes = [14, 0.16];
    stage.air = [140, 0.0018];
    people = stage.small ? 200 : 640;
    update_ms = 0;
    shape = -1;
    fired = 0;
    geom = recast_geom_create();
    recast_geom_set_axes(geom, RecastAxes.ZUp);

    /// Is a point (-1 to 1) in the picture? Gives its colour, or -1
    static inside = function(_shape, _x, _y)
    {
        switch (_shape)
        {
            case 0: // a heart
                var _hx = abs(_x), _hy = _y - 0.30;
                if (_hy > 0) return point_distance(_hx, _hy, 0.46, 0) < 0.47 ? #e0243c : -1;
                return _hx < 0.93 * power(max(0, 1 + _hy / 1.22), 0.86) ? #e0243c : -1;
            case 1: // a star
                return star(_x, _y) ? #ffc52e : -1;
            case 2: // a face
                if (point_distance(_x, _y, 0, 0) > 0.98) return -1;
                if (point_distance(_x * 1.35, _y, -0.45, 0.32) < 0.19 || point_distance(_x * 1.35, _y, 0.45, 0.32) < 0.19) return #1c1a20;
                var _m = point_distance(_x, _y, 0, 0);
                if (_m > 0.48 && _m < 0.72 && _y < -0.10) return #1c1a20;
                return #ffd028;
            default: // an arrow
                return (abs(_y) < 0.26 && _x > -0.95 && _x < 0.15) || (_x >= 0.1 && _x < 0.98 && abs(_y) < 0.98 - _x) ? #2f8fe0 : -1;
        }
    };
    static star = function(_x, _y)
    {
        var _in = false;
        for (var _i = 0, _j = 9; _i < 10; _j = _i++)
        {
            var _r1 = _i & 1 ? 0.46 : 1.02, _r2 = _j & 1 ? 0.46 : 1.02, _xi = _r1 * dcos(90 + _i * 36), _yi = _r1 * dsin(90 + _i * 36), _xj = _r2 * dcos(90 + _j * 36), _yj = _r2 * dsin(90 + _j * 36);
            if ((_yi > _y) != (_yj > _y) && _x < (_xj - _xi) * (_y - _yi) / (_yj - _yi) + _xi) _in = !_in;
        }
        return _in;
    };
    /// As many places as people, in rows, as far apart as fits
    static places = function(_shape)
    {
        var _low = 0.03, _high = 0.2, _best = [];
        for (var _try = 0; _try < 18; _try++)
        {
            var _gap = (_low + _high) / 2, _list = [], _row = 0;
            for (var _y = -1.05; _y < 1.1; _y += _gap * 0.87)
            {
                for (var _x = -1.05 + (_row & 1) * _gap / 2; _x < 1.1; _x += _gap) { var _c = inside(_shape, _x, _y); if (_c != -1) array_push(_list, [_x, _y, _c]); }
                _row++;
            }
            if (array_length(_list) >= people) { _best = _list; _low = _gap; } else _high = _gap;
        }
        return _best;
    };
    static form = function(_shape)
    {
        shape = _shape;
        var _p = places(_shape), _big = 21, _left = [];
        for (var _i = 0; _i < people; _i++) _left[_i] = _i;
        // the places in the middle first; each takes the nearest one who has none yet
        array_sort(_p, function(_a, _b) { return sign(point_distance(0, 0, _a[0], _a[1]) - point_distance(0, 0, _b[0], _b[1])); });
        var _n = people;
        for (var _i = 0; _i < people; _i++)
        {
            var _x = _p[_i][0] * _big, _y = _p[_i][1] * _big, _far = infinity, _who = 0;
            for (var _k = 0; _k < _n; _k++) { var _o = _left[_k] * 32, _dx = buffer_peek(agents, _o, buffer_f32) - _x, _dy = buffer_peek(agents, _o + 4, buffer_f32) - _y, _d = _dx * _dx + _dy * _dy; if (_d < _far) { _far = _d; _who = _k; } }
            var _a = _left[_who];
            _left[_who] = _left[--_n];
            goals[_a] = [_x, _y];
            colours[_a] = _p[_i][2];
            recast_crowd_set_target(crowd, _a, _x, _y, 0);
        }
    };
    static scatter = function()
    {
        shape = -1;
        for (var _i = 0; _i < people; _i++) { var _a = random(360), _r = random_range(24, 31); goals[_i] = [lengthdir_x(_r, _a), lengthdir_y(_r, _a) * 0.9]; recast_crowd_set_target(crowd, _i, goals[_i][0], goals[_i][1], 0); }
    };
    static build = function()
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, stage.format);
        town_quad(_b, [-34, -32, 0.02, 34, -32, 0.02, 34, 32, 0.02, -34, 32, 0.02], #5f9a3c, 0, 4);
        town_quad(_b, [-400, -400, -0.05, 400, -400, -0.05, 400, 400, -0.05, -400, 400, -0.05], #8f9a72, 0, 8);
        // the track around the lawn, and the stands: steps with people
        for (var _i = 0; _i < 96; _i++)
        {
            var _a = _i * 3.75, _c = _a + 3.75;
            static _ring = function(_a, _r) { return [dcos(_a) * _r * 1.06, dsin(_a) * _r]; };
            var _p = _ring(_a, 33), _q = _ring(_c, 33), _r = _ring(_c, 41), _s = _ring(_a, 41);
            town_quad(_b, [_p[0], _p[1], 0.05, _s[0], _s[1], 0.05, _r[0], _r[1], 0.05, _q[0], _q[1], 0.05], #b5533c, 0, 8);
            var _e = [34.9, 36.9, 38.9];
            for (var _k = 0; _k < 3; _k++) { var _l1 = _ring(_a, _e[_k]), _l2 = _ring(_c, _e[_k]), _l3 = _ring(_c, _e[_k] + 0.14), _l4 = _ring(_a, _e[_k] + 0.14); town_quad(_b, [_l1[0], _l1[1], 0.07, _l4[0], _l4[1], 0.07, _l3[0], _l3[1], 0.07, _l2[0], _l2[1], 0.07], #f0e8dc, 0, 0); }
            for (var _k = 0; _k < 14; _k++)
            {
                var _r1 = 42 + _k * 1.15, _r2 = _r1 + 1.15, _z = 1.3 + _k * 0.62, _l1 = _ring(_a, _r1), _l2 = _ring(_c, _r1), _l3 = _ring(_c, _r2), _l4 = _ring(_a, _r2), _c1 = (_i div 4) & 1 ? #c9ced4 : #b4bbc4;
                town_quad(_b, [_l1[0], _l1[1], _z, _l4[0], _l4[1], _z, _l3[0], _l3[1], _z, _l2[0], _l2[1], _z], _c1, 0, 0);
                var _z0 = _k == 0 ? 0 : _z - 0.62;
                town_quad(_b, [_l2[0], _l2[1], _z0, _l1[0], _l1[1], _z0, _l1[0], _l1[1], _z, _l2[0], _l2[1], _z], _k == 0 ? #2d5f8f : _c1, 0, 0);
            }
            var _w1 = _ring(_a, 58.2), _w2 = _ring(_c, 58.2), _w3 = _ring(_c, 50), _w4 = _ring(_a, 50), _zz = 16.5;
            town_quad(_b, [_w2[0], _w2[1], 0, _w1[0], _w1[1], 0, _w1[0], _w1[1], 11.5, _w2[0], _w2[1], 11.5], #d5dade, 0, 0);
            if ((_i mod 12) > 0) town_quad(_b, [_w4[0], _w4[1], _zz + 1.4, _w1[0], _w1[1], _zz, _w2[0], _w2[1], _zz, _w3[0], _w3[1], _zz + 1.4], #eef0f2, 0, 0);
            if (_i mod 4 == 0) { day_lathe(_b, _w1[0], _w1[1], [[0, 0.3], [_zz, 0.22]], 6, #9aa4ae, 0); var _f = merge_colour(make_colour_hsv(_i * 2.66, 190, 235), c_white, 0.05), _g = _ring(_a + 2, 58.2); town_quad(_b, [_w1[0], _w1[1], _zz + 1.2, _g[0], _g[1], _zz + 1.1, _g[0], _g[1], _zz + 2.6, _w1[0], _w1[1], _zz + 2.7], _f, 0, 0); town_box(_b, _w1[0] - 0.06, _w1[1] - 0.06, _zz - 0.1, _w1[0] + 0.06, _w1[1] + 0.06, _zz + 2.8, #e8e8e8); }
        }
        for (var _i = 0; _i < 260; _i++) { var _a = random(360), _r = random_range(72, 190); day_tree(_b, lengthdir_x(_r, _a), lengthdir_y(_r, _a), 0, random_range(1.3, 2.3)); }
        day_hills(_b, 230, #6b8f4c, #7c95a0);
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };
    static walk = function(_dt)
    {
        var _start = get_timer();
        recast_crowd_update(crowd, _dt);
        update_ms = lerp(update_ms, (get_timer() - _start) / 1000, 0.05);
        recast_crowd_read_agents(crowd, agents, 0);
        arrived = 0;
        for (var _i = 0; _i < people; _i++)
        {
            var _o = _i * 32, _x = buffer_peek(agents, _o, buffer_f32), _y = buffer_peek(agents, _o + 4, buffer_f32), _g = goals[_i], _there = point_distance(_x, _y, _g[0], _g[1]) < 0.7;
            arrived += _there;
            folk.put(_i, _x, _y, 0.02, buffer_peek(agents, _o + 12, buffer_f32), buffer_peek(agents, _o + 16, buffer_f32), _dt);
            // who stands in its place raises the arms, in the colour of the picture
            var _up = _there && shape >= 0;
            glad[_i] = lerp(glad[_i], _up, 1 - exp(-3 * _dt));
            folk.arms[_i] = -2.75 * glad[_i] + (_up ? 0.18 * sin(stage.time * 7 + _i) : 0);
            if (shape >= 0) { tone[_i] = merge_colour(tone[_i], colours[_i], 0.10); folk.wear(_i, tone[_i]); }
        }
    };
    static step = function(_dt)
    {
        stage.time += _dt;
        var _t = stage.time;
        walk(_dt);
        if (film == "")
        {
            orbit.step(_dt);
            for (var _i = 0; _i < 4; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) form(_i);
            if (keyboard_check_pressed(ord("5"))) scatter();
        }
        else
        {
            if (fired == 0) { fired = 1; form(0); }
            if (fired == 1 && _t > 6.2) { fired = 2; form(1); }
        }
        // those who watch: a wave goes around
        for (var _i = 0; _i < watchers; _i++) { var _s = seats[_i], _k = power(max(0, dcos(_s[3] - _t * 70)), 14); fans.arms[_i] = -2.7 * _k; fans.put(_i, _s[0], _s[1], _s[2] + 0.25 * _k, 0, 0, _dt); }
    };
    static draw = function(_w, _h, _show_w, _show_h)
    {
        var _v;
        if (film != "") _v = day_path([[-12, -36, 22, 0, -4, 0], [-5, -35, 30, 0, -2, 0], [3, -32, 35, 0, -1, 0], [9, -29, 35, 0, -1, 0]], stage.time / seconds * 3);
        else { var _e = orbit.eye(); _v = [_e[0], _e[1], _e[2], 0, 0, 0]; }
        stage.draw([_v[0], _v[1], _v[2]], [_v[3], _v[4], _v[5]], fov, _w, _h, _show_w, _show_h);
    };
    static gui = function()
    {
        rc_ui_text(16, 62, $"{people} people, one crowd: {string_format(update_ms, 1, 2)} ms a step   {arrived} in their places", RC_COL_TEXT);
        var _n = ["Heart", "Star", "Smile", "Arrow", "Run around"];
        for (var _i = 0; _i < 5; _i++) if (rc_ui_button(16, 92 + _i * 42, 130, 36, _n[_i])) { if (_i < 4) form(_i); else scatter(); }
    };
    static test = function(_time)
    {
        if (_time == 20) form(0);
        if (_time == 380) global.rc_autotest_check("stadium: the crowd walks into the picture", arrived > people * 0.3, $"{arrived} of {people} there, {string_format(update_ms, 1, 2)} ms");
    };
    static clean = function()
    {
        recast_crowd_destroy(crowd); recast_navmesh_destroy(nav); recast_geom_destroy(geom);
        buffer_delete(agents);
        stage.clean();
    };

    stage.thing(build());
    recast_geom_add_box(geom, -33, -32, -1, 33, 32, 0, RC_AREA_GROUND);
    var _c = new RecastConfig();
    _c.axes = RecastAxes.ZUp;
    _c.agent_radius = 0.4; _c.agent_height = 1.8; _c.cell_size = 0.25; _c.cell_height = 0.1;
    nav = rc_check(recast_navmesh_build(geom, _c), "navmesh_build");
    crowd = rc_check(recast_crowd_create(nav, people, 0.5), "crowd_create");
    agents = buffer_create(people * 32, buffer_fixed, 1);
    buffer_fill(agents, 0, buffer_u8, 0, people * 32);
    goals = array_create(people);
    colours = array_create(people, c_white);
    glad = array_create(people, 0);
    tone = array_create(people, c_white);
    arrived = 0;
    folk = stage.folk(0, people);
    var _p = new RecastAgentParams();
    _p.radius = 0.36; _p.height = 1.8; _p.max_acceleration = 22; _p.avoidance_quality = 2;
    _p.separation = false;
    for (var _i = 0; _i < people; _i++)
    {
        var _a = random(360), _r = 31 * sqrt(random(1));
        _p.max_speed = random_range(4.6, 5.8);
        recast_crowd_add_agent(crowd, lengthdir_x(_r, _a), lengthdir_y(_r, _a) * 0.95, 0, _p);
        goals[_i] = [0, 0];
        tone[_i] = make_colour_hsv(random(255), random_range(60, 190), random_range(150, 240));
        folk.wear(_i, tone[_i]);
    }
    scatter();
    watchers = stage.small ? 300 : 1300;
    fans = stage.folk(0, watchers);
    seats = [];
    for (var _i = 0; _i < watchers; _i++)
    {
        var _a = random(360), _k = irandom(12), _r = 42 + _k * 1.15 + 0.7;
        array_push(seats, [dcos(_a) * _r * 1.06, dsin(_a) * _r, 1.3 + _k * 0.62, _a]);
        fans.angle[_i] = _a + 180;
        fans.wear(_i, make_colour_hsv(random(255), random_range(90, 200), random_range(140, 250)));
    }
    orbit = new DayOrbit(0, 0, 0, 62, 264, 42);
    for (var _i = 0; _i < (film == "" ? 1 : 120); _i++) walk(1 / 30);
    random_set_seed(_seed);
}
