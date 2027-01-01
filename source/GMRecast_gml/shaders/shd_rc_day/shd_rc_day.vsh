// Everything that is built: format position, normal, colour, (how much it shines, what it is made of)
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_colour;
varying vec2 v_what;
void main()
{
    vec4 p = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_world = p.xyz;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_colour = in_Colour.rgb;
    v_what = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * p);
}
