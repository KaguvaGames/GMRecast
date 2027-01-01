precision highp float;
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
