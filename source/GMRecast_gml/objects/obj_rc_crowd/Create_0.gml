/// Crowd: 150 agents in two teams cross a plaza of pillars. Room pixels are the units (ZDown: the ground is z = 0).
/// The navmesh has a tile cache, so obstacles can be added and removed while the agents walk.
x1 = 40; y1 = 70; x2 = 1240; y2 = 680;
geom = recast_geom_create();
recast_geom_add_rect(geom, x1, y1, x2, y2, 0, RC_AREA_GROUND);
pillars = [];
for (var _i = 0; _i < 4; _i++)
for (var _j = 0; _j < 3; _j++)
{
    if (_i == 1 && _j == 1) continue;   // the middle stays open (the autotest puts an obstacle there)
    var _px = 330 + _i * 200, _py = 180 + _j * 200;
    array_push(pillars, [_px - 25, _py - 25, _px + 25, _py + 25]);
    recast_geom_add_box(geom, _px - 25, _py - 25, -60, _px + 25, _py + 25, 0, 0);
}
var _c = new RecastConfig();
_c.agent_radius = 8;
_c.agent_height = 30;
_c.agent_max_climb = 8;
_c.cell_size = 4;
_c.cell_height = 2;
_c.obstacles = true;
_c.tile_size = 48;
_c.max_obstacles = 64;
var _t = get_timer();
nav = rc_check(recast_navmesh_build(geom, _c), "navmesh_build");
build_ms = (get_timer() - _t) / 1000;

agent_count = 150;
crowd = 0;
team = array_create(agent_count, 0);
goal = array_create(agent_count, 0);   // the x each agent heads for
arrived = 0;                           // targets reached since the page opened
obstacles = [];                        // { id, x, y }
vb_tris = -1;
dirty = true;
update_ms = 0;
frame = 0;
buf = -1;

if (nav > 0)
{
    crowd = rc_check(recast_crowd_create(nav, agent_count, 8), "crowd_create");
    buf = buffer_create(agent_count * 32, buffer_fixed, 1);
    var _p = new RecastAgentParams();
    _p.radius = 8;
    _p.height = 30;
    _p.max_speed = 110;
    _p.max_acceleration = 400;
    random_set_seed(12);
    for (var _i = 0; _i < agent_count; _i++)
    {
        var _team = _i mod 2;
        var _x = (_team == 0) ? random_range(60, 220) : random_range(1060, 1220);
        var _y = random_range(y1 + 20, y2 - 20);
        var _a = recast_crowd_add_agent(crowd, _x, _y, 0, _p);
        if (_a < 0) continue;
        team[_a] = _team;
        goal[_a] = (_team == 0) ? random_range(1060, 1220) : random_range(60, 220);
        recast_crowd_set_target(crowd, _a, goal[_a], random_range(y1 + 20, y2 - 20), 0);
    }
}

/// Adds an obstacle at (x, y) or removes the one there
toggle_obstacle = function(_x, _y)
{
    for (var _i = 0; _i < array_length(obstacles); _i++)
    {
        if (point_distance(_x, _y, obstacles[_i].x, obstacles[_i].y) < 30)
        {
            recast_obstacle_remove(nav, obstacles[_i].id);
            array_delete(obstacles, _i, 1);
            return;
        }
    }
    var _id = rc_check(recast_obstacle_add_cylinder(nav, _x, _y, 0, 30, 40), "obstacle_add");
    if (_id > 0) array_push(obstacles, { id: _id, x: _x, y: _y });
};
