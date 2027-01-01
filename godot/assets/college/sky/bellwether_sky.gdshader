shader_type sky;

uniform bool after_dark = false;
uniform sampler2D cloud_field : filter_linear_mipmap, repeat_enable;
uniform vec3 sunlight_direction = vec3(-0.56, 0.56, 0.61);
uniform vec4 high_sky : source_color = vec4(0.35, 0.55, 0.75, 1.0);
uniform vec4 horizon : source_color = vec4(0.77, 0.81, 0.83, 1.0);
uniform vec4 cloud_lit : source_color = vec4(0.94, 0.94, 0.91, 1.0);
uniform vec4 cloud_shade : source_color = vec4(0.64, 0.70, 0.75, 1.0);
uniform vec4 night_high : source_color = vec4(0.008, 0.012, 0.022, 1.0);
uniform vec4 night_horizon : source_color = vec4(0.034, 0.041, 0.060, 1.0);

void sky() {
	float height = max(0.0, EYEDIR.y);
	if (after_dark) {
		// The horizon gives the town a silhouette. Exterior illumination comes from fixtures.
		COLOR = mix(night_horizon.rgb, night_high.rgb, smoothstep(0.0, 0.28, height));
	} else {
		vec3 clear_sky = mix(horizon.rgb, high_sky.rgb, pow(height, 0.42));
		float sun_angle = max(dot(EYEDIR, sunlight_direction), 0.0);
		clear_sky += vec3(0.12, 0.085, 0.036) * pow(sun_angle, 10.0);
		vec2 cloud_uv = EYEDIR.xz * (0.35 / (height + 0.17)) + vec2(0.18, 0.34);
		float broad = texture(cloud_field, cloud_uv).r;
		float detail = texture(cloud_field, cloud_uv * 2.35 + vec2(0.23, -0.31)).r;
		float density = broad + (detail - 0.48) * 0.28;
		float coverage = smoothstep(0.48, 0.71, density) * smoothstep(0.02, 0.24, height);
		vec3 clouds = mix(cloud_shade.rgb, cloud_lit.rgb, smoothstep(0.46, 0.86, density + 0.14 * sun_angle));
		COLOR = mix(clear_sky, clouds, coverage * 0.87);
		COLOR = mix(COLOR, vec3(0.29, 0.28, 0.26), smoothstep(0.01, 0.25, -EYEDIR.y));
	}
}
