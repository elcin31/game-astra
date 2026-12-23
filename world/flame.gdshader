shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
varying vec3 heat;
void vertex() {
	float t = TIME*7.0 + MODEL_MATRIX[3].z + UV.y;
	float h = UV.x;
	float gust = sin(t) + .4*sin(2.3*t+h*4.);
	VERTEX.y *= 1.0+.19*gust*h;
	VERTEX.xz += h*h*vec2(.064*sin(t+3.*h)+.075,.071*cos(.74*t+h));
	heat = mix(vec3(3.2,1.66,.35),vec3(1.48,.085,.007),smoothstep(.06,.97,h + .12*gust));
}
void fragment(){ ALBEDO=heat; }
