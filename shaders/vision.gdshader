shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float dirt : hint_range(0.0, 1.0) = 0.0;
uniform float eyelid : hint_range(0.0, 1.0) = 0.0;

float random(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 spread = SCREEN_PIXEL_SIZE * dirt * dirt * 8.0;
    vec3 color = vec3(0.0);

    for (int x = -1; x <= 1; x++) {
        for (int y  = -1; y <= 1; y++) {
            color += texture(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * spread).rgb;
        }
    }
    color /= 9.0;

    float speck = step(1.0 - dirt * 0.25, random(floor(UV * vec2(160.0, 90.0))));
    color = mix(color, vec3(0.35, 0.30, 0.22), speck * 0.7);

    float edge = distance(UV, vec2(0.5));
    color *= 1.0 - smoothstep(0.2, 0.7, edge) * dirt;

    float lid_edge = 0.52 * (1.0 - eyelid);
    float lid = smoothstep(lid_edge - 0.02, lid_edge, abs(UV.y - 0.5));
    color = mix(color, vec3(0.0), lid);

    COLOR = vec4(color, 1.0);
}