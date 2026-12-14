// GMRecast demo: small immediate-mode UI (Draw GUI), a 3D orbit camera with mouse picking, and the demo levels.
// Axes: the demo uses GMRecast's default, RecastAxes.ZDown: x right, y down (as in a room), z down, so "up" is -z.
// A 2D top-down game is that world seen from above: the ground is z = 0 and room coordinates are the x/y.

#macro RC_COL_BG       make_colour_rgb(24, 26, 32)
#macro RC_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro RC_COL_BTN      make_colour_rgb(52, 58, 72)
#macro RC_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro RC_COL_ACCENT   make_colour_rgb(90, 200, 160)
#macro RC_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro RC_COL_DIM      make_colour_rgb(140, 146, 160)
#macro RC_COL_OK       make_colour_rgb(110, 220, 120)
#macro RC_COL_BAD      make_colour_rgb(255, 100, 90)

// Demo area ids (area 1 = ground is GMRecast's default)
#macro RC_AREA_GROUND 1
#macro RC_AREA_WATER  2
#macro RC_AREA_MUD    3
#macro RC_AREA_DOOR   4
#macro RC_FLAG_WALK   1
#macro RC_FLAG_DOOR   2

// ---------------------------------------------------------------------------------------------------------------------
// UI
// ---------------------------------------------------------------------------------------------------------------------

function rc_ui_text(_x, _y, _text, _col = RC_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

/// A button: returns true on the frame it is clicked
function rc_ui_button(_x, _y, _w, _h, _label)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_hot ? RC_COL_BTN_HOT : RC_COL_BTN);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_colour(RC_COL_TEXT);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// The page title and its one-line help
function rc_draw_header(_title, _help)
{
    var _w = display_get_gui_width();
    draw_set_colour(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(0, 0, _w, 52, false);
    draw_set_alpha(1);
    rc_ui_text(16, 6, _title, RC_COL_ACCENT);
    rc_ui_text(16, 28, _help, RC_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = _w - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        rc_ui_text(_bx + 91, 14, "Back to menu", RC_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_rc_menu);
    }
    else rc_ui_text(_w - 16, 6, "Esc: menu", RC_COL_DIM, fa_right);
}

/// True when the mouse is over the header or the footer (clicks there are not for the world)
function rc_mouse_on_ui()
{
    var _my = device_mouse_y_to_gui(0);
    return _my < 52 || _my > display_get_gui_height() - 30;
}

/// Shows an error in the footer when a GMRecast call failed (code < 0). Returns the code
function rc_check(_code, _what)
{
    if (_code < 0) global.rc_last_message = _what + ": " + recast_error_name(_code) + ": " + recast_last_error();
    return _code;
}

/// Replaces a vertex buffer kept in a variable: deletes the old one
function rc_vb_free(_vb)
{
    if (_vb >= 0) vertex_delete_buffer(_vb);
    return -1;
}

// ---------------------------------------------------------------------------------------------------------------------
// 3D camera (orbit) and picking
// ---------------------------------------------------------------------------------------------------------------------

function RcCamera(_tx, _ty, _tz, _dist) constructor
{
    tx = _tx; ty = _ty; tz = _tz;
    dist = _dist;
    yaw = 225;       // degrees around the up axis
    pitch = 50;      // degrees above the ground
    view = matrix_build_identity();
    proj = matrix_build_identity();
    eye = [0, 0, 0];
    drag_x = 0; drag_y = 0; dragging = false;

    /// Keys / right-drag orbit, wheel zoom
    static update = function()
    {
        if (keyboard_check(vk_left)) yaw -= 2;
        if (keyboard_check(vk_right)) yaw += 2;
        if (keyboard_check(vk_up)) pitch = min(pitch + 1.5, 89);
        if (keyboard_check(vk_down)) pitch = max(pitch - 1.5, 8);
        if (mouse_check_button_pressed(mb_right)) { dragging = true; drag_x = window_mouse_get_x(); drag_y = window_mouse_get_y(); }
        if (!mouse_check_button(mb_right)) dragging = false;
        if (dragging)
        {
            yaw += (window_mouse_get_x() - drag_x) * 0.4;
            pitch = clamp(pitch + (window_mouse_get_y() - drag_y) * 0.3, 8, 89);
            drag_x = window_mouse_get_x(); drag_y = window_mouse_get_y();
        }
        if (mouse_wheel_up()) dist = max(dist * 0.9, 4);
        if (mouse_wheel_down()) dist = min(dist * 1.1, 200);
    };

    /// Builds the matrices (ZDown: up is -z)
    static build = function()
    {
        var _cp = dcos(pitch);
        eye = [tx + lengthdir_x(dist * _cp, yaw), ty + lengthdir_y(dist * _cp, yaw), tz - dist * dsin(pitch)];
        view = matrix_build_lookat(eye[0], eye[1], eye[2], tx, ty, tz, 0, 0, -1);
        // GameMaker flips y when it renders: with "up" = -z the fov and aspect are negative, or the world shows upside down
        proj = matrix_build_projection_perspective_fov(-60, -window_get_width() / max(1, window_get_height()), 0.1, 1000);
    };

    /// Builds the matrices and sets them for the 3D drawing that follows
    static apply = function()
    {
        build();
        matrix_set(matrix_view, view);
        matrix_set(matrix_projection, proj);
    };

    /// Window pixel -> world ray [ox, oy, oz, dx, dy, dz] (direction not normalised)
    static ray = function(_sx, _sy)
    {
        var _v = view, _p = proj;
        var _mx = 2 * (_sx / window_get_width() - 0.5) / _p[0];
        var _my = 2 * (_sy / window_get_height() - 0.5) / _p[5];
        return [eye[0], eye[1], eye[2],
            _v[2] + _mx * _v[0] + _my * _v[1],
            _v[6] + _mx * _v[4] + _my * _v[5],
            _v[10] + _mx * _v[8] + _my * _v[9]];
    };

    /// World point -> window pixel [x, y] (undefined behind the camera)
    static project = function(_x, _y, _z)
    {
        var _v = view, _p = proj;
        var _w = _v[2] * _x + _v[6] * _y + _v[10] * _z + _v[14];
        if (_w <= 0) return undefined;
        var _cx = _p[8] + _p[0] * (_v[0] * _x + _v[4] * _y + _v[8] * _z + _v[12]) / _w;
        var _cy = _p[9] + _p[5] * (_v[1] * _x + _v[5] * _y + _v[9] * _z + _v[13]) / _w;
        return [(0.5 + 0.5 * _cx) * window_get_width(), (0.5 + 0.5 * _cy) * window_get_height()];
    };
}

/// The first point of the navmesh under a window pixel: walks the camera ray in small steps and asks the navmesh
/// for the nearest polygon at each. Returns a RecastPoint (found = false when the ray misses)
function rc_pick_navmesh(_nav, _cam, _sx, _sy)
{
    var _r = _cam.ray(_sx, _sy);
    var _len = point_distance_3d(0, 0, 0, _r[3], _r[4], _r[5]);
    var _step = 0.2;
    var _dx = _r[3] / _len * _step, _dy = _r[4] / _len * _step, _dz = _r[5] / _len * _step;
    var _x = _r[0], _y = _r[1], _z = _r[2];
    for (var _i = 0; _i < 2000; _i++)
    {
        _x += _dx; _y += _dy; _z += _dz;
        if (_z > 1) break;   // below the lowest floor
        if (_z < -6) continue;   // above the highest floor
        var _p = recast_find_nearest(_nav, _x, _y, _z, 0.15, 0.25, 0);
        if (_p.found && abs(_p.x - _x) < 0.2 && abs(_p.y - _y) < 0.2)
        {
            // refine: meet the ray with the surface's height there, a few times (exact on flat ground)
            for (var _k = 0; _k < 4 && abs(_r[5]) > 0.0001; _k++)
            {
                var _t = (_p.z - _r[2]) / _r[5];
                var _q = recast_find_nearest(_nav, _r[0] + _r[3] * _t, _r[1] + _r[4] * _t, _p.z, 0.3, 0.5, 0);
                if (!_q.found) break;
                _p = _q;
            }
            return _p;
        }
    }
    return new RecastPoint();
}

// ---------------------------------------------------------------------------------------------------------------------
// Meshes for drawing (same vertex format as GMRecast's debug geometry: position 3d + colour)
// ---------------------------------------------------------------------------------------------------------------------

function rc_vb_quad(_vb, _ax, _ay, _az, _bx, _by, _bz, _cx, _cy, _cz, _dx, _dy, _dz, _col)
{
    vertex_position_3d(_vb, _ax, _ay, _az); vertex_colour(_vb, _col, 1);
    vertex_position_3d(_vb, _bx, _by, _bz); vertex_colour(_vb, _col, 1);
    vertex_position_3d(_vb, _cx, _cy, _cz); vertex_colour(_vb, _col, 1);
    vertex_position_3d(_vb, _ax, _ay, _az); vertex_colour(_vb, _col, 1);
    vertex_position_3d(_vb, _cx, _cy, _cz); vertex_colour(_vb, _col, 1);
    vertex_position_3d(_vb, _dx, _dy, _dz); vertex_colour(_vb, _col, 1);
}

/// A unit-sized box (x, y -0.5..0.5, z -1..0: standing on the ground, ZDown) for drawing agents
function rc_make_agent_vb(_col)
{
    var _vb = vertex_create_buffer();
    vertex_begin(_vb, recast_debug_format());
    var _top = _col, _side = merge_colour(_col, c_black, 0.25), _dark = merge_colour(_col, c_black, 0.5);
    rc_vb_quad(_vb, -0.5, -0.5, -1, 0.5, -0.5, -1, 0.5, 0.5, -1, -0.5, 0.5, -1, _top);
    rc_vb_quad(_vb, -0.5, -0.5, 0, 0.5, -0.5, 0, 0.5, -0.5, -1, -0.5, -0.5, -1, _side);
    rc_vb_quad(_vb, -0.5, 0.5, 0, 0.5, 0.5, 0, 0.5, 0.5, -1, -0.5, 0.5, -1, _dark);
    rc_vb_quad(_vb, -0.5, -0.5, 0, -0.5, 0.5, 0, -0.5, 0.5, -1, -0.5, -0.5, -1, _dark);
    rc_vb_quad(_vb, 0.5, -0.5, 0, 0.5, 0.5, 0, 0.5, 0.5, -1, 0.5, -0.5, -1, _side);
    // a nose on +x, to see where it faces
    rc_vb_quad(_vb, 0.5, -0.15, -0.75, 0.8, -0.15, -0.75, 0.8, 0.15, -0.75, 0.5, 0.15, -0.75, c_white);
    vertex_end(_vb);
    vertex_freeze(_vb);
    return _vb;
}

// ---------------------------------------------------------------------------------------------------------------------
// Demo levels
// ---------------------------------------------------------------------------------------------------------------------

/// The 3D level (units: metres; ZDown so heights are negative z). Returns a struct with the geometry handle and
/// the part ids the level page changes at run time
function rc_build_level_geom()
{
    var _g = recast_geom_create();
    var _lv = { geom: _g, gate: 0, size: 20 };
    // floor (top at z = 0), solid 1 m thick
    recast_geom_add_box(_g, -20, -20, 0, 20, 20, 1, RC_AREA_GROUND);
    // outer walls are not needed (the floor's edge is a navmesh edge); inner walls: area 0 = solid, never walkable
    recast_geom_add_box(_g, -14, -2, -3, 2, -1, 0, 0);
    recast_geom_add_box(_g, 5, -2, -3, 20, -1, 0, 0);
    recast_geom_add_box(_g, -2, -20, -3, -1, -9, 0, 0);
    recast_geom_add_box(_g, -2, -6, -3, -1, -2, 0, 0);
    // the gate: a wall piece in the gap between the two walls of row y -2..-1 (G opens / closes it)
    _lv.gate = recast_geom_add_box(_g, 2, -2, -3, 5, -1, 0, 0);
    // pillars
    for (var _i = 0; _i < 4; _i++)
    {
        var _px = -15 + _i * 4;
        recast_geom_add_box(_g, _px, -15, -3, _px + 1, -14, 0, 0);
    }
    // a raised platform 2 m high (top at z = -2) and a ramp up to it, made of raw triangles (a vertex buffer layout)
    recast_geom_add_box(_g, 8, 8, -2, 16, 16, 0, RC_AREA_GROUND);
    var _b = buffer_create(6 * 12, buffer_fixed, 1);
    // facing up = corners counter-clockwise seen from above on screen (x right, y down)
    var _ramp = [10, 2, 0, 14, 8, -2, 14, 2, 0, 10, 2, 0, 10, 8, -2, 14, 8, -2];
    for (var _i = 0; _i < 18; _i++) buffer_write(_b, buffer_f32, _ramp[_i]);
    recast_geom_add_triangles(_g, _b, 0, 6, 12, RC_AREA_GROUND);
    buffer_delete(_b);
    // a pond: area 2 (water), walkable but costly with the demo's filter
    recast_geom_add_area_box(_g, -16, 5, -1, -6, 15, 1, RC_AREA_WATER);
    // a jump down from the platform's east edge (one way)
    recast_geom_add_link(_g, 15.6, 12, -2, 18, 12, 0, 0.6, false, RC_AREA_GROUND, RC_FLAG_WALK);
    return _lv;
}

/// The level's navmesh settings (agent 0.4 m radius, 2 m tall; tiles of 32 cells so G rebuilds only nearby tiles)
function rc_level_config()
{
    var _c = new RecastConfig();
    _c.agent_radius = 0.4;
    _c.agent_height = 2.0;
    _c.agent_max_climb = 0.5;
    _c.cell_size = 0.2;
    _c.cell_height = 0.1;
    _c.tile_size = 32;
    return _c;
}

/// The 2D top-down map, in room pixels (agent radius 10 px). Returns { geom, walls } (walls: [x1, y1, x2, y2] each)
function rc_build_topdown_geom(_x1, _y1, _x2, _y2)
{
    var _g = recast_geom_create();
    recast_geom_add_rect(_g, _x1, _y1, _x2, _y2, 0, RC_AREA_GROUND);
    var _walls = [
        [_x1 + 300, _y1, _x1 + 320, _y1 + 380],
        [_x1 + 300, _y1 + 460, _x1 + 320, _y2],
        [_x1 + 620, _y1 + 160, _x1 + 920, _y1 + 180],
        [_x1 + 620, _y1 + 180, _x1 + 640, _y1 + 470],
        [_x1 + 900, _y1 + 180, _x1 + 920, _y1 + 250],
        [_x1 + 900, _y1 + 330, _x1 + 920, _y1 + 470],
        [_x1 + 640, _y1 + 450, _x1 + 900, _y1 + 470],
    ];
    // walls are solid boxes 50 px tall (area 0): Recast keeps the agent's radius away from them
    for (var _i = 0; _i < array_length(_walls); _i++)
    {
        var _w = _walls[_i];
        recast_geom_add_box(_g, _w[0], _w[1], -50, _w[2], _w[3], 0, 0);
    }
    // mud (area 3) between the hero's side and the rest; a door (area 4, flag 2) in the room's east wall gap
    var _poly = buffer_create(5 * 8, buffer_fixed, 1);
    var _pts = [_x1 + 360, _y1 + 40, _x1 + 560, _y1 + 20, _x1 + 600, _y1 + 260, _x1 + 470, _y1 + 330, _x1 + 350, _y1 + 220];
    for (var _i = 0; _i < 10; _i++) buffer_write(_poly, buffer_f32, _pts[_i]);
    recast_geom_add_area_polygon(_g, _poly, 0, 5, -10, 10, RC_AREA_MUD);
    buffer_delete(_poly);
    recast_geom_add_area_box(_g, _x1 + 890, _y1 + 250, -10, _x1 + 930, _y1 + 330, 10, RC_AREA_DOOR);
    recast_geom_set_area_flags(_g, RC_AREA_DOOR, RC_FLAG_WALK | RC_FLAG_DOOR);
    return { geom: _g, walls: _walls };
}

function rc_topdown_config()
{
    var _c = new RecastConfig();
    _c.agent_radius = 10;
    _c.agent_height = 40;
    _c.agent_max_climb = 10;
    _c.cell_size = 4;
    _c.cell_height = 2;
    return _c;
}

/// Sets the demo's colours for its areas in the debug drawing
function rc_demo_area_colours()
{
    recast_debug_set_area_color(RC_AREA_GROUND, make_colour_rgb(60, 140, 230), 0.5);
    recast_debug_set_area_color(RC_AREA_WATER, make_colour_rgb(40, 200, 230), 0.6);
    recast_debug_set_area_color(RC_AREA_MUD, make_colour_rgb(150, 100, 50), 0.7);
    recast_debug_set_area_color(RC_AREA_DOOR, make_colour_rgb(240, 170, 40), 0.7);
}
