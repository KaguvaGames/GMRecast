if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_rc_menu) room_goto(rm_rc_menu);
    else game_end();
}

if (autotest && --autotest_timer <= 0)
{
    if (autotest_index >= 0)
    {
        var _name = room_get_name(room);
        screen_save(game_save_id + "gmrecast_autotest_" + _name + ".png");
        global.rc_autotest_log($"page {_name}: footer='{global.rc_last_message}'");
        global.rc_last_message = "";
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = autotest_frames[autotest_index];
    }
    else
    {
        if (global.rc_ok)
        {
            var _a = global.rc_async;
            var _ok = is_struct(_a) && _a.success && _a.request == async_request && recast_is_valid(_a.navmesh);
            if (_ok)
            {
                var _pb = buffer_create(256 * 16, buffer_fixed, 1);
                var _p = recast_find_path(_a.navmesh, 10, 5, 0, 30, 5, 0, 0, _pb, 0, 256, 0);
                buffer_delete(_pb);
                _ok = _p.found && _p.length > 50;
                recast_navmesh_destroy(_a.navmesh);
            }
            global.rc_autotest_check("async build callback", _ok, is_struct(_a) ? $"success={_a.success} request={_a.request} navmesh={_a.navmesh} {_a.build_ms} ms '{_a.message}'" : "no callback");
        }
        global.rc_autotest_log(autotest_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({autotest_failed} failed)");
        autotest = false; // Android still runs a step after game_end(): finish only once
        game_end();
    }
}
