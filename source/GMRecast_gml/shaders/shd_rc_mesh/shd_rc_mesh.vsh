// The navigation mesh as light on the ground. Format position, colour (recast_debug_format)
attribute vec3 in_Position;
attribute vec4 in_Colour;
uniform float u_lift;
varying vec3 v_world;
varying vec4 v_colour;
void main()
{
    v_world = in_Position + vec3(0.0, 0.0, u_lift);
    v_colour = in_Colour;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * vec4(v_world, 1.0));
}
