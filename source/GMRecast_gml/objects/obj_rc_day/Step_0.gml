if (scene == undefined) exit;
scene.step(show != "" || global.rc_autotest ? 1 / 60 : min(delta_time / 1000000, 0.05));
if (global.rc_autotest) scene.test(++frames);
if (show != "" && ++film_frames > 60 * scene.seconds) game_end();
