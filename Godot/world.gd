extends "res://rooms.gd"
const END=420.0
const GATE=-138.0

func path_x(z):
	return 0. if z<=0 or z>=END else 8*sin(z*PI/42)+3*sin(z*PI/21)

func batch(id,matrices):
	if matrices.is_empty():return
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	if id=="box":m.mesh=geo(id)
	else:
		var scene=packed(id).instantiate()
		m.mesh=scene.find_children("*","MeshInstance3D")[0].mesh
		scene.free()
	m.instance_count=matrices.size()
	for i in matrices.size():m.set_instance_transform(i,matrices[i])
	var n=MultiMeshInstance3D.new()
	n.multimesh=m
	if id=="box":n.material_override=paint(0x1b1b20,8)
	elif id=="fern":
		n.material_override=material("fern_02")
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visibility_range_end=48
	else:
		# Fir C has bark, needle cards, dry limbs and a UV-less trunk.
		for i in [0,2,3]:m.mesh.surface_set_material(i,paint(0x99745c,1))
		m.mesh.surface_set_material(1,material("twig"))
		n.visibility_range_end=79
	add_child(n)

func trees(start,mode=0):
	var trees_in_cell=[]
	var ferns=[]
	for j in 51:
		var s=start+rng.randf()*28
		var side=1 if j%2==0 else -1
		var p=v(path_x(s)+side*rng.randf_range(4.31,29),0,s)
		if mode==1:
			if abs(s-GATE)<6:continue
			p=v(s,0,-6+side*rng.randf_range(10,31))
		if mode==2:p=v(side*rng.randf_range(29,48),0,s)
		if mode==3:p=v(rng.randf_range(-32,32),0,s)
		var size=rng.randf_range(1.13,2.38)
		var scale_tree=Vector3(size*1.29,size*rng.randf_range(1.03,1.43),size*1.29)
		if j%4==0:scale_tree=Vector3(.94,.31+rng.randf()*.36,.94)
		var turn_tree=Basis(Vector3.UP,rng.randf_range(0,TAU))
		trees_in_cell.append(Transform3D(turn_tree*Basis.from_scale(scale_tree),p))
	for j in 131:
		var s=start+rng.randf()*28
		var side=1 if j%2==0 else -1
		var p=v(path_x(s)+side*rng.randf_range(2.42,12),.018,s)
		if mode==1:p=v(s,0,-6+side*rng.randf_range(6.7,14))
		if mode==2 or mode==3:p=v(side*rng.randf_range(29,40),0,s)
		var h=rng.randf_range(1.1,3.54)
		ferns.append(Transform3D(Basis(Vector3.UP,j*2.39).scaled(Vector3.ONE*h),p))
	batch("fern",ferns)
	if mode==0:
		for j in 8:
			var z=start+j*3.5
			var x=path_x(z)+(5.92+1.23*sin(z*1.72))*(1 if j%2==0 else -1)
			var sapling=Vector3(.611,.193+.055*sin(z),.611)
			trees_in_cell.append(Transform3D(Basis(Vector3.UP,z)*Basis.from_scale(sapling),v(x,-.04,z)))
	batch("fir",trees_in_cell)
	if mode==0:
		for j in 6:
			var z=start+4.32*j
			var rock=asset("rock",v(path_x(z)+(3.73+.89*sin(z))*(1 if j%2==0 else -1),.01,z))
			rock.rotation.y=z
			rock.scale=Vector3.ONE*(.53+.31*sin(z*4))

func title_view():
	sky(0x15233c,0x617da8,.024,.33)
	moon.rotation_degrees=Vector3(-26,152,0)
	moon.light_energy=.51
	box(v(0,-.12,19),v(81,.24,75),0x726456,null,15)
	for z in [0,28,56]:trees(z,3)
	var trunks=[]
	for p in [v(-4,0,4),v(5.5,0,5),v(-2,0,9),v(4.5,0,12),v(-8,0,15)]:
		trunks.append(Transform3D(Basis(Vector3.UP,p.z).scaled(Vector3(4.,2.,4.)),p))
	batch("fir",trunks)
	var center=v(1,.03,22)
	flame(center,2.1)
	lake_fire=lamp(center+Vector3.UP*2,FIRE,16,13)
	lake_fire.light_volumetric_fog_energy=4.2
	var smoke=MeshInstance3D.new()
	smoke.mesh=QuadMesh.new()
	smoke.mesh.size=Vector2(12,17)
	smoke.position=center+Vector3.UP*9
	smoke.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var haze=ShaderMaterial.new()
	haze.shader=preload("res://plume.gdshader")
	haze.set_shader_parameter("field",texture_for(2))
	smoke.material_override=haze
	add_child(smoke)

func bush(p):
	bushes.append(p)
	var ferns=[]
	for i in 26:
		var a=i*2.399
		var h=rng.randf_range(1.59,2.84) if sin(a)<-.15 and cos(a)>-.43 else rng.randf_range(3.6,5.3)
		var base=p+v(sin(a)*1.6,0,cos(a)*1.6)
		ferns.append(Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*h),base))
	batch("fern",ferns)

func tower(p):
	var t=group(p)
	t.rotation_degrees.y=23
	for i in [-1,1]:
		for j in [-1,1]:box(v(i*1.62,4.14,j*1.62),v(.21,8.28,.21),WOOD,t,5)
		for j in 2:
			box(v(0,2.1+j*4.08,1.62*i),v(.158,5.19,.137),WOOD,t,5).rotation.z=i*.67
			box(v(1.62*i,2.1+j*4.08,0),v(.158,5.19,.137),WOOD,t,5).rotation.x=i*.67
		box(v(0,9.33,2.48*i),v(5.15,.095,.113),0x6a5548,t,5)
		box(v(2.48*i,9.33,0),v(.105,.095,5.15),0x6a5548,t,5)
		for j in range(-4,5):
			box(v(.62*j,8.81,i*2.48),v(.057,1.08,.063),WOOD,t)
			box(v(i*2.48,8.81,.62*j),v(.057,1.08,.063),WOOD,t)
			if abs(j)>2:continue
			box(v(j*.67,9.94,i*1.78),v(.617,1.15,.043),0x9c6a37 if j in [-1,0] else 0x333643,t,4 if j in [-1,0] else 8)
	box(v(0,8.234,0),v(5.3,.226,5.3),WOOD,t)
	box(v(0,9.56,0),v(3.55,2.57,3.55),0x766551,t,11)
	box(v(0,10.96,0),v(4.46,.288,4.46),0x282630,t,5)
	rod(v(.97,12.12,.54),.048,3.02,DARK,t)
	rod(v(-1.86,8.023,-2.16),.37,.136,0xffdb94,t,4)
	var l=pool(v(-1.86,7.88,-2.16),0xffbd71,16,10.,27,t)
	l.rotation_degrees.x=-114
	l.light_volumetric_fog_energy=16.

func lantern(p):
	box(p-Vector3.UP*1.04,v(.083,1.53,.087),WOOD)
	asset("lantern",p-Vector3.UP*.286).scale=Vector3.ONE*.77
	lamp(p,FIRE,8.5,3.8)

func guard(p):
	var l=SpotLight3D.new()
	add_child(l)
	l.position=p
	l.spot_range=23.
	l.spot_angle=14.
	l.light_energy=5.1
	l.light_volumetric_fog_energy=2.1
	shadows(l)
	if env.volumetric_fog_enabled:
		guards.append(l)
		return l
	l.light_color=col(0xd2dcff)
	ball(Vector3.ZERO,Vector3.ONE*.142,CREAM,l,4)
	var shaft=CylinderMesh.new()
	shaft.top_radius=.042
	shaft.bottom_radius=3.81
	shaft.height=15.5
	var glow=StandardMaterial3D.new()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color=Color(.73,.82,1.,.092)
	glow.cull_mode=BaseMaterial3D.CULL_DISABLED
	var o=MeshInstance3D.new()
	o.mesh=shaft
	o.material_override=glow
	l.add_child(o)
	o.position.z=-7.75
	o.rotation_degrees.x=90
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	guards.append(l)
	return l

func perimeter():
	sky(0x0b1628,0x627598,.021,.22)
	moon.light_energy=.17
	tower(v(GATE+1,0,11))
	box(v(-69,-.11,0),v(240,.22,90),0x554435,null,15)
	box(v(GATE,.009,0),v(7,.017,90),0x45444b,null,7)
	for j in range(-6,1):trees(j*28,1)
	var bars=[]
	for i in range(-163,24):
		if abs(i-GATE)<4:continue
		var gap=abs(i)<=1
		for j in 3:
			var x=i+.333*j-.33
			bars.append(Transform3D(Basis.from_scale(Vector3(.071,1.86 if gap else 3.1,.107)),v(x,2.16 if gap else 1.55,0)))
		for y in [2.85,1.25 if gap else .31]:
			bars.append(Transform3D(Basis.from_scale(Vector3(1,.083,.115)),v(i,y,0)))
		if i%22==0 and not gap:lantern(v(i,1.8,-.25))
	batch("box",bars)
	for i in [-1,1]:
		box(v(GATE+4*i,2,0),v(.83,4,.83),0x665145)
		pool(v(GATE+4*i,3.79,-.87),0xffcc79,10,4.1,48)
		ball(v(GATE+4*i,3.921,-.87),v(.26,.26,.26),CREAM,null,4)
		var gate=group(v(GATE+4*i,0,0))
		gate.rotation_degrees.y=-i*85
		for j in 13:box(v(-i*j*.31,1.77,0),v(.09,3.54,.11),DARK,gate)
		box(v(-i*2,2.9,0),v(4,.117,.12),DARK,gate)
		for j in 6:
			var log_group=group(v(GATE+20+21*j,.65,-14.5-i*.43))
			log_group.rotation_degrees=Vector3(0,j*4,89)
			rod(Vector3.ZERO,1.29,9,0x533228,log_group,1)
			rod(Vector3.UP*4.53,1.124,.024,0x946847,log_group)
	bush(v(GATE+6,0,-5))
	lamp(v(GATE+6,2.4,-5),0xffcc88,5,1.8)
	for i in [-1,1]:lantern(v(i*1.92,1.67,-.31))
	box(v(0,2.16,-.21),v(2.98,.166,.171),0xcf973e).rotation_degrees.z=-12
	for j in 4:cars.append(vehicle(v(GATE,0,-26-16*j),0,true))
	guard(v(GATE-2,2.14,.19))

func grove():
	sky(0x101f34,0x647da3,.016,.236)
	moon.light_energy=.17
	box(v(0,-.116,END/2.-1),v(126,.228,END+18),0x39402d,null,15)
	for z in range(0,int(END),28):trees(z)
	for z in range(0,int(END),4):
		var a=v(path_x(z),0,z)
		var b=v(path_x(z+4),0,z+4)
		var track=box((a+b)*.5,v(4.49,.018,(b-a).length()+.62),0x78523e,null,12)
		track.look_at(b)
		if z%16==0:lantern(a+v(2.15 if z%32==0 else -2.15,1.39,0))
		if z%84==28:
			guard(a+v(3.21,1.88,0)).hide()
			human(a+v(3.21,0,0),-95,"hood")
			bush(a+v(-2.39,0,-6))
	for i in range(-24,25):
		var gap=abs(i)<4
		box(v(i*.4,2.1 if gap else 1.5,-1),v(.073,1.8 if gap else 3,.12),DARK)
	box(v(0,1.23,-1),v(21,.12,.1),DARK)
	box(v(0,2.87,-1),v(21,.13,.1),DARK)
	for i in [-1,1]:lantern(v(i*1.71,1.62,-.85))
	for j in 3:trees(END+j*28,2)
	trees(END+47,3)
	shrine()

func flame(p,size,parent=null):
	var base=group(p,parent)
	for i in 9:
		var a=i*2.4
		var f=MeshInstance3D.new()
		f.mesh=QuadMesh.new()
		base.add_child(f)
		f.scale=Vector3(.92+rng.randf()*.51,1.29+rng.randf()*.997,1)
		f.position=v(.34*sin(a),.426*f.scale.y,.348*cos(a))
		f.rotation.y=a
		f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var shader=ShaderMaterial.new()
		shader.shader=preload("res://fire.gdshader")
		shader.set_shader_parameter("ember",texture_for(2))
		shader.set_shader_parameter("phase",a)
		f.material_override=shader
	base.scale=Vector3.ONE*size
	fires.append(base)
	return base

func shrine():
	var z=END
	box(v(0,-.218,z+23),v(63,.36,30),0x101928,null,2)
	box(v(0,-.11,z+53),v(146,.2,30),0x403529)
	for i in 5:box(v(0,i*.243,z+37+i*.72),v(21-i,.32,6.1),0x665b4c)
	owl=group(v(0,1.121,z+40.5))
	var stone=0x938874
	var moss=0x646649
	cone(Vector3.ZERO,8.88,7.44,.69,.64,stone,owl,3)
	cone(v(0,7,0),6.44,3.12,.73,.81,moss,owl,3)
	for i in [-1,1]:
		cone(v(i*3.13,0,.136),3.62,8.36,.645,1.33,stone,owl,3)
		var ear=group(v(i*1.54,9.12,0),owl)
		ear.rotation_degrees.z=-i*21
		cone(Vector3.ZERO,3.02,3.27,.039,1.21,stone,ear,3)
		ball(v(i*1.265,8.52,-1.835),v(2.42,2.32,1.127),stone,owl,3)
		ball(v(i*1.251,8.51,-2.253),v(1.452,1.456,.622),0x251e19,owl)
		ball(v(i*1.251,8.51,-2.527),v(.501,.533,.205),0x693629,owl,3)
		ball(v(i*1.251,8.51,-2.605),v(.193,.238,.116),0x99512b,owl,4)
		ball(v(i*1.46,9.368,-2.166),v(3.74,.897,1.175),moss,owl,3).rotation_degrees.z=i*23
		for j in 5:cone(v(i*(2.43+.426*j),.01,-1.21),.758,6.76-j*.3,.18,1.5,moss if j%2==0 else stone,owl,3)
	cone(v(0,6.437,-2.44),.122,2.15,13,1.28,stone,owl,3)
	for j in 24:
		var y=rng.randf_range(.34,6.94)
		var x=rng.randf_range(-2.59,2.59)
		var ledge=asset("rock",v(x,y,-2.62+y*.107+x*x*.105),owl)
		ledge.scale=Vector3(rng.randf_range(.55,1.08),.637,.46)
		ledge.rotation.y=rng.randf()*TAU
	for i in [-1,1]:
		for j in 8:
			var boulder=asset("rock",v(i*rng.randf_range(9.,23.),0,z+rng.randf_range(35.,44.)))
			boulder.scale=Vector3.ONE*rng.randf_range(1.44,4.27)
			boulder.rotation.y=rng.randf()*TAU
	flame(v(0,1.21,z+35.89),2.15)
	lake_fire=shadows(lamp(v(0,4,z+34),0xff7834,21,12.4))
	lake_fire.light_volumetric_fog_energy=2.57
	lamp(v(0,9,z+34),0xffae6a,18,8.9)
	for i in [-1,1]:
		for j in 8:human(v(i*(3.46+j*1.34),.34,z+35+rng.randf()),-i*17,"hood")
		for j in 9:
			var figure=human(v(i*(1.94+(j%4)*1.45),0,z+2.7+floor(j/4.)*1.62),180+i*8,"hood")
			if i==1 and j==0:witness=figure
		for j in 3:
			var p=v(i*[1.94,7,9][j],1.81,z+[0,6,34][j])
			rod(p-Vector3.UP*.91,.103,1.87,WOOD)
			flame(p,.393)
			if j==0:shadows(lamp(p,FIRE,9,2.26))
			else:lamp(p,FIRE,9,3.8)
	friend=human(v(-.994,0,z+.855),180,"white")
	for x in [-4,-6]:carry.append(human(v(x,0,z+6),180,"hood"))
	raft=group(v(-5,.78,z+6))
	for j in range(-3,4):box(v(.24*j,.082,0),v(.237,.17,3.57),WOOD,raft)
	box(v(0,.43,0),v(1.114,.593,2.32),0x8c5634,raft)
	box(v(0,.762,0),v(1.228,.12,2.461),0xca9353,raft)
	var effigy=human(v(0,.84,0),16,"hood",raft)
	effigy.scale=Vector3.ONE*.89
	offering=flame(v(0,.83,0),1.42,raft)
	lamp(v(0,1,0),FIRE,12,6,offering)
	lamp(v(-2.87,2.34,z+4.41),0xff8e45,7,2.17)
	shadows(lamp(v(1.92,1.46,z+2.64),0xff8a37,4.9,3.47))
	offering.hide()

func animate(t,dt):
	if friend:
		cast.idle(friend,t)
	for f in fires:
		f.scale.y=f.scale.x*(.97+.11*sin(t*13+f.position.z)+.094*sin(t*21+f.position.x))
		f.rotate_y(dt*.6)
	if lake_fire:lake_fire.light_energy=13.+1.36*sin(t*8.15)+.37*sin(t*21.6)
