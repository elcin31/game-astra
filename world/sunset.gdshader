shader_type sky;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform float day=1.;
void sky(){
    vec3 d=EYEDIR;
    float y=max(.001,d.y);
    float s=distance(normalize(vec3(.39,.29,-1.)),d);
    vec3 col=mix(vec3(.85,.653,.475),vec3(.079,.229,.396),smoothstep(.0,.31,y));
    vec2 uv=d.xz/(y+.04)*.075;
    float c=texture(clouds,uv*vec2(.62,1.3)+TIME*.0006).r;
    col=mix(col,vec3(1.,.806,.616)*(1.-.33*c),smoothstep(.43,.75,c)*smoothstep(.01,.17,y)*.84);
    col+=vec3(1.,.58,.205)*(.043/(s+.052)+.5*exp(-s*9.));
    col+=vec3(2.,2.,1.4)*(1.-smoothstep(.035,.039,s));
    COLOR=mix(mix(vec3(.108,.151,.239),vec3(.014,.028,.079),smoothstep(.0,.52,y)),col,day);
}
