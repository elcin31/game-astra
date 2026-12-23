shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment() {
	float r = length((UV - 0.5) * vec2(2.0,2.4));
	ALBEDO = vec3(.034,.02,.014);
	ALPHA = (1.0-smoothstep(.03,1.0,r))*.53;
}
