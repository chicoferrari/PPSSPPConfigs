#version 130

uniform sampler2D tex0;
in vec2 vTexCoord;
out vec4 fragColor;

void main() {
    vec2 uv = vTexCoord;

    vec4 color = texture(tex0, uv);

    // Sharpen simples estilo remaster (sem exagero)
    vec2 texel = vec2(1.0 / 960.0, 1.0 / 544.0);

    vec3 center = color.rgb;
    vec3 left   = texture(tex0, uv - vec2(texel.x, 0)).rgb;
    vec3 right  = texture(tex0, uv + vec2(texel.x, 0)).rgb;
    vec3 up     = texture(tex0, uv + vec2(0, texel.y)).rgb;
    vec3 down   = texture(tex0, uv - vec2(0, texel.y)).rgb;

    vec3 sharpen = center * 1.6 - (left + right + up + down) * 0.15;

    fragColor = vec4(clamp(sharpen, 0.0, 1.0), color.a);
}
