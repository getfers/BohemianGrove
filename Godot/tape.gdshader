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
	float panic=smoothstep(.40,.98,stress);
	float band=smoothstep(.945,.989,fract(uv.y*.97-TIME*.19));
	float frame=floor(TIME*24.);
	uv+=d*r*.015*k;
	float row=hash(vec2(floor(uv.y*310.),frame))-.5;
	uv.x+=k*(row*.00035+panic*(row*.003+band*.017*sin(uv.y*119.+TIME*6.)+.002*sin(uv.y*32.+TIME*4.)));
	vec2 shift=k*d*(.005*r+.0004+.009*panic);
	vec3 c=texture(screen,uv).rgb;
	c.r=texture(screen,uv+shift).r;
	c.b=texture(screen,uv-shift).b;
	// Gentle chroma bleed and phosphor halation.
	vec3 nearby=texture(screen,uv+vec2(.0016,0.)).rgb;
	c=mix(c,nearby,k*.129);
	vec3 halo=vec3(0.);
	for(int j=0;j<6;j++){
		float a=float(j)*1.0472;
		vec2 tap=vec2(cos(a)*.005,sin(a)*.009);
		halo+=max(texture(screen,uv+tap).rgb-.66,vec3(0.));
	}
	c+=halo*.071*k;
	c=max(vec3(0.),c*(1.+.055*k)-.016*k);
	c*=1.-k*(.025+.021*cos(uv.y*2155.));
	c*=1.-k*.54*smoothstep(.041,.53,r);
	float noise=hash(floor(uv*vec2(1096.,616.))+frame*7.7)-.5;
	c+=noise*k*(.047+.055*panic+.03*band*panic);
	c*=1.-hood*.875*smoothstep(.202,.394,r);
	COLOR=vec4(c,1.);
}
