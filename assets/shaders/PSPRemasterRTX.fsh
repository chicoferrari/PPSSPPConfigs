#ifdef GL_ES
precision mediump float;
#endif

varying vec2 v_texcoord0;
uniform sampler2D sampler0;

void main() {
    vec4 c = texture2D(sampler0, v_texcoord0);

    c.rgb = pow(c.rgb, vec3(0.95));

    c.rgb *= 1.08;

    float lum =
        dot(c.rgb,
            vec3(0.299,0.587,0.114));

    c.rgb =
        mix(vec3(lum),
            c.rgb,
            1.15);

    gl_FragColor = c;
}
