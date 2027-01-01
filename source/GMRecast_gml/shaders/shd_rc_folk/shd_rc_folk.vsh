// Fifty people in one draw: red of the colour is the number of the person
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
uniform vec4 u_people[50]; // x, y, angle, team + a number of their own
uniform float u_time;
void main()
{
    vec4 who = u_people[int(in_Colour.r * 255.0 + 0.5)];
    float part = in_Colour.g * 2.55, own = fract(who.w), team = floor(who.w), c = cos(who.z), s = sin(who.z), big = 1.0 + 0.22 * fract(own * 7.0);
    vec3 p = in_Position * big * 1.12;
    p.z += abs(sin(u_time * 7.0 + own * 6.28)) * 0.07;
    p = vec3(p.x * c - p.y * s + who.x, p.x * s + p.y * c + who.y, p.z);
    v_world = p;
    v_normal = vec3(in_Normal.x * c - in_Normal.y * s, in_Normal.x * s + in_Normal.y * c, in_Normal.z);
    vec3 cloth = team < 0.5 ? mix(vec3(0.50, 0.16, 0.09), vec3(0.62, 0.42, 0.20), fract(own * 13.0)) : mix(vec3(0.10, 0.22, 0.38), vec3(0.25, 0.42, 0.42), fract(own * 13.0));
    if (team > 1.5) cloth = vec3(0.75, 0.52, 0.12);
    vec3 skin = mix(vec3(0.62, 0.40, 0.28), vec3(0.26, 0.14, 0.09), fract(own * 5.0)), lantern = team < 0.5 ? vec3(1.0, 0.55, 0.16) : vec3(0.22, 0.75, 1.0);
    if (team > 1.5) lantern = vec3(1.0, 0.75, 0.25);
    v_colour = vec4(part < 0.5 ? cloth : (part < 1.5 ? skin : lantern), part > 1.5 ? 1.0 : 0.0);
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * vec4(p, 1.0));
}
