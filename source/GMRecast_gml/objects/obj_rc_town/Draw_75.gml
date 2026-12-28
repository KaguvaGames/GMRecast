/// @desc Pictures of the film
if (show != "" && film_frames >= 0 && film_frames mod (show == "quick" ? 90 : 2) == 0) surface_save(application_surface, "show/" + string_replace_all(string_format(film_frames div 2, 4, 0), " ", "0") + ".png");
