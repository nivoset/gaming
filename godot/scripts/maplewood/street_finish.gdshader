shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec3 tint : source_color;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform int surface_kind;
uniform float age;
uniform vec3 exterior = vec3(0.0);
varying vec3 location;
varying vec3 face;

void vertex() {
	location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	face = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	// Keep grain continuous across cut-out wall sections and adjoining paving slabs.
	vec2 p = location.xz;
	if (abs(face.y) < 0.5) {
		p = abs(face.x) < 0.5 ? location.xy : location.zy;
	}
	float cloud = texture(grain, p * 0.034).r;
	float grit = texture(grain, p * 0.85).r;
	float fleck = texture(grain, p * 3.3).r;
	vec3 col = tint * (1.0 + age * ((cloud-0.5)*0.16 + (grit-0.5)*0.13 + (fleck-0.5)*0.17));
	float curb = abs(location.z);
	if (surface_kind == 0) {
		// Tire paths and accumulated dirt at the gutter.
		float track = abs(abs(curb - 1.94) - 0.78);
		col *= 1.0 - 0.095*(1.0-smoothstep(0.04,0.39,track)) - 0.28*smoothstep(4.1,4.9,curb);
	} else if (surface_kind == 1) {
		float slab = floor(0.5 * (p.x + 1.0));
		float variety = fract(sin(slab*38.7+sign(p.y))*577.0);
		col *= 0.9 + 0.16 * variety;
		col *= 0.87 + 0.13 * smoothstep(0.0,0.13,abs(mod(p.x,2.0)-1.0));
	} else if (surface_kind == 2) {
		// Sun-bleached grass. Mowing patterns stop at lot lines.
		float lot = floor((p.x+10.5)/21.0);
		float mow = sin(p.y*4.7 + p.x*sign(lot)*1.9) * 0.035;
		float dry = smoothstep(0.51,0.78,cloud*0.8+grit*0.2+lot*0.02);
		col = mix(col, vec3(0.60,0.48,0.25), dry*0.58) * (0.95 + mow);
	} else if (surface_kind == 3) {
		float splash = 1.0 - smoothstep(0.04,0.52+cloud*0.45,location.y);
		float board = texture(grain, vec2(p.x*0.015,floor(p.y/0.24)*0.072)).r;
		col *= 1.0 + age * (0.17*(board-0.5) - 0.31*splash);
	}
	if (dot(exterior, exterior) > 0.5 && dot(face, exterior) < 0.9) {
		col = tint;
	}
	ALBEDO = col;
	ROUGHNESS = 0.94;
}
