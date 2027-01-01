/// GMRecast demo app: shared state, footer, autotest. Persistent: lives across every demo room.

global.rc_last_message = "";
global.rc_ok = (extension_exists("GMRecast") && recast_get_version() != undefined);
window_set_caption("GMRecast demo");
if (global.rc_ok)
{
    show_debug_message("[GMRecast demo] " + recast_get_version());
    rc_demo_area_colours();
}
else global.rc_last_message = "GMRecast is not available on this platform";

// The film of a page: see obj_rc_day
global.rc_show = environment_get_variable("GMRECAST_SHOW");

// Unattended run (CI / test machines): GMRECAST_AUTOTEST=1 (or the command-line argument -autotest) runs the
// self-test, visits every page (each page runs its own scripted check), saves a screenshot of each to the save
// folder, writes gmrecast_autotest_log.txt there and quits.
autotest = environment_get_variable("GMRECAST_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
// phones have neither: tools/windows/rc_apk.ps1 -Autotest puts this included file in the build
if (file_exists("gmrecast_run_autotest.txt")) autotest = true;
// GMRECAST_BENCH=1 or -bench: the speed benchmark only (rc_run_bench), written to gmrecast_bench_log.txt, then quits
bench = environment_get_variable("GMRECAST_BENCH") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-bench") bench = true;
if (bench && global.rc_ok)
{
    autotest = false;
    var _bl = rc_run_bench();
    var _bf = file_text_open_write(game_save_id + "gmrecast_bench_log.txt");
    file_text_write_string(_bf, "GMRecast bench " + recast_get_version() + " os=" + string(os_type)); file_text_writeln(_bf);
    for (var _i = 0; _i < array_length(_bl); _i++) { show_debug_message("[GMRecast] " + _bl[_i]); file_text_write_string(_bf, _bl[_i]); file_text_writeln(_bf); }
    file_text_close(_bf);
    game_end();
}
autotest_rooms = [rm_rc_town, rm_rc_castle, rm_rc_stadium, rm_rc_meadow, rm_rc_chase, rm_rc_level, rm_rc_crowd, rm_rc_topdown, rm_rc_tests];
autotest_frames = [400, 400, 400, 400, 400, 420, 600, 200, 60];
autotest_index = -1;
autotest_timer = 30;
autotest_failed = 0;
global.rc_autotest = autotest;

/// Appends a line to <save folder>/gmrecast_autotest_log.txt (show_debug_message does not reach -debugoutput)
global.rc_autotest_log = function(_line)
{
    show_debug_message("[GMRecast autotest] " + _line);
    var _f = file_text_open_append(game_save_id + "gmrecast_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};

/// A check made by a page during the autotest (counts towards the result)
global.rc_autotest_check = function(_name, _pass, _detail = "")
{
    if (!global.rc_autotest) return;
    if (!_pass) obj_rc_app.autotest_failed++;
    global.rc_autotest_log((_pass ? "PASS " : "FAIL ") + _name + "  (" + string(_detail) + ")");
};

// The async build: started now, its callback arrives on a later frame (checked when the autotest ends)
global.rc_async = undefined;
async_request = 0;

if (autotest)
{
    if (file_exists(game_save_id + "gmrecast_autotest_log.txt")) file_delete(game_save_id + "gmrecast_autotest_log.txt");
    global.rc_autotest_log("start os=" + string(os_type) + " ok=" + string(global.rc_ok) + " " + (global.rc_ok ? recast_get_version() : global.rc_last_message));
    if (global.rc_ok)
    {
        var _res = rc_run_checks();
        var _pass = 0;
        for (var _i = 0; _i < array_length(_res); _i++)
        {
            var _c = _res[_i];
            if (_c.pass) _pass++;
            else autotest_failed++;
            global.rc_autotest_log((_c.pass ? "PASS " : "FAIL ") + _c.name + "  (" + _c.detail + ")");
        }
        global.rc_autotest_log($"checks: {_pass} passed, {autotest_failed} failed, {array_length(_res)} total");

        var _g = rc_map_c(RecastAxes.ZDown);
        async_request = recast_navmesh_build_async(_g, rc_cfg(0.5, 0.25), function(_result)
        {
            global.rc_async = _result;
        });
        // the build copied the geometry: it can go at once
        recast_geom_destroy(_g);
        global.rc_autotest_log($"async build started: request {async_request}");
    }
    else autotest_failed++;
}
if (global.rc_show != "" && global.rc_ok) room_goto(rm_rc_castle);
