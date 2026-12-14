// Free everything this page made. A build still running reports to job, which frees its navmesh when it arrives.
job.alive = false;
if (crowd > 0) recast_crowd_destroy(crowd);
if (nav > 0) recast_navmesh_destroy(nav);
recast_geom_destroy(lv.geom);
recast_filter_destroy(filter);
rc_vb_free(vb_geom); rc_vb_free(vb_tris); rc_vb_free(vb_lines); rc_vb_free(vb_crowd); rc_vb_free(vb_path);
for (var _i = 0; _i < array_length(vb_agent); _i++) vertex_delete_buffer(vb_agent[_i]);
