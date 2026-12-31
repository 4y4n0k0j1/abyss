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
    vec4 pathColor;
    float pathLength;
    vec4 cursor;
};

layout(binding = 1) uniform sampler2D circuit;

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

vec2 screenPos;

// texture holds: red = track, green = distance along it, blue = track id
vec3 traces(vec3 p) {
    vec3 a = abs(p);
    vec2 uv;
    float side;
    if (a.x >= a.y && a.x >= a.z) {
        uv = vec2(-p.z * sign(p.x), -p.y);
        side = p.x > 0.0 ? 1.0 : 2.0;
    } else if (a.z >= a.y) {
        uv = vec2(p.x * sign(p.z), -p.y);
        side = p.z > 0.0 ? 3.0 : 4.0;
    } else {
        uv = p.xz;
        side = 5.0;
    }
    vec3 t = texture(circuit, uv * 0.5 + 0.5).rgb;

    float run = time * 0.25 + t.b + side * 0.37;
    float behind = fract(run) * (1.0 + 0.35 * pathLength) - t.g;
    float chosen = step(0.45, hash(vec3(t.b * 97.0, floor(run), side)));
    float tail = behind >= 0.0 ? exp(-behind * 11.0 / pathLength) : 0.0;
    vec2 gap = screenPos - cursor.xy;
    float lamp = cursor.z * exp(-dot(gap, gap) / 900.0);
    // rings of light that run inwards, towards the pointer
    float inward = 0.45 + 0.55 * pow(0.5 + 0.5 * sin(length(gap) * 0.3 + time * 6.2831853 * 1.5), 3.0);
    return pathColor.rgb * 255.0 * t.r * max(tail * chosen, lamp * inward);
}

void main() {
    // the camera backs away while zooming in, which removes perspective
    float dist = mix(13.99, 200.0, flatten * flatten * flatten);
    EYE = vec3(0.0, mix(1.572, 0.0, flatten), dist);
    FOCAL = 83.73 * (dist - 1.0);
    CENTRE = vec2(262.5, 159.7 - FOCAL * EYE.y / dist);
    int level = int(quality + 0.5);
    vec2 s = view.xy + qt_TexCoord0 * view.zw;
    screenPos = s;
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
            cubeColour = vec3(grey + e.w) + traces(face);
        }
    }

    vec3 col = cubeColour / 255.0 * coverage + backdrop(s) * (1.0 - coverage) * scene;
    float alpha = scene > 0.5 ? 1.0 : coverage;
    if (max(col.r, col.b) > 0.5 / 255.0)
        col += (hash(vec3(gl_FragCoord.xy, 1.0)) - 0.5) / 255.0;
    fragColor = vec4(col, alpha) * qt_Opacity;
}
