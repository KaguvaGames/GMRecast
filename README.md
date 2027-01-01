# GMRecast

![600 people with lanterns walk around a closed bridge, in the demo](docs/town.jpg)

Navigation meshes, pathfinding and crowds for GameMaker, built on
[recastnavigation](https://github.com/recastnavigation/recastnavigation) (Recast, Detour, DetourCrowd,
DetourTileCache). Every function starts with `recast_`. It works for 3D levels and for 2D top-down games (a flat
navmesh in room coordinates).

- Build a navmesh from triangle buffers (the layout of a vertex buffer), boxes or flat rects, with every Recast
  setting: on the calling thread or on a worker thread with a callback.
- Solo meshes, tiled meshes whose tiles can be rebuilt while the game runs, and tile-cache meshes with temporary
  obstacles (cylinders, boxes, rotated boxes).
- Area types (up to 63) with costs, polygon flags, query filters, off-mesh links (jumps, ladders, doors).
- Queries: path (straight path into a buffer), nearest point, raycast (line of sight), random point (anywhere or
  around a point), move along the surface, distance to a wall.
- Crowds: agents that walk to targets and avoid each other; read every agent in one call into a buffer.
- Save and load a navmesh to a buffer or a file.
- Debug geometry for a vertex buffer: the navmesh (by area or tile), its edges and links, the input triangles,
  the crowd (agents, corners, velocities).

## When to use it

**A good choice for:**

- Finding the way in 3D levels with ramps, bridges, doors and jumps.
- Crowds that walk around each other: 500 characters took 3.3 ms a step on our Windows PC.
- Many path searches on a big 2D map: 100 searches took 2.1 ms, against 14.1 ms with mp_grid.

**Better with something else:**

- Small 2D maps or maps that change all the time: mp_grid is built in and ready in 1.3 ms, against 107 ms in our test.
- Web games: it doesn't run in HTML5, but GameMaker's mp_grid does.
- Enemies that only walk around a few obstacles: mp_potential_step needs no map and no extension.

## Status

| Platform | Built | Verified |
|---|---|---|
| Windows x64 | yes (MSVC 2022, no warnings) | demo autotest **PASS** (97 self-checks + 14 page checks, 2027-01-01), Windows PC, runtime 2024.14.4.268 |
| macOS (x86_64 + arm64) | yes (strict warnings, none) | demo autotest **PASS** (97 + 14, 2027-01-01), Mac mini (arm64), runtime 2024.14.4.268 |
| Android (arm64-v8a, armeabi-v7a, x86_64) | yes (NDK r27c, 16 KB page aligned) | arm64-v8a: demo autotest **PASS** (97 + 10) on a real Pixel 9 (Android 17, 2026-12-22) and the Android 15 emulator |
| iOS (device arm64, simulator arm64 + x86_64) | yes (xcframework, Recast/Detour inside) | real iPhone 13: demo autotest **PASS** (2026-12-12); simulator not run |
| Linux x64 | yes (clang, Ubuntu 22.04 libraries, no warnings) | demo autotest **PASS** (97 + 14, 2027-01-01), Ubuntu 24.04 VM, runtime 2024.14.4.268 |
| HTML5 | not supported | see below |

Never tried: Android armeabi-v7a and x86_64 libraries (built, no device), the iOS simulator, a real Ubuntu 22.04 machine.

HTML5: the extension is C++ only. A web version would need recastnavigation compiled to WebAssembly (as
recast-navigation-js does) behind a hand-written JS file speaking the extgen wire format. Not done.

## Speed

Windows PC, VM build, runtime 2024.14.4.268; median of 5-10 rounds after a warm-up; lower is better.
Same 2D map for both: 1920 x 1920 px, 40 random walls, agent radius 10 px. GameMaker's column is its own `mp_grid`
(16 px cells, walls grown by the radius).

| Case | GMRecast | GameMaker (mp_grid) |
|---|---|---|
| Build the map's navigation data | 107 ms | 1.3 ms |
| 100 path searches (same point pairs, all found) | 2.1 ms | 14.1 ms |
| Crowd step, 100 agents (avoidance + steering) | 0.49 ms | no built-in equivalent |
| Crowd step, 500 agents | 3.3 ms | no built-in equivalent |
| Add a temporary obstacle (tiles rebuilt) | 0.14 ms | 0.001 ms (mark cells) |

They don't do the same work. Recast voxelises the floor (4 px cells here) into a polygon mesh, once: building is
about 80x slower than filling a grid, so build big levels once, save them (`recast_navmesh_save` / `recast_navmesh_save_file`) or use
`recast_navmesh_build_async`. Its paths are corner to corner (4.2 points, 994 px on average) where `mp_grid_path`
steps cell by cell (56.9 points, 1050 px), and searching is about 7x faster. Crowds have no GameMaker equivalent.
Repeat it: `GMRECAST_BENCH=1` (or `-bench`) runs `rc_run_bench()` and writes `gmrecast_bench_log.txt` to the save
folder; on the Windows PC `tools/windows/rc_task.ps1 -Bench`.

## Quick start (3D)

```gml
// geometry: positions in GameMaker's 3D axes (RecastAxes.ZDown: x, y on the ground, z down, so "up" is -z)
geom = recast_geom_create();
recast_geom_add_box(geom, -20, -20, 0, 20, 20, 1, 1);        // floor, top at z = 0, area 1 (ground)
recast_geom_add_box(geom, -2, -10, -3, 2, 10, 0, 0);         // a wall: area 0 = solid, never walkable
recast_geom_add_vertex_buffer(geom, level_vbuff, 36, 1);     // a level model (format starts with position 3d)

var _cfg = new RecastConfig();       // every field is optional; the defaults scale with agent_radius
_cfg.agent_radius = 0.4;
_cfg.agent_height = 2;
_cfg.agent_max_climb = 0.5;
nav = recast_navmesh_build(geom, _cfg);   // > 0: a handle; < 0: a RecastError (recast_last_error() says why)

// a path into an array of { x, y, z, flags, area }
var _path = recast_find_path_array(nav, x, y, z, target_x, target_y, target_z);

// a crowd
crowd = recast_crowd_create(nav, 64, 0.5);
var _p = new RecastAgentParams();
_p.max_speed = 3.5;
agent = recast_crowd_add_agent(crowd, x, y, z, _p);
recast_crowd_set_target(crowd, agent, tx, ty, tz);
// each step
recast_crowd_update(crowd, delta_time / 1000000);
var _a = recast_crowd_get_agent(crowd, agent);   // _a.x, _a.y, _a.z, _a.vx ...
```

## Quick start (2D top-down)

A 2D game is the same thing seen from above: room coordinates are x/y and the ground is z = 0.

```gml
geom = recast_geom_create();
recast_geom_add_rect(geom, 0, 0, room_width, room_height, 0, 1);   // the floor
with (obj_wall) recast_geom_add_box(other.geom, bbox_left, bbox_top, -64, bbox_right, bbox_bottom, 0, 0);
var _cfg = new RecastConfig();
_cfg.agent_radius = 12;   // pixels
_cfg.cell_size = 4;       // smaller = more precise, slower to build (about a third of the radius is good)
nav = recast_navmesh_build(geom, _cfg);
var _path = recast_find_path_array(nav, x, y, 0, mouse_x, mouse_y, 0);
// draw it: the debug geometry is at z = 0, so it draws in the room as it is
vb = recast_debug_vertex_buffer(nav, RecastDebugWhat.NavMeshTriangles);
vertex_submit(vb, pr_trianglelist, -1);
```

## Things to know

- **Handles and errors.** Functions return a handle (> 0), a count, or a negative `RecastError`. Struct results
  have an `error` field. `recast_last_error()` / `recast_last_error_code()` describe the last failure.
  `recast_destroy_all()` frees everything and runs by itself at game end.
- **Axes.** `recast_geom_set_axes` (or `config.axes`): `ZDown` (default: GameMaker 3D and 2D rooms), `ZUp`
  (z up, e.g. models from Blender) or `YUp` (Recast's own). Every position you pass and get back uses it.
- **Winding.** A triangle is walkable only when it faces up: with `ZDown`, its corners go counter-clockwise on
  screen seen from above (x right, y down). Boxes and rects are always right. For models with mixed winding set
  `config.two_sided = true`. A mirroring matrix (`recast_geom_set_matrix`) is handled for you.
- **The transform** (`recast_geom_set_matrix`) applies to triangles, boxes and rects added after it, not to area
  volumes or links.
- **Areas.** Area ids 1-63 (1 = ground by default, 0 = not walkable). Mark parts of the mesh with
  `recast_geom_add_area_box` / `recast_geom_add_area_polygon` (0 cuts a hole). Each area has polygon flags
  (`recast_geom_set_area_flags`, default 1); filters (`recast_filter_create`) set area costs and include /
  exclude flags. Filter 0 is the default filter: every area costs 1.
- **Buffers.** `recast_find_path` writes 16 bytes per point (f32 x, y, z, u8 RecastPointFlags, u8 area, u16 0).
  `recast_crowd_read_agents` writes 32 bytes per agent slot (f32 x, y, z, vx, vy, vz, remaining; u8 active,
  state, target state, flags). Debug geometry is 16 bytes per vertex (f32 x, y, z, u32 colour). Bytes written by an
  extension do not move a GML buffer's used size: read them with `buffer_read`/`buffer_peek`, give sizes
  explicitly (`vertex_create_buffer_from_buffer_ext`), or call `buffer_set_used_size` before `buffer_save`.
- **Async builds.** `recast_navmesh_build_async(geom, config, callback)` copies the geometry, builds on a worker
  thread and calls `callback(result)` on a later frame (`result.success`, `result.navmesh`, `result.request`,
  `result.build_ms`, `result.message`). The geometry can be destroyed right after the call.
- **Rebuilding tiles.** Tiled meshes (`config.tile_size > 0`): change the geometry (`recast_geom_set_enabled`,
  `recast_geom_remove`, add parts) and call `recast_navmesh_rebuild_area(nav, geom, box)`: only the tiles the box
  reaches are rebuilt.
- **Obstacles.** Meshes built with `config.obstacles = true` take `recast_obstacle_add_cylinder / _add_box /
  _add_oriented_box` (angle in degrees, as `point_direction`). They apply over the next
  `recast_navmesh_update(nav, dt)` calls (returns 1 when up to date): call it every step.
- **Save / load.** `recast_navmesh_save` / `recast_navmesh_load` (or `recast_navmesh_save_file` / `_load_file`).
  Saved obstacles come back with new ids.
- **Crowds** keep their navmesh alive: destroying the navmesh handle while a crowd uses it is safe.

The full reference is in [docs/extgen_docs.js](docs/extgen_docs.js) and the comments of
[spec.gmidl](source/GMRecast_gml/extensions/GMRecast/source/spec.gmidl). GML helpers live in
[GMRecast_Tools](source/GMRecast_gml/scripts/GMRecast_Tools/GMRecast_Tools.gml):
`recast_geom_set_matrix`, `recast_geom_add_vertex_buffer`, `recast_debug_vertex_buffer`, `recast_debug_format`,
`recast_find_path_array`, `recast_path_buffer_read`, `recast_navmesh_save_file`, `recast_navmesh_load_file`,
`recast_error_name`. Copy that script with the extension.

## Demo

[source/GMRecast_gml/GMRecast.yyp](source/GMRecast_gml/GMRecast.yyp), one page per room:

- **Lantern town.** The showcase: 600 people with lanterns (200 on phones) cross a town with three bridges. Close a bridge with 1, 2 or 3 or
  its button, and everyone finds another way. On a Mac mini M1 the town's navmesh takes 51 ms to build and the crowd of 600 takes 2.0 ms a step.
  Its look is the shaders `shd_rc_town`, `shd_rc_folk` and `shd_rc_glow`, part of the demo.
- **Castle.** 450 people (150 on phones) between a castle and its meadows. B breaks the wooden bridge (tile cache obstacles) and everyone
  turns round and takes the stone one; a click drops a crate that cuts a hole into the navmesh; M draws the navmesh over the level.
- **Stadium.** A crowd of 640 (200 on phones) forms a heart, a star and a smile: one target for each person.
- **Meadow.** 220 sheep (90 on phones) and a dog on hilly land. Hold the left button and the dog runs there. What frightens the sheep is a
  few lines of the demo; the crowd and the navmesh bring them through the gate.
- **Chase.** The lantern town with one thief and fifty guards. Each guard has a target of its own near the thief, set six times a second.
- **3D level: click to move.** Built on a worker thread. A ramp up to a platform, a pond that costs 4x, a one-way
  jump down (off-mesh link), and a gate (G) that opens by rebuilding only its tiles. Orbit with the arrows or a
  right drag.
- **Crowd: 150 agents.** Two teams cross a plaza of pillars; left click sends everyone, right click adds or removes
  an obstacle (tile cache).
- **2D top-down.** Paths on click, WASD walking kept on the navmesh, mud that costs 6x (M), a door locked by a flag
  (L), a line of sight to the mouse.
- **Self-test.** Every check of `scr_rc_demo_checks`.

The look of Castle, Stadium and Meadow (day light, shadows, water, people, sheep) is the script `scr_rc_day` and the shaders `shd_rc_day*`,
`shd_rc_walk*` and `shd_rc_mesh`, written by `tools/make_day_shaders.py`; it is part of the demo, not of the extension. Right button and
wheel, or two fingers, move the camera.

`GMRECAST_SHOW=bridge`, `mesh`, `crates`, `shapes`, `sheep`, `chase` or `town` films a page: 60 pictures for each second, raw RGBA of
1920x1080, in the folder `gmrecast_show` of the save folder. With `GMRECAST_QUICK=1` it is only about twelve small PNG files.

### Autotest

`GMRECAST_AUTOTEST=1` or the argument `-autotest` runs the self-test, visits every page (each runs its own scripted
check: agents climb the ramp, the gate shortens a path, mouse picking, the jump link, 150 agents never inside a
pillar or obstacle, mud costs, door flags, the async build's callback), saves a screenshot of each page and
`gmrecast_autotest_log.txt` to the save folder, and quits. The log ends with `RESULT=PASS` or `RESULT=FAIL`.

- macOS: `bash tools/mac/rc_run_mac.sh` on the Mac (builds the dylib, runs Igor, runs the game).
- Windows: `tools/windows/rc_task.ps1` (runs `rc_run.ps1` as a one-time task in the logged-in desktop session).
- Android: `tools/windows/rc_apk.ps1 -Autotest` builds an APK that starts the autotest by itself (it adds the included
  file `gmrecast_run_autotest.txt`); `tools/mac/run_android.sh <apk>` runs it on the Mac mini's emulator.
- Linux: the commands are at the top of `tools/linux_build.sh`.

## Building the native libraries

The glue code is generated by extgen from [spec.gmidl](source/GMRecast_gml/extensions/GMRecast/source/spec.gmidl);
our code is in `source/src/native` and `source/third_party` (recastnavigation at commit 9f4ce64, see
`third_party/recastnavigation/COMMIT`, plus fastlz from RecastDemo). After editing the spec:
`tools/mac/sync_to_mac.sh`, then `extgen --config config.json` on the Mac, then `tools/mac/pull_generated.sh`.

- Windows: `tools/windows/rc_build.ps1` (preset `win-x64-release`).
- macOS: preset `macos-release` (universal).
- Android: `tools/windows/rc_android.ps1 -Root <repo> -Ndk <NDK r27+>` (presets `android-<abi>-release`).
- iOS: `cmake --preset ios-xcframework-native-release`, then
  `cmake --build out/build/ios-xcframework-native-release --target package_ios_xcframework`.
- Linux: preset `linux-clang-x64-release`; `tools/linux_build.sh` builds it on the Ubuntu VM and copies it back.

## Support

GMRecast is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMRecast: free to use, also in games you sell. Your game's credits must say "Uses GMRecast by Kaguva". See [LICENSE](LICENSE).
recastnavigation: zlib (Copyright (c) 2009 Mikko Mononen, see
`third_party/recastnavigation/License.txt`). fastlz: MIT (Copyright (C) 2005-2007 Ariya Hidayat).
