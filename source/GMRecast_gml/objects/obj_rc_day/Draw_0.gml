if (scene == undefined) exit;
if (show == "") { var _k = scene.stage.small ? 1 : 1.5; scene.draw(1280 * _k, 720 * _k, room_width, room_height); exit; }
if (quick)
{
    if (film_frames < 1 || (film_frames != 2 && film_frames mod (scene.seconds * 5) != 0)) exit;
    if (!surface_exists(film_small)) film_small = surface_create(1280, 720);
    surface_set_target(film_small);
    scene.draw(1920, 1080, 1280, 720);
    surface_reset_target();
    surface_save(film_small, "gmrecast_show/" + string_replace_all(string_format(film_number++, 4, 0), " ", "0") + ".png");
    exit;
}
if (!surface_exists(film_small)) film_small = surface_create(1920, 1080);
if (film_bytes == -1) film_bytes = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
surface_set_target(film_small);
scene.draw(3840, 2160, 1920, 1080);
surface_reset_target();
if (film_frames < 1) exit;
buffer_get_surface(film_bytes, film_small, 0);
buffer_save(film_bytes, "gmrecast_show/" + string_replace_all(string_format(film_number++, 4, 0), " ", "0") + ".raw");
