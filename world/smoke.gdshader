shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D noise_tex:repeat_enable;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX.x += .3*(1.-UV.y);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float billow=texture(noise_tex,UV*.67+vec2(.0,TIME*.33)).r;
	ALBEDO=vec3(.31,.28,.25);
	ALPHA=.22*smoothstep(.31,.7,billow)*max(0.,1.-dot(p,p));
}
