// The menu: one button per page
var _w = display_get_gui_width();
rc_ui_text(_w / 2, 90, "GMRecast", RC_COL_ACCENT, fa_center);
rc_ui_text(_w / 2, 120, "Navigation meshes, pathfinding and crowds for GameMaker (Recast & Detour)", RC_COL_DIM, fa_center);
var _pages = [
    ["Lantern town", rm_rc_town, "600 people, two streams, three bridges that close"],
    ["3D level: click to move", rm_rc_level, "Ramp, platform, water, a one-way jump, a gate rebuilt at run time"],
    ["Crowd: 150 agents", rm_rc_crowd, "Tile cache obstacles, avoidance, the crowd buffer"],
    ["2D top-down", rm_rc_topdown, "Paths, area costs, a door flag, line of sight, WASD on the navmesh"],
    ["Self-test", rm_rc_tests, "Every check of scr_rc_demo_checks"],
];
for (var _i = 0; _i < array_length(_pages); _i++)
{
    var _y = 170 + _i * 92;
    if (rc_ui_button(_w / 2 - 220, _y, 440, 56, _pages[_i][0]) && global.rc_ok) room_goto(_pages[_i][1]);
    rc_ui_text(_w / 2, _y + 62, _pages[_i][2], RC_COL_DIM, fa_center);
}
