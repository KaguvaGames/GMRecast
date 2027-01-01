// Fifty people or animals in one draw
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;       // who of the fifty; which limb; what it is made of
attribute vec2 in_TextureCoord; // where the limb turns: height; x
uniform vec4 u_who[50];  // x, y, z, angle
uniform vec4 u_how[50];  // step, how far the limbs swing, size, arms up
uniform vec4 u_look[50]; // colour of the clothes, a number of their own
vec3 walk(out vec3 n, out float what, out vec4 look)
{
    int i = int(in_Colour.r * 255.0 + 0.5);
    vec4 who = u_who[i];
    vec4 how = u_how[i];
    look = u_look[i];
    float limb = floor(in_Colour.g * 10.0 + 0.5); // 0 body, 1 and 2 arms or front legs, 3 and 4 legs, 5 head
    what = floor(in_Colour.b * 10.0 + 0.5);
    vec3 p = in_Position;
    n = in_Normal;
    float a = 0.0;
    float swing = sin(how.x) * how.y;
    if (limb == 1.0) a = -swing + how.w;
    if (limb == 2.0) a = swing + how.w;
    if (limb == 3.0) a = swing * 1.1;
    if (limb == 4.0) a = -swing * 1.1;
    if (limb == 5.0) a = sin(how.x * 2.0) * how.y * 0.05;
    float c = cos(a);
    float s = sin(a);
    vec2 q = p.xz - in_TextureCoord.yx;
    p.xz = vec2(q.x * c - q.y * s, q.x * s + q.y * c) + in_TextureCoord.yx;
    n.xz = vec2(n.x * c - n.z * s, n.x * s + n.z * c);
    p.z += abs(cos(how.x)) * how.y * 0.10;
    p *= how.z;
    c = cos(who.w);
    s = sin(who.w);
    n.xy = vec2(n.x * c - n.y * s, n.x * s + n.y * c);
    return vec3(p.x * c - p.y * s, p.x * s + p.y * c, p.z) + who.xyz;
}
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
void main()
{
    vec3 n;
    float what;
    vec4 look;
    vec3 p = walk(n, what, look);
    float own = look.w;
    vec3 c = look.rgb;
    if (what == 1.0) c = mix(vec3(0.80, 0.52, 0.36), vec3(0.28, 0.15, 0.09), fract(own * 5.0));
    if (what == 2.0) c = mix(vec3(0.07, 0.09, 0.16), vec3(0.24, 0.17, 0.11), fract(own * 3.0));
    if (what == 3.0) c = mix(vec3(0.05, 0.035, 0.03), vec3(0.42, 0.24, 0.09), pow(fract(own * 11.0), 2.0));
    if (what == 4.0) c = vec3(0.78, 0.75, 0.68);
    if (what == 5.0) c = vec3(0.035, 0.032, 0.035);
    if (what == 6.0) c = vec3(0.45, 0.42, 0.40);
    v_world = p;
    v_normal = n;
    v_colour = vec4(c, what);
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * vec4(p, 1.0));
}
