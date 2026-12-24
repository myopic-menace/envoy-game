shader_type canvas_item;
// The ground of an outdoor map. The map only knows one kind of ground per tile;
// this gives natural ground wandering edges and soft joins, waters a shoreline,
// and leaves anything built (paving, decks) as straight as it was laid.

uniform sampler2D tiles : filter_nearest, repeat_disable; // red: which ground
uniform sampler2D g0 : filter_linear, repeat_enable;
uniform sampler2D g1 : filter_linear, repeat_enable;
uniform sampler2D g2 : filter_linear, repeat_enable;
uniform sampler2D g3 : filter_linear, repeat_enable;
uniform sampler2D g4 : filter_linear, repeat_enable;
uniform sampler2D g5 : filter_linear, repeat_enable;
uniform sampler2D g6 : filter_linear, repeat_enable;
uniform sampler2D g7 : filter_linear, repeat_enable;
uniform float kind[8]; // 0 natural, 1 built, 2 water, 3 molten
uniform float rise[8]; // built ground: 1 stands on posts, 2 is laid stone, 3 is a sunken pool
uniform float mat[8]; // 1 is woven, and hemmed all the way round
uniform ivec2 dims = ivec2(1);
uniform float still = 0.0; // 1 with effects switched off
varying vec2 at;

void vertex() {
	at = VERTEX / 24.0;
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

int tile(ivec2 t) {
	t = clamp(t, ivec2(0), dims - 1);
	return int(texelFetch(tiles, t, 0).r * 255.0 + 0.5);
}

vec3 paint(int i, vec2 uv) {
	if (i == 0) { return textureLod(g0, uv, 0.0).rgb; }
	if (i == 1) { return textureLod(g1, uv, 0.0).rgb; }
	if (i == 2) { return textureLod(g2, uv, 0.0).rgb; }
	if (i == 3) { return textureLod(g3, uv, 0.0).rgb; }
	if (i == 4) { return textureLod(g4, uv, 0.0).rgb; }
	if (i == 5) { return textureLod(g5, uv, 0.0).rgb; }
	if (i == 6) { return textureLod(g6, uv, 0.0).rgb; }
	return textureLod(g7, uv, 0.0).rgb;
}

// Wild ground is laid twice, the second time turned and stretched, and the two
// are mixed in broad patches, so the eye never catches the picture repeating.
vec3 spread(int i, vec2 uv) {
	vec3 a = paint(i, uv);
	if (kind[i] != 0.0) { return a; }
	vec2 turned = vec2(uv.x * 0.80 + uv.y * 0.60, uv.y * 0.80 - uv.x * 0.60) * 0.83 + 0.37;
	float n = noise(at * 0.21 + 3.0) * 0.7 + noise(at * 0.55 + 17.0) * 0.3;
	vec3 b = mix(a, paint(i, turned), smoothstep(0.42, 0.60, n));
	float m = noise(at * 0.13 + 41.0) * 0.65 + noise(at * 0.42 + 5.0) * 0.35;
	return b * mix(vec3(0.86, 0.88, 0.95), vec3(1.10, 1.07, 1.01), m);
}

vec3 lively(int i, vec3 col) {
	if (kind[i] == 2.0) {
		float s = sin(TIME * 1.3 + at.x * 0.9 + at.y * 0.6) * (1.0 - still);
		return mix(col, vec3(1.0), 0.05 + 0.04 * s);
	}
	if (kind[i] == 3.0) {
		float s = sin(TIME * 0.8 + at.x * 0.7 + at.y * 1.1) * (1.0 - still);
		return mix(col, vec3(1.0, 0.55, 0.15), 0.1 + 0.08 * s);
	}
	return col;
}

bool raised(ivec2 t) {
	float r = rise[tile(t)];
	return r == 1.0 || r == 2.0;
}

// A woven mat has its own border, even where it lies on something as high as it is.
bool joins(int here, ivec2 t) {
	return raised(t) && !(mat[here] > 0.5 && tile(t) != here);
}

// The edge of a deck or a pavement, seen from above: a border along the rim.
vec3 rim(int here, ivec2 t, vec3 col) {
	vec2 f = fract(at);
	float d = 9.0;
	float top = 9.0;
	if (!joins(here, t + ivec2(0, -1))) { d = min(d, f.y); top = f.y; }
	if (!joins(here, t + ivec2(0, 1))) { d = min(d, 1.0 - f.y); }
	if (!joins(here, t + ivec2(-1, 0))) { d = min(d, f.x); }
	if (!joins(here, t + ivec2(1, 0))) { d = min(d, 1.0 - f.x); }
	if (!joins(here, t + ivec2(-1, -1))) { d = min(d, max(f.x, f.y)); }
	if (!joins(here, t + ivec2(1, -1))) { d = min(d, max(1.0 - f.x, f.y)); }
	if (!joins(here, t + ivec2(-1, 1))) { d = min(d, max(f.x, 1.0 - f.y)); }
	if (!joins(here, t + ivec2(1, 1))) { d = min(d, max(1.0 - f.x, 1.0 - f.y)); }
	float band = rise[here] == 1.0 ? 0.17 : 0.21;
	if (d > band + 0.08) { return col; }
	float in_band = 1.0 - smoothstep(band - 0.02, band, d);
	float pale = smoothstep(0.50, 0.72, dot(col, vec3(0.34)));
	col = mix(col, mix(col, vec3(dot(col, vec3(0.34))), 0.25) * mix(1.22, 1.02, pale) + 0.02, in_band);
	if (mat[here] > 0.5) { // a plaited rope, sewn on
		float plait = 0.72 + 0.28 * sin((at.x + at.y) * 26.0) * smoothstep(0.0, 0.06, d) * smoothstep(band, band - 0.06, d);
		col = mix(col, vec3(0.74, 0.66, 0.46) * plait, 0.85 * in_band);
	}
	// a groove inside the border: a shadow in wood and rough stone, an inlaid line in pale paving
	float groove = smoothstep(band - 0.03, band, d) * (1.0 - smoothstep(band, band + 0.07, d));
	col = mix(col, mix(col * 0.45, col * vec3(0.88, 0.74, 0.54), pale), groove);
	col += mix(0.10, 0.03, pale) * (1.0 - smoothstep(0.0, 0.05, d));
	return col;
}

// What stands above the ground beside it: the side of it that faces us, and the shade it throws.
vec3 beside(int here, ivec2 t, vec3 col, vec2 uv) {
	bool water = kind[here] == 2.0;
	vec2 f = fract(at);
	float face = 0.0;
	ivec2 up = t + ivec2(0, -1);
	int above = tile(up);
	bool deck = rise[above] == 1.0;
	if (raised(up)) { face = deck ? (water ? 0.34 : 0.16) : 0.13; }
	if (f.y < face) {
		float down = f.y / face;
		vec3 side = paint(above, vec2(uv.x, uv.y * 1.0 + 0.31));
		if (deck) {
			float beam = smoothstep(0.42, 0.5, down) * (1.0 - smoothstep(0.5, 0.58, down));
			side *= mix(0.62, 0.36, down) * (1.0 - 0.45 * beam);
		} else {
			side *= mix(0.66, 0.42, down);
		}
		return side;
	}
	float post = 0.0;
	vec3 wood = vec3(0.0);
	if (deck && water) {
		// the posts it stands on, and the line where the water meets it
		float p = abs(fract(at.x * 0.5 + 0.25) - 0.5) * 2.0;
		post = (1.0 - smoothstep(0.06, 0.085, p)) * (1.0 - smoothstep(0.46, 0.80, f.y));
		wood = paint(above, uv.yx * 1.7) * (0.40 + 0.55 * (1.0 - smoothstep(0.0, 0.08, abs(p - 0.02))));
	}
	float shade = 0.0;
	float reach = water ? 0.52 : 0.24;
	for (int n = 0; n < 5; n++) {
		vec2 off = vec2(0.42, 1.0) * reach * (float(n) + 0.6) / 5.0;
		if (raised(ivec2(floor(at - off)))) { shade += 0.2; }
	}
	for (int n = 0; n < 3; n++) {
		float o = 0.05 * float(n + 1);
		if (raised(ivec2(floor(at + vec2(o, 0.0)))) || raised(ivec2(floor(at + vec2(0.0, o))))) { shade += 0.07; }
	}
	col *= 1.0 - (water ? 0.62 : 0.46) * min(shade, 1.0);
	if (water) {
		float lap = 0.035 + 0.02 * sin(TIME * 0.9 + noise(at * 0.7) * 6.0) * (1.0 - still);
		float edge = face > 0.0 ? f.y - face : 9.0;
		if (raised(t + ivec2(0, 1))) { edge = min(edge, 1.0 - f.y); }
		if (raised(t + ivec2(-1, 0))) { edge = min(edge, f.x); }
		if (raised(t + ivec2(1, 0))) { edge = min(edge, 1.0 - f.x); }
		edge += 0.10 * (noise(at * 5.0) - 0.4);
		col = mix(col, vec3(0.86, 0.96, 0.94), 0.34 * (1.0 - smoothstep(lap, lap + 0.06, edge)));
		col = mix(col, wood, post);
	}
	return col;
}

void fragment() {
	vec2 uv = at / 16.0;
	int here = tile(ivec2(floor(at)));
	vec3 col = lively(here, spread(here, uv));
	if (kind[here] != 1.0) {
		vec2 wander = vec2(noise(at * 1.1 + 7.0), noise(at * 1.1 + 31.0)) - 0.5;
		wander += 0.45 * (vec2(noise(at * 3.7 + 3.0), noise(at * 3.7 + 19.0)) - 0.5);
		vec2 q = at + wander * 0.85 - 0.5;
		ivec2 c = ivec2(floor(q));
		vec2 f = smoothstep(0.34, 0.66, fract(q) + 0.16 * (noise(at * 11.0) - 0.5));
		int k[4];
		float w[4];
		k[0] = tile(c);
		k[1] = tile(c + ivec2(1, 0));
		k[2] = tile(c + ivec2(0, 1));
		k[3] = tile(c + ivec2(1, 1));
		w[0] = (1.0 - f.x) * (1.0 - f.y);
		w[1] = f.x * (1.0 - f.y);
		w[2] = (1.0 - f.x) * f.y;
		w[3] = f.x * f.y;
		for (int n = 0; n < 4; n++) {
			if (kind[k[n]] == 1.0) { k[n] = here; }
		}
		if (k[0] != k[1] || k[0] != k[2] || k[0] != k[3]) {
			vec3 sum = vec3(0.0);
			float wet = 0.0;
			float most = 0.0;
			for (int n = 0; n < 4; n++) {
				sum += lively(k[n], spread(k[n], uv)) * w[n];
				if (kind[k[n]] == 2.0) { wet += w[n]; }
				float mine = 0.0;
				for (int m = 0; m < 4; m++) { if (k[m] == k[n]) { mine += w[m]; } }
				most = max(most, mine);
			}
			col = sum;
			bool shore = wet > 0.0 && wet < 1.0;
			if (shore) {
				// wet earth, then a line of foam that breathes in and out
				float lap = 0.62 + 0.10 * sin(TIME * 0.9 + noise(at * 0.7) * 6.0) * (1.0 - still);
				col *= 1.0 - 0.30 * smoothstep(0.05, 0.35, wet) * (1.0 - smoothstep(0.35, 0.6, wet));
				col = mix(col, vec3(0.93, 0.98, 0.97), 0.42 * (1.0 - smoothstep(0.0, 0.16, abs(wet - lap))));
			} else {
				col *= 1.0 - 0.22 * (1.0 - smoothstep(0.5, 0.95, most));
			}
		}
	}
	ivec2 t = ivec2(floor(at));
	if (rise[here] == 1.0 || rise[here] == 2.0) {
		col = rim(here, t, col);
	} else if (kind[here] != 1.0) {
		col = beside(here, t, col, uv);
	} else if (rise[here] == 3.0) {
		// a pool is let into the ground: its far wall shows, and shades the water
		float wall = 0.0;
		if (rise[tile(t + ivec2(0, -1))] != 3.0) { wall = 1.0 - smoothstep(0.12, 0.55, fract(at.y)); }
		if (rise[tile(t + ivec2(-1, 0))] != 3.0) { wall = max(wall, 0.7 * (1.0 - smoothstep(0.12, 0.36, fract(at.x)))); }
		col *= 1.0 - 0.38 * wall;
	}
	COLOR = vec4(col, 1.0);
}
