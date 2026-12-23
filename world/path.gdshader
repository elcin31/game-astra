shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 gravel : source_color=vec3(.69,.525,.35);
uniform vec3 scrub : source_color=vec3(.42,.414,.235);
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec3 n=texture(grain,p.xz*.093).rgb;
	vec3 f=texture(grain,p.xz*.62).rgb;
	float dune=abs(p.x+.21*sin(p.z*.28));
	float bank=smoothstep(3.55,5.63,abs(p.z+16.));
	float edge=smoothstep(1.61,2.9,dune+(n.r-.5)*1.6+(f.g-.5)*.8)*bank;
	float rut=1.-smoothstep(.0,.121,abs(dune-1.11+(f.r-.5)*.11));
	ALBEDO=mix(gravel,scrub,edge)*(.68+.57*n.r+.25*(f.r-.5)+.37*(n.g-.5)-.17*rut);
	if (!FRONT_FACING) NORMAL=-NORMAL;
	NORMAL=normalize(NORMAL+vec3(f.gb-.5,0.)*.29);
	ROUGHNESS=.96;
}
