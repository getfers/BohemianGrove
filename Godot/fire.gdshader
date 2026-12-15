shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform sampler2D ember:repeat_enable,filter_linear;
uniform float phase;
void fragment(){
	float t=TIME*.75+phase;
	float h=1.-UV.y;
	vec2 flow=vec2(UV.x*.49,h*.51-t*.56);
	float noise=texture(ember,flow).b-.5;
	float ripple=texture(ember,flow*2.35+vec2(.02,t*.47)).r-.63;
	float edge=abs(UV.x-.5+.13*h*sin(t*9.-h*5.)+.16*noise);
	float flame=(1.-h)*.43-edge+noise*.32+ripple*.174;
	float alpha=smoothstep(.002,.109,flame)*smoothstep(0.,.11,h)*(1.-smoothstep(.76,1.,h));
	ALBEDO=mix(vec3(1.,.092,.009),vec3(1.,.733,.166),smoothstep(.0,.36,flame))*1.89;
	ALPHA=alpha;
}
