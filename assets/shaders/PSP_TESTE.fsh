#ifdef GL_ES
precision mediump float;
precision mediump int;
#endif

uniform sampler2D sampler0;
varying vec4 v_texcoord0;

void main() {
    vec4 c = texture2D(sampler0, v_texcoord0.xy);
    gl_FragColor = vec4(c.r, 0.0, 0.0, 1.0);
}
