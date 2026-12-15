shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform vec4 pigment : source_color;
uniform sampler2D maps : filter_nearest_mipmap,repeat_enable;
uniform int kind=0;
uniform vec4 haze : source_color;
uniform float density=0.;
uniform float bump=.19;
uniform float frequency=1.;
varying vec3 wp;
varying vec3 local;
varying vec3 axis;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	local=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	axis=abs(NORMAL);
}
void fragment(){
	vec3 p=local;
	if(kind==1 || kind==3 || kind==12 || kind==2 || kind==7){p=wp;}
	vec2 uv=(axis.y>max(axis.x,axis.z)) ? p.xz : (axis.x>axis.z?p.zy:p.xy);
	uv*=frequency;
	if(kind==14){uv=UV;}
	if(kind==2){uv+=vec2(.014,.019)*TIME;uv.y+=.016*sin(p.x*4.+TIME*1.72);}
	vec3 tile=texture(maps,uv).rgb;
	if(kind==14 && tile.b<.39){discard;}
	vec3 normal=FRONT_FACING?NORMAL:-NORMAL;
	// Perturb the geometric normal from the tiled height field, including generated meshes without UV tangents.
	vec3 vx=dFdx(VERTEX),vy=dFdy(VERTEX);
	vec3 r1=cross(vy,normal),r2=cross(normal,vx);
	float det=dot(vx,r1);
	vec2 texel=vec2(1./256.,0.);
	vec2 dh=vec2(texture(maps,uv+texel).b-tile.b,texture(maps,uv+texel.yx).b-tile.b);
	vec3 grad=(dot(dh,dFdx(uv))*r1+dot(dh,dFdy(uv))*r2)*sign(det);
	NORMAL=normalize(max(abs(det),.00000001)*normal-grad*(bump/frequency));
	ALBEDO=pigment.rgb*tile.r*1.09;
	ROUGHNESS=tile.g;
	SPECULAR=.36;
	if(kind==14){ALBEDO*=.71+.28*UV.y;}
	if(kind==1){
		ALBEDO=mix(ALBEDO,vec3(.039,.062,.015),max(0.,1.-p.y*.45)*smoothstep(.59,.86,tile.r));
	}else if(kind==2){
		float x=p.x+sin(p.z*4.+TIME)*1.1;
		float stripe=clamp(1.-abs(x)*.15,0.,1.)*smoothstep(.54,.89,tile.b);
		EMISSION=vec3(.79,.194,.026)*stripe+vec3(.004,.012,.021)*tile.b;
		SPECULAR=.8;
	}else if(kind==3){
		float moss=smoothstep(.57,.78,texture(maps,uv*.173).b);
		ALBEDO=mix(ALBEDO,vec3(.064,.094,.023)*tile.r,moss);
	}else if(kind==12){
		vec2 trail=local.xz;
		float fringe=1.-smoothstep(1.47,2.21,abs(trail.x)+.84*(tile.b-.42));
		if(pigment.r>.12) ALBEDO=mix(vec3(.026,.046,.017)*tile.r,ALBEDO,fringe);
	}else if(kind==7 || kind==8){
		SPECULAR=.77;
		METALLIC=kind==8?.53:.03;
		if(kind==7){ROUGHNESS=clamp(ROUGHNESS,.143,.53);SPECULAR=.61;}
	}else if(kind==6){
		SPECULAR=.14;
		RIM=.14;
		RIM_TINT=.85;
	}else if(kind==10){SPECULAR=.23;}
	// Additional exp-squared extinction for distant terrain behind the local light shafts.
	if(density>0.){
		float transmission=exp(-dot(VERTEX,VERTEX)*density*density);
		ALBEDO*=transmission;
		EMISSION=EMISSION*transmission+haze.rgb*(1.-transmission);
	}
}
