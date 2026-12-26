// GMRecast demo: the self-test. rc_run_checks() returns an array of { name, pass, detail }.
// Every check builds its own small level, so they do not depend on each other; every handle is destroyed at the end.

function rc_cfg(_radius, _cell, _axes = RecastAxes.ZDown)
{
    var _c = new RecastConfig();
    _c.axes = _axes;
    _c.agent_radius = _radius;
    _c.cell_size = _cell;
    return _c;
}

function rc_near(_a, _b, _tol) { return abs(_a - _b) <= _tol; }

/// The test map "C": a 40 x 40 floor with a 2 x 30 wall from (19, 0) to (21, 30), 3 high, in any axes mode.
/// Coordinates are given as ground (a, b) + height h and placed by the axes
function rc_map_c(_axes)
{
    var _g = recast_geom_create();
    recast_geom_set_axes(_g, _axes);
    recast_geom_add_rect(_g, 0, 0, 40, 40, 0, 1);
    switch (_axes)
    {
        case RecastAxes.ZDown: recast_geom_add_box(_g, 19, 0, -3, 21, 30, 0, 0); break;
        case RecastAxes.ZUp:   recast_geom_add_box(_g, 19, 0, 0, 21, 30, 3, 0); break;
        case RecastAxes.YUp:   recast_geom_add_box(_g, 19, 0, 0, 21, 3, 30, 0); break;
    }
    return _g;
}

/// A ground point (a, b) at height 0 as [x, y, z] in an axes mode
function rc_ground(_axes, _a, _b) { return (_axes == RecastAxes.YUp) ? [_a, 0, _b] : [_a, _b, 0]; }

/// A quad (two triangles) as raw f32 positions in a new buffer, corners in the order given
function rc_quad_buffer(_pts)
{
    var _b = buffer_create(6 * 12, buffer_fixed, 1);
    var _order = [0, 1, 2, 0, 2, 3];
    for (var _i = 0; _i < 6; _i++)
    {
        var _p = _pts[_order[_i]];
        buffer_write(_b, buffer_f32, _p[0]);
        buffer_write(_b, buffer_f32, _p[1]);
        buffer_write(_b, buffer_f32, _p[2]);
    }
    return _b;
}

/// How many triangles of a one-quad geometry are walkable (navmesh info), -1 when the build failed
function rc_walkable_quad(_axes, _pts, _two_sided)
{
    var _g = recast_geom_create();
    recast_geom_set_axes(_g, _axes);
    var _b = rc_quad_buffer(_pts);
    recast_geom_add_triangles(_g, _b, 0, 6, 12, 1);
    buffer_delete(_b);
    var _c = rc_cfg(0.5, 0.25, _axes);
    _c.two_sided = _two_sided;
    var _n = recast_navmesh_build(_g, _c);
    var _w = -1;
    if (_n > 0) { _w = recast_navmesh_get_info(_n).walkable_triangles; recast_navmesh_destroy(_n); }
    recast_geom_destroy(_g);
    return _w;
}

function rc_run_checks()
{
    var _res = [];
    var _add = method({ res: _res }, function(_name, _pass, _detail = "")
    {
        array_push(res, { name: _name, pass: bool(_pass), detail: string(_detail) });
    });
    var _pb = buffer_create(256 * 16, buffer_fixed, 1);
    var _t0 = get_timer();

    // ---- general and errors -------------------------------------------------------------------------------------
    var _v = recast_get_version();
    _add("version", is_string(_v) && string_pos("GMRecast", _v) > 0, _v);
    _add("is_valid(0) is false", !recast_is_valid(0));
    var _e = recast_geom_destroy(123456);
    _add("bad handle -> InvalidHandle", _e == RecastError.InvalidHandle && recast_last_error_code() == RecastError.InvalidHandle
        && recast_last_error() != "", $"{_e} '{recast_last_error()}'");
    var _g = recast_geom_create();
    _e = recast_navmesh_build(_g, undefined);
    _add("empty geometry -> NoGeometry", _e == RecastError.NoGeometry, recast_error_name(_e));
    var _small = buffer_create(16, buffer_fixed, 1);
    _e = recast_geom_add_triangles(_g, _small, 0, 3, 12, 1);
    _add("triangles past the buffer's end -> error", _e < 0, recast_error_name(_e));
    _e = recast_geom_add_triangles(_g, _small, 0, 4, 12, 1);
    _add("vertex_count not a multiple of 3 -> error", _e < 0, recast_error_name(_e));
    buffer_delete(_small);
    recast_geom_add_rect(_g, 0, 0, 10, 10, 0, 1);
    var _bad = new RecastConfig();
    _bad.agent_radius = -1;
    _e = recast_navmesh_build(_g, _bad);
    _add("agent_radius -1 -> InvalidArgument", _e == RecastError.InvalidArgument, recast_error_name(_e));
    _bad = new RecastConfig();
    _bad.bounds_min_x = 0;
    _e = recast_navmesh_build(_g, _bad);
    _add("only some bounds -> InvalidArgument", _e == RecastError.InvalidArgument, recast_error_name(_e));
    var _gi = recast_geom_get_info(_g);
    _add("geom info", _gi.error == RecastError.Ok && _gi.parts == 1 && _gi.triangles == 2 && rc_near(_gi.max_x, 10, 0.001),
        $"parts={_gi.parts} tris={_gi.triangles} max_x={_gi.max_x}");
    recast_geom_destroy(_g);

    // ---- a flat 100 x 100 floor (2D top-down, ZDown) --------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_add_rect(_g, 0, 0, 100, 100, 0, 1);
    var _n = recast_navmesh_build(_g, rc_cfg(1, 0.5));
    _add("flat build", _n > 0, _n > 0 ? "" : recast_last_error());
    if (_n > 0)
    {
        var _i = recast_navmesh_get_info(_n);
        _add("flat info", _i.kind == RecastMeshKind.Solo && _i.tiles == 1 && _i.polys > 0 && rc_near(_i.agent_radius, 1, 0.001),
            $"kind={_i.kind} tiles={_i.tiles} polys={_i.polys} {_i.build_ms} ms");
        var _p = recast_find_nearest(_n, 50, 50, -5, 2, 10, 0);
        _add("nearest point", _p.found && rc_near(_p.x, 50, 0.01) && rc_near(_p.y, 50, 0.01) && abs(_p.z) < 0.3 && _p.poly > 0,
            $"{_p.x},{_p.y},{_p.z} poly={_p.poly}");
        var _r = recast_find_path(_n, 10, 50, 0, 90, 50, 0, 0, _pb, 0, 256, RecastPathOptions.None);
        var _pts = recast_path_buffer_read(_pb, 0, max(0, _r.count));
        _add("straight path", _r.found && !_r.partial && _r.count == 2 && rc_near(_r.length, 80, 0.5)
            && (_pts[0].flags & RecastPointFlags.Start) && (_pts[1].flags & RecastPointFlags.End),
            $"count={_r.count} length={_r.length}");
        _r = recast_find_path(_n, 10, 50, 0, 90, 50, 0, 0, _pb, 0, 1, 0);
        _add("path into a 1-point buffer: count 1 of 2", _r.found && _r.count == 1 && _r.total == 2, $"count={_r.count} total={_r.total}");
        _r = recast_find_path(_n, 10, 50, 0, 90, 50, 0, 0, _pb, 0, 0, 0);
        _add("path with max_points 0: length only", _r.found && _r.count == 0 && rc_near(_r.length, 80, 0.5), $"count={_r.count} length={_r.length}");
        _r = recast_find_path(_n, 10, 50, 0, 90, 50, 0, 0, _pb, 0, -1, 0);
        _add("path with max_points -1 -> InvalidArgument", _r.error == RecastError.InvalidArgument, recast_error_name(_r.error));
        var _inside = true;
        for (var _k = 0; _k < 50; _k++)
        {
            _p = recast_random_point(_n, 0);
            if (!_p.found || _p.x < 0.9 || _p.x > 99.1 || _p.y < 0.9 || _p.y > 99.1 || abs(_p.z) > 0.5) { _inside = false; break; }
        }
        _add("random points on the floor", _inside, _p.found ? $"{_p.x},{_p.y},{_p.z}" : recast_last_error());
        recast_set_seed(7); var _a = recast_random_point(_n, 0);
        recast_set_seed(7); var _b = recast_random_point(_n, 0);
        _add("set_seed repeats random points", _a.found && _a.x == _b.x && _a.y == _b.y, $"{_a.x} {_b.x}");
        _p = recast_random_point_around(_n, 50, 50, 0, 10, 0);
        _add("random point around", _p.found && point_distance(50, 50, _p.x, _p.y) < 25, $"{_p.x},{_p.y}");
        var _w = recast_distance_to_wall(_n, 50, 50, 0, 100, 0);
        _add("distance to wall", _w.found && _w.distance > 47 && _w.distance < 50, $"{_w.distance}");
        _p = recast_move_along_surface(_n, 50, 50, 0, 150, 50, 0, 0);
        _add("move along surface stops at the edge", _p.found && _p.x <= 100 && _p.x > 95, $"{_p.x}");
        var _rc = recast_raycast(_n, 10, 10, 0, 90, 90, 0, 0);
        _add("raycast on open floor", _rc.error == RecastError.Ok && !_rc.hit, $"hit={_rc.hit} t={_rc.t}");
        recast_navmesh_destroy(_n);
        _add("destroyed navmesh is invalid", !recast_is_valid(_n) && recast_find_nearest(_n, 50, 50, 0, 1, 1, 0).error == RecastError.InvalidHandle);
    }
    recast_geom_destroy(_g);

    // ---- the transform (matrix) -------------------------------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_set_matrix(_g, matrix_build(100, 0, 0, 0, 0, 0, 1, 1, 1));
    recast_geom_add_rect(_g, 0, 0, 10, 10, 0, 1);
    recast_geom_reset_transform(_g);
    _n = recast_navmesh_build(_g, rc_cfg(0.5, 0.25));
    if (_n > 0)
    {
        var _in = recast_find_nearest(_n, 105, 5, 0, 0.5, 1, 0), _out = recast_find_nearest(_n, 5, 5, 0, 0.5, 1, 0);
        _add("transform moves triangles", _in.found && !_out.found, $"in={_in.found} out={_out.found}");
        recast_navmesh_destroy(_n);
    }
    else _add("transform moves triangles", false, recast_last_error());
    recast_geom_destroy(_g);

    // ---- a wall to walk around, in all three axes modes -------------------------------------------------------------
    var _lens = [];
    var _axes_list = [RecastAxes.ZDown, RecastAxes.ZUp, RecastAxes.YUp];
    var _axes_names = ["ZDown", "ZUp", "YUp"];
    for (var _ai = 0; _ai < 3; _ai++)
    {
        var _ax = _axes_list[_ai];
        _g = rc_map_c(_ax);
        _n = recast_navmesh_build(_g, rc_cfg(0.5, 0.25, _ax));
        if (_n <= 0) { _add(_axes_names[_ai] + ": build", false, recast_last_error()); recast_geom_destroy(_g); continue; }
        var _s = rc_ground(_ax, 10, 5), _d = rc_ground(_ax, 30, 5);
        var _r = recast_find_path(_n, _s[0], _s[1], _s[2], _d[0], _d[1], _d[2], 0, _pb, 0, 256, 0);
        _lens[_ai] = _r.length;
        // every corner stays out of the wall (19..21 x 0..30 on the ground) and on the floor
        var _ok = _r.found && !_r.partial && _r.length > 50 && _r.count >= 3;
        var _pts = recast_path_buffer_read(_pb, 0, max(0, _r.count));
        for (var _k = 0; _k < array_length(_pts); _k++)
        {
            var _pa = _pts[_k].x, _pbb = (_ax == RecastAxes.YUp) ? _pts[_k].z : _pts[_k].y;
            var _h = (_ax == RecastAxes.YUp) ? _pts[_k].y : _pts[_k].z;
            if (_pa > 18.6 && _pa < 21.4 && _pbb < 30.4) _ok = false;
            if (abs(_h) > 0.3) _ok = false;
        }
        _add(_axes_names[_ai] + ": path around the wall", _ok, $"found={_r.found} count={_r.count} length={_r.length}");
        var _rc = recast_raycast(_n, _s[0], _s[1], _s[2], _d[0], _d[1], _d[2], 0);
        _add(_axes_names[_ai] + ": raycast hits the wall", _rc.hit && rc_near(_rc.x, 18.5, 0.6),
            $"hit={_rc.hit} x={_rc.x} t={_rc.t} n={_rc.nx},{_rc.ny},{_rc.nz}");
        var _s2 = rc_ground(_ax, 10, 35), _d2 = rc_ground(_ax, 30, 35);
        _rc = recast_raycast(_n, _s2[0], _s2[1], _s2[2], _d2[0], _d2[1], _d2[2], 0);
        _add(_axes_names[_ai] + ": raycast past the wall's end", !_rc.hit, $"hit={_rc.hit} t={_rc.t}");
        recast_navmesh_destroy(_n);
        recast_geom_destroy(_g);
    }
    if (array_length(_lens) == 3)
        _add("same path in every axes mode", rc_near(_lens[0], _lens[1], 0.3) && rc_near(_lens[0], _lens[2], 0.3), $"{_lens[0]} {_lens[1]} {_lens[2]}");

    // ---- winding: which triangles face up -----------------------------------------------------------------------------
    // ZDown (room coordinates): counter-clockwise on screen (y down) faces up
    var _zd_up = [[0, 0, 0], [0, 10, 0], [10, 10, 0], [10, 0, 0]];
    var _zd_down = [[0, 0, 0], [10, 0, 0], [10, 10, 0], [0, 10, 0]];
    var _w1 = rc_walkable_quad(RecastAxes.ZDown, _zd_up, false), _w2 = rc_walkable_quad(RecastAxes.ZDown, _zd_down, false);
    var _w3 = rc_walkable_quad(RecastAxes.ZDown, _zd_down, true);
    _add("ZDown winding (one-sided, two_sided)", _w1 == 2 && _w2 == -1 && _w3 == 2, $"{_w1} {_w2} {_w3}");
    // ZUp (maths coordinates, y up): counter-clockwise seen from above faces up
    _w1 = rc_walkable_quad(RecastAxes.ZUp, _zd_down, false); _w2 = rc_walkable_quad(RecastAxes.ZUp, _zd_up, false);
    _add("ZUp winding", _w1 == 2 && _w2 == -1, $"{_w1} {_w2}");
    var _yu_up = [[0, 0, 0], [0, 0, 10], [10, 0, 10], [10, 0, 0]];
    var _yu_down = [[0, 0, 0], [10, 0, 0], [10, 0, 10], [0, 0, 10]];
    _w1 = rc_walkable_quad(RecastAxes.YUp, _yu_up, false); _w2 = rc_walkable_quad(RecastAxes.YUp, _yu_down, false);
    _add("YUp winding", _w1 == 2 && _w2 == -1, $"{_w1} {_w2}");

    // ---- a slope and a step (3D) -------------------------------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_add_box(_g, 0, 0, 0, 10, 10, 1, 1);           // low floor, top z = 0
    recast_geom_add_box(_g, 20, 0, -3, 30, 10, 0, 1);         // high floor, top z = -3
    var _ramp_b = rc_quad_buffer([[10, 2, 0], [10, 8, 0], [20, 8, -3], [20, 2, -3]]);   // 17 degrees
    recast_geom_add_triangles(_g, _ramp_b, 0, 6, 12, 1);
    buffer_delete(_ramp_b);
    var _cfg3 = rc_cfg(0.4, 0.2);
    _cfg3.agent_max_climb = 0.4;
    _n = recast_navmesh_build(_g, _cfg3);
    if (_n > 0)
    {
        var _r = recast_find_path(_n, 2, 5, 0, 28, 5, -3, 0, _pb, 0, 256, 0);
        var _pts = recast_path_buffer_read(_pb, 0, max(0, _r.count));
        var _last = _r.count > 0 ? _pts[_r.count - 1] : { z: 99 };
        _add("3D: path up a ramp", _r.found && !_r.partial && rc_near(_last.z, -3, 0.3), $"count={_r.count} end z={_last.z}");
        var _top = recast_find_nearest(_n, 25, 5, -6, 1, 6, 0);
        _add("3D: nearest point on the high floor", _top.found && rc_near(_top.z, -3, 0.3), $"z={_top.z}");
        recast_navmesh_destroy(_n);
    }
    else _add("3D: ramp build", false, recast_last_error());
    // now a 3 m wall instead of the ramp: the high floor is not reachable
    recast_geom_clear(_g);
    recast_geom_add_box(_g, 0, 0, 0, 10, 10, 1, 1);
    recast_geom_add_box(_g, 10, 0, -3, 20, 10, 0, 1);
    _n = recast_navmesh_build(_g, _cfg3);
    if (_n > 0)
    {
        var _r = recast_find_path(_n, 2, 5, 0, 18, 5, -3, 0, _pb, 0, 256, 0);
        _add("3D: a 3 m step is not climbed", !_r.found || _r.partial, $"found={_r.found} partial={_r.partial}");
        recast_navmesh_destroy(_n);
    }
    recast_geom_destroy(_g);

    // ---- areas, filters and flags ---------------------------------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_add_rect(_g, 0, 0, 60, 30, 0, 1);
    recast_geom_add_area_box(_g, 25, -1, -2, 35, 22, 2, 2);    // water across most of the strip
    recast_geom_add_box(_g, 44, 0, -3, 46, 12, 0, 0);          // a wall with a door gap 12..18 ...
    recast_geom_add_box(_g, 44, 18, -3, 46, 30, 0, 0);
    recast_geom_add_area_box(_g, 43, 11, -2, 47, 19, 2, 4);    // ... marked as area 4
    recast_geom_set_area_flags(_g, 4, 1 | 2);
    _n = recast_navmesh_build(_g, rc_cfg(0.5, 0.25));
    if (_n > 0)
    {
        var _r1 = recast_find_path(_n, 5, 5, 0, 40, 5, 0, 0, _pb, 0, 256, RecastPathOptions.AreaCrossings);
        var _pts = recast_path_buffer_read(_pb, 0, max(0, _r1.count));
        var _wet = false;
        for (var _k = 0; _k < array_length(_pts); _k++) if (_pts[_k].area == 2) _wet = true;
        _add("default filter walks through water", _r1.found && rc_near(_r1.length, 35, 0.6) && _wet,
            $"length={_r1.length} count={_r1.count} wet={_wet}");
        var _f = recast_filter_create();
        recast_filter_set_area_cost(_f, 2, 10);
        _add("filter area cost", rc_near(recast_filter_get_area_cost(_f, 2), 10, 0.0001) && rc_near(recast_filter_get_area_cost(_f, 1), 1, 0.0001));
        var _r2 = recast_find_path(_n, 5, 5, 0, 40, 5, 0, _f, _pb, 0, 256, 0);
        _add("costly water is avoided", _r2.found && !_r2.partial && _r2.length > _r1.length + 15, $"length={_r2.length}");
        var _rd = recast_find_path(_n, 40, 15, 0, 55, 15, 0, 0, _pb, 0, 256, 0);
        _add("door: open by default", _rd.found && !_rd.partial, $"length={_rd.length}");
        recast_filter_set_exclude_flags(_f, 2);
        _add("filter flags", recast_filter_get_exclude_flags(_f) == 2 && recast_filter_get_include_flags(_f) == 0xffff,
            $"{recast_filter_get_include_flags(_f)} {recast_filter_get_exclude_flags(_f)}");
        _rd = recast_find_path(_n, 40, 15, 0, 55, 15, 0, _f, _pb, 0, 256, 0);
        _add("door: excluded flag blocks it", !_rd.found || _rd.partial, $"found={_rd.found} partial={_rd.partial}");
        var _pw = recast_find_nearest(_n, 30, 10, 0, 1, 2, 0);
        _add("poly area in the water", _pw.found && _pw.area == 2 && recast_poly_get_area(_n, _pw.poly) == 2, $"{_pw.area}");
        recast_poly_set_flags(_n, _pw.poly, 5);
        _add("poly flags set / get", recast_poly_get_flags(_n, _pw.poly) == 5);
        _add("poly 0 -> error", recast_poly_get_flags(_n, 0) < 0);
        recast_filter_destroy(_f);
        _add("destroyed filter -> InvalidHandle", recast_find_path(_n, 5, 5, 0, 40, 5, 0, _f, _pb, 0, 256, 0).error == RecastError.InvalidHandle);
        recast_navmesh_destroy(_n);
    }
    else _add("areas build", false, recast_last_error());
    recast_geom_destroy(_g);

    // ---- off-mesh links ----------------------------------------------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_add_rect(_g, 0, 0, 10, 10, 0, 1);
    recast_geom_add_rect(_g, 14, 0, 24, 10, 0, 1);
    _n = recast_navmesh_build(_g, rc_cfg(0.5, 0.25));
    var _r = recast_find_path(_n, 5, 5, 0, 19, 5, 0, 0, _pb, 0, 256, 0);
    _add("no link: islands are apart", _n > 0 && (!_r.found || _r.partial), $"found={_r.found} partial={_r.partial}");
    recast_navmesh_destroy(_n);
    var _link = recast_geom_add_link(_g, 9.2, 5, 0, 14.8, 5, 0, 0.6, true, 1, 1);
    _n = recast_navmesh_build(_g, rc_cfg(0.5, 0.25));
    if (_n > 0)
    {
        _r = recast_find_path(_n, 5, 5, 0, 19, 5, 0, 0, _pb, 0, 256, 0);
        var _pts = recast_path_buffer_read(_pb, 0, max(0, _r.count));
        var _has_link = false;
        for (var _k = 0; _k < array_length(_pts); _k++) if (_pts[_k].flags & RecastPointFlags.Link) _has_link = true;
        _add("link: path jumps the gap", _link > 0 && _r.found && !_r.partial && _has_link, $"count={_r.count} link point={_has_link}");
        _r = recast_find_path(_n, 19, 5, 0, 5, 5, 0, 0, _pb, 0, 256, 0);
        _add("link: both ways", _r.found && !_r.partial);
        _add("link counted", recast_navmesh_get_info(_n).links == 1);
        recast_navmesh_destroy(_n);
    }
    else _add("link build", false, recast_last_error());
    recast_geom_remove(_g, _link);
    _add("geom_remove(link)", recast_geom_get_info(_g).links == 0);
    recast_geom_destroy(_g);

    // ---- tiled: runtime tile rebuild -----------------------------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_add_rect(_g, 0, 0, 64, 64, 0, 1);
    var _wall = recast_geom_add_box(_g, 30, 0, -3, 34, 64, 0, 0);
    recast_geom_set_enabled(_g, _wall, false);
    var _ct = rc_cfg(0.5, 0.5);
    _ct.tile_size = 32;
    _n = recast_navmesh_build(_g, _ct);
    if (_n > 0)
    {
        var _i = recast_navmesh_get_info(_n);
        _add("tiled info", _i.kind == RecastMeshKind.Tiled && _i.tiles_x == 4 && _i.tiles_y == 4 && _i.tiles >= 16,
            $"kind={_i.kind} {_i.tiles_x}x{_i.tiles_y} tiles={_i.tiles}");
        _add("tile of a point", recast_navmesh_tile_x(_n, 20, 40, 0) == 1 && recast_navmesh_tile_y(_n, 20, 40, 0) == 2,
            $"{recast_navmesh_tile_x(_n, 20, 40, 0)},{recast_navmesh_tile_y(_n, 20, 40, 0)}");
        var _clear = !recast_raycast(_n, 10, 32, 0, 54, 32, 0, 0).hit;
        recast_geom_set_enabled(_g, _wall, true);
        var _rb = recast_navmesh_rebuild_area(_n, _g, 30, 0, -3, 34, 64, 0);
        var _blocked = recast_raycast(_n, 10, 32, 0, 54, 32, 0, 0).hit;
        var _path = recast_find_path(_n, 10, 32, 0, 54, 32, 0, 0, _pb, 0, 256, 0);
        _add("rebuild area adds the wall", _clear && _rb >= 4 && _blocked && (!_path.found || _path.partial),
            $"clear={_clear} rebuilt={_rb} blocked={_blocked} path={_path.found}/{_path.partial}");
        recast_geom_set_enabled(_g, _wall, false);
        _rb = recast_navmesh_rebuild_area(_n, _g, 30, 0, -3, 34, 64, 0);
        _add("rebuild area removes it again", _rb >= 4 && !recast_raycast(_n, 10, 32, 0, 54, 32, 0, 0).hit, $"rebuilt={_rb}");
        _e = recast_navmesh_remove_tile(_n, 0, 0);
        var _gone = !recast_find_nearest(_n, 5, 5, 0, 0.5, 1, 0).found;
        _e = recast_navmesh_rebuild_tile(_n, _g, 0, 0);
        var _back = recast_find_nearest(_n, 5, 5, 0, 0.5, 1, 0).found;
        _add("remove / rebuild one tile", _gone && _back && _e >= 0, $"gone={_gone} back={_back} {recast_error_name(_e)}");
        _add("rebuild a tile outside the grid -> error", recast_navmesh_rebuild_tile(_n, _g, 40, 40) < 0);

        // save and load (tiled)
        var _size = recast_navmesh_save_size(_n);
        var _sb = buffer_create(_size, buffer_fixed, 1);
        var _wr = recast_navmesh_save(_n, _sb, 0);
        var _n2 = recast_navmesh_load(_sb, 0, _wr);
        var _p1 = recast_find_path(_n, 2, 2, 0, 60, 60, 0, 0, _pb, 0, 256, 0);
        var _p2 = _n2 > 0 ? recast_find_path(_n2, 2, 2, 0, 60, 60, 0, 0, _pb, 0, 256, 0) : _p1;
        _add("tiled save / load", _wr == _size && _n2 > 0 && rc_near(_p1.length, _p2.length, 0.001)
            && recast_navmesh_get_info(_n2).tiles == recast_navmesh_get_info(_n).tiles,
            $"size={_size} written={_wr} loaded={_n2} {_p1.length} {_p2.length}");
        _add("save into a small buffer -> BufferTooSmall", recast_navmesh_save(_n, _pb, 0) == RecastError.BufferTooSmall || _size <= buffer_get_size(_pb));
        _add("load with a cut size -> InvalidData", recast_navmesh_load(_sb, 0, _wr div 2) == RecastError.InvalidData);
        buffer_poke(_sb, 0, buffer_u8, ord("X"));
        _add("load of other data -> InvalidData", recast_navmesh_load(_sb, 0, _wr) == RecastError.InvalidData);
        buffer_delete(_sb);
        if (_n2 > 0) recast_navmesh_destroy(_n2);

        // save / load through a file (GMRecast_Tools)
        var _file = game_save_id + "gmrecast_autotest_nav.bin";
        var _saved = recast_navmesh_save_file(_n, _file);
        var _n3 = recast_navmesh_load_file(_file);
        _add("save / load a file", _saved && _n3 > 0, $"{_saved} {_n3}");
        if (_n3 > 0) recast_navmesh_destroy(_n3);
        file_delete(_file);
        recast_navmesh_destroy(_n);
    }
    else _add("tiled build", false, recast_last_error());
    recast_geom_destroy(_g);

    // ---- obstacles (tile cache) -----------------------------------------------------------------------------------------
    _g = recast_geom_create();
    recast_geom_add_rect(_g, 0, 0, 40, 40, 0, 1);
    var _co = rc_cfg(0.5, 0.25);
    _co.obstacles = true;
    _co.tile_size = 48;
    _n = recast_navmesh_build(_g, _co);
    if (_n > 0)
    {
        var _i = recast_navmesh_get_info(_n);
        _add("obstacles info", _i.kind == RecastMeshKind.Obstacles && _i.tiles_x == 4 && _i.max_obstacles > 0, $"kind={_i.kind} tiles_x={_i.tiles_x}");
        var _ob = recast_obstacle_add_cylinder(_n, 20, 20, 0, 3, 2);
        var _steps = 0;
        while (recast_navmesh_update(_n, 0) == 0 && _steps < 100) _steps++;
        var _hit = recast_raycast(_n, 10, 20, 0, 30, 20, 0, 0);
        _add("cylinder obstacle blocks", _ob > 0 && _hit.hit && rc_near(_hit.x, 16.5, 0.8), $"id={_ob} steps={_steps} hit={_hit.hit} x={_hit.x}");
        var _bx = recast_obstacle_add_box(_n, 5, 30, -2, 8, 34, 0);
        var _ox = recast_obstacle_add_oriented_box(_n, 30, 8, 0, 3, 1, 0.5, 90);
        while (recast_navmesh_update(_n, 0) == 0 && _steps < 200) _steps++;
        _add("box obstacles", _bx > 0 && _ox > 0 && recast_navmesh_get_info(_n).obstacles == 3, $"{_bx} {_ox} n={recast_navmesh_get_info(_n).obstacles}");
        // the oriented box at 90 degrees is long along y (3) and thin along x (1): blocks a line along x at y = 8
        var _h1 = recast_raycast(_n, 25, 8, 0, 35, 8, 0, 0).hit, _h2 = recast_raycast(_n, 25, 12.5, 0, 35, 12.5, 0, 0).hit;
        _add("oriented box angle", _h1 && !_h2, $"through={_h1} beside={_h2}");
        recast_obstacle_remove(_n, _ob);
        while (recast_navmesh_update(_n, 0) == 0 && _steps < 300) _steps++;
        _add("removed obstacle clears", !recast_raycast(_n, 10, 20, 0, 30, 20, 0, 0).hit && recast_navmesh_get_info(_n).obstacles == 2);
        _add("remove a gone obstacle -> error", recast_obstacle_remove(_n, _ob) < 0);
        // save / load keeps the obstacles
        var _sb = buffer_create(recast_navmesh_save_size(_n), buffer_fixed, 1);
        var _wr = recast_navmesh_save(_n, _sb, 0);
        var _n2 = recast_navmesh_load(_sb, 0, _wr);
        buffer_delete(_sb);
        if (_n2 > 0)
        {
            while (recast_navmesh_update(_n2, 0) == 0 && _steps < 400) _steps++;
            _add("obstacles save / load", recast_navmesh_get_info(_n2).kind == RecastMeshKind.Obstacles
                && recast_raycast(_n2, 25, 8, 0, 35, 8, 0, 0).hit, $"obstacles={recast_navmesh_get_info(_n2).obstacles}");
            recast_navmesh_destroy(_n2);
        }
        else _add("obstacles save / load", false, recast_last_error());
        recast_obstacle_remove_all(_n);
        while (recast_navmesh_update(_n, 0) == 0 && _steps < 500) _steps++;
        _add("remove all obstacles", recast_navmesh_get_info(_n).obstacles == 0 && !recast_raycast(_n, 25, 8, 0, 35, 8, 0, 0).hit);
        recast_navmesh_destroy(_n);
    }
    else _add("obstacles build", false, recast_last_error());
    recast_geom_destroy(_g);

    // ---- save / load (solo) and debug geometry ----------------------------------------------------------------------
    _g = rc_map_c(RecastAxes.ZDown);
    _n = recast_navmesh_build(_g, rc_cfg(0.5, 0.25));
    if (_n > 0)
    {
        _add("obstacle on a solo mesh -> NotSupported", recast_obstacle_add_cylinder(_n, 5, 5, 0, 1, 1) == RecastError.NotSupported);
        var _sb = buffer_create(recast_navmesh_save_size(_n), buffer_fixed, 1);
        var _n2 = recast_navmesh_load(_sb, 0, recast_navmesh_save(_n, _sb, 0));
        buffer_delete(_sb);
        var _p1 = recast_find_path(_n, 10, 5, 0, 30, 5, 0, 0, _pb, 0, 256, 0);
        var _p2 = _n2 > 0 ? recast_find_path(_n2, 10, 5, 0, 30, 5, 0, 0, _pb, 0, 256, 0) : { length: -1 };
        _add("solo save / load", _n2 > 0 && rc_near(_p1.length, _p2.length, 0.001), $"{_p1.length} {_p2.length}");
        if (_n2 > 0) recast_navmesh_destroy(_n2);

        var _bytes = recast_debug_build(_n, RecastDebugWhat.NavMeshTriangles, 0);
        var _db = buffer_create(max(16, _bytes), buffer_fixed, 1);
        var _cnt = recast_debug_read(_db, 0);
        var _x0 = buffer_peek(_db, 0, buffer_f32), _y0 = buffer_peek(_db, 4, buffer_f32), _z0 = buffer_peek(_db, 8, buffer_f32);
        _add("debug navmesh triangles", _bytes > 0 && _bytes mod 48 == 0 && _cnt == _bytes div 16
            && _x0 >= 0 && _x0 <= 40 && _y0 >= 0 && _y0 <= 40 && abs(_z0) < 0.5, $"bytes={_bytes} count={_cnt} first={_x0},{_y0},{_z0}");
        buffer_delete(_db);
        var _small2 = buffer_create(16, buffer_fixed, 1);
        _add("debug read into a small buffer -> BufferTooSmall", recast_debug_read(_small2, 0) == RecastError.BufferTooSmall);
        buffer_delete(_small2);
        var _vb = recast_debug_vertex_buffer(_n, RecastDebugWhat.NavMeshLines, RecastDebugFlags.TileBorders);
        _add("debug lines vertex buffer", _vb >= 0 && vertex_get_number(_vb) > 0 && vertex_get_number(_vb) mod 2 == 0,
            _vb >= 0 ? string(vertex_get_number(_vb)) : recast_last_error());
        if (_vb >= 0) vertex_delete_buffer(_vb);
        _vb = recast_debug_vertex_buffer(_g, RecastDebugWhat.GeomTriangles);
        _add("debug geometry triangles", _vb >= 0 && vertex_get_number(_vb) == 3 * (2 + 12), _vb >= 0 ? string(vertex_get_number(_vb)) : recast_last_error());
        if (_vb >= 0) vertex_delete_buffer(_vb);
        _add("debug: wrong handle kind -> error", recast_debug_build(_g, RecastDebugWhat.NavMeshLines, 0) < 0);

        // ---- crowd ---------------------------------------------------------------------------------------------
        var _cr = recast_crowd_create(_n, 20, 1);
        _add("crowd create", _cr > 0 && recast_crowd_max_agents(_cr) == 20, recast_last_error());
        var _ids = [];
        for (var _k = 0; _k < 10; _k++)
        {
            var _prm = new RecastAgentParams();
            _prm.radius = 0.5;
            _prm.max_speed = 4;
            array_push(_ids, recast_crowd_add_agent(_cr, 5 + (_k mod 5) * 1.5, 3 + (_k div 5) * 1.5, 0, _prm));
        }
        _add("crowd add agents", _ids[0] >= 0 && _ids[9] >= 0 && recast_crowd_agent_count(_cr) == 10, string(_ids));
        _add("agent off the navmesh -> NotFound", recast_crowd_add_agent(_cr, 500, 500, 0, undefined) == RecastError.NotFound);
        var _big = new RecastAgentParams();
        _big.radius = 2;
        _add("agent radius over max -> InvalidArgument", recast_crowd_add_agent(_cr, 5, 5, 0, _big) == RecastError.InvalidArgument);
        recast_crowd_set_target_all(_cr, 30, 5, 0);
        var _in_wall = false;
        for (var _s = 0; _s < 900; _s++)
        {
            recast_crowd_update(_cr, 1 / 30);
            for (var _k = 0; _k < 10; _k++)
            {
                var _ag = recast_crowd_get_agent(_cr, _ids[_k]);
                if (_ag.x > 19.1 && _ag.x < 20.9 && _ag.y < 29.9) _in_wall = true;
            }
        }
        var _arrived = 0, _min_d = 999;
        var _ags = [];
        for (var _k = 0; _k < 10; _k++) _ags[_k] = recast_crowd_get_agent(_cr, _ids[_k]);
        for (var _k = 0; _k < 10; _k++)
        {
            if (point_distance(_ags[_k].x, _ags[_k].y, 30, 5) < 4) _arrived++;
            for (var _j = _k + 1; _j < 10; _j++) _min_d = min(_min_d, point_distance(_ags[_k].x, _ags[_k].y, _ags[_j].x, _ags[_j].y));
        }
        _add("crowd walks around the wall to the target", _arrived == 10 && !_in_wall, $"arrived={_arrived} in_wall={_in_wall}");
        _add("crowd agents keep apart", _min_d > 0.6, $"closest={_min_d}");
        var _ab = buffer_create(20 * 32, buffer_fixed, 1);
        var _slots = recast_crowd_read_agents(_cr, _ab, 0);
        var _bx = buffer_peek(_ab, _ids[0] * 32, buffer_f32), _bact = buffer_peek(_ab, _ids[0] * 32 + 28, buffer_u8);
        _add("read agents buffer", _slots == 20 && rc_near(_bx, _ags[0].x, 0.001) && _bact == 1, $"slots={_slots} x={_bx} active={_bact}");
        _add("read agents: small buffer -> BufferTooSmall", recast_crowd_read_agents(_cr, _pb, 4000) == RecastError.BufferTooSmall);
        buffer_delete(_ab);
        recast_crowd_remove_agent(_cr, _ids[3]);
        _add("crowd remove agent", recast_crowd_agent_count(_cr) == 9 && !recast_crowd_get_agent(_cr, _ids[3]).active);
        recast_crowd_teleport(_cr, _ids[0], 35, 35, 0);
        var _tp = recast_crowd_get_agent(_cr, _ids[0]);
        _add("crowd teleport", rc_near(_tp.x, 35, 0.01) && rc_near(_tp.y, 35, 0.01), $"{_tp.x},{_tp.y}");
        recast_crowd_set_velocity(_cr, _ids[1], 2, 0, 0);
        recast_crowd_update(_cr, 0.1);
        var _vel = recast_crowd_get_agent(_cr, _ids[1]);
        _add("crowd velocity control", _vel.target_state == RecastTargetState.Velocity && _vel.vx > 0.5, $"state={_vel.target_state} vx={_vel.vx}");
        recast_crowd_stop(_cr, _ids[1]);
        _add("crowd stop", recast_crowd_get_agent(_cr, _ids[1]).target_state == RecastTargetState.None);
        var _cb = recast_debug_build(_cr, RecastDebugWhat.CrowdLines, 0);
        _add("debug crowd lines", _cb > 0 && _cb mod 32 == 0, string(_cb));
        // the crowd keeps its navmesh alive after the handle is destroyed
        recast_navmesh_destroy(_n);
        _add("crowd survives navmesh_destroy", recast_crowd_update(_cr, 1 / 30) == 9);
        recast_crowd_destroy(_cr);
        _add("destroyed crowd -> InvalidHandle", recast_crowd_update(_cr, 1 / 30) == RecastError.InvalidHandle);
    }
    else _add("map C build", false, recast_last_error());
    recast_geom_destroy(_g);

    buffer_delete(_pb);
    _add("checks time", true, string((get_timer() - _t0) / 1000) + " ms");
    return _res;
}

/// Speed benchmark (GMRECAST_BENCH=1 or the argument -bench): GMRecast against GameMaker's own mp_grid on the same
/// 2D map (1920 x 1920 px, 40 walls, agent radius 10 px). Every case is warmed up, then timed in several rounds; the
/// median round is reported. Returns an array of log lines. Note the difference: Recast builds a polygon mesh of the
/// floor (cell 4 px) and its paths are smooth corners; mp_grid is a grid of 16 px cells and its paths step cell by cell.
function rc_run_bench()
{
    var _lines = [];
    var _median = function(_a) { array_sort(_a, true); return _a[array_length(_a) div 2]; };
    var _ms = function(_us) { return string_format(_us / 1000, 1, 3) + " ms"; };
    var _S = 1920, _R = 10, _CELL = 16;
    random_set_seed(7);
    var _walls = [];
    for (var _i = 0; _i < 40; _i++)
    {
        var _w = irandom_range(20, 220), _h = irandom_range(20, 220);
        var _x = irandom_range(40, _S - 40 - _w), _y = irandom_range(40, _S - 40 - _h);
        array_push(_walls, [_x, _y, _x + _w, _y + _h]);
    }
    var _geom = recast_geom_create();
    recast_geom_add_rect(_geom, 0, 0, _S, _S, 0, 1);
    for (var _i = 0; _i < 40; _i++) { var _w = _walls[_i]; recast_geom_add_box(_geom, _w[0], _w[1], -50, _w[2], _w[3], 0, 0); }
    var _cfg = rc_topdown_config();   // cell 4 px, agent radius 10 px

    // 1. building the navigation data for the map
    var _t = [], _nav = 0;
    for (var _r = 0; _r < 6; _r++)
    {
        if (_nav > 0) recast_navmesh_destroy(_nav);
        var _t0 = get_timer(); _nav = recast_navmesh_build(_geom, _cfg); var _dt = get_timer() - _t0;
        if (_r > 0) array_push(_t, _dt);
    }
    var _build_rc = _median(_t);
    _t = []; var _grid = -1;
    for (var _r = 0; _r < 6; _r++)
    {
        if (_grid >= 0) mp_grid_destroy(_grid);
        var _t0 = get_timer();
        _grid = mp_grid_create(0, 0, _S div _CELL, _S div _CELL, _CELL, _CELL);
        for (var _i = 0; _i < 40; _i++)
        {
            var _w = _walls[_i];
            // cells the agent's centre must not enter (wall grown by the agent's radius)
            for (var _cx = floor((_w[0] - _R) / _CELL); _cx <= floor((_w[2] + _R) / _CELL); _cx++)
            for (var _cy = floor((_w[1] - _R) / _CELL); _cy <= floor((_w[3] + _R) / _CELL); _cy++)
                mp_grid_add_cell(_grid, _cx, _cy);
        }
        var _dt = get_timer() - _t0;
        if (_r > 0) array_push(_t, _dt);
    }
    var _build_gm = _median(_t);
    array_push(_lines, $"bench build: recast {_ms(_build_rc)} mp_grid {_ms(_build_gm)}");

    // 2. 100 path searches between the same random points (free in both)
    var _pts = [], _guard = 0;
    while (array_length(_pts) < 200 && _guard++ < 100000)
    {
        var _px = random_range(30, _S - 30), _py = random_range(30, _S - 30);
        if (mp_grid_get_cell(_grid, _px div _CELL, _py div _CELL) != 0) continue;
        var _ok = true;
        for (var _i = 0; _i < 40; _i++) { var _w = _walls[_i]; if (_px > _w[0] - _R - 8 && _px < _w[2] + _R + 8 && _py > _w[1] - _R - 8 && _py < _w[3] + _R + 8) { _ok = false; break; } }
        if (_ok) array_push(_pts, [_px, _py]);
    }
    var _pb = buffer_create(256 * 16, buffer_fixed, 1);
    var _path = path_add();
    var _found_rc = 0, _found_gm = 0, _len_rc = 0, _len_gm = 0, _pts_rc = 0, _pts_gm = 0;
    var _trc = [], _tgm = [];
    for (var _r = 0; _r < 6; _r++)
    {
        var _t0 = get_timer();
        for (var _i = 0; _i < 100; _i++)
        {
            var _a = _pts[_i * 2], _b = _pts[_i * 2 + 1];
            var _p = recast_find_path(_nav, _a[0], _a[1], 0, _b[0], _b[1], 0, 0, _pb, 0, 256, 0);
            if (_r == 0 && _p.found && !_p.partial) { _found_rc++; _len_rc += _p.length; _pts_rc += _p.count; }
        }
        var _dt = get_timer() - _t0; if (_r > 0) array_push(_trc, _dt);
        _t0 = get_timer();
        for (var _i = 0; _i < 100; _i++)
        {
            var _a = _pts[_i * 2], _b = _pts[_i * 2 + 1];
            var _f = mp_grid_path(_grid, _path, _a[0], _a[1], _b[0], _b[1], true);
            if (_r == 0 && _f) { _found_gm++; _len_gm += path_get_length(_path); _pts_gm += path_get_number(_path); }
        }
        _dt = get_timer() - _t0; if (_r > 0) array_push(_tgm, _dt);
    }
    array_push(_lines, $"bench 100 paths: recast {_ms(_median(_trc))} (found {_found_rc}, avg {round(_len_rc / max(1, _found_rc))} px, {string_format(_pts_rc / max(1, _found_rc), 1, 1)} points) mp_grid {_ms(_median(_tgm))} (found {_found_gm}, avg {round(_len_gm / max(1, _found_gm))} px, {string_format(_pts_gm / max(1, _found_gm), 1, 1)} points)");
    path_delete(_path);
    buffer_delete(_pb);

    // 3. one crowd step (avoidance + steering + moving) with 100 and 500 agents; GameMaker has no built-in equivalent
    var _counts = [100, 500];
    for (var _k = 0; _k < 2; _k++)
    {
        var _n = _counts[_k];
        var _crowd = recast_crowd_create(_nav, _n, 10);
        var _ap = new RecastAgentParams(); _ap.radius = 8; _ap.height = 30; _ap.max_speed = 110; _ap.max_acceleration = 400;
        recast_set_seed(3);
        for (var _i = 0; _i < _n; _i++)
        {
            var _s = recast_random_point(_nav, 0), _g = recast_random_point(_nav, 0);
            var _id = recast_crowd_add_agent(_crowd, _s.x, _s.y, _s.z, _ap);
            if (_id >= 0) recast_crowd_set_target(_crowd, _id, _g.x, _g.y, _g.z);
        }
        for (var _i = 0; _i < 30; _i++) recast_crowd_update(_crowd, 1 / 60);   // warm-up: agents get moving
        _t = [];
        for (var _i = 0; _i < 120; _i++) { var _t0 = get_timer(); recast_crowd_update(_crowd, 1 / 60); array_push(_t, get_timer() - _t0); }
        array_push(_lines, $"bench crowd {_n}: recast {_ms(_median(_t))} per step (agents {recast_crowd_agent_count(_crowd)})");
        recast_crowd_destroy(_crowd);
    }

    // 4. a temporary obstacle (tile cache): add, then recast_navmesh_update until the tiles are rebuilt; then remove it
    var _ocfg = rc_topdown_config(); _ocfg.obstacles = true; _ocfg.tile_size = 48; _ocfg.max_obstacles = 64;
    var _onav = recast_navmesh_build(_geom, _ocfg);
    var _tadd = [], _trem = [], _tgadd = [];
    for (var _r = 0; _r < 11; _r++)
    {
        var _ox = 300 + _r * 120, _oy = 960;
        var _t0 = get_timer();
        var _oid = recast_obstacle_add_cylinder(_onav, _ox, _oy, 0, 30, 40);
        var _g2 = 0; while (recast_navmesh_update(_onav, 1 / 60) == 0 && _g2++ < 1000) {}
        var _dt = get_timer() - _t0;
        _t0 = get_timer();
        recast_obstacle_remove(_onav, _oid);
        _g2 = 0; while (recast_navmesh_update(_onav, 1 / 60) == 0 && _g2++ < 1000) {}
        var _dt2 = get_timer() - _t0;
        // GameMaker: mark and clear the cells under the same circle (grown by the agent's radius)
        _t0 = get_timer();
        mp_grid_add_rectangle(_grid, _ox - 40, _oy - 40, _ox + 40, _oy + 40);
        mp_grid_clear_rectangle(_grid, _ox - 40, _oy - 40, _ox + 40, _oy + 40);
        var _dt3 = get_timer() - _t0;
        if (_r > 0) { array_push(_tadd, _dt); array_push(_trem, _dt2); array_push(_tgadd, _dt3); }
    }
    array_push(_lines, $"bench obstacle: recast add {_ms(_median(_tadd))} remove {_ms(_median(_trem))} mp_grid add+clear {_ms(_median(_tgadd))}");
    recast_navmesh_destroy(_onav);

    mp_grid_destroy(_grid);
    recast_navmesh_destroy(_nav);
    recast_geom_destroy(_geom);
    return _lines;
}
