// Lantern town: walls, paving, roofs, water and grass by night
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec3 v_colour;
varying vec2 v_what;
uniform sampler2D u_lamps;  // light on the ground, seen from above
uniform sampler2D u_trails; // where the lanterns have been
uniform sampler2D u_shade;  // red: how high the moon's shadow reaches; green: how high the town is around
uniform vec3 u_eye;
uniform vec4 u_area;        // half the size of the town, 1 / size
uniform vec3 u_moon;
uniform float u_time;
vec2 place(vec2 p) { return (p + u_area.xy) * u_area.zw; }
float inside(vec2 q) { return step(abs(q.x - 0.5), 0.499) * step(abs(q.y - 0.5), 0.499); }
vec3 lamps(vec3 p, vec3 n) // the light of lamps and lanterns at p
{
    vec2 q = place(p.xy + n.xy * 0.6);
    vec3 l = texture2D(u_lamps, q).rgb * inside(q);
    l = l * l * 5.0;
    return l / (1.0 + 0.55 * max(l.r, max(l.g, l.b))) * exp(-max(p.z - 1.4, 0.0) * 0.55);
}
vec3 sky(vec3 p, vec3 n) // moon and night
{
    vec2 q = place(p.xy), s = mix(vec2(0.0), texture2D(u_shade, q).rg, inside(q));
    float moon = max(dot(n, u_moon), 0.0) * smoothstep(-0.25, 0.25, p.z + 0.15 - (s.x * 31.875 - 4.0));
    float free = clamp(1.0 - (s.y * 31.875 - p.z) * 0.10, 0.25, 1.0);
    return vec3(0.42, 0.56, 1.0) * 0.62 * moon + vec3(0.075, 0.115, 0.25) * free * (0.65 + 0.35 * n.z);
}
vec3 finish(vec3 c, vec3 p)
{
    float d = distance(p, u_eye);
    c = mix(c, vec3(0.016, 0.028, 0.072), 1.0 - exp(-max(d - 50.0, 0.0) * 0.0065));
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}

float dice(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float soft(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y); }
void main()
{
    vec3 n = normalize(v_normal), base = pow(v_colour, vec3(2.2)), p = v_world, c;
    float far = clamp(1.0 - distance(p, u_eye) / 110.0, 0.0, 1.0), kind = floor(v_what.y + 0.5);
    if (kind == 3.0) // water
    {
        vec3 to = normalize(u_eye - p);
        vec2 w = vec2(cos(p.y * 2.1 + u_time * 1.1) + cos(p.x * 1.3 + p.y * 3.7 + u_time * 1.7), cos(p.x * 2.7 - u_time * 1.4) + cos(p.x * 3.9 - p.y * 1.1 + u_time * 2.0)) * 0.030;
        vec3 m = normalize(vec3(w, 1.0)), r = reflect(-to, m);
        r.z = max(r.z, 0.08);
        float f = 0.04 + 0.96 * pow(1.0 - max(dot(m, to), 0.0), 5.0);
        vec3 seen = vec3(0.030, 0.050, 0.120) * (1.0 + 2.0 * r.z);
        for (int i = 0; i < 5; i++) // what the water mirrors: lamps on the bridges and the banks
        {
            vec2 q = place(p.xy + r.xy / r.z * (2.4 + float(i) * 0.7));
            vec3 l = texture2D(u_lamps, q).rgb * inside(q);
            l *= l;
            seen += l * 0.75 / (1.0 + 2.5 * max(l.r, max(l.g, l.b)));
        }
        c = seen * (f * 0.75 + 0.18) + vec3(0.6, 0.75, 1.0) * pow(max(dot(r, u_moon), 0.0), 300.0) * 3.0;
        c += lamps(p, vec3(0.0)) * vec3(0.03, 0.06, 0.08);
    }
    else
    {
        if (kind == 1.0) // paving stones
        {
            vec2 g = p.xy * vec2(1.6, 2.6); g.x += 0.5 * mod(floor(g.y), 2.0);
            vec2 e = abs(fract(g) - 0.5);
            base *= mix(1.0, (0.72 + 0.5 * dice(floor(g))) * (1.0 - 0.45 * smoothstep(0.38, 0.5, max(e.x, e.y))), far);
        }
        else if (kind == 2.0) // tiles
        {
            float row = p.z * 4.2, side = dot(p.xy, abs(n.x) > abs(n.y) ? vec2(0.0, 1.0) : vec2(1.0, 0.0)) * 3.0 + 0.5 * mod(floor(row), 2.0);
            base *= mix(0.85, (0.55 + 0.5 * fract(row)) * (0.8 + 0.4 * dice(vec2(floor(row), floor(side)))), far);
        }
        else if (kind == 4.0) base *= 0.7 + 0.6 * soft(p.xy * 1.7);
        else if (kind == 0.0) base *= 0.82 + 0.3 * soft(vec2(p.x + p.y, p.z) * 1.4);
        vec3 l = lamps(p, n);
        c = base * (sky(p, n) + l * (kind == 1.0 ? 1.0 : 0.8));
        if (kind == 1.0) { vec2 q = place(p.xy); vec3 t = texture2D(u_trails, q).rgb * inside(q); c += t * t * 0.40; }
        if (kind == 5.0) c += base * v_what.x * (v_what.x > 1.2 ? 2.2 : 1.35);
        if (kind == 6.0) c = base * 3.0;
    }
    gl_FragColor = vec4(finish(c, p), 1.0);
}
