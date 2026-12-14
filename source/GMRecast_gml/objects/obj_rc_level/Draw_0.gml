// 3D: the level's triangles, the navmesh over them, the agents
cam.apply();
gpu_set_ztestenable(true);
gpu_set_zwriteenable(true);
gpu_set_cullmode(cull_noculling);
if (vb_geom >= 0) vertex_submit(vb_geom, pr_trianglelist, -1);
if (nav > 0)
{
    // the navmesh floats a little above the floor so they do not fight in the depth buffer (up is -z)
    matrix_set(matrix_world, matrix_build(0, 0, -0.03, 0, 0, 0, 1, 1, 1));
    gpu_set_zwriteenable(false);
    if (vb_tris >= 0) vertex_submit(vb_tris, pr_trianglelist, -1);
    matrix_set(matrix_world, matrix_build(0, 0, -0.05, 0, 0, 0, 1, 1, 1));
    if (vb_lines >= 0) vertex_submit(vb_lines, pr_linelist, -1);
    // crowd debug lines (corners, velocities) change every step: rebuilt each frame
    vb_crowd = rc_vb_free(vb_crowd);
    vb_crowd = recast_debug_vertex_buffer(crowd, RecastDebugWhat.CrowdLines);
    if (vb_crowd >= 0) vertex_submit(vb_crowd, pr_linelist, -1);
    gpu_set_zwriteenable(true);

    // agent 0's path
    matrix_set(matrix_world, matrix_build_identity());
    if (vb_path >= 0) vertex_submit(vb_path, pr_linestrip, -1);

    for (var _i = 0; _i < array_length(agents); _i++)
    {
        var _a = recast_crowd_get_agent(crowd, agents[_i]);
        if (!_a.active) continue;
        var _dir = (_a.speed > 0.05) ? darctan2(_a.vy, _a.vx) : 0;
        matrix_set(matrix_world, matrix_build(_a.x, _a.y, _a.z, 0, 0, _dir, 0.8, 0.8, 1.8));
        vertex_submit(vb_agent[_i mod array_length(vb_agent)], pr_trianglelist, -1);
    }
    if (is_array(target))
    {
        matrix_set(matrix_world, matrix_build(target[0], target[1], target[2], 0, 0, current_time / 5, 0.3, 0.3, 0.3));
        vertex_submit(vb_agent[3], pr_trianglelist, -1);
    }
}
matrix_set(matrix_world, matrix_build_identity());
gpu_set_ztestenable(false);
gpu_set_zwriteenable(false);
