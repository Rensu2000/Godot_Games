shader_type canvas_item;

uniform vec4 color_top : source_color = vec4(0.1, 0.1, 0.3, 1.0);
uniform vec4 color_bottom : source_color = vec4(0.2, 0.05, 0.15, 1.0);
uniform float time_scale : hint_range(0.0, 2.0) = 0.3;
uniform float wave_strength : hint_range(0.0, 0.5) = 0.1;

void fragment() {
    float time = TIME * time_scale;
    
    // Animated wave offset
    float wave = sin(UV.x * 3.0 + time) * wave_strength;
    float gradient_y = UV.y + wave;
    
    // Blend colors
    vec4 color = mix(color_top, color_bottom, gradient_y);
    
    // Add subtle shimmer
    float shimmer = sin(UV.x * 20.0 + time * 2.0) * sin(UV.y * 20.0 + time) * 0.03;
    color.rgb += shimmer;
    
    COLOR = color;
}
