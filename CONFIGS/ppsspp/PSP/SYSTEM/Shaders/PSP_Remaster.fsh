#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D sampler0;
varying vec2 v_texcoord0;

void main() {
    vec4 color = texture2D(sampler0, v_texcoord0);

    color.rgb = pow(color.rgb, vec3(1.08));

    color.rgb *= 1.10;

    float luma =
        dot(color.rgb,
        vec3(0.299, 0.587, 0.114));

    color.rgb =
        mix(vec3(luma),
        color.rgb,
        1.20);

    color.rgb =
        clamp(color.rgb,
        0.0,
        1.0);

    gl_FragColor = color;
}