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

// Printed paper is registered to the room, including the narrow strips over doors.
vec3 wall_paper(vec2 uv, float grit) {
	bool west = location.z > 0.0;
	bool rose = location.x > 12.0;
	float h = uv.y - (uv.y > 3.19 ? 3.2 : 0.0);
	vec3 base = west ? vec3(.80,.68,.48) : (rose ? vec3(.88,.71,.48) : vec3(.62,.73,.61));
	vec3 motif = west ? vec3(.32,.42,.26) : (rose ? vec3(.60,.25,.115) : vec3(.125,.37,.33));
	vec2 q = uv / vec2(.31,.36);
	q.x += mod(floor(q.y),2.)*.5;
	q = fract(q)-.5;
	float d = length(q * vec2(1.,.72));
	float petals = abs(d-.146-.046*cos(6.*atan(q.y,q.x)));
	float shape = rose ? min(petals, d*.55) : abs(abs(q.x)+abs(q.y)*.56-.225);
	if (west) { shape = abs(length(vec2(abs(q.x)-.12, q.y))-.13); }
	float fade = 1.-smoothstep(.009,.038,length(fwidth(uv)));
	vec3 paint = mix(base,motif,fade*.56*(1.-smoothstep(.011,.030,shape)));
	if (h < .77) {
		paint = mix(motif,base,.24) * (.96+.04*cos(uv.x*37.));
	}
	if (abs(h-.77)<.026 || h<.135 || h>2.948) {
		paint = vec3(.24,.124,.061)*(1.+.16*grit);
	}
	if (abs(h-.81)<.009 || abs(h-.144)<.008) { paint=vec3(.85,.60,.30); }
	return paint*(.95+.1*grit)*(.72+.28*smoothstep(0.,.43,h));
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
	if (abs(face.y)<.2 && (surface_kind == 5 || (surface_kind == 3 && dot(face,exterior)<-.9))) {
		col = wall_paper(p,grit);
	}
	if (surface_kind == 6) {
		if (face.y>.9) {
			vec2 board = p*vec2(5.8,.65);
			board.y += fract(sin(floor(board.x)*72.77)*197.13);
			vec2 edge = min(fract(board),1.-fract(board));
			float seam = min(smoothstep(0.,.026,edge.x),smoothstep(0.,.003,edge.y));
			float wood = texture(grain,p*vec2(3.1,.15)).r;
			col = vec3(.38,.205,.095)*(.76+.34*wood+.17*fract(sin(dot(floor(board),vec2(12.,71.)))*342.1));
			col *= .58+.42*seam;
		} else { col = vec3(.85,.79,.66); }
	}
	ALBEDO = col;
	ROUGHNESS = surface_kind == 6 ? .65 : .94;
}
