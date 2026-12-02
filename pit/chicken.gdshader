shader_type spatial;
render_mode cull_back, specular_disabled;
#include "res://scripts/character_ink.gdshaderinc"

uniform float flap = 0.0;
uniform float flap_skew = 0.0;
uniform float head_dip = 0.0;
uniform float foot_step = 0.0;
uniform float foot_kick = 0.0;
uniform float effort_face = 0.0; // Negative: losing ground. Positive: pulling hard.

mat3 turn_x(float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, c, s), vec3(0.0, -s, c));
}

mat3 turn_z(float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return mat3(vec3(c, s, 0.0), vec3(-s, c, 0.0), vec3(0.0, 0.0, 1.0));
}

void vertex() {
	float part = UV2.x;
	if (part > 0.5 && part < 2.5) {
		float side = part < 1.5 ? 1.0 : -1.0;
		vec3 hinge = vec3(-0.25, 1.02, side * 0.30);
		mat3 rotation = turn_x(-side * (flap + side * flap_skew));
		VERTEX = hinge + rotation * (VERTEX - hinge);
		NORMAL = rotation * NORMAL;
	} else if (part > 2.5 && part < 3.5) {
		float focus = max(effort_face, 0.0);
		float worry = max(-effort_face, 0.0);
		float feature = UV2.y;
		if (feature > 0.5 && feature < 2.5) {
			float height = 1.0 - 0.38 * focus + 0.15 * worry;
			VERTEX.y = 1.34 + (VERTEX.y - 1.34) * height;
			NORMAL.y /= height;
			if (feature > 1.5) {
				VERTEX.xy += vec2(0.022 * focus - 0.04 * worry, 0.018 * worry);
			}
		} else if (feature > 2.5) {
			bool brow = feature < 3.5;
			vec2 pivot = brow ? vec2(0.505, 1.455) : vec2(0.62, 1.178);
			mat3 action = turn_z(brow ? 0.36 * worry - 0.40 * focus : -0.32 * worry);
			vec3 at = vec3(pivot, 0.0);
			VERTEX = at + action * (VERTEX - at);
			NORMAL = action * NORMAL;
			if (brow) { VERTEX.y += 0.06 * worry - 0.04 * focus; }
		}
		vec3 hinge = vec3(0.20, 1.02, 0.0);
		mat3 rotation = turn_z(head_dip);
		VERTEX = hinge + rotation * (VERTEX - hinge);
		NORMAL = rotation * NORMAL;
	} else if (part > 3.5) {
		float side = part < 4.5 ? 1.0 : -1.0;
		vec3 hip = vec3(-0.08, 0.43, side * 0.22);
		mat3 rotation = turn_z(side * foot_step * foot_kick);
		VERTEX = hip + rotation * (VERTEX - hip);
		NORMAL = rotation * NORMAL;
		VERTEX.x += foot_step * side;
		VERTEX.y += abs(foot_step) * 0.35;
	}
}

void fragment() {
	ALBEDO = ink_colour(COLOR.rgb, normalize(NORMAL), normalize(VIEW));
	ROUGHNESS = 1.0;
}
