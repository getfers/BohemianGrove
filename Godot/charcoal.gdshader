shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 charcoal:source_color=vec3(.039216,.039216,.047059);
uniform sampler2D cloth:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D folds:hint_normal,filter_nearest_mipmap,repeat_enable;
uniform sampler2D weave:filter_nearest_mipmap,repeat_enable;
uniform bool tailored=false;
varying vec3 offset;
void vertex(){
	offset=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-MODEL_MATRIX[3].xyz;
}
void fragment(){
	vec2 uv=UV*1.78;
	vec3 fibers=texture(cloth,uv).rgb;
	ALBEDO=charcoal*(.85+1.6*dot(fibers,vec3(.31,.52,.17)));
	if(tailored){
		float x=abs(offset.x);
		float y=offset.y;
		float collar=(y-1.19)*.33;
		if(offset.z>.035 && y<1.735 && x<collar+.05){
			ALBEDO+=vec3(.014,.014,.017);
			if(x<collar)ALBEDO=vec3(.43,.412,.397);
			if(x<.029+.009*cos(y*24.))ALBEDO=vec3(.005);
		}
	}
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
