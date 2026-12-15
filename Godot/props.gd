extends Node3D
const SURFACE=preload("res://surface.gdshader")
const DARK=0x17141c
const RED=0x923723
const CREAM=0xf5dfb0
const WOOD=0x794832
const FIRE=0xff8726
var paints={}
var meshes={}
var rng=RandomNumberGenerator.new()
var labels={}
var things={}
var home_y=0.0
var cars=[]
var fires=[]
var guards=[]
var bushes=[]
var plates=[]
var visitors=[]
var hinges=[]
var friend
var sedan
var owl
var raft
var lake_fire
var offering
var witness
var carry=[]
var door
var woman
var coffee
var moon
var env
var focus

func v(x,y,z):
	return Vector3(x,y,-z)

func col(c):
	return Color.hex((int(c)<<8)+255)

func group(p=Vector3.ZERO,parent=null):
	var t=Node3D.new()
	(parent if parent else self).add_child(t)
	t.position=p
	return t

static var maps={}
const TYPES=["plaster","bark","water","stone","laminate","wood","fabric","asphalt","steel","leather","hair","siding","needles","fern"]
const TILING=[.49,.54,.32,.4,1.3,.58,2.4,.27,.68,2.3,4.4,.415,.68,1.]
const RELIEF=[.1,.77,.32,.58,.085,.28,.053,.39,.026,.067,.088,.18,.39,0.]

func texture_for(kind):
	if not maps.has(kind):
		var raw=FileAccess.get_file_as_bytes("res://generated/"+TYPES[kind]+".texbin")
		var img=Image.create_from_data(256,256,false,Image.FORMAT_RGB8,raw)
		img.convert(Image.FORMAT_RGBA8)
		img.generate_mipmaps()
		maps[kind]=ImageTexture.create_from_image(img)
	return maps[kind]

func paint(c,kind=0):
	if kind==0:
		if c in [WOOD,0x56352a,0x916742,0x915c3a,0x845d43,0x865938,0x794832,0x544943]:kind=5
		elif c in [RED,0x571e1a]:kind=9
		elif c in [0x675a49,0x665145,0x665b4c]:kind=3
		elif c in [0x172b3e,0x303641,0x13141a,0x313743,0x21232a,0xa7a29a,0xb6b8ad,0x969da4]:kind=8
		elif c in [CREAM,0xe9c291,0x262525]:kind=13
		elif c in [0x673740,0x4c4944,0x79604c,0x7d6855]:kind=6
	var key=int(c)+kind*16777216
	if paints.has(key):return paints[key]
	var m
	if kind==4:
		m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=col(c)
		m.emission_enabled=true
		m.emission=col(c)
		m.emission_energy_multiplier=1.35
	else:
		var tile=4 if kind==13 else 13 if kind==14 else kind
		m=ShaderMaterial.new()
		m.shader=SURFACE
		m.set_shader_parameter("pigment",col(c))
		m.set_shader_parameter("kind",kind)
		m.set_shader_parameter("maps",texture_for(tile))
		m.set_shader_parameter("frequency",TILING[tile])
		m.set_shader_parameter("bump",RELIEF[tile])
		if env and env.fog_density>=.014:
			m.set_shader_parameter("haze",env.fog_light_color)
			m.set_shader_parameter("density",env.fog_density*.81)
	paints[key]=m
	return m

func geo(key):
	if meshes.has(key):return meshes[key]
	var m
	if key is String and key=="box":
		m=BoxMesh.new()
	elif key is String and key=="ball":
		m=SphereMesh.new()
		m.radial_segments=12
		m.rings=7
	else:
		m=CylinderMesh.new()
		m.height=1.0
		m.bottom_radius=.5
		m.top_radius=float(key)*.5
		m.radial_segments=10
		m.rings=1
	meshes[key]=m
	return m

func shape(key,p,s,c,parent=null,kind=0):
	var o=MeshInstance3D.new()
	o.mesh=geo(key)
	o.material_override=paint(c,kind)
	(parent if parent else self).add_child(o)
	o.position=p
	o.scale=s.abs()
	if kind==4:o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

func box(p,s,c,parent=null,kind=0):return shape("box",p,s,c,parent,kind)
func ball(p,s,c,parent=null,kind=0):return shape("ball",p,s,c,parent,kind)
func rod(p,w,h,c,parent=null,kind=0):return shape(1.0,p,Vector3(w,h,w),c,parent,kind)
func cone(p,w,h,top,depth,c,parent=null,kind=0):return shape(top,p+Vector3.UP*h*.5,Vector3(w,h,w*depth),c,parent,kind)

func words(txt,p,width,c,parent=null):
	var l=Label3D.new()
	l.text=txt
	l.font_size=58
	l.pixel_size=width/maxf(1,34.0*txt.length())
	l.modulate=col(c)
	l.outline_size=0
	l.double_sided=false
	(parent if parent else self).add_child(l)
	l.position=p
	return l

func lamp(p,c,r,e,parent=null):
	var l=OmniLight3D.new()
	(parent if parent else self).add_child(l)
	l.position=p
	l.light_color=col(c)
	l.omni_range=r
	l.omni_attenuation=1.58
	l.light_energy=e
	l.light_volumetric_fog_energy=.43
	return l

func shadows(l,width=1.45):
	l.shadow_enabled=true
	l.shadow_blur=width
	l.shadow_bias=.046
	l.shadow_normal_bias=.63
	return l

func pool(p,c,r,e,angle,parent=null):
	var l=SpotLight3D.new()
	(parent if parent else self).add_child(l)
	l.position=p
	l.rotation_degrees.x=-90
	l.spot_range=r
	l.spot_angle=angle
	l.spot_angle_attenuation=1.48
	l.light_color=col(c)
	l.light_energy=e
	l.light_volumetric_fog_energy=5.1
	return shadows(l)

func sky(fog,amb,density,energy=.63):
	rng.seed=11987
	var node=WorldEnvironment.new()
	add_child(node)
	env=Environment.new()
	node.environment=env
	env.background_mode=Environment.BG_COLOR
	env.background_color=col(fog)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=col(amb)
	env.ambient_light_energy=energy
	env.fog_enabled=true
	env.fog_density=density
	env.fog_light_color=col(fog)
	env.fog_light_energy=1.
	env.fog_sky_affect=.8
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.23
	env.tonemap_white=4.4
	env.glow_enabled=true
	env.glow_intensity=.73
	env.glow_bloom=.045
	env.glow_hdr_threshold=.91
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		env.volumetric_fog_enabled=true
		env.volumetric_fog_density=.008 if density<.014 else .013
		env.volumetric_fog_length=51
		env.volumetric_fog_anisotropy=.32
		env.volumetric_fog_albedo=Color(.81,.851,.96)
		env.volumetric_fog_ambient_inject=0.
		env.volumetric_fog_temporal_reprojection_amount=.76
		env.ssr_enabled=true
		env.ssr_max_steps=72
		env.ssr_depth_tolerance=.22
		env.ssao_enabled=true
		env.ssao_radius=.74
		env.ssao_intensity=2.35
		env.ssao_light_affect=.47
	moon=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-42,33,0)
	moon.light_color=col(0x819acd)
	moon.light_energy=.24
	moon.light_volumetric_fog_energy=.11
	shadows(moon,1.72)
	moon.directional_shadow_max_distance=39
	moon.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS

func item(key,o,offset=Vector3.ZERO):
	things[key]=o
	o.set_meta("aim",offset)
	return o

var cast=preload("res://cast.gd").new()

func human(p,angle=0,style="marcus",parent=null):
	return cast.make(self,p,angle,style,parent)

func vehicle(p,angle,suv):
	var t=group(p)
	t.rotation_degrees.y=angle
	cast.stage=self
	var coat=0x323340 if suv else 0x383740
	var roof=1.732 if suv else 1.49
	var offset=.339 if suv else .135
	var length=1.84 if suv else 1.521
	var top=1.548 if suv else .984
	cast.rings(t,[[.267,.882,2.218],[.335,.944,2.39],[.49,.986,2.441],[.719,.994,2.424],[.794,.968,2.414],[.878,.942,2.314],[.926,.925,1.888],[.962,.913,1.66]],coat,0,8,56)
	cast.rings(t,[[.867,.921,length+.08,offset],[.955,.922,length,offset],[roof-.077,.777,top,offset+.109],[roof-.018,.743,top-.116,offset+.109]],0x151d27,0,8,48)
	cast.rings(t,[[roof-.086,.786,top+.018,offset+.109],[roof-.033,.769,top-.026,offset+.109],[roof,.657,top-.156,offset+.109]],coat,0,8,48)
	cast.rings(t,[[.411,.995,2.443],[.489,.999,2.455],[.517,.996,2.437]],0x171820,0,8,48)
	for i in [-1,1]:
		for j in [-1,1]:
			var a=Vector3(i*.884,.92,offset+length*j*.925)
			var b=Vector3(i*.731,roof-.054,offset+.109+top*j*.883)
			var pillar=box((a+b)*.5,v(.092,.083,a.distance_to(b)),coat,t,8)
			pillar.look_at(t.to_global(b))
		ball(v(i*1.012,1.046,1.08),v(.311,.136,.214),coat,t,8)
		box(v(i*.858,(roof+.91)*.5,-offset),v(.065,roof-.93,.132),coat,t,8).rotation.z=i*.241
		box(v(i*.87,.74,-2.216),v(.095,.143,.208),0x6c170d,t,4)
	for i in [-1,1]:
		box(v(.952*i,.913,0),v(.038,.024,3.8),0xa7a29a,t)
		box(v(.992*i,.549,0),v(.012,.036,2.18),0x636164,t,8)
		box(v(.598*i,.716,2.377),v(.442,.15,.154),CREAM if suv else 0x454954,t,4 if suv else 0)
		box(v(.598*i,.721,-2.35),v(.433,.141,.182),0x8d1c12,t,4 if suv else 0)
		if suv:
			var l=SpotLight3D.new()
			t.add_child(l)
			l.position=v(.65*i,.73,2.54)
			l.rotation_degrees.x=-7
			l.spot_range=18
			l.spot_angle=24
			l.light_energy=3.9
			l.light_volumetric_fog_energy=.8
			shadows(l)
		else:
			var hinge=group(v(1.01,0,i*1.35),t)
			hinges.append(hinge)
			box(v(-.029,.659,-i*.63),v(.045,.5,1.24),coat,hinge,8)
			box(v(-.147,1.164,-i*.626),v(.037,.447,1.078),0x151d27,hinge,8).rotation.z=.265
			box(v(.014,.819,-i*1.01),v(.043,.047,.22),0xb2a693,hinge)
		for j in [-1,1]:
			rod(v(.938*i,.37,j*1.55),.742,.236,DARK,t).rotation_degrees.z=90
			rod(v(1.067*i,.37,j*1.55),.432,.027,0x575559,t,8).rotation_degrees.z=90
			for k in 6:
				var a=k*PI/6.
				box(v(1.085*i,.37,j*1.55),v(.012,.389,.036),0xaaa79c,t,8).rotation.x=a
			rod(v(1.094*i,.37,j*1.55),.14,.033,0x423e3d,t,8).rotation.z=PI/2
	for j in 4:box(v(0,.535+j*.079,2.421),v(.714,.025,.059),0x969da4,t)
	return t
