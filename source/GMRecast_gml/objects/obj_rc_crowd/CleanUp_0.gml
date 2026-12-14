if (crowd > 0) recast_crowd_destroy(crowd);
if (nav > 0) recast_navmesh_destroy(nav);
recast_geom_destroy(geom);
if (buf >= 0) buffer_delete(buf);
rc_vb_free(vb_tris);
