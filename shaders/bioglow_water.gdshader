shader_type spatial;
uniform sampler2D albedo_texture;
uniform float animation_speed = 1.0;
uniform vec2 tile_scale = vec2(1.0, 1.0);
uniform float time_scale = 1.0;

void fragment() {
    // Calculate UV tiling
    vec2 uv = UV * tile_scale;

    // Animate the texture (horizontal sprite sheet)
    float frame_count = 4.0; // Number of frames in the sprite sheet
    float frame_duration = 1.0 / animation_speed;
    float time = TIME * time_scale;
    float frame = mod(time / frame_duration, frame_count);

    // Sample the correct frame
    vec2 sprite_uv = vec2((frame + 0.5) / frame_count, 0.5);
    vec2 final_uv = vec2(
        mix(uv.x, sprite_uv.x, 0.5),
        mix(uv.y, sprite_uv.y, 0.5)
    );

    // Sample the texture
    ALBEDO = texture(albedo_texture, final_uv).rgb;
}
