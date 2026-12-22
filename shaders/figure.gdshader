shader_type canvas_item;
render_mode unshaded;
// Poses a figure on the GPU. The mesh holds every part in its resting place; COLOR.r says which part a
// vertex belongs to. Rig works out one transform and one bend per part each frame.

uniform vec4 turn[32];  // the part's transform: x axis, y axis
uniform vec4 place[32]; // origin, bend in radians, 1 if shown
uniform vec4 bone[32];  // pivot, and the way from pivot to tip (zero if the part is stiff)

void vertex() {
	int i = int(COLOR.r * 255.0 + 0.5);
	vec2 p = VERTEX;
	vec2 along = bone[i].zw;
	float len = length(along);
	float bend = place[i].z;
	if (len > 0.0 && abs(bend) > 0.001) {
		// Curls the straight line from pivot to tip into an arc and carries the vertex with it.
		vec2 u = along / len;
		vec2 n = vec2(-u.y, u.x);
		vec2 d = p - bone[i].xy;
		float s = dot(d, u) / len;
		float side = dot(d, n);
		float k = clamp(s, 0.0, 1.0);
		float a = bend * k;
		vec2 c = len * vec2(sin(a) / bend, (1.0 - cos(a)) / bend);
		c += vec2(cos(a), sin(a)) * (s - k) * len + vec2(-sin(a), cos(a)) * side;
		p = bone[i].xy + u * c.x + n * c.y;
	}
	VERTEX = place[i].w > 0.5 ? mat2(turn[i].xy, turn[i].zw) * p + place[i].xy : vec2(0.0);
	COLOR = vec4(1.0);
}
