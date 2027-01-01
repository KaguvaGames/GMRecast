# Writes the shaders of the demo's day scenes (castle, stadium, meadow) into source/GMRecast_gml/shaders. Usage: python tools/make_day_shaders.py
import os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'source', 'GMRecast_gml', 'shaders')

COMMON = r'''precision highp float;
uniform vec3 u_eye;
uniform vec3 u_sun;        // towards the sun
uniform vec3 u_sun_colour;
uniform vec3 u_ambient;
uniform vec3 u_fog;        // colour of the far air
uniform vec2 u_air;        // where it starts, how thick
uniform float u_time;
uniform sampler2D u_shadow; // how near the sun sees something
uniform vec4 u_sx;         // from the world to that picture
uniform vec4 u_sy;
uniform vec4 u_sz;
uniform float u_dim;       // how bright the picture is: less while the navmesh shines
uniform vec2 u_map;        // 1 / size, 1 or -1: which way up the picture is
float dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y); }
float cloudy(vec2 p) { return soft(p) * 0.5 + soft(p * 2.1 + 3.7) * 0.27 + soft(p * 4.3 + 9.1) * 0.15 + soft(p * 8.9 + 1.3) * 0.08; }
// Ends at its first turn and changes nothing. Windows' compiler tries to fit a shader into an older model first, for minutes with a long
// one. A loop that it can't unroll there tells it at once that this one needs the newer model
void modern()
{
    float k = 0.0;
    for (int i = 0; i < 1024; i++)
    {
        if (float(i) > -u_time) break;
        k = fract(sin(k + float(i)) * 437.5);
    }
    if (k > 2.0) discard;
}
float seen(vec2 q, float z) { return step(z, texture2D(u_shadow, q).r); }
float lit(vec3 p, vec3 n, vec2 pixel)
{
    vec4 a = vec4(p + n * 0.10, 1.0);
    vec3 q = vec3(dot(a, u_sx), dot(a, u_sy), dot(a, u_sz));
    vec2 e = abs(q.xy - 0.5);
    if (max(e.x, e.y) > 0.495) return 1.0;
    q.y = u_map.y > 0.0 ? q.y : 1.0 - q.y;
    q.z -= 0.0009;
    float turn = dice(pixel) * 6.2831;
    vec2 s = vec2(cos(turn), sin(turn)) * u_map.x * 1.7;
    vec2 t = vec2(-s.y, s.x);
    return (seen(q.xy + s, q.z) + seen(q.xy - s, q.z) + seen(q.xy + t, q.z) + seen(q.xy - t, q.z) + seen(q.xy + (s + t) * 0.4, q.z) + seen(q.xy - (s + t) * 0.4, q.z)) / 6.0;
}
vec3 heaven(vec3 d)
{
    float up = max(d.z, 0.0);
    vec3 c = mix(u_fog, vec3(0.13, 0.30, 0.66), pow(up, 0.55));
    float s = max(dot(d, u_sun), 0.0);
    c += u_sun_colour * (pow(s, 900.0) * 8.0 + pow(s, 12.0) * 0.05);
    if (d.z > 0.015)
    {
        vec2 p = d.xy / (d.z + 0.12) * 1.5 + u_time * 0.006;
        float k = smoothstep(0.50, 0.78, cloudy(p));
        c = mix(c, vec3(0.92, 0.94, 0.98) * (0.85 + 0.25 * cloudy(p * 1.7 + 4.0)), k * smoothstep(0.015, 0.2, d.z) * 0.85);
    }
    return c;
}
vec3 finish(vec3 c, vec3 p)
{
    float d = distance(p, u_eye);
    float k = 1.0 - exp(-max(d - u_air.x, 0.0) * u_air.y);
    float s = max(dot((p - u_eye) / d, u_sun), 0.0);
    c = mix(c, u_fog + u_sun_colour * 0.10 * pow(s, 8.0), k);
    return c;
}
vec3 film(vec3 c)
{
    c *= 0.54 * u_dim;
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    c = pow(c, vec3(1.0 / 2.2));
    return mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.12);
}
'''

S = {}
S['shd_rc_day'] = (r'''// Everything that is built: format position, normal, colour, (how much it shines, what it is made of)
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
''', '// Day: walls, paving, roofs, water, grass, rock and wood in the sun\n' + COMMON + r'''
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_colour;
varying vec2 v_what;
uniform vec4 u_stripes; // a lawn cut in stripes: width, how strong; worn by feet: how much
void main()
{
    modern();
    vec3 n = normalize(v_normal);
    vec3 p = v_world;
    vec3 to = normalize(u_eye - p);
    vec3 base = pow(v_colour, vec3(2.2));
    float eye = distance(p, u_eye);
    float near0 = clamp(1.0 - eye / 130.0, 0.0, 1.0);
    float kind = floor(v_what.y + 0.5);
    vec2 side = abs(n.x) > abs(n.y) ? p.yz : p.xz;
    if (kind == 9.0) { gl_FragColor = vec4(film(heaven(normalize(p - u_eye))), 1.0); return; }
    float sun = max(dot(n, u_sun), 0.0);
    float shade = lit(p, n, gl_FragCoord.xy);
    vec3 c;
    if (kind == 3.0) // water
    {
        vec2 w = vec2(soft(p.xy * 0.9 + vec2(0.0, u_time * 1.6)) - 0.5, soft(p.xy * 0.9 + vec2(7.0, u_time * 1.9)) - 0.5) + 0.6 * vec2(soft(p.xy * 2.6 + vec2(3.0, u_time * 2.8)) - 0.5, soft(p.xy * 2.6 + vec2(9.0, u_time * 2.5)) - 0.5);
        vec3 m = normalize(vec3(w * 0.22, 1.0));
        vec3 r = reflect(-to, m);
        r.z = abs(r.z);
        float f = 0.03 + 0.97 * pow(1.0 - max(dot(m, to), 0.0), 5.0);
        c = mix(base * (u_ambient + u_sun_colour * 0.30 * shade), heaven(r) * 0.8, f) + u_sun_colour * pow(max(dot(r, u_sun), 0.0), 260.0) * 2.0 * shade;
        float white = smoothstep(0.58, 0.85, soft(vec2(p.x * 1.1, p.y * 0.30 + u_time * 1.2)) * 0.5 + soft(vec2(p.x * 3.3, p.y * 0.9 + u_time * 2.2)) * 0.3 + soft(vec2(p.x * 7.0, p.y * 3.0 + u_time * 3.0)) * 0.2);
        c = mix(c, vec3(0.8) * (u_ambient + u_sun_colour * 0.3 * shade), white * 0.5 * v_what.x);
    }
    else
    {
        if (kind == 1.0) // paving
        {
            vec2 g = p.xy * vec2(0.9, 1.5);
            g.x += 0.5 * mod(floor(g.y), 2.0);
            vec2 e = abs(fract(g) - 0.5);
            base *= mix(1.0, (0.80 + 0.34 * dice(floor(g))) * (1.0 - 0.35 * smoothstep(0.42, 0.5, max(e.x, e.y))), near0) * (0.84 + 0.32 * soft(p.xy * 0.35));
        }
        else if (kind == 2.0) // tiles of a roof
        {
            float row = p.z * 3.6;
            float along = dot(p.xy, abs(n.x) > abs(n.y) ? vec2(0.0, 1.0) : vec2(1.0, 0.0)) * 2.6 + 0.5 * mod(floor(row), 2.0);
            base *= mix(0.9, (0.66 + 0.42 * fract(row)) * (0.78 + 0.44 * dice(vec2(floor(row), floor(along)))), near0);
        }
        else if (kind == 4.0) // grass
        {
            float a = soft(p.xy * 0.13);
            float b = soft(p.xy * 1.1);
            float d = soft(p.xy * vec2(6.0, 7.0));
            base *= mix(vec3(0.80, 0.90, 0.75), vec3(1.25, 1.08, 0.85), a) * (0.78 + 0.26 * b + 0.26 * d * near0);
            if (u_stripes.y > 0.0) base *= 1.0 + u_stripes.y * (step(0.5, fract(p.x / u_stripes.x)) - 0.5);
            sun = sun * 0.9 + 0.1;
        }
        else if (kind == 6.0) // wood
        {
            vec2 g = vec2(dot(side, vec2(1.0, 0.13)), dot(side, vec2(0.0, 1.0)));
            if (n.z > 0.7) g = p.yx;
            base *= 0.72 + 0.30 * soft(g * vec2(1.3, 16.0)) + 0.22 * soft(g * vec2(0.5, 3.0));
        }
        else if (kind == 7.0) // rock
        {
            float h = p.z * 0.9 + 1.2 * soft(p.xy * 0.3);
            base *= (0.62 + 0.5 * soft(vec2(h * 1.3, 2.5)) + 0.25 * soft(vec2(side.x * 1.3, side.y * 2.1))) * (0.8 + 0.4 * soft(side * vec2(4.0, 6.0)));
        }
        else if (kind == 8.0) base *= 0.80 + 0.28 * soft(p.xy * 0.8) + 0.16 * soft(p.xy * 5.0); // sand, a trodden path
        else if (kind == 10.0) // big blocks of a wall
        {
            vec2 g = side * vec2(0.62, 1.25);
            g.x += 0.5 * mod(floor(g.y), 2.0);
            vec2 e = abs(fract(g) - 0.5);
            base *= mix(1.0, (0.84 + 0.28 * dice(floor(g))) * (1.0 - 0.28 * smoothstep(0.43, 0.5, max(e.x, e.y))), near0) * (0.84 + 0.3 * soft(side * 0.5));
        }
        else if (kind == 11.0) // leaves
        {
            base *= 0.66 + 0.68 * soft(p.xy * 2.1 + p.z * 1.7);
            sun = sun * 0.75 + 0.25 * max(dot(-to, u_sun), 0.0) + 0.06;
        }
        else if (kind == 0.0) base *= 0.90 + 0.18 * soft(side * 1.3);
        float low = kind == 4.0 || n.z > 0.8 ? 1.0 : 0.86 + 0.14 * n.z;
        vec3 thrown = u_sun_colour * 0.055 * vec3(1.0, 0.95, 0.8) * (1.0 - 0.6 * n.z);
        c = base * (u_sun_colour * sun * shade + u_ambient * (0.66 + 0.34 * n.z) * low + thrown) + base * v_what.x * 4.0;
    }
    gl_FragColor = vec4(film(finish(c, p)), 1.0);
}
''')
WALK = r'''attribute vec3 in_Position;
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
'''
S['shd_rc_walk'] = ('// Fifty people or animals in one draw\n' + WALK + r'''varying vec3 v_world;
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
''', COMMON + r'''
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
void main()
{
    modern();
    vec3 n = normalize(v_normal);
    vec3 to = normalize(u_eye - v_world);
    vec3 base = v_colour.rgb;
    if (v_colour.a > 3.5 && v_colour.a < 4.5) base *= 0.72 + 0.5 * soft(v_world.xy * 7.0 + v_world.z * 9.0);
    float sun = max(dot(n, u_sun), 0.0) * lit(v_world, n * 0.6, gl_FragCoord.xy);
    float edge = pow(1.0 - max(dot(n, to), 0.0), 3.0);
    vec3 c = base * (u_sun_colour * sun + u_ambient * (0.66 + 0.34 * n.z) + u_sun_colour * 0.05) + u_ambient * edge * 0.10;
    gl_FragColor = vec4(film(finish(c, v_world)), 1.0);
}
''')
DEPTH_V = r'''uniform vec4 u_sx;
uniform vec4 u_sy;
uniform vec4 u_sz;
varying float v_far;
'''
DEPTH_F = r'''precision highp float;
varying float v_far;
void main() { gl_FragColor = vec4(v_far, 0.0, 0.0, 1.0); }
'''
S['shd_rc_day_sun'] = ('// What the sun sees of everything built\nattribute vec3 in_Position;\n' + DEPTH_V + r'''void main()
{
    vec4 p = vec4((gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0)).xyz, 1.0);
    v_far = dot(p, u_sz);
    gl_Position = vec4(dot(p, u_sx) * 2.0 - 1.0, dot(p, u_sy) * 2.0 - 1.0, clamp(v_far, 0.001, 0.999), 1.0);
}
''', DEPTH_F)
S['shd_rc_walk_sun'] = ('// What the sun sees of the people\n' + WALK + DEPTH_V + r'''void main()
{
    vec3 n;
    float what;
    vec4 look;
    vec4 p = vec4(walk(n, what, look), 1.0);
    v_far = dot(p, u_sz);
    gl_Position = vec4(dot(p, u_sx) * 2.0 - 1.0, dot(p, u_sy) * 2.0 - 1.0, clamp(v_far, 0.001, 0.999), 1.0);
}
''', DEPTH_F)
S['shd_rc_mesh'] = (r'''// The navigation mesh as light on the ground. Format position, colour (recast_debug_format)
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
''', r'''precision highp float;
varying vec3 v_world;
varying vec4 v_colour;
uniform vec4 u_wave;  // a wave of light: middle x, y; how far it is; 1 = shows inside it, -1 = outside
uniform vec3 u_shine; // how strong, lines or areas, time
void main()
{
    float d = distance(v_world.xy, u_wave.xy) - u_wave.z;
    float on = smoothstep(1.5, -1.5, d * u_wave.w);
    float front = exp(-d * d * 0.05);
    vec3 c = v_colour.rgb * v_colour.rgb * (on * (0.92 + 0.08 * sin(u_shine.z * 2.0 + v_world.x * 0.3)) + front * 2.2);
    gl_FragColor = vec4(c * u_shine.x, 1.0);
}
''')
YY = '''{
  "$GMShader":"",
  "%%Name":"%s",
  "name":"%s",
  "parent":{"name":"Shaders","path":"folders/Demo/Shaders.yy",},
  "resourceType":"GMShader",
  "resourceVersion":"2.0",
  "type":1,
}'''
for name, (v, f) in S.items():
    d = os.path.join(ROOT, name)
    os.makedirs(d, exist_ok=True)
    for end, text in (('.vsh', v), ('.fsh', f), ('.yy', YY % (name, name))):
        open(os.path.join(d, name + end), 'w', newline='\n').write(text)
print('ok', len(S), 'shaders')
