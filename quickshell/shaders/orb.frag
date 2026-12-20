#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    vec4 auraColor;
    vec4 rimColor;
    float morph;
    float speed;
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

float smin(float a, float b, float k) {
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - h * h * k * 0.25;
}

void main() {
    vec2 p = qt_TexCoord0 - 0.5;
    float r = length(p);

    if (r > 0.5) {
        fragColor = vec4(0.0);
        return;
    }

    // every period below divides 600, so the clock wrap is invisible
    float T = time * max(1.0, floor(speed + 0.5));
    float breathe = 0.5 + 0.5 * sin(T * TAU / 6.0);
    float R0 = 0.30;

    // body outline, a circle whose radius is bent by four waves running around it
    float th = atan(p.y, p.x);
    float amp = morph * (0.75 + 0.25 * sin(T * TAU / 20.0 + 1.0));
    float bend = 0.045 * sin(2.0 * th + T * TAU / 12.0)
               + 0.040 * sin(3.0 * th - T * TAU / 8.0 + 1.7)
               + 0.028 * sin(4.0 * th + T * TAU / 10.0 + 3.1)
               + 0.020 * sin(5.0 * th - T * TAU / 6.0 + 4.4);
    float Rth = R0 * (1.0 + amp * bend);

    // two droplets orbiting the body, they drift in until they merge and out until they detach
    float a1 = T * TAU / 12.0;
    float a2 = -T * TAU / 8.0 + 2.0;
    float o1 = 0.325 + 0.055 * sin(T * TAU / 20.0);
    float o2 = 0.31 + 0.06 * sin(T * TAU / 24.0 + 2.0);
    float sMain = r - Rth;
    float s1 = length(p - o1 * vec2(cos(a1), sin(a1))) - 0.05;
    float s2 = length(p - o2 * vec2(cos(a2), sin(a2))) - 0.035;
    float sdf = smin(smin(sMain, s1, 0.07), s2, 0.07);

    float aa = 0.0015;
    float inside = 1.0 - smoothstep(-aa, aa, sdf);

    // how far we are below the surface, which drives the rim light
    float depth = max(-sdf, 0.0);
    float rimP = 1.0 - clamp(depth / 0.09, 0.0, 1.0);
    float fres = rimP * rimP * rimP;
    float wide = 1.0 - clamp(depth / 0.2, 0.0, 1.0);
    float lower = 0.7 + 0.6 * clamp(p.y / R0, 0.0, 1.0);

    vec3 body = rimColor.rgb * fres * 0.55 * lower * (0.8 + 0.2 * breathe);

    // liquid veins, noise fed into noise so the pattern folds like marbled ink
    vec2 pp = rot(p, T * TAU / 120.0) * 3.2;
    vec2 n1 = 0.9 * vec2(cos(T * TAU / 30.0), sin(T * TAU / 30.0));
    vec2 n2 = 0.9 * vec2(cos(T * TAU / 40.0 + 2.0), sin(T * TAU / 40.0 + 2.0));
    vec2 q = vec2(fbm(pp + n1), fbm(pp + n2 + 5.2));
    float v = fbm(pp + 2.2 * q + n1.yx);
    float vein1 = 1.0 - smoothstep(0.0, 0.05, abs(v - 0.46));
    float vein2 = 1.0 - smoothstep(0.0, 0.04, abs(v - 0.60));
    vec3 tint = mix(auraColor.rgb, rimColor.rgb, v);
    body += tint * (vein1 * 0.55 + vein2 * 0.3) * (0.2 + 0.8 * wide) * 0.7;

    // glass highlight, a thin arc that sways and waves with the liquid under it
    float t = r / Rth;
    float ha = -2.25 + 0.25 * sin(T * TAU / 10.0);
    vec2 hdir = vec2(cos(ha), sin(ha));
    float along = dot(p / max(r, 0.0001), hdir);
    float w = smoothstep(0.6, 0.97, along);
    float ringDist = abs(t - 0.86 + 0.06 * (v - 0.45));
    float ring = 1.0 - smoothstep(0.0, 0.01 + 0.035 * w, ringDist);
    vec2 sd = p - hdir * R0 * 0.5;
    float sheen = exp(-dot(sd, sd) * 60.0) * 0.06;
    body += vec3(1.0) * (ring * w * 0.8 + sheen);
    body = min(body, vec3(1.0));

    // tight halo hugging the moving edge
    float dOut = max(sdf, 0.0);
    float halo = exp(-dOut * 38.0) * 0.7 + exp(-dOut * 9.0) * 0.1;
    halo *= (0.75 + 0.25 * breathe) * (1.0 - smoothstep(0.4, 0.5, r));

    vec2 e = vec2(p.x / 0.3, (p.y - (R0 + 0.075)) / 0.04);
    float ground = exp(-dot(e, e) * 2.0) * (0.2 + 0.08 * breathe);

    float g = min(halo + ground, 1.0);

    vec4 bodyL = vec4(body * inside, inside);
    vec4 glowL = vec4(auraColor.rgb * g, g * 0.85);
    fragColor = (bodyL + glowL * (1.0 - bodyL.a)) * qt_Opacity;
}
