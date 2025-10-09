local shader_code = [[
uniform float time;
uniform vec2 resolution;

// Simple noise function
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Fractal noise for clouds
float fbm(vec2 p) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;
    
    for(int i = 0; i < 5; i++) {
        value += amplitude * noise(p * frequency);
        frequency *= 2.0;
        amplitude *= 0.5;
    }
    return value;
}

vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
    vec2 uv = screen_coords / resolution;
    
    // Animate clouds
    vec2 p = uv * 3.0;
    p.x += time * 0.1;  // Drift speed
    
    // Generate cloud pattern
    float cloud = fbm(p);
    cloud = smoothstep(0.4, 0.7, cloud);  // Create cloud shapes
    
    // Sky gradient (top = darker blue, bottom = lighter)
    //vec3 sky_top = vec3(0.3, 0.5, 0.9);
    //vec3 sky_bottom = vec3(0.6, 0.8, 1.0);
    vec3 sky_top = vec3(0.639, 0.153, 0.298); 
    vec3 sky_bottom = vec3(0.988, 0.596, 0.337); 
    vec3 sky_color = mix(sky_bottom, sky_top, uv.y);
    
    // Cloud color
    //vec3 cloud_color = vec3(1.0, 1.0, 1.0);
    vec3 cloud_color = vec3(1.0, 0.5, 0.2);
    
    // Mix sky and clouds
    vec3 final_color = mix(sky_color, cloud_color, cloud * 0.8);
    
    return vec4(final_color, 1.0);
}
]]

return love.graphics.newShader(shader_code)