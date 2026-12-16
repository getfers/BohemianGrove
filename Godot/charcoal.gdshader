shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 charcoal:source_color=vec3(.039216,.039216,.047059);
uniform sampler2D cloth:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D folds:hint_normal,filter_nearest_mipmap,repeat_enable;
uniform sampler2D weave:filter_nearest_mipmap,repeat_enable;
void fragment(){
	vec2 uv=UV*1.78;
	vec3 fibers=texture(cloth,uv).rgb;
	ALBEDO=charcoal*(.85+1.6*dot(fibers,vec3(.31,.52,.17)));
	NORMAL_MAP=texture(folds,uv).rgb;
	NORMAL_MAP_DEPTH=.8;
	ROUGHNESS=texture(weave,uv).r;
}
void light(){
	float edge=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.75);
	float backside=smoothstep(-.4,.51,-dot(LIGHT,VIEW));
	float diffuse=max(dot(NORMAL,LIGHT),0.);
	DIFFUSE_LIGHT+=ATTENUATION*LIGHT_COLOR*diffuse*.42;
	// Cloth sheen comes from grazing light. The separate face material never runs this shader.
	SPECULAR_LIGHT+=ATTENUATION*LIGHT_COLOR*edge*(.012+.157*backside)*(.25+.75*diffuse);
}
