shader_type canvas_item;
// A painted room, with its water moving. Up to eight pools, each an ellipse
// (w = 0) or a rectangle (w = 1); positions are in map pixels.

uniform vec4 pool[8];
uniform float square[8];
uniform int pools = 0;
uniform float still = 0.0;
varying vec2 at;

void vertex() {
	at = VERTEX;
}

float ripple(vec2 p, float t) {
	return sin(p.x * 0.19 + t * 1.7 + 1.6 * sin(p.y * 0.11 + t * 0.6)) + sin(p.y * 0.27 - t * 1.3 + 1.4 * sin(p.x * 0.09 - t * 0.5));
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
	float wet = 0.0;
	float calm = 1.0; // a flooded room sways less than a pool in one
	for (int i = 0; i < pools; i++) {
		vec2 q = abs(at - pool[i].xy) / pool[i].zw;
		float d = square[i] > 0.5 ? max(q.x, q.y) : length(q);
		float in_it = 1.0 - smoothstep(0.80, 1.0, d);
		if (in_it > wet) {
			wet = in_it;
			calm = clamp(110.0 / max(pool[i].z, pool[i].w), 0.35, 1.0);
		}
	}
	vec2 uv = UV;
	if (wet > 0.0 && still < 0.5) {
		float r = ripple(at, TIME);
		vec2 shift = vec2(r, ripple(at.yx + 40.0, TIME * 0.9)) * wet * calm * 0.55;
		uv += shift * TEXTURE_PIXEL_SIZE * 2.0;
	}
	vec4 col = texture(TEXTURE, uv);
	if (wet > 0.0 && still < 0.5) {
		// only light what is already water: blue or green, not its rim
		float blue = smoothstep(0.02, 0.16, max(col.g, col.b) - col.r);
		col.rgb += vec3(0.55, 0.95, 0.90) * caustic(at, TIME) * wet * blue * mix(0.10, 0.20, calm);
	}
	// the painting's outer edge melts into the dark round it instead of stopping at a line
	vec2 rim = min(at, vec2(576.0, 384.0) - at);
	float edge = smoothstep(0.0, 11.0, min(rim.x, rim.y));
	col.rgb = mix(vec3(0.04, 0.03, 0.09), col.rgb, edge);
	COLOR = col;
}
