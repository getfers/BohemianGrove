extends "res://rooms.gd"
const END=420.0
const GATE=-138.0

func path_x(z):
	return 0. if z<=0 or z>=END else 8*sin(z*PI/42)+3*sin(z*PI/21)

func batch(geometry,c,kind,matrices):
	if matrices.is_empty():return
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=geo(geometry)
	m.instance_count=matrices.size()
	for i in matrices.size():m.set_instance_transform(i,matrices[i])
	var n=MultiMeshInstance3D.new()
	n.multimesh=m
	n.material_override=paint(c,kind)
	if kind==0:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func trees(start,mode=0):
	var trunks=[]
	var roots=[]
	var cover=[]
	var leaves=[]
	for j in 66:
		var s=start+rng.randf()*28
		var side=1 if j%2==0 else -1
		var p=v(path_x(s)+side*rng.randf_range(5.1,34),0,s)
		if mode==1:
			if abs(s-GATE)<6:continue
			p=v(s,0,-6+side*rng.randf_range(10,31))
		if mode==2:p=v(side*rng.randf_range(29,48),0,s)
		if mode==3:p=v(rng.randf_range(-32,32),0,s)
		var w=rng.randf_range(1.46,3.54)
		var h=rng.randf_range(36,74)
		trunks.append(Transform3D(Basis.from_scale(Vector3(w,h,w)),p+Vector3.UP*h*.499))
		roots.append(Transform3D(Basis.from_scale(Vector3(w*1.52,4,w*1.44)),p+Vector3.UP*1.92))
		for q in 2:
			var size=rng.randf_range(3.,7.)
			cover.append(Transform3D(Basis.from_scale(Vector3(size,3.8,size)),p+Vector3.UP*rng.randf_range(10.,23.)))
	for j in 166:
		var s=start+rng.randf()*28
		var side=1 if j%2==0 else -1
		var p=v(path_x(s)+side*rng.randf_range(2.42,12),.068,s)
		if mode==1:p=v(s,0,-6+side*rng.randf_range(6.7,14))
		if mode==2 or mode==3:p=v(side*rng.randf_range(29,40),0,s)
		var h=rng.randf_range(.33,1.27)
		for a in 7:
			var rot=Basis(Vector3.UP,a*2.39)*Basis(Vector3.RIGHT,rng.randf_range(.22,1.21))
			leaves.append(Transform3D(rot*Basis.from_scale(Vector3(.21,h,.083)),p+rot.y*h*.421))
		if j==82:
			batch(.025,0x345339,0,leaves)
			leaves=[]
	batch(.04,0x51673c,0,leaves)
	batch(.48,0x773e2c,1,trunks)
	batch(.582,0x633924,1,roots)
	batch(.34,0x28422b,0,cover)

func bush(p):
	bushes.append(p)
	for i in 16:
		var a=i*2.399
		var h=rng.randf_range(.46,.79) if sin(a)<-.15 and cos(a)>-.43 else rng.randf_range(.98,1.39)
		cone(p+v(sin(a)*1.6,0,cos(a)*1.6),1.11,h,.096,.85,0x466438 if i%2==0 else 0x254930)
		for j in 3:
			var leaf=cone(p+v(sin(a)*1.58,0,cos(a)*1.58),.22,h*1.14,.026,.26,0x506736)
			leaf.rotation_degrees=Vector3(26*cos(j+a),a*57.,34*sin(j+a))

func lantern(p):
	box(p-Vector3.UP*.876,v(.076,1.77,.079),WOOD)
	box(p,v(.207,.343,.196),0xffb54a,null,4)
	box(p+Vector3.UP*.19,v(.245,.061,.245),DARK)
	lamp(p,FIRE,7.5,2.1)

func guard(p):
	var l=SpotLight3D.new()
	add_child(l)
	l.position=p
	l.spot_range=23.
	l.spot_angle=14.
	l.light_energy=6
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
	sky(0x182130,0x8797bc,.032,.48)
	box(v(-69,-.11,0),v(240,.22,90),0x554435)
	box(v(GATE,.009,0),v(7,.017,90),0x45444b)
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
	batch("box",0x1b1b20,0,bars)
	for i in [-1,1]:
		box(v(GATE+4*i,2,0),v(.83,4,.83),0x665145)
		lamp(v(GATE+4*i,3.5,-.87),0xffcc79,10,2.3)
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
	sky(0x152338,0x94a6cb,.022,.42)
	box(v(0,-.116,END/2.-1),v(126,.228,END+18),0x31402b)
	for z in range(0,int(END),28):trees(z)
	for z in range(0,int(END),4):
		var a=v(path_x(z),0,z)
		var b=v(path_x(z+4),0,z+4)
		var track=box((a+b)*.5,v(4.49,.018,(b-a).length()+.62),0x78523e)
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
	for i in 10:
		var a=i*2.4
		var f=cone(v(.38*sin(a),0,.38*cos(a)),.63,rng.randf_range(.81,1.89),.016,1,FIRE if i%2==0 else 0xffe083,base,4)
		f.rotation_degrees=Vector3(11*sin(a),0,17*cos(a))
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
		ball(v(i*1.251,8.51,-2.527),v(.649,.669,.205),0xdb9449,owl,4)
		box(v(i*1.46,9.368,-2.166),v(3.52,.572,.924),moss,owl,3).rotation_degrees.z=i*23
		for j in 5:cone(v(i*(2.43+.426*j),.01,-1.21),.758,6.76-j*.3,.18,1.5,moss if j%2==0 else stone,owl,3)
	cone(v(0,6.437,-2.44),.122,2.15,13,1.28,stone,owl,3)
	for j in 51:
		var y=rng.randf_range(1.1,6.94)
		var x=rng.randf_range(-2.27,2.27)
		ball(v(x,y,-2.75+y*.11+x*x*.105),v(rng.randf_range(.3,1.28),.652,.427),moss if j%4==0 else stone,owl,3)
	flame(v(0,1.21,z+35.89),2.15)
	lake_fire=lamp(v(0,4,z+34),0xff7834,21,7.6)
	lamp(v(0,9,z+34),0xffae6a,18,4.6)
	for i in [-1,1]:
		for j in 8:human(v(i*(3.46+j*1.34),.34,z+35+rng.randf()),-i*17,"hood")
		for j in 9:
			var figure=human(v(i*(1.94+(j%4)*1.45),0,z+2.7+floor(j/4.)*1.62),180+i*8,"hood")
			if i==1 and j==0:witness=figure
		for j in 3:
			var p=v(i*[1.94,7,9][j],1.81,z+[0,6,34][j])
			rod(p-Vector3.UP*.91,.103,1.87,WOOD)
			flame(p,.393)
			lamp(p,FIRE,9,2.3)
	friend=human(v(-.994,0,z+.855),180,"white")
	for x in [-4,-6]:carry.append(human(v(x,0,z+6),180,"hood"))
	raft=group(v(-5,.78,z+6))
	for j in range(-3,4):box(v(.24*j,.082,0),v(.237,.17,3.57),WOOD,raft)
	box(v(0,.43,0),v(1.114,.593,2.32),0x8c5634,raft)
	box(v(0,.762,0),v(1.228,.12,2.461),0xca9353,raft)
	offering=flame(v(0,.83,0),.97,raft)
	lamp(v(0,1,0),FIRE,12,3,offering)
	offering.hide()

func animate(t,dt):
	if friend and friend.has_node("Head"):
		friend.get_node("Head").rotation_degrees=Vector3(2*sin(t*1.9),4*sin(t*.71),2*cos(t*.62))
	for f in fires:
		f.scale.y=f.scale.x*(.97+.11*sin(t*13+f.position.z)+.094*sin(t*21+f.position.x))
		f.rotate_y(dt*.6)
	if lake_fire:lake_fire.light_energy=7.6+.66*sin(t*8.15)+.37*sin(t*21.6)
