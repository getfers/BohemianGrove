shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform vec4 pigment : source_color;
uniform float kind=0.;
varying vec3 wp;
float grain(vec3 p){
    p=fract(p*.1031);
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
void vertex(){
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 p=wp;
    float f=grain(floor(p*49.))*.3+grain(floor(p*14.))*.3+grain(floor(p*4.))*.4;
    ALBEDO=pigment.rgb*(.78+f*.42);
    ROUGHNESS=.86;
    if(kind==1.){
        float bark=grain(floor(p*vec3(9.,.38,9.)));
        ALBEDO*=.44+bark*.99;
        ALBEDO+=vec3(.024,.043,.007)*smoothstep(.64,.83,grain(floor(p*1.23)))*max(0.,1.-p.y*.32);
    } else if(kind==2.){
        float ripple=sin(p.z*31.+TIME*2.+sin(p.x*3.+TIME)+f*5.);
        float x=p.x+sin(p.z*4.+TIME)*1.1;
        float stripe=clamp(1.-abs(x)*.145,0.,1.)*clamp(.24+ripple*.56,0.,1.);
        EMISSION=vec3(.96,.31,.036)*stripe+vec3(.014,.028,.052)*(ripple+1.);
        ROUGHNESS=.19;
    } else if(kind==3.){
        ALBEDO=mix(ALBEDO,vec3(.102,.133,.049),smoothstep(.52,.73,f));
    }
}
