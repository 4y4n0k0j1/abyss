#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float shapeTime;
    float reveal;
    float startR;
    float aspect;
    vec4 tint;
    vec4 rimColor;
};

const float TAU = 6.2831853;

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 3; i++) {
        v += a * vnoise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}

vec2 rot(vec2 v, float a) {
    float c = cos(a);
    float s = sin(a);
    return vec2(c * v.x - s * v.y, s * v.x + c * v.y);
}

// height of the black surface, three huge bulges drifting on slow loops plus fine ripples
float field(vec2 p, float T) {
    float h = 0.0;
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        vec2 c = vec2(sin(T * (0.11 + 0.037 * fi) + fi * 2.1) * 0.55,
                      cos(T * (0.083 + 0.051 * fi) + fi * 1.3) * 0.32);
        float r = 0.34 + 0.07 * sin(T * 0.17 + fi);
        vec2 d = p - c;
        h += exp(-dot(d, d) / (r * r));
    }
    h += 0.12 * fbm(p * 2.2 + vec2(T * 0.05, -T * 0.04));
    return h;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * vec2(aspect, 1.0);
    float r = length(p);
    float th = atan(p.y, p.x);

    // the front of the dark spreads from the orb radius to past the screen corners, its edge wobbles like the orb
    float Rmax = length(vec2(aspect, 1.0) * 0.5) * 1.15;
    float bend = 0.05 * sin(3.0 * th + time * TAU / 12.0)
               + 0.04 * sin(5.0 * th - time * TAU / 8.0 + 1.7)
               + 0.03 * sin(8.0 * th + time * TAU / 6.0 + 3.1);
    float R = mix(startR, Rmax, reveal) * (1.0 + bend * sin(3.14159 * reveal));

    // nothing is computed far outside the front
    if (r > R + 0.25) {
        fragColor = vec4(0.0);
        return;
    }

    float d = r - R;
    float inside = 1.0 - smoothstep(-0.003, 0.003, d);

    vec3 col = vec3(0.0);
    if (inside > 0.0) {
        float T = shapeTime * 1.6;
        float h0 = field(p, T);
        float hx = field(p + vec2(0.005, 0.0), T);
        float hy = field(p + vec2(0.0, 0.005), T);
        vec2 g = vec2(hx - h0, hy - h0) / 0.005;
        float slope = length(g);
        vec3 n = normalize(vec3(-g * 0.35, 1.0));
        float lit = pow(max(dot(n, normalize(vec3(-0.45, -0.5, 0.75))), 0.0), 8.0);
        float mound = smoothstep(0.4, 1.6, h0);
        col += tint.rgb * (0.06 * mound + 0.30 * lit * smoothstep(0.05, 0.9, slope));
        col *= 1.0 - 0.7 * smoothstep(0.45, 1.1, r);

        // violet glow just inside the spreading front
        col += rimColor.rgb * exp(-max(-d, 0.0) * 16.0) * 0.35 * (1.0 - reveal);

        col = min(col, vec3(1.0));
    }

    // glow outside the front, it fades as the dark covers the screen
    float front = exp(-max(d, 0.0) * 70.0) * 0.9 * (1.0 - reveal);
    vec4 bodyL = vec4(col * inside, inside);
    vec4 glowL = vec4(rimColor.rgb * front, front);
    fragColor = (bodyL + glowL * (1.0 - bodyL.a)) * qt_Opacity;
}
