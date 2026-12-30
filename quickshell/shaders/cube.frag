#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float quality;
    float scene;
};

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

// all positions are in the pixels of the reference picture, 502 by 307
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

// x is the grey level, y is 1 where the ray hits the cube
vec2 cube(vec2 s, int octaves, int steps) {
    const float c = 0.7071068;
    mat3 toCube = mat3(c, 0, c, 0, 1, 0, -c, 0, c);
    vec3 ro = toCube * vec3(0.0, 1.572, 13.99);
    vec3 rd = toCube * normalize(vec3(s.x - 262.5, 37.5 - s.y, -1087.7));

    vec3 t0 = (-1.0 - ro) / rd, t1 = (1.0 - ro) / rd;
    vec3 lo = min(t0, t1), hi = max(t0, t1);
    float near = max(max(lo.x, lo.y), lo.z);
    float far = min(min(hi.x, hi.y), hi.z);
    if (near > far)
        return vec2(0.0);

    vec3 p = ro + rd * near;
    vec3 n = normalize(sign(p) * max(abs(p) - 0.965, 0.0));
    vec3 nw = transpose(toCube) * n;
    float top = clamp(n.y, 0.0, 1.0);
    float side = nw.x < 0.0 ? 10.0 : 14.0;
    float grey = mix(side, 29.0, top);

    float surface = fbm(p * 1.9 + 3.0, octaves);
    float depth = surface;
    if (steps > 0) {
        float sum = 0.0;
        for (int i = 0; i < 32; i++) {
            if (i >= steps) break;
            float d = (float(i) + 0.5) / float(steps) * 0.7;
            sum += fbm(p * 2.4 + rd * d * 2.4 + vec3(0.0, time * 0.04, 0.0), 3);
        }
        depth = sum / float(steps);
    }
    grey += (surface - 0.5) * 20.0 + (depth - 0.5) * 12.0;

    float bevel = 1.0 - max(max(abs(n.x), abs(n.y)), abs(n.z));
    bool upper = n.y > 0.05 && n.y < 0.98;
    grey += smoothstep(0.0, 0.3, bevel) * (upper ? 34.0 : 9.0);
    return vec2(max(grey, 1.0) / 255.0, 1.0);
}

bool covers(vec2 s) {
    const float c = 0.7071068;
    mat3 toCube = mat3(c, 0, c, 0, 1, 0, -c, 0, c);
    vec3 ro = toCube * vec3(0.0, 1.572, 13.99);
    vec3 rd = toCube * normalize(vec3(s.x - 262.5, 37.5 - s.y, -1087.7));
    vec3 t0 = (-1.0 - ro) / rd, t1 = (1.0 - ro) / rd;
    vec3 lo = min(t0, t1), hi = max(t0, t1);
    return max(max(lo.x, lo.y), lo.z) <= min(min(hi.x, hi.y), hi.z);
}

void main() {
    int level = int(quality + 0.5);
    int octaves = level + 2;
    int steps = (level - 1) * 4;

    vec2 s = qt_TexCoord0 * vec2(502.0, 307.0);
    float px = fwidth(s.x);

    int corners = 0;
    for (int i = 0; i < 4; i++) {
        vec2 off = vec2(i == 1 || i == 3 ? 0.5 : -0.5, i > 1 ? 0.5 : -0.5);
        if (covers(s + off * px)) corners++;
    }

    float coverage = corners == 4 ? 1.0 : 0.0;
    vec2 at = s;
    if (corners > 0 && corners < 4) {
        vec2 total = vec2(0.0);
        float inside = 0.0;
        for (int x = 0; x < 4; x++) {
            for (int y = 0; y < 4; y++) {
                vec2 q = s + ((vec2(x, y) + 0.5) / 4.0 - 0.5) * px;
                if (covers(q)) {
                    total += q;
                    inside += 1.0;
                }
            }
        }
        coverage = inside / 16.0;
        if (inside > 0.0) at = total / inside;
    }

    float grey = coverage > 0.0 ? cube(at, octaves, steps).x : 0.0;
    vec3 col = vec3(grey * coverage) + backdrop(s) * (1.0 - coverage) * scene;
    float alpha = scene > 0.5 ? 1.0 : coverage;
    col += (hash(vec3(gl_FragCoord.xy, 1.0)) - 0.5) / 255.0 * alpha;
    fragColor = vec4(col, alpha) * qt_Opacity;
}
