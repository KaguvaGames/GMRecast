if (nav > 0) recast_navmesh_destroy(nav);
recast_geom_destroy(map.geom);
recast_filter_destroy(filter);
rc_vb_free(vb_tris);
rc_vb_free(vb_lines);
