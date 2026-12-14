{
  "$GMExtension": "",
  "%Name": "GMRecast",
  "androidactivityinject": null,
  "androidclassname": "GMRecast",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMRecast",
  "copyToTargets": -1,
  "description": "Navigation meshes, pathfinding and crowds (Recast \u0026 Detour)",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMRecast.ext",
      "final": "recast_destroy_all",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__recast_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__recast_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_destroy_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_destroy_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_destroy_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_set_seed",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_set_seed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_set_seed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} geom\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} geom\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_set_axes",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} axes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_set_axes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_set_axes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_geom_set_transform",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_set_transform",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_geom_set_transform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_reset_transform",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} geom\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_reset_transform",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_reset_transform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_geom_add_triangles",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_triangles",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_geom_add_triangles",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_geom_add_triangles_2d",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_triangles_2d",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_geom_add_triangles_2d",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_geom_add_indexed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_indexed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_geom_add_indexed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_add_box",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} area\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_add_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_add_rect",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} a1\n@param {Real} b1\n@param {Real} a2\n@param {Real} b2\n@param {Real} height\n@param {Real} area\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_rect",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_add_rect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_add_area_box",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} area\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_area_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_add_area_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_geom_add_area_polygon",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_area_polygon",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_geom_add_area_polygon",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_add_link",
          "argCount": 11,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} radius\n@param {Real} bidirectional\n@param {Real} area\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_add_link",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_add_link",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_set_enabled",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} part\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_set_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_set_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_geom_set_area_flags",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Real} area\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_set_area_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_geom_set_area_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_geom_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} geom\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_geom_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_geom_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_navmesh_build",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_build",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_navmesh_build",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_navmesh_build_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_build_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_navmesh_build_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} navmesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_navmesh_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_navmesh_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_rebuild_area",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} geom\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_rebuild_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_rebuild_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_rebuild_tile",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} geom\n@param {Real} tx\n@param {Real} ty\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_rebuild_tile",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_rebuild_tile",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_remove_tile",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} tx\n@param {Real} ty\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_remove_tile",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_remove_tile",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_tile_x",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_tile_x",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_tile_x",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_tile_y",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_tile_y",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_tile_y",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_update",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} dt\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_set_query_extents",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} horizontal\n@param {Real} vertical\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_set_query_extents",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_set_query_extents",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_set_area_flags",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} area\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_set_area_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_set_area_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_navmesh_save_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} navmesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_save_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_navmesh_save_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_navmesh_save",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_save",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_navmesh_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_navmesh_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_navmesh_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_navmesh_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_poly_get_flags",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} poly\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_poly_get_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_poly_get_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_poly_set_flags",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} poly\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_poly_set_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_poly_set_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_poly_get_area",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} poly\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_poly_get_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_poly_get_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_poly_set_area",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} poly\n@param {Real} area\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_poly_set_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_poly_set_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_obstacle_add_cylinder",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_obstacle_add_cylinder",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_obstacle_add_cylinder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_obstacle_add_box",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_obstacle_add_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_obstacle_add_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_obstacle_add_oriented_box",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} half_x\n@param {Real} half_y\n@param {Real} half_z\n@param {Real} angle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_obstacle_add_oriented_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_obstacle_add_oriented_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_obstacle_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} obstacle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_obstacle_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_obstacle_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_obstacle_remove_all",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} navmesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_obstacle_remove_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_obstacle_remove_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} filter\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_set_area_cost",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} filter\n@param {Real} area\n@param {Real} cost\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_set_area_cost",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_set_area_cost",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_get_area_cost",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} filter\n@param {Real} area\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_get_area_cost",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_get_area_cost",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_set_include_flags",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} filter\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_set_include_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_set_include_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_set_exclude_flags",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} filter\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_set_exclude_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_set_exclude_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_get_include_flags",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} filter\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_get_include_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_get_include_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_filter_get_exclude_flags",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} filter\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_filter_get_exclude_flags",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_filter_get_exclude_flags",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_find_nearest",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_find_nearest",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_find_nearest",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_find_path",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_find_path",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_find_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_raycast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_raycast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_raycast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_random_point",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} filter\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_random_point",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_random_point",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_random_point_around",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_random_point_around",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_random_point_around",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_move_along_surface",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_move_along_surface",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_move_along_surface",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_distance_to_wall",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_distance_to_wall",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_distance_to_wall",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_create",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} navmesh\n@param {Real} max_agents\n@param {Real} max_agent_radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} crowd\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_set_filter",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} slot\n@param {Real} filter\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_set_filter",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_set_filter",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_crowd_set_avoidance",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_set_avoidance",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_crowd_set_avoidance",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_crowd_add_agent",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_add_agent",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_crowd_add_agent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_remove_agent",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} agent\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_remove_agent",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_remove_agent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_crowd_set_agent_params",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_set_agent_params",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_crowd_set_agent_params",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_set_target",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} agent\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_set_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_set_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_set_target_all",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_set_target_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_set_target_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_set_velocity",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} agent\n@param {Real} vx\n@param {Real} vy\n@param {Real} vz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_set_velocity",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_set_velocity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_stop",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} agent\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_teleport",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} agent\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_teleport",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_teleport",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_update",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} dt\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_crowd_get_agent",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} crowd\n@param {Real} agent\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_get_agent",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_crowd_get_agent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_agent_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} crowd\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_agent_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_agent_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_crowd_max_agents",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} crowd\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_max_agents",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_crowd_max_agents",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_crowd_read_agents",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_crowd_read_agents",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_crowd_read_agents",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_debug_build",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} what\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_debug_build",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_debug_build",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__recast_debug_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_debug_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__recast_debug_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "recast_debug_set_area_color",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} area\n@param {Real} colour\n@param {Real} alpha\n@returns {Real}",
          "externalName": "__EXT_NATIVE__recast_debug_set_area_color",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "recast_debug_set_area_color",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRecast_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRecast_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRecast_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMRecast_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMRecast_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMRecast_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMRecast.dll",
          "name": "GMRecast.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRecast.dylib",
          "name": "libGMRecast.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMRecast.so",
          "name": "libGMRecast.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMRecast.xcframework",
      "embed": 0,
      "name": "GMRecast.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMRecast",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMRecast",
    "path": "folders/GMRecast.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}