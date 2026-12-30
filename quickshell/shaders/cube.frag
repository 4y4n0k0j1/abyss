#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float quality;
    float scene;
    float amoled;
    float yaw;
    float flatten;
    vec4 view;
};

vec3 EYE;
float FOCAL;
vec2 CENTRE;


float hash(vec3 p) {
    p = fract(p * 0.3183099 + 0.1);
    p *= 17.0;
    return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
    vec3 i = floor(p), f = fract(p);
    f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
                   mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
               mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
                   mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm(vec3 p, int octaves) {
    float sum = 0.0, amp = 0.5;
    for (int i = 0; i < 8; i++) {
        if (i >= octaves) break;
        sum += amp * noise(p);
        p = mat3(0.00, 0.80, 0.60, -0.80, 0.36, -0.48, -0.60, -0.48, 0.64) * p * 2.03 + 7.1;
        amp *= 0.5;
    }
    return sum / (1.0 - amp * 2.0);
}

vec3 backdrop(vec2 s) {
    float g = mix(11.0, 19.0, smoothstep(0.0, 165.0, s.y));
    g = mix(g, mix(27.0, 45.0, smoothstep(175.0, 307.0, s.y)), smoothstep(155.0, 195.0, s.y));
    g *= 1.0 - 0.25 * smoothstep(100.0, 300.0, abs(s.x - 251.0));
    float dx = min(s.x, 502.0 - s.x), dy = s.y - 176.0;
    g += 120.0 * exp(-dx * dx / 2500.0 - dy * dy / 14.0);
    g += 28.0 * exp(-dx * dx / 12000.0 - dy * dy / 700.0);
    vec2 q = (s - vec2(262.0, 246.0)) / vec2(135.0, 22.0);
    g *= 1.0 - 0.55 * exp(-dot(q, q));
    return vec3(g / 255.0);
}

vec3 toWorld(vec3 v) {
    float c = cos(yaw), n = sin(yaw);
    return vec3(c * v.x + n * v.z, v.y, -n * v.x + c * v.z);
}

vec3 toCube(vec3 v) {
    float c = cos(yaw), n = sin(yaw);
    return vec3(c * v.x - n * v.z, v.y, n * v.x + c * v.z);
}

vec2 project(vec3 v) {
    vec3 w = toWorld(v);
    return CENTRE + FOCAL * vec2(w.x, EYE.y - w.y) / (EYE.z - w.z);
}

float turned(vec3 normal) {
    vec3 w = toWorld(normal);
    return clamp(dot(w, EYE - w) * 2.0, 0.0, 1.0);
}

// x is the signed distance to the flat outline, yz its direction, w the edge light
vec4 edges(vec2 s) {
    float outline = -1000.0, light = 0.0;
    vec2 dir = vec2(0.0);
    vec2 middle = project(vec3(0.0));
    for (int axis = 0; axis < 3; axis++) {
        for (int k = 0; k < 4; k++) {
            float u = k < 2 ? -1.0 : 1.0;
            float v = k == 0 || k == 2 ? -1.0 : 1.0;
            vec3 a, b, n1, n2;
            if (axis == 0) {
                a = vec3(-1.0, u, v); b = vec3(1.0, u, v);
                n1 = vec3(0.0, u, 0.0); n2 = vec3(0.0, 0.0, v);
            } else if (axis == 1) {
                a = vec3(u, -1.0, v); b = vec3(u, 1.0, v);
                n1 = vec3(u, 0.0, 0.0); n2 = vec3(0.0, 0.0, v);
            } else {
                a = vec3(u, v, -1.0); b = vec3(u, v, 1.0);
                n1 = vec3(u, 0.0, 0.0); n2 = vec3(0.0, v, 0.0);
            }
            float f1 = turned(n1), f2 = turned(n2);
            if (f1 <= 0.0 && f2 <= 0.0) continue;

            vec2 pa = project(a), along = project(b) - pa;
            if (f1 <= 0.0 || f2 <= 0.0) {
                vec2 normal = normalize(vec2(along.y, -along.x));
                if (dot(middle - pa, normal) > 0.0) normal = -normal;
                float d = dot(s - pa, normal);
                if (d > outline) {
                    outline = d;
                    dir = normal;
                }
            }
            float t = clamp(dot(s - pa, along) / dot(along, along), 0.0, 1.0);
            float dist = length(s - pa - along * t);
            bool top = a.y > 0.0 && b.y > 0.0;
            float strength = top ? mix(10.0, 34.0, min(f1, f2)) : mix(7.0, 9.0, min(f1, f2));
            light = max(light, strength * (1.0 - smoothstep(0.25, 1.0, dist)));
        }
    }
    return vec4(outline, dir, light);
}

// where the thing is at a given moment, always inside the cube
vec3 mover(float t) {
    float w = t * 6.2831853 / 600.0;
    w += 0.004 * sin(w * 90.0);
    return 0.5 * vec3(sin(w * 47.0) + 0.35 * sin(w * 131.0),
                      sin(w * 61.0 + 2.0) + 0.3 * sin(w * 173.0),
                      sin(w * 37.0 + 4.0) + 0.35 * sin(w * 149.0));
}

vec3 inner(vec3 ro, vec3 rd, float near, vec3 face) {
    vec3 drift = vec3(0.0, time * 0.6, 0.0);
    vec3 wob = vec3(noise(face * 3.0 + drift), noise(face * 3.0 + 9.0 - drift),
                    noise(face * 3.0 + 21.0 + drift)) - 0.5;
    float body = 0.0, touch = 0.0;
    for (int i = 0; i < 10; i++) {
        float f = float(i);
        vec3 c = mover(time - f * 0.16);
        float along = max(dot(c - ro, rd), near);
        vec3 gap = ro + rd * along - c + wob * 0.34;
        float r = 0.44 * (1.0 - f / 14.0);
        float seen = exp(-dot(gap, gap) / (r * r) * 2.2) * exp(-(along - near) * 0.35);
        body = max(body, seen * (1.0 - f / 13.0));

        vec3 q = abs(c);
        float close = smoothstep(0.45, 0.75, max(max(q.x, q.y), q.z));
        touch = max(touch, exp(-dot(face - c, face - c) * 12.0) * close);
    }
    float wisp = 0.45 + 1.1 * fbm(face * 6.0 + wob * 2.0 + drift, 4);
    vec3 glow = body * wisp * vec3(70.0, 46.0, 112.0) + touch * vec3(72.0, 46.0, 116.0);
    return max(glow - 1.5, 0.0);
}

void main() {
    // the camera backs away while zooming in, which removes perspective
    float dist = mix(13.99, 200.0, flatten * flatten * flatten);
    EYE = vec3(0.0, mix(1.572, 0.0, flatten), dist);
    FOCAL = 83.73 * (dist - 1.0);
    CENTRE = vec2(262.5, 159.7 - FOCAL * EYE.y / dist);
    int level = int(quality + 0.5);
    vec2 s = view.xy + qt_TexCoord0 * view.zw;
    float px = fwidth(s.x);
    float coverage = 0.0;
    vec3 cubeColour = vec3(0.0);

    if (s.x > 145.0 && s.x < 380.0 && s.y > 70.0 && s.y < 268.0) {
        vec4 e = edges(s);
        coverage = clamp(0.5 - e.x / px, 0.0, 1.0);
        if (coverage > 0.0) {
            vec2 at = s - e.yz * max(e.x + px, 0.0);
            vec3 ro = toCube(EYE);
            vec3 rd = toCube(normalize(vec3((at - CENTRE) * vec2(1.0, -1.0), -FOCAL)));
            vec3 lo = min((-1.0 - ro) / rd, (1.0 - ro) / rd);
            float near = max(max(lo.x, lo.y), lo.z);
            vec3 face = clamp(ro + rd * near, -1.0, 1.0);

            float top = step(0.999, face.y);
            float side = toWorld(face).x < 0.0 ? 10.0 : 14.0;
            float smoke = (fbm(face * 1.9 + 3.0, level + 2) - 0.5) * 32.0;
            float grey = mix(side, 29.0, top) + smoke;
            grey = max(mix(grey, max(smoke - 1.0, 0.0) * 0.75 + top * 4.0, amoled), 0.0);
            cubeColour = vec3(grey + e.w) + inner(ro, rd, near, face);
        }
    }

    vec3 col = cubeColour / 255.0 * coverage + backdrop(s) * (1.0 - coverage) * scene;
    float alpha = scene > 0.5 ? 1.0 : coverage;
    if (max(col.r, col.b) > 0.5 / 255.0)
        col += (hash(vec3(gl_FragCoord.xy, 1.0)) - 0.5) / 255.0;
    fragColor = vec4(col, alpha) * qt_Opacity;
}
