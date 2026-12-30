shader_type spatial;
varying vec2 field;

void vertex() {
	field = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float patch_color(vec2 p) {
	vec2 cell = floor(p);
	return fract(52.982 * fract(dot(cell, vec2(0.06711, 0.00583)))) - 0.5;
}

void fragment() {
	vec2 p = field * mat2(vec2(0.96, -0.28), vec2(0.28, 0.96));
	float detail = 1.0 - smoothstep(150.0, 500.0, length(VERTEX));
	float shade = 0.24 * patch_color(p / vec2(85.0, 115.0));
	shade += detail * (0.13 * patch_color(p / 13.0) + 0.09 * patch_color(p / vec2(2.0, 4.0)));
	ALBEDO = vec3(0.32, 0.58, 0.19) * (1.0 + shade);
	SPECULAR = 0.0;
	ROUGHNESS = 1.0;
}
