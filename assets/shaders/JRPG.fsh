// JRPG shader - Remaster Edition
// Soft Sharp + Warm Grade + Filmic Tonemap + FXAA + Vignette
// Optimized for 6x upscale - (Crisis Core, Persona 3, Tales series)
#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D sampler0;
varying vec2 v_texcoord0;

vec3 fxaa(sampler2D tex, vec2 uv, vec2 texel) {
    float FXAA_SPAN_MAX   = 8.0;
    float FXAA_REDUCE_MUL = 1.0 / 8.0;
    float FXAA_REDUCE_MIN = 1.0 / 128.0;

    vec3 rgbNW = texture2D(tex, uv + vec2(-1.0, -1.0) * texel).rgb;
    vec3 rgbNE = texture2D(tex, uv + vec2( 1.0, -1.0) * texel).rgb;
    vec3 rgbSW = texture2D(tex, uv + vec2(-1.0,  1.0) * texel).rgb;
    vec3 rgbSE = texture2D(tex, uv + vec2( 1.0,  1.0) * texel).rgb;
    vec3 rgbM  = texture2D(tex, uv).rgb;

    vec3 luma = vec3(0.299, 0.587, 0.114);
    float lumaNW = dot(rgbNW, luma);
    float lumaNE = dot(rgbNE, luma);
    float lumaSW = dot(rgbSW, luma);
    float lumaSE = dot(rgbSE, luma);
    float lumaM  = dot(rgbM,  luma);

    float lumaMin = min(lumaM, min(min(lumaNW, lumaNE), min(lumaSW, lumaSE)));
    float lumaMax = max(lumaM, max(max(lumaNW, lumaNE), max(lumaSW, lumaSE)));

    vec2 dir;
    dir.x = -((lumaNW + lumaNE) - (lumaSW + lumaSE));
    dir.y =  ((lumaNW + lumaSW) - (lumaNE + lumaSE));

    float dirReduce = max((lumaNW + lumaNE + lumaSW + lumaSE) * 0.25 * FXAA_REDUCE_MUL, FXAA_REDUCE_MIN);
    float rcpDirMin = 1.0 / (min(abs(dir.x), abs(dir.y)) + dirReduce);
    dir = min(vec2(FXAA_SPAN_MAX), max(vec2(-FXAA_SPAN_MAX), dir * rcpDirMin)) * texel;

    vec3 rgbA = 0.5 * (
        texture2D(tex, uv + dir * (1.0/3.0 - 0.5)).rgb +
        texture2D(tex, uv + dir * (2.0/3.0 - 0.5)).rgb);
    vec3 rgbB = rgbA * 0.5 + 0.25 * (
        texture2D(tex, uv + dir * -0.5).rgb +
        texture2D(tex, uv + dir *  0.5).rgb);

    float lumaB = dot(rgbB, luma);
    if (lumaB < lumaMin || lumaB > lumaMax)
        return rgbA;
    return rgbB;
}

vec3 filmicTonemap(vec3 x) {
    float A = 0.15, B = 0.50, C = 0.10, D = 0.20, E = 0.02, F = 0.30;
    return ((x*(A*x+C*B)+D*E)/(x*(A*x+B)+D*F))-E/F;
}

void main() {
    vec2 uv    = v_texcoord0;
    vec2 texel = vec2(0.00028);

    // FXAA
    vec3 color = fxaa(sampler0, uv, texel);

    // SOFT SHARPEN
    vec3 blur =
        texture2D(sampler0, uv + vec2( texel.x,  texel.y)).rgb +
        texture2D(sampler0, uv + vec2(-texel.x,  texel.y)).rgb +
        texture2D(sampler0, uv + vec2( texel.x, -texel.y)).rgb +
        texture2D(sampler0, uv + vec2(-texel.x, -texel.y)).rgb;
    blur *= 0.25;
    color += (color - blur) * 0.30;

    // SATURATION
    float lum = dot(color, vec3(0.299, 0.587, 0.114));
    color = mix(vec3(lum), color, 1.18);

    // WARM GRADE
    color.r *= 1.03;
    color.g *= 1.01;
    color.b *= 0.97;

    // FILMIC TONEMAP
    color = filmicTonemap(color * 1.5) / filmicTonemap(vec3(11.2));
    color = pow(max(color, 0.0), vec3(1.0 / 2.2));

    // VIGNETTE (softer for JRPG)
    vec2 vig = uv * (1.0 - uv.yx);
    float vignette = pow(vig.x * vig.y * 18.0, 0.14);
    color *= vignette;

    gl_FragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
