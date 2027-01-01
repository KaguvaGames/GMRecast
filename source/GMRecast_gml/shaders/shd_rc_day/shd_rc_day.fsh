// Day: walls, paving, roofs, water, grass, rock and wood in the sun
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
