/// The pages Castle, Stadium, Meadow and Chase: one object, the room says which scene. It also makes the films:
/// GMRECAST_SHOW=bridge, mesh, crates, shapes, sheep, chase or town saves 60 pictures for each second as raw files of 1920 x 1080 in
/// the folder gmrecast_show, drawn twice as large. GMRECAST_QUICK=1: only twelve small ones, to look at
show = global.rc_show;
quick = show != "" && environment_get_variable("GMRECAST_QUICK") != "";
film_frames = -3;  // the first ones load what they need
film_number = 0;
film_small = -1;
film_bytes = -1;
frames = 0;
scene = undefined;
if (!global.rc_ok) exit;
if (show != "")
{
    window_set_position(-3000, 100); // out of the way
    switch (show)
    {
        case "shapes": scene = new StadiumScene(show); break;
        case "sheep": scene = new MeadowScene(show); break;
        case "chase": case "town": scene = new TownScene(show); break;
        default: scene = new CastleScene(show);
    }
}
else switch (room)
{
    case rm_rc_stadium: scene = new StadiumScene(); break;
    case rm_rc_meadow: scene = new MeadowScene(); break;
    case rm_rc_chase: scene = new TownScene(); break;
    default: scene = new CastleScene();
}
