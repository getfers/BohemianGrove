shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength = 0.7;
uniform float stress = 0.0;
uniform float hood = 0.0;
float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx)*.1031);
    q += dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
void fragment(){
    vec2 uv=SCREEN_UV;
    vec2 d=uv-.5;
    float r=dot(d,d);
    float k=strength;
    float band=smoothstep(.954,1.,fract(uv.y*.97-TIME*.14));
    float frame=floor(TIME*24.);
    uv+=d*r*.041*k;
    uv.x+=k*((hash(vec2(floor(uv.y*338.),frame))-.5)*.00145+
      band*(.003+stress*.024)*sin(uv.y*140.+TIME*8.)+stress*.002*sin(uv.y*31.+TIME*6.));
    vec2 grid=vec2(640.,360.);
    uv=mix(uv,(floor(uv*grid)+.5)/grid,k);
    vec2 shift=vec2(k*(.00085+stress*.003+r*.003),0.);
    vec3 c=texture(screen,uv).rgb;
    c.r=texture(screen,uv+shift).r;
    c.b=texture(screen,uv-shift).b;
    vec3 glow=textureLod(screen,uv,0.).rgb;
    for(int j=0;j<4;j++) {
        float a=float(j)*1.570796;
        glow+=max(texture(screen,uv+vec2(cos(a)*.005,sin(a)*.009)).rgb-.58,vec3(0.));
    }
    c+=k*glow*.052;
    c*=1.-k*(.048+.048*cos(SCREEN_UV.y*2261.946));
    c+=k*(hash(floor(SCREEN_UV*grid*1.6)+frame*7.7)-.5)*(.078+band*.062+stress*.058);
    c*=clamp(1.-k*r*(1.46+stress*.43),.12,1.);
    c*=1.-hood*smoothstep(.175,.29,r);
    COLOR=vec4(c,1.);
}
