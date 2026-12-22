#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float openAmt;
    float tilt;
    float halfW;
    float halfH;
    vec2 sizePx;
    vec2 eyeC;
    vec4 seam;
};
layout(binding = 1) uniform sampler2D src;

float sq(float x) {
    return x * x;
}

void main() {
    vec4 tex = texture(src, qt_TexCoord0);

    // e.x runs along the eye and e.y across it, positive towards the lower lid, in picture pixels
    vec2 p = qt_TexCoord0 * sizePx - eyeC;
    vec2 ax = vec2(cos(tilt), sin(tilt));
    vec2 e = vec2(dot(p, ax), dot(p, vec2(-ax.y, ax.x)));

    // the lids only pinch towards the corners while the eye is closing
    float lensX = max(0.0, 1.0 - sq(e.x / halfW));
    float pinch = 1.0 - smoothstep(0.55, 1.0, openAmt);
    float Lm = mix(1.0, pow(lensX, 0.6), pinch);

    // fully open the bounds are wider than the whole picture, closed they meet just below the middle
    float reach = halfH * 1.3;
    float yc = 0.10 * halfH;
    float yTop = mix(yc, -reach, openAmt) * Lm;
    float yBot = mix(yc, reach, openAmt) * Lm;

    float aa = 3.0;
    float inside = smoothstep(yTop - aa, yTop + aa, e.y) * (1.0 - smoothstep(yBot - aa, yBot + aa, e.y));

    // the lids shade the eye near their edge, not at all once fully open
    float edge = min(e.y - yTop, yBot - e.y);
    float shade = mix(0.35, 1.0, smoothstep(0.0, 30.0, edge));
    shade = mix(1.0, shade, 1.0 - smoothstep(0.8, 1.0, openAmt));

    // a thin glowing seam where the lids meet
    float closedL = pow(lensX, 0.6);
    float seamAmt = exp(-sq((e.y - yc * closedL) / 5.0)) * closedL * (1.0 - smoothstep(0.0, 0.35, openAmt));

    vec4 body = vec4(tex.rgb * shade, tex.a) * inside;
    vec4 seamL = vec4(seam.rgb * seamAmt, seamAmt * 0.9);
    fragColor = (body + seamL * (1.0 - body.a)) * qt_Opacity;
}
