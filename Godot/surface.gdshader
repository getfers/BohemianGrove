shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform vec4 pigment : source_color;
uniform sampler2D maps : filter_nearest_mipmap,repeat_enable;
uniform int kind=0;
uniform bool photo=false;
uniform sampler2D diffuse_map : source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D normal_map : hint_normal,filter_nearest_mipmap,repeat_enable;
uniform sampler2D rough_map : filter_nearest_mipmap,repeat_enable;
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
	if(kind==1 || kind==3 || kind==12 || kind==15 || kind==2 || kind==7){p=wp;}
	vec2 uv=(axis.y>max(axis.x,axis.z)) ? p.xz : (axis.x>axis.z?p.zy:p.xy);
	uv*=frequency;
	if(kind==11){uv.y*=1.63;}
	if(kind==2){uv+=vec2(.014,.019)*TIME;uv.y+=.016*sin(p.x*4.+TIME*1.72);}
	vec3 tile=photo?texture(diffuse_map,uv).rgb:texture(maps,uv).rgb;

	vec3 normal=FRONT_FACING?NORMAL:-NORMAL;
	// Perturb the geometric normal from the tiled height field, including generated meshes without UV tangents.
	vec3 vx=dFdx(VERTEX),vy=dFdy(VERTEX);
	vec3 r1=cross(vy,normal),r2=cross(normal,vx);
	float det=dot(vx,r1);
	vec2 texel=vec2(1./256.,0.);
	vec2 dh=photo ? (vec2(.5)-texture(normal_map,uv).rg)*1.75 :
		vec2(texture(maps,uv+texel).b-tile.b,texture(maps,uv+texel.yx).b-tile.b);
	vec3 grad=(dot(dh,dFdx(uv))*r1+dot(dh,dFdy(uv))*r2)*sign(det);
	NORMAL=normalize(max(abs(det),.00000001)*normal-grad*(bump/frequency)*(kind==7?.08:1.));
	ALBEDO=pigment.rgb*tile.r*1.09;
	ROUGHNESS=tile.g;
	SPECULAR=.36;
	if(photo){
		ALBEDO=tile*mix(vec3(.74),pigment.rgb*2.7,.32);
		ROUGHNESS=texture(rough_map,uv).r;
		if(kind==5||kind==11) ALBEDO*=2.38;
		if(kind==6)ALBEDO*=pigment.rgb*4.;
		if(kind==0||kind==9||kind==13||kind==8){
			float luminosity=dot(tile,vec3(.2126,.7152,.0722));
			ALBEDO=pigment.rgb*(.43+.97*luminosity);
			if(kind==13)ROUGHNESS*=.65;
		}
	}
	if(kind==1){
		ALBEDO=mix(ALBEDO,vec3(.039,.062,.015),max(0.,1.-p.y*.45)*smoothstep(.59,.86,tile.r));
	}else if(kind==2){
		float x=p.x+sin(p.z*4.+TIME)*1.1;
		float stripe=clamp(1.-abs(x)*.15,0.,1.)*smoothstep(.54,.89,tile.b);
		EMISSION=vec3(.79,.194,.026)*stripe+vec3(.004,.012,.021)*tile.b;
		SPECULAR=.8;
	}else if(kind==3){
		float moss=smoothstep(.02,.19,tile.g-tile.r);
		ALBEDO=mix(ALBEDO,vec3(.064,.094,.023)*tile.r,moss);
	}else if(kind==12){
		vec2 trail=local.xz;
		float fringe=1.-smoothstep(1.47,2.21,abs(trail.x)+.84*(tile.b-.42));
		if(pigment.r>.12) ALBEDO*=.71+.52*fringe;
	}else if(kind==7 || kind==8){
		SPECULAR=.77;
		METALLIC=kind==8?.53:.03;
		if(kind==7){
			float water=1.-smoothstep(.53,.87,texture(rough_map,uv*.46).r);
			ALBEDO*=.44-.28*water;
			ROUGHNESS=mix(.085,.42,ROUGHNESS*(1.-water*.9));
			SPECULAR=.74;
		}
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
