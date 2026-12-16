shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform sampler2D field:repeat_enable,filter_linear;
void fragment(){
	float h=1.-UV.y;
	vec2 p=vec2(UV.x*1.22,UV.y*1.64+TIME*.093);
	float w=texture(field,p).r-.5;
	float cloud=texture(field,vec2(p.x*1.7+w*.32,p.y*1.36-TIME*.042)).b;
	float x=UV.x-.46-.14*h+.056*sin(h*9.-TIME*.75)+w*.23;
	float falloff=1.-smoothstep(.02,.08+h*.51,abs(x));
	ALBEDO=mix(vec3(.79,.166,.05),vec3(.17,.18,.21),smoothstep(.03,.46,h));
	ALPHA=.62*falloff*cloud*smoothstep(.0,.11,h)*(1.-smoothstep(.35,1.,h));
}
