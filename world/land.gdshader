shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool grass = false;
uniform bool actor = false;
instance uniform float hurt = 0.0;
varying vec3 pos;
void vertex(){
    pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
    if(grass) VERTEX.x += VERTEX.y * sin(TIME*2.7 + pos.x*1.6 + pos.z*.66)*.24;
    if(actor) pos=VERTEX;
}
void fragment(){
    vec2 uv=pos.xz+pos.y*vec2(.45,.82);
    vec3 n=texture(grain,uv*.21).rgb;
    float fine=texture(grain,uv*1.71).g;
    float m=dot(n-.5,vec3(.69,.46,.17))+(fine-.5)*.37;
    vec3 col=COLOR.rgb;
    if(OUTPUT_IS_SRGB) col=pow(col,vec3(.4545));
    ALBEDO=col*(1.+m*(actor?.34:.88));
    ROUGHNESS=actor ? .57+.23*n.r : .91;
    if(!FRONT_FACING) NORMAL=-NORMAL;
    EMISSION=vec3(.36,.065,.012)*hurt;
}
