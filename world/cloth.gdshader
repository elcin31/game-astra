shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform sampler2D links : repeat_enable,filter_linear_mipmap;
uniform vec3 skin : source_color;
uniform vec3 eyes : source_color;
uniform vec3 hair : source_color;
uniform vec3 dye : source_color = vec3(1.);
uniform vec3 colors;
uniform bool bronze;
uniform float hurt = 0.;
uniform float wear = 0.;
varying vec3 pos;
varying vec3 base;
varying float metal;
varying float mail;
void vertex(){
    pos=VERTEX;
    int group=int(round(COLOR.a*10.));
    vec3 c=COLOR.rgb;
    if(OUTPUT_IS_SRGB)c=pow(c,vec3(.4545));
    mail=group==5?1.:0.;
    metal=group==4||group==5?.64:0.;
    if(group==1)c*=skin*vec3(1.,1.16,1.29);
    if(group==2)c*=hair;
    if(group==3)c*=eyes;
    if(group==5)c*=bronze?vec3(3.1,1.97,.91):vec3(1.9,1.95,2.);
    if(group==6){
        if(colors.x>1.5)c=c.brg*vec3(.83,.78,1.26);
        else if(colors.x>.5)c=mix(c,vec3(.54,.32,.15),.62);
        c*=dye;
    }
    if(group==7&&colors.y>.5)c*=vec3(2.4,1.46,.75);
    if(group==8&&colors.z>.5)c*=vec3(.33,.51,.51);
    base=c;
}
void fragment(){
    vec2 uv=vec2(pos.x+.36*pos.z,pos.y+.17*pos.z);
    vec3 n=texture(grain,uv*2.7).rgb;
    float dirt=(n.r-.5)*(.46+wear)+(n.g-.5)*.39;
    ALBEDO=base*(1.+dirt);
    ROUGHNESS=.84-metal*.6+.22*(n.b-.5)+wear*.12;
    METALLIC=metal;
    if(!FRONT_FACING) NORMAL=-NORMAL;
    if(mail>.5){
        vec3 link=texture(links,uv*vec2(4.5,4.2)).rgb;
        ALBEDO*=link.b*1.35;
        NORMAL=normalize(NORMAL+vec3((link.xy-.5)*.83,0.));
    }
    EMISSION=vec3(.36,.065,.012)*hurt;
}
