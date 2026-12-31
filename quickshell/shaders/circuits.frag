#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float aspect;
    float pathLength;
    vec4 pathColor;
};

layout(binding = 1) uniform sampler2D circuit;

float hash(vec3 p) {
    p = fract(p * 0.3183099 + 0.1);
    p *= 17.0;
    return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void main() {
    vec2 p = qt_TexCoord0 * vec2(aspect, 1.0);
    // mirrored tiles, so tracks meet themselves at the seams
    vec3 t = texture(circuit, 1.0 - abs(mod(p, 2.0) - 1.0)).rgb;
    float side = hash(vec3(floor(p), 1.0)) * 5.0;

    float run = time * 0.25 + t.b + side * 0.37;
    float behind = fract(run) * (1.0 + 0.35 * pathLength) - t.g;
    float chosen = step(0.45, hash(vec3(t.b * 97.0, floor(run), floor(side))));
    float tail = behind >= 0.0 ? exp(-behind * 11.0 / pathLength) : 0.0;

    float glow = t.r * tail * chosen;
    fragColor = vec4(pathColor.rgb * glow, glow) * qt_Opacity;
}
