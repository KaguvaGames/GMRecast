precision highp float;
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
