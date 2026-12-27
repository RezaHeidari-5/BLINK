shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float water : hint_range(0.0, 1.0) = 0.0;
uniform float eyelid : hint_range(0.0, 1.0) = 0.0;

float random(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    uv.x += sin(SCREEN_UV.y * 25.0 + TIME * 3.0) * 0.008 * water * water;
    uv.y += cos(SCREEN_UV.x * 20.0 + TIME * 2.0) * 0.008 * water * water;

    vec2 gird = UV * vec2(16.0, 9.0);
    vec2 cell = floor(gird);
    vec2 local = fract(gird) - 0.5;
    float size = 0.15 + 0.3 * random(cell + 7.0);
    float drop = step(1.0 - water * 0.6, random(cell)) * smoothstep(size, size * 0.6, length(local));
    uv -= local * drop * 0.05;

    vec2 spread = SCREEN_PIXEL_SIZE * water * water * 7.0;
    vec3 color = vec3(0.0);

    for (int x = -1; x <= 1; x++) {
        for (int y  = -1; y <= 1; y++) {
            color += texture(screen_tex, uv + vec2(float(x), float(y)) * spread).rgb;
        }
    }
    color /= 9.0;

    color = mix(color, color * vec3(0.7, 0.85, 1.15), water);
    color += drop * 0.08;    

    float lid_edge = 0.52 * (1.0 - eyelid);
    float lid = smoothstep(lid_edge - 0.02, lid_edge, abs(UV.y - 0.5));
    color = mix(color, vec3(0.0), lid);

    COLOR = vec4(color, 1.0);
}