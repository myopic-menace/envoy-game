shader_type canvas_item;
// What passes over an outdoor place: cloud shadow, light under water, a wash of
// dawn or storm. Drawn above everything in the world and below the interface.

uniform int kind = 0; // 1 clouds, 2 under water, 3 northern lights, 4 storm
uniform float strength = 0.2;
uniform vec4 wash : source_color = vec4(0.0);
varying vec2 at;

void vertex() {
	at = VERTEX;
}

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Light gathered by moving water: thin bright threads that drift and rejoin.
float thread(vec2 p) {
	return pow(1.0 - abs(2.0 * noise(p) - 1.0), 9.0);
}

float caustic(vec2 p, float t) {
	vec2 q = p * 0.034;
	q += 0.55 * vec2(noise(q * 1.7 + t * 0.23), noise(q * 1.7 + 9.0 - t * 0.19));
	float a = thread(q + vec2(t * 0.09, -t * 0.05));
	float b = thread(q * 1.35 + 21.0 + vec2(-t * 0.07, t * 0.08));
	return clamp(0.62 * (a + b) * (0.55 + 0.45 * noise(p * 0.012 + t * 0.06)), 0.0, 1.0);
}

void fragment() {
	vec4 c = wash;
	if (kind == 1) {
		vec2 p = at * 0.0052 + vec2(TIME * 0.020, TIME * 0.008);
		float n = noise(p) * 0.62 + noise(p * 2.3 + 9.0) * 0.27 + noise(p * 5.1) * 0.11;
		float shade = smoothstep(0.48, 0.66, n) * strength;
		c = vec4(mix(c.rgb, vec3(0.03, 0.05, 0.16), shade / max(0.001, shade + c.a)), shade + c.a * (1.0 - shade));
	} else if (kind == 2) {
		float l = caustic(at * 0.8, TIME);
		c = vec4(mix(c.rgb, vec3(0.75, 1.0, 0.98), l), max(c.a, l * strength));
	} else if (kind == 3) {
		float x = at.x * 0.006 + noise(vec2(at.x * 0.004, TIME * 0.05)) * 2.0;
		float band = 0.5 + 0.5 * sin(x * 3.0 + at.y * 0.005 + TIME * 0.18);
		float l = pow(band, 3.0) * (0.55 + 0.45 * noise(vec2(at.x * 0.05 - TIME * 0.2, at.y * 0.004)));
		c = vec4(mix(c.rgb, mix(vec3(0.35, 1.0, 0.72), vec3(0.62, 0.5, 1.0), 0.5 + 0.5 * sin(at.x * 0.007 + TIME * 0.1)), l), max(c.a, l * strength));
	}
	COLOR = c;
}
