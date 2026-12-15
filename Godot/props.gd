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

func paint(c,kind=0):
	var key=int(c)+kind*16777216
	if paints.has(key): return paints[key]
	var m
	if kind==4:
		m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=col(c)
	else:
		m=ShaderMaterial.new()
		m.shader=SURFACE
		m.set_shader_parameter("pigment",col(c))
		m.set_shader_parameter("kind",float(kind))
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
	l.omni_attenuation=1.28
	l.light_energy=e
	return l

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
	moon=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-52,33,0)
	moon.light_color=col(0x9caee0)
	moon.light_energy=.24
	moon.shadow_enabled=true
	moon.directional_shadow_max_distance=36
	moon.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS

func item(key,o,offset=Vector3.ZERO):
	things[key]=o
	o.set_meta("aim",offset)
	return o

func human(p,angle=0,style="marcus",parent=null):
	var t=group(p,parent)
	t.rotation_degrees.y=angle
	var robe=style in ["hood","white"]
	var suit=style=="suit"
	var jacket=0x251e25 if robe else 0x14141a if suit else 0x38545c if style=="marcus" else 0x783c27
	var skin=0x976048 if suit else 0xc98d68
	var hair=0x382323 if style!="leo" else 0x8c5a35
	for i in [-1,1]:
		var leg=group(v(.116*i,.89,0),t)
		leg.name="Left" if i==-1 else "Right"
		box(v(0,-.415,0),v(.173,.82,.211),DARK if suit else 0x293444,leg)
		box(v(0,-.816,-.057),v(.177,.133,.322),CREAM if style in ["marcus","white"] else DARK,leg)
		box(v(0,-.862,-.057),v(.185,.044,.33),0xeeeeea if style=="white" else DARK,leg)
		var arm=group(v(.256*i,1.379,0),t)
		arm.name="Sleeve"+str(i)
		arm.rotation_degrees=Vector3(-8,0,i*8)
		cone(v(0,-.564,0),.156,.626,1.15,1.23,jacket,arm)
		ball(v(0,-.61,0),v(.115,.19,.139),DARK if robe else skin,arm)
	cone(v(0,.82,0),.446,.648,1.378,.596,jacket,t)
	if robe:
		cone(v(0,.136,0),.824,1.222,.621,.811,jacket,t)
		cone(v(0,1.318,0),.728,.36,.606,.82,jacket,t)
		cone(v(0,1.66,0),.441,.334,.14,.95,jacket,t)
		ball(v(0,1.6,-.156),v(.31,.382,.14),0x080709,t)
		cone(v(0,.98,0),.631,.044,.99,.846,0xb58850,t)
		for i in [-1,1]:
			box(v(i*.041,.838,-.273),v(.024,.369,.021),0x9a7849,t).rotation_degrees.z=i*11
		rod(v(0,1.367,-.285),.108,.045,0xa78347,t).rotation_degrees.x=90
	else:
		rod(v(0,1.489,0),.16,.19,skin,t)
		var head=group(v(0,1.646,-.023),t)
		head.name="Head"
		cone(v(0,-.167,0),.18,.19,1.64,1.12,skin,head)
		cone(v(0,.023,0),.295,.137,.86,1.12,skin,head)
		ball(v(0,.131,.025),v(.345,.193,.374),hair,head)
		for j in range(-2,3):
			ball(v(.063*j,.111+.01*j,-.11+.012*abs(j)),v(.112,.111,.122),hair,head)
		for i in [-1,1]:
			ball(v(i*.145,-.028,0),v(.049,.086,.061),skin,head)
			ball(v(i*.064,.004,-.142),v(.061,.022,.021),0xd9bf9f,head)
			ball(v(i*.061,.004,-.153),v(.022,.023,.013),0x252126,head)
			box(v(i*.064,.039,-.147),v(.077,.015,.022),hair,head).rotation_degrees.z=i*6
			box(v(i*.064,1.4,-.17),v(.073,.151,.031),CREAM if suit else 0x648481,t).rotation_degrees.z=-i*33
		ball(v(0,-.038,-.16),v(.044,.075,.045),skin,head)
		box(v(0,-.093,-.141),v(.092,.012,.024),0x75392e,head)
		for j in 4:ball(v(0,1.28-j*.118,-.175),Vector3.ONE*.022,CREAM,t)
		if suit:box(v(0,1.259,-.186),v(.058,.367,.017),0x26202b,t)
	return t

func vehicle(p,angle,suv):
	var t=group(p)
	t.rotation_degrees.y=angle
	box(v(0,.629,0),v(1.945,.717,4.87),0x13141a,t)
	box(v(0,1.213,-.41 if suv else 0),v(1.77,.878 if suv else .58,3.535 if suv else 2.71),0x303641,t)
	box(v(0,1.667 if suv else 1.526,-.41 if suv else 0),v(1.838,.109,3.61 if suv else 2.77),DARK,t)
	for i in [-1,1]:
		box(v(.963*i,.91,0),v(.063,.048,4.8),0xa7a29a,t)
		box(v(.886*i,1.233,0),v(.061,.65,.14),DARK,t)
		box(v(.653*i,.743,2.447),v(.483,.183,.042),CREAM if suv else 0x454954,t,4 if suv else 0)
		box(v(.653*i,.743,-2.447),v(.483,.183,.042),0x8d1c12,t,4 if suv else 0)
		if suv:
			var l=SpotLight3D.new()
			t.add_child(l)
			l.position=v(.65*i,.73,2.54)
			l.rotation_degrees.x=-7
			l.spot_range=18
			l.spot_angle=24
			l.light_energy=3.9
		else:
			var hinge=group(v(1.01,0,i*1.35),t)
			hinges.append(hinge)
			box(v(0,.678,-i*.63),v(.091,.68,1.24),0x21232a,hinge)
			box(v(0,1.242,-i*.63),v(.059,.47,1.24),0x313743,hinge)
			box(v(.069,.891,-i*1.01),v(.043,.047,.22),0xb2a693,hinge)
		for j in [-1,1]:
			rod(v(.938*i,.37,j*1.55),.742,.236,DARK,t).rotation_degrees.z=90
			rod(v(1.067*i,.37,j*1.55),.414,.021,0x67636a,t).rotation_degrees.z=90
	for j in 4:box(v(0,.509+j*.091,2.44),v(.714,.025,.039),0x969da4,t)
	return t
