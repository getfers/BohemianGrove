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

const TILING=[.49,.54,.32,.4,1.3,.58,2.4,.27,.68,2.3,4.4,.415,.68,1.]
const RELIEF=[.1,.77,.32,.58,.085,.28,.053,.39,.026,.067,.088,.18,.39,0.]

func texture_for(kind):
	if not maps.has(kind):
		var raw=FileAccess.get_file_as_bytes("res://generated/water.texbin")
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
		var tile=4 if kind==13 else 12 if kind==15 else kind
		m=ShaderMaterial.new()
		m.shader=SURFACE
		m.set_shader_parameter("pigment",col(c))
		m.set_shader_parameter("kind",kind)
		if PHOTO.has(kind):
			var base=LIB+PHOTO[kind]
			m.set_shader_parameter("photo",true)
			m.set_shader_parameter("diffuse_map",load(base+"_Diffuse.jpg"))
			m.set_shader_parameter("normal_map",load(base+"_nor_gl.jpg"))
			m.set_shader_parameter("rough_map",load(base+"_Rough.jpg"))
		else:m.set_shader_parameter("maps",texture_for(tile))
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

const PHOTO={0:"grey_plaster",8:"metal_plate",9:"leather_white",13:"laminate_floor",1:"metasequoia_bark",3:"mossy_rock",5:"dark_wooden_planks",6:"denim_fabric",7:"asphalt_02",11:"dark_wooden_planks",12:"forest_ground_04",15:"forrest_ground_03"}
const LIB="res://library/"
static var catalog={}
static var skins={}

func packed(id):
	if not catalog.has(id):catalog[id]=load(LIB+id+".glb")
	return catalog[id]

func material(id):
	if skins.has(id):return skins[id]
	var m=StandardMaterial3D.new()
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.metallic_specular=.22
	if id in ["twig","fern_02"]:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold=.32
		m.albedo_texture=load(LIB+id+"_Diffuse.png")
		m.backlight_enabled=true
		m.backlight=Color(.13,.18,.1)
	elif id=="lantern_glass":
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color=Color(1.,.69,.34,.19)
		m.roughness=.15
	elif id in ["lantern_flame","bulb"]:
		m.emission_enabled=true
		m.emission=Color("ffb050")
		m.emission_energy_multiplier=3.1
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	else:m.albedo_texture=load(LIB+id+"_Diffuse.jpg")
	if ResourceLoader.exists(LIB+id+"_nor_gl.jpg"):
		m.normal_enabled=true
		m.normal_texture=load(LIB+id+"_nor_gl.jpg")
		m.roughness_texture=load(LIB+id+"_Rough.jpg")
		m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
	skins[id]=m
	return m

const FINISHES={
	"wooden_table_02":["wooden_table_02"],"rock":["rock_moss_set_01"],
	"lamp":["lamp","lamp"],"stool":["stool"],
	"lantern":["lantern_glass","lantern","lantern_flame"],
	"street_lamp_01":["street_lamp_01","lantern_glass","bulb"]
}

func asset(id,p,parent=null):
	var t=packed(id).instantiate()
	(parent if parent else self).add_child(t)
	t.position=p
	if FINISHES.has(id):
		var mesh=t.find_children("*","MeshInstance3D")[0]
		for i in FINISHES[id].size():mesh.set_surface_override_material(i,material(FINISHES[id][i]))
	return t

func vehicle(p,angle,suv):
	var t=group(p)
	t.rotation_degrees.y=angle
	var car=asset("car" if suv else "car2",Vector3.ZERO,t)
	if suv:
		car.rotation.y=PI
		car.scale=Vector3(1.19,1.31,1.22)
	for mesh in car.find_children("*","MeshInstance3D"):
		var paintwork=mesh.mesh.surface_get_material(0).duplicate()
		paintwork.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		paintwork.albedo_color=Color("373941")
		paintwork.metallic=.23
		paintwork.roughness=.28
		mesh.material_override=paintwork
	if suv:
		for i in [-1,1]:
			var l=SpotLight3D.new()
			t.add_child(l)
			l.position=v(.734*i,.878,2.63)
			l.rotation_degrees.x=-7
			l.spot_range=18
			l.spot_angle=24
			l.light_energy=3.9
			l.light_volumetric_fog_energy=.8
			shadows(l)
	return t
