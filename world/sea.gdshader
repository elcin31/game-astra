shader_type spatial;
render_mode unshaded;
uniform sampler2D flow:repeat_enable, filter_linear_mipmap;
uniform float amplitude=1.;
uniform vec3 stern=vec3(0.);
varying vec3 p;
void vertex(){
    p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    VERTEX.y+=amplitude*(.16*sin(p.x*1.1+TIME)*sin(p.z*.66-TIME)+.08*cos(p.z*1.4+TIME*1.6));
}
uniform float glint=1.;
void fragment(){
    vec2 uv=p.xz*vec2(.036,.073);
    float foam=texture(flow,uv*.53+vec2(TIME*.011,0.)).r;
    float swell=texture(flow,uv-vec2(TIME*.008,TIME*.023)).r;
    float u=.33*foam+.67*swell;
    float glow=glint* (1.-smoothstep(.0,.54,abs(normalize(p-CAMERA_POSITION_WORLD).x-.34)));
    vec3 c=mix(vec3(.021,.116,.164),vec3(.118,.486,.487),smoothstep(.16,.91,u));
    c+=vec3(1.,.691,.36)*glow*smoothstep(.35,.8,u);
    c+=vec3(.78,.789,.72)*smoothstep(.74,.82,u);
    vec2 trail=p.xz-stern.xz;
    float side=abs(abs(trail.x)-2.4-.217*trail.y);
    float wash=(1.-smoothstep(.04,1.9,side))*smoothstep(-2.,3.,trail.y)*(1.-smoothstep(4.,15.,trail.y));
    ALBEDO=mix(c,vec3(.9,.995,.98),wash*foam*clamp(stern.y*.1,0.,1.));
}
