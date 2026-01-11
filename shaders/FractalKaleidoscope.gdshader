shader_type spatial;

// Fractal Parameters
uniform float zoom_level : hint_range(0.1, 100.0) = 1.0;
uniform float zoom_speed : hint_range(0.0, 5.0) = 1.0;
uniform vec2 fractal_center = vec2(-0.5, 0.0);
uniform int max_iterations : hint_range(32, 256) = 128;

// Kaleidoscope Parameters
uniform float kaleidoscope_segments = 6.0;
uniform float rotation_speed : hint_range(0.0, 2.0) = 0.5;
uniform float segment_rotation = 0.0;

// Color Parameters (Vibrant Rainbow)
uniform vec3 color_start : source_color = vec3(1.0, 0.0, 0.5);
uniform vec3 color_mid : source_color = vec3(0.0, 1.0, 0.5);
uniform vec3 color_end : source_color = vec3(0.5, 0.0, 1.0);
uniform float color_intensity : hint_range(0.5, 2.0) = 1.0;

// Performance Parameters
uniform float detail_level : hint_range(0.1, 1.0) = 0.8;
uniform bool enable_smoothing = true;

// Constants
#define PI 3.14159265359
#define TWO_PI 6.28318530718
#define MAX_ITERATIONS 256

// HSV to RGB conversion for vibrant colors
vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

// Optimized Mandelbrot calculation with smooth coloring
vec4 mandelbrot_smooth(vec2 c, int iterations) {
    vec2 z = vec2(0.0);
    vec2 z2 = vec2(0.0);
    int i = 0;

    // Early exit optimization for main bulb
    float q = (c.x - 0.25) * (c.x - 0.25) + c.y * c.y;
    if (q * (q + (c.x - 0.25)) < 0.25 * c.y * c.y) {
        return vec4(z, float(iterations), 1.0);
    }

    while (z2.x + z2.y <= 4.0 && ++i < iterations) {
        z = vec2(z2.x - z2.y + c.x, 2.0 * z.x * z.y + c.y);
        z2 = z * z;
    }

    float smooth_iter = float(i);
    if (i < iterations && enable_smoothing) {
        smooth_iter += 1.0 - log(log(length(z))) / log(2.0);
    }

    return vec4(z, smooth_iter, i == iterations ? 1.0 : 0.0);
}

// Kaleidoscope transformation using polar coordinates
vec2 kaleidoscope_transform(vec2 coord, float segments, float rotation) {
    // Convert to polar coordinates
    float r = length(coord);
    float a = atan(coord.y, coord.x) + rotation;

    // Create angular segments
    float segment_angle = TWO_PI / segments;
    float ma = mod(a, segment_angle);
    ma = abs(ma - segment_angle * 0.5);

    // Convert back to cartesian
    return r * vec2(cos(ma), sin(ma));
}

// Vibrant rainbow coloring based on iterations
vec3 rainbow_coloring(float iterations, float max_iter, float inside) {
    if (inside > 0.5) {
        return vec3(0.0); // Black for points inside the set
    }

    float normalized = iterations / max_iter;

    // Create vibrant rainbow using HSV color space
    float hue = normalized * 0.8; // 0.8 = 288 degrees for vibrant range
    float saturation = 0.9;
    float value = 0.7 + 0.3 * sin(iterations * 0.1);

    vec3 rainbow = hsv2rgb(vec3(hue, saturation, value));

    // Mix with custom colors for more variety
    vec3 custom_mix = mix(color_start, color_mid, smoothstep(0.0, 0.5, normalized));
    custom_mix = mix(custom_mix, color_end, smoothstep(0.5, 1.0, normalized));

    return mix(rainbow, custom_mix, 0.3) * color_intensity;
}

void fragment() {
    // Use view direction for sky mapping
    vec3 view_dir = normalize(VIEW);
    vec2 coord = view_dir.xy;

    // Apply kaleidoscope transformation
    coord = kaleidoscope_transform(coord, kaleidoscope_segments, segment_rotation);

    // Apply zoom and map to complex plane
    float aspect_ratio = 1.0;
    coord = (coord * vec2(aspect_ratio, 1.0)) / zoom_level + fractal_center;

    // Calculate adaptive iterations based on detail level
    int adaptive_iterations = int(float(max_iterations) * detail_level);

    // Calculate Mandelbrot
    vec4 result = mandelbrot_smooth(coord, adaptive_iterations);

    // Apply coloring
    vec3 color = rainbow_coloring(result.z, float(adaptive_iterations), result.w);

    // Apply subtle animation for debanding
    float noise_factor = sin(TIME * 2.0 + result.z * 0.5) * 0.02;
    color += noise_factor;

    ALBEDO = color;
    ALPHA = 1.0;
}