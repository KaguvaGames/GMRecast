precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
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

void main()
{
    vec3 n = normalize(v_normal), base = v_colour.rgb;
    vec3 c = base * (sky(v_world, n) + lamps(v_world, vec3(0.0)) * (0.75 + 0.25 * n.z));
    c = mix(c, base * 3.2, v_colour.a);
    gl_FragColor = vec4(finish(c, v_world), 1.0);
}
