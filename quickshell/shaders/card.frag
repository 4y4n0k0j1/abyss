#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float edgeWidth;
    float flame;
    float strength;
    float curve;
    float cornerRadius;
    float margin;
    vec2 cardSize;
};

layout(binding = 1) uniform sampler2D source;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// three layers of noise, each one drifting sideways at its own speed so the flames evolve
float fbm(vec2 p, float t) {
    float v = 0.0;
    float a = 0.5;
    for (int k = 0; k < 3; k++) {
        v += a * noise(p + vec2(t * 0.25 * float(k), 0.0));
        p = p * 2.03 + vec2(17.3, 9.1);
        a *= 0.5;
    }
    return v / 0.875;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * cardSize;
    vec2 halfSize = cardSize * 0.5;
    float minHalf = min(halfSize.x, halfSize.y);
    float r = min(cornerRadius, minHalf);

    // distance to the rounded rectangle, negative inside and zero on the edge
    vec2 q = abs(p) - (halfSize - vec2(r));
    float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
    float depth = -d;

    // tongues stretched vertically, the pattern rises with time
    vec2 np = vec2(p.x * 0.022, p.y * 0.009 + time * 0.5);
    float n = smoothstep(0.15, 0.85, fbm(np, time));

    // the fade reaches deeper where the noise is high, that is the flame shape
    float w = edgeWidth * (1.0 + flame * (n * 2.0 - 1.0));
    w = clamp(w, 1.0, minHalf);

    float t = clamp(depth / w, 0.0, 1.0);
    float v = strength * pow(1.0 - t, max(curve, 0.01));

    // the picture layer is larger than the card by margin on every side, so only its middle is used
    vec2 uv = vec2(0.5) + (qt_TexCoord0 - vec2(0.5)) * (cardSize / (cardSize + vec2(2.0 * margin)));
    vec4 c = texture(source, uv);

    // the picture darkened by the black vignette, both premultiplied
    vec4 col = vec4(c.rgb * (1.0 - v), c.a * (1.0 - v) + v);

    float aa = clamp(0.5 - d, 0.0, 1.0);
    fragColor = col * (aa * qt_Opacity);
}
