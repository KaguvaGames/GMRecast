// What the sun sees of everything built
attribute vec3 in_Position;
uniform vec4 u_sx;
uniform vec4 u_sy;
uniform vec4 u_sz;
varying float v_far;
void main()
{
    vec4 p = vec4((gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0)).xyz, 1.0);
    v_far = dot(p, u_sz);
    gl_Position = vec4(dot(p, u_sx) * 2.0 - 1.0, dot(p, u_sy) * 2.0 - 1.0, clamp(v_far, 0.001, 0.999), 1.0);
}
