if (scene != undefined) scene.clean();
if (surface_exists(film_small)) surface_free(film_small);
if (film_bytes != -1) buffer_delete(film_bytes);
