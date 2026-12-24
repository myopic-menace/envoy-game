shader_type canvas_item;
// The title painting, alive: water glints, clouds drift, the tree sways, and
// the sun goes down and comes up again. dusk is the painting without its ship;
// moves holds water (r), what sways (g) and clouds (b); lights holds how near
// each thing is (r), windows (g) and open sky (b).

uniform sampler2D dusk : filter_linear, repeat_disable;
uniform sampler2D moves : filter_linear, repeat_disable;
uniform sampler2D lights : filter_linear, repeat_disable;
uniform float t = 0.0;
uniform float amt = 1.0;
uniform float night = 0.0;
uniform float gold = 0.0;
uniform vec2 cam = vec2(0.0);
uniform float dim = 0.0; // for the pages that lie over it
uniform float rise = 1.0; // up from black

float h(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float n(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

float grey(vec3 c) {
	return dot(c, vec3(0.3, 0.59, 0.11));
}

void fragment() {
	vec2 u = (UV - 0.5) * 0.955 + 0.5;
	float d = texture(lights, u).r;
	d = texture(lights, u - cam * (d - 0.3)).r;
	u -= cam * (d - 0.3);
	vec3 a = texture(moves, u).rgb;
	vec3 b = texture(lights, u).rgb;
	// leaves and flowers in the wind, and ripples
	u += a.g * amt * vec2(0.0034 * sin(t * 0.9 + u.x * 11.0 + u.y * 7.0) + 0.0014 * sin(t * 2.1 + u.x * 31.0), 0.0020 * sin(t * 1.15 + u.x * 17.0));
	u += a.r * amt * vec2(0.0011 * sin(u.y * 520.0 + t * 1.9 + 3.0 * n(u * 30.0 + t * 0.2)), 0.0008 * sin(u.x * 170.0 + u.y * 300.0 - t * 1.3));
	// clouds: two copies drifting, each fading in as the other goes
	vec2 f = vec2(-0.030, 0.0015) * a.b * amt;
	float p = fract(t / 16.0);
	float q = fract(t / 16.0 + 0.5);
	vec3 c = mix(texture(dusk, u + f * (p - 0.5)).rgb, texture(dusk, u + f * (q - 0.5)).rgb, abs(2.0 * p - 1.0));
	// stars
	vec2 e = vec2(0.0028, 0.0045);
	float s = grey(c) - 0.25 * grey(texture(dusk, u + vec2(e.x, 0.0)).rgb + texture(dusk, u - vec2(e.x, 0.0)).rgb + texture(dusk, u + vec2(0.0, e.y)).rgb + texture(dusk, u - vec2(0.0, e.y)).rgb);
	float cell = h(floor(u * vec2(110.0, 68.0)));
	float tw = max(s - 0.03, 0.0) * b.b * (1.0 - a.b);
	c += c * tw * amt * 4.0 * (0.55 + sin(t * (1.2 + cell * 3.0) + cell * 40.0)) + vec3(0.8, 0.9, 1.0) * tw * night * 3.0;
	// light on the water
	float gl = pow(n(vec2(u.x * 230.0, u.y * 620.0) + vec2(t * 0.9, -t * 1.7)), 6.0) * a.r * amt * mix(0.16, 0.8, smoothstep(0.76, 0.88, u.y)) * (0.35 + 0.65 * n(u * vec2(9.0, 22.0) + t * 0.12));
	c += gl * (c * 3.2 + vec3(0.25, 0.2, 0.12)) * (0.5 + gold * 0.6);
	// night
	vec3 dark = mix(vec3(grey(c)), c, 0.62) * vec3(0.30, 0.40, 0.68);
	vec2 sun = (u - vec2(0.233, 0.466)) * vec2(1.6, 1.0);
	vec3 day = c;
	c = mix(c, dark * (1.0 - 0.2 * exp(-dot(sun, sun) * 5200.0)), night);
	c += vec3(1.0, 0.62, 0.28) * exp(-dot(sun, sun) * 14.0) * gold * (0.24 + 0.04 * sin(t * 0.8));
	c += c * vec3(0.14, 0.05, -0.05) * gold * (1.0 - night);
	// windows, and their light on the bay
	c += b.g * (day * vec3(1.0, 0.86, 0.62) * night * 0.95 + vec3(1.0, 0.72, 0.36) * (night * 0.12 + 0.12 * amt)) * (0.72 + 0.4 * n(u * vec2(48.0, 30.0) + vec2(t * 0.7, -t * 0.4)));
	c += a.r * night * 0.10 * vec3(1.0, 0.7, 0.35) * pow(n(vec2(u.x * 70.0, u.y * 26.0 + t * 0.5)), 3.0) * (1.0 - smoothstep(0.82, 0.9, u.y));
	// northern lights
	float y = u.y + 0.05 * sin(u.x * 7.0 + t * 0.13) + 0.03 * sin(u.x * 17.0 - t * 0.19);
	float y1 = (y - 0.17) * 8.0;
	float y2 = (y - 0.29) * 11.0;
	float r = exp(-y1 * y1) * (0.35 + 0.65 * n(vec2(u.x * 26.0 + t * 0.25, t * 0.12))) + exp(-y2 * y2) * 0.5 * n(vec2(u.x * 34.0 - t * 0.22, t * 0.1 + 9.0));
	c += b.b * smoothstep(0.13, 0.42, u.x) * night * night * r * 0.8 * mix(vec3(0.15, 0.75, 0.6), vec3(0.55, 0.3, 0.9), smoothstep(0.12, 0.32, y));
	c = mix(c, vec3(0.05, 0.08, 0.16), dim);
	COLOR = vec4(mix(vec3(0.02, 0.02, 0.06), c, rise), 1.0);
}
