shader_type spatial;
render_mode unshaded;
uniform sampler2D flow:repeat_enable,filter_linear_mipmap;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;VERTEX.y+=.038*sin(p.x*2.+TIME)*sin(p.z*4.-TIME);}
uniform float glint=1.;
void fragment(){
    vec2 uv=p.xz*vec2(.073,.33);
    vec3 n=texture(flow,uv+vec2(TIME*.028,0.)).rgb;
    float f=texture(flow,uv*.46-vec2(TIME*.013,TIME*.016)).r;
    float t=.51*n.r+.25*n.g+.24*f;
    float edge=abs(p.z+16.);
    float sun=glint* (1.-smoothstep(.1,.48,abs(normalize(p-CAMERA_POSITION_WORLD).x-.36)));
    vec3 c=mix(vec3(.026,.108,.107),vec3(.22,.37,.31),smoothstep(.29,.76,t));
    c=mix(c,vec3(1.,.75,.39),sun*smoothstep(.45,.73,t)*.77);
    c+=vec3(.9,.7,.39)*smoothstep(.66,.72,t)*sun;
    ALBEDO=c+smoothstep(3.43,3.8,edge+t*.38)*.33;
}
