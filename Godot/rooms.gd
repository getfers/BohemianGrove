extends "res://props.gd"

func booth(x,z):
	var t=group(v(x,0,z))
	asset("wooden_table_02",Vector3.ZERO,t).scale=Vector3(2.12,.965,1.871)
	for i in [-1,1]:
		box(v(0,.257,1.01*i),v(2.45,.49,.64),RED,t)
		box(v(0,.65,1.34*i),v(2.45,1.26,.17),RED,t)
		box(v(0,1.186,1.34*i),v(2.47,.045,.19),CREAM,t)
		for j in range(-4,5):box(v(.254*j,.884,1.245*i),v(.018,.62,.022),0x571e1a,t)
	rod(v(-.881,.909,0),.107,.28,RED,t)
	cone(v(-.881,1.039,0),.112,.105,.17,1,CREAM,t)
	box(v(-1.01,.883,0),v(.142,.217,.198),0xb2a082,t)
	for i in 2:
		rod(v(-.728,.841,.11*i),.071,.127,CREAM if i==0 else DARK,t)
		rod(v(-.728,.914,.11*i),.073,.028,0x948f88,t)
	rod(v(0,2.77,0),.023,.97,DARK,t)
	cone(v(0,2.219,0),.682,.21,.25,1,0x547468,t)
	rod(v(0,2.208,0),.666,.032,0xffdb94,t,4)
	lamp(v(0,2.066,0),0xffcf89,3.8,.32,t)
	pool(v(0,2.15,0),0xffd49a,4.5,1.27,49,t)
	for j in 3:
		rod(v(-.881,.89+.07*j,0),.108,.02,CREAM,t)
	for i in [-1,1]:
		rod(v(.931,.818,.079*i),.111,.092,0x42322b,t,8)
		rod(v(.931,.937,.079*i),.102,.157,RED if i<0 else 0xd99829,t,9)
		cone(v(.931,1.015,.079*i),.086,.072,.235,1,CREAM,t)

func diner(outro=false):
	sky(0x382820,0xc0a284,.007,.145)
	moon.light_energy=.016
	box(v(2,3.28,1),v(15,.16,15),0x916742)
	for x in range(-3,9):
		for z in range(-5,9):
			box(v(x,-.06,z),v(1,.119,1),CREAM if (x+z)%2==0 else 0x262525)
	box(v(2,1.6,7),v(15,3.4,.12),WOOD)
	box(v(-1.34,1.6,1),v(.1,3.4,15),0x172b3e)
	for j in range(-2,3):
		box(v(-1.266,1.6,2.65*j),v(.11,3.4,.144),WOOD)
		box(v(-1.255,1.98,2.65*j+1),v(.07,.036,1.63),0xff4b29,null,4)
	box(v(-1.22,.5,1),v(.14,1,15),WOOD)
	for j in 17:
		box(v(-1.18,2.936-.051*j,1),v(.067,.016,14),0x6e6454).rotation.z=.56
	for x in [-.63,3.52,5.48]:
		box(v(x,2.215,6.724),v(.026,1.2,.025),0xb6b8ad)
		box(v(x,2.825,6.724),v(1.81,.033,.05),0xb6b8ad)
		pool(v(x,3.03,5.62),0xffc97d,3.9,1.45,51)
	for i in 4:
		box(v(.88*i,1.284,5.61),v(.568,.052,.425),0x503e2b)
		for j in 5:rod(v(.88*i,1.32+.027*j,5.6),.301,.023,CREAM)
	box(v(2.27,2.66,6.26),v(.92,.378,.15),0x195636,null,4)
	words("EXIT",v(2.27,2.66,6.172),.62,CREAM)
	for i in 8:
		box(v(5.85,1.3,.57*i),v(.21,2.61,.53),0x8c7661,null,8)
		rod(v(5.706,1.21,.57*i+.17),.03,.22,0xa7a29a)
	if not outro:
		for j in range(-1,2):booth(0,3.08*j)
	booth(3.47,3.08)
	box(v(4,1.21,5.63),v(10,.093,.87),CREAM)
	box(v(4,.59,5.63),v(10,1.18,.61),RED)
	box(v(6.12,1.62,0),v(.18,3.3,12),WOOD)
	for j in 7:
		asset("stool",v(.8*j,0,4.83)).scale=Vector3.ONE*1.123
		box(v(.81*j,2.2,6.85),v(.756,1,.072),0x282525)
		words(labels["board"+str(j)],v(.81*j,2.29,6.79),.527,CREAM)
		words("$ "+str(j+2)+".99",v(.81*j,2.04,6.79),.396,0xf5ab71)
	for j in 6:
		box(v(j*1.27-1.11,3.105,2),v(.135,.18,12),0x5c3c2b)
	lamp(v(2.1,2.4,5.45),0xffd484,6,.83)
	human(v(1.59,0,6.24),155,"leo")
	human(v(3.41,-.41,4),12)
	if outro:
		box(v(0,1.52,1.5),v(3.1,1.834,.11),WOOD)
		for j in range(-3,4):
			box(v(.36*j,1.467+(j%3)*.125,1.429),v(.332,.58,.01),CREAM if j%2==0 else 0xe9a94c).rotation_degrees.z=j*7
		flyer(v(0,1.5,1.396))
		return
	friend=human(v(0,-.344,.989))
	friend.rotation_degrees.y=3
	shadows(lamp(v(.818,1.63,.628),0xffdcaf,2.41,.73))
	rod(v(0,.789,.38),.44,.038,CREAM)
	rod(v(0,.849,.38),.341,.091,0xd78b3e)
	var stack=item("bite",group(v(-.08,.79,-.374)),Vector3.UP*.12)
	rod(Vector3.ZERO,.492,.031,CREAM,stack)
	for j in 3:
		var cake=group(v(0,.041+.043*j,0),stack)
		rod(Vector3.ZERO,.369,.044,0xe29b52,cake)
		rod(v(0,.023,0),.316,.007,0x9a4517,cake)
		box(v(.013,.036,0),v(.066,.019,.058),0xffde86,cake)
		plates.append(cake)
	var mug=item("sip",group(v(.338,.775,-.359)),Vector3.UP*.12)
	asset("mug",Vector3.ZERO,mug).scale=Vector3.ONE*1.39
	coffee=rod(v(-.028,.154,0),.138,.006,0x331906,mug)
	box(v(-.375,.784,-.377),v(.024,.018,.329),0x9d8c79)
	for i in 4:box(v(-.401+.015*i,.783,-.187),v(.009,.013,.072),0x9d8c79)
	box(v(.449,.782,.236),v(.163,.022,.28),DARK).rotation_degrees.y=16
	box(v(.449,.794,.236),v(.146,.008,.224),0x517591,null,4).rotation_degrees.y=16

func house(late):
	sky(0x0b1322 if late else 0x57383c,0x526088 if late else 0xbb9987,.017,.19 if late else .47)
	moon.light_energy=.15 if late else .28
	box(v(0,-.1,2),v(12,.2,16),WOOD)
	box(v(0,2.89,-2),v(12,.22,8),0x915c3a)
	box(v(-1.69,2.94,6),v(8.52,.17,8.15),0x544943)
	box(v(0,6.2,-2),v(12,.124,8),0x90725d)
	box(v(0,3,-6),v(12,6.4,.18),0x937456)
	for i in [-1,1]:
		box(v(6*i,3,2),v(.17,6.4,16),0x876651)
		box(v(3.47*i,1.5,10),v(5.05,3,.17),0x806950)
		box(v(2.52*i,4.63,2),v(.14,3.2,.17),WOOD)
		box(v(2.323*i,4.71,1.894),v(.32,2.37,.177),0x673740)
	box(v(-4.3,4.57,2),v(3.4,3.14,.16),0x95745a)
	box(v(-.06,3.44,2),v(5.18,.88,.24),WOOD)
	box(v(0,5.88,2),v(5.18,.67,.23),WOOD)
	if late:item("window",group(v(0,4.42,1.964)))
	for j in 18:
		var h=(18-j)/6.
		box(v(4.32,h*.5,2.15+.3*j),v(3.36,h,.303),WOOD if j%2==0 else 0x865938)
		box(v(4.32,h+.003,2.28+.3*j),v(3.36,.018,.033),0xd7b67c)
	box(v(2.625,1.85,4.64),v(.115,3.7,5.45),WOOD)
	door=group(v(-.968,0,9.93))
	item("open" if late else "out",box(v(.968,1.41,0),v(1.929,2.82,.108),0x56352a,door))
	ball(v(1.67,1.26,-.103),Vector3.ONE*.157,0xd3a153,door)
	for j in 3:box(v(.97,.53+j*.88,-.064),v(1.31,.68,.028),WOOD,door)
	shadows(lamp(v(1,2.4,8),0xffae68,7,.81 if late else 1.5))
	box(v(0,2.94,11.316),v(5.22,.197,2.77),0x66412a,null,5)
	rod(v(.75,2.78,10.81),.162,.19,CREAM,null,4)
	pool(v(.75,2.66,10.81),0xffc775,6,4.2,57).rotation_degrees.x=-68
	for i in [-1,1]:
		box(v(1.984*i,1.43,12.42),v(.183,2.87,.183),0x968574,null,5)
		box(v(i*1.964,.86,11.181),v(.146,.119,2.58),0x826856,null,5)
		for j in 10:rod(v(1.96*i,.43,10.16+j*.242),.051,.863,0x867257)
	box(v(0,-.013,11.4),v(4.29,.115,2.8),0x75563a,null,5)
	lamp(v(4.2,4,3),0xfccb83,7,1.16)
	lamp(v(-2,5.41,-1.44),0xffbb75,7,.62 if late else 1.65)
	box(v(-3.55,3.4,-3.36),v(3.44,.8,1.1),0x4c4944)
	box(v(-3.55,3.81,-3.88),v(3.44,1.16,.19),0x79604c)
	for j in 3:box(v(-4.6+j*1.05,3.85,-3.45),v(.958,.226,.92),0x7d6855)
	for i in [-1,1]:
		asset("wooden_table_02",v(-2.87+1.174*i,3,.53)).scale=Vector3(2.06,1.086,1.588)
	box(v(.2,3.008,-2.05),v(3.08,.013,2.46),0x6a2a27)
	for j in 6:box(v(.2,3.018,-3.13+j*.42),v(3.08,.006,.045),0xb37653)
	rod(v(-5.09,4.13,.77),.045,.58,DARK)
	cone(v(-5.09,4.34,.77),.55,.307,.52,1,0xffdd97,null,4)
	lamp(v(-4.55,4.36,.35),0xffbe6e,3.7,1.07)
	friend=human(v(2.06,3,-1.59),-50)
	var receiver=item("receiver",asset("receiver",v(-4.24,3.988,.44)),Vector3.UP*.1)
	receiver.scale=Vector3.ONE*2.35
	receiver.rotation_degrees=Vector3(-90,-12,0)
	if not late:
		for j in 3:
			var page=item(["map","letter","print"][j],group(v(-3.24+.733*j,3.882,.46)))
			box(Vector3.ZERO,v(.612,.032,.697),CREAM,page)
			if j==2:
				var picture=Sprite3D.new()
				page.add_child(picture)
				picture.texture=preload("res://library/shore.png")
				picture.rotation_degrees.x=-90
				picture.pixel_size=.00055
				picture.position=v(0,.025,0)
				picture.modulate=Color("aba49a")
			for n in (0 if j==2 else 9):
				box(v(.097*sin(n*.83) if j==0 else .015*sin(n),.019,-.223+n*.049),v(.077 if j==0 else .39+.061*sin(n),.002,.013),RED if j==0 else DARK,page).rotation.y=-.8*cos(n*.83) if j==0 else 0.
			var heading=words(["MONTE RIO   /   1989","THE GROVE   •   STAFF","PLATE No. 04"][j],v(0,.026,.267),.485,DARK,page)
			heading.rotation_degrees.x=-90
			page.rotation_degrees.y=[-7,3,9][j]
		var torch=item("lamp",asset("lamp",v(-.902,3.867,.436)),Vector3.UP*.08)
		torch.scale=Vector3.ONE*1.65
		var cloth=item("cloth",asset("cowl",v(-3.53,4.019,-3.36)),Vector3.UP*.15)
		cloth.scale=Vector3(.644,.32,.61)
		cloth.find_children("*","MeshInstance3D")[0].material_override=cast.cloth()
	else:
		box(v(1.34,3.224,-2.77),v(.763,.421,.51),0x261e28)
	street(late)

func facade(x,tint):
	var house_front=group(v(x,0,25.22))
	box(v(0,2.93,3.8),v(7.46,5.86,7.6),tint,house_front,11)
	box(v(0,2.823,-.134),v(7.87,.212,.43),0xac9673,house_front,5)
	box(v(0,5.85,3.7),v(7.95,.162,8.52),0x6a6158,house_front,5)
	box(v(0,6.591,1.81),v(8.176,.192,4.876),0x353039,house_front,3).rotation.x=.32
	box(v(2.51,6.17,2.1),v(.643,2.03,.921),0x59372a,house_front,3)
	box(v(0,1.219,-.087),v(1.283,2.44,.19),0x392020,house_front,5)
	box(v(0,1.781,-.195),v(.698,.786,.021),0x9a7743,house_front,4)
	for i in [-2.46,0.,2.46]:
		for y in [1.71,4.366]:
			if y<2 and i==0:continue
			box(v(i,y,-.082),v(1.31,1.739,.132),0x897563,house_front,5)
			var on=abs(sin(x+y+i*5.61))>.62
			box(v(i,y,-.16),v(1.131,1.546,.036),[0x956842,0xe3b777,0xc0a276][int(abs(x+y+i))%3] if on else 0x21222f,house_front,4 if on else 8)
			box(v(i,y,-.199),v(.065,1.59,.061),0x403328,house_front,5)
			for k in [-1,0,1]:box(v(i,y+k*.371,-.199),v(1.16,.045,.055),0x544334,house_front,5)
			box(v(i,y-.87,-.165),v(1.43,.123,.269),0x887863,house_front,5)
	box(v(0,2.762,-.99),v(7.71,.126,2.319),0x514539,house_front,5).rotation.x=.103
	box(v(0,.141,-1.),v(7.44,.296,2.15),0x544942,house_front,3)
	for i in [-1,1]:
		for u in [1.17,3.539]:box(v(u*i,1.45,-1.84),v(.18,2.61,.18),0x9b896f,house_front,5)
		for y in [.439,1.14]:box(v(i*2.35,y,-1.84),v(2.38,.093,.132),0xa08a69,house_front,5)
		for j in 10:box(v(i*(1.29+.219*j),.791,-1.84),v(.063,.712,.078),0x807157,house_front,5)
	rod(v(.711,2.461,-1.107),.168,.242,0xffd18a,house_front,4)
	if abs(x)<10:pool(v(.711,2.298,-1.107),0xffbd66,5.3,3.7,51,house_front)

var headlights=[]
func street(parked,commercial=false):
	box(v(0,-.11,23),v(97,.19,26),0x3f4939,null,15)
	box(v(0,.01,17),v(97,.033,8.48),0x37353b,null,7)
	for j in range(-10,11):
		box(v(j*2.254,.038,22.07),v(2.24,.137,1.746),0x746e64,null,3)
	for j in range(-4,5):
		box(v(j*5,.032,17),v(2.91,.009,.124),0x978050)
		if abs(j)<=2 and (not commercial or j not in [0,1]):facade(j*8,0x897969 if j%2==0 else 0x6f6a63)
		rod(v(j*9+4,4.4,21.64),.25,8.8,WOOD,null,1)
		box(v(j*9+4,8,21.64),v(.15,.14,2.1),WOOD)
		for k in [-1,0,1]:box(v(j*9,8.09,21.64+k*.78),v(9,.023,.023),DARK)
		if abs(j)<2:
			asset("street_lamp_01",v(j*9+4,0,21.14)).scale=Vector3.ONE*1.41
			pool(v(j*9+4,4.93,20.72),0xffcb89,13,6.4,53).rotation_degrees.x=-108
	lamp(v(2.5,3.59,17.33),0xffce88,10,1.4)
	if parked:
		sedan=vehicle(v(0,0,19),-90,false)
		for side in [-1,1]:
			var glow=lamp(v(-2.01,.71,19+side*.61),0xffe6bc,4.7,0.)
			glow.light_volumetric_fog_energy=.86
			headlights.append(glow)

func flyer(p):
	var f=group(p)
	box(Vector3.ZERO,v(.88,1.16,.013),CREAM,f,4)
	words(labels.missing,v(0,.436,-.017),.681,RED,f)
	words(labels.names,v(0,-.278,-.023),.749,DARK,f)
	words(labels.last,v(0,-.437,-.024),.737,DARK,f)
	for i in [-1,1]:
		var picture=Sprite3D.new()
		f.add_child(picture)
		picture.texture=load(LIB+("leo.png" if i<0 else "marcus.png"))
		picture.position=v(i*.19,.061,-.026)
		picture.pixel_size=.002
		picture.modulate=Color("dfd0b1")
		picture.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	ball(v(0,.548,-.021),Vector3.ONE*.047,RED,f)

func storefront():
	var t=group(v(4.,.106,23.46))
	box(v(0,.034,2.5),v(15.7,.1,5.2),0x726552,t,13)
	box(v(0,1.54,5.1),v(15.7,3.2,.25),0x864630,t,11)
	box(v(0,3.041,2.),v(16.1,.171,6.45),0x71352c,t,8)
	box(v(0,3.875,.12),v(15.84,1.71,.56),0x54211d,t,8)
	box(v(0,3.894,-.189),v(15.46,1.403,.132),0xaa1834,t,4)
	words("L A S T    R E F I L L",v(0,3.935,-.282),10.57,0xffeee0,t)
	for i in [-1,1]:
		words("24 H",v(i*6.395,3.89,-.281),1.376,CREAM,t)
		box(v(i*7.639,1.55,2.45),v(.32,3.25,5.1),0x514032,t,11)
		box(v(i*4.29,.361,0),v(6.76,.625,.22),0x73402f,t,11)
		box(v(i*4.29,.701,0),v(6.8,.097,.319),0xc9ae92,t,8)
		lamp(v(i*4,3.568,-.717),0xff294b,8,2.1,t)
		pool(v(i*3.76,2.86,-.68),0xffce97,6,2.81,58,t)
		for j in 3:
			var x=i*(2.1+j*2.114)
			box(v(x,1.015,2.7),v(1.957,.082,.94),CREAM,t)
			rod(v(x,.5,2.7),.136,1.,DARK,t)
			cone(v(x,2.241,2.7),.571,.243,.355,1,0x893627,t)
			rod(v(x,2.229,2.7),.57,.026,CREAM,t,4)
			rod(v(x,2.75,2.7),.034,.627,DARK,t)
			box(v(x,1.94,4.9),v(1.48,.93,.091),0x271f1a,t)
			words(labels["board"+str(j+2)],v(x,1.971,4.836),.983,CREAM,t)
			lamp(v(x,2.116,2.7),0xffcd85,4,1.1,t)
		for j in 4:
			box(v(i*(.91+j*2.182),1.521,.016),v(.111,2.842,.127),0x393033,t,8)
			box(v(i*(1.021+j*2.164),.706,2.7),v(.226,1.35,1.42),RED,t)
		box(v(.133*i,1.274,-.123),v(.046,.624,.086),0xa7a29a,t)
	box(v(0,1.55,0),v(.119,3,.118),DARK,t)
	box(v(0,2.486,0),v(15.4,.109,.137),0x553532,t)
	box(v(0,2.68,-.082),v(1.183,.342,.075),0x343032,t)
	words("OPEN",v(0,2.68,-.131),.87,0xffc395,t)
	vehicle(v(10.47,.025,19.1),-67,false)

func outside():
	sky(0x111c2c,0x7382ac,.018,.28)
	street(false,true)
	storefront()
	for j in range(-3,4):flyer(v(j*9+4,1.66,20.91))
	lamp(v(4,2,20.38),CREAM,3,1.1)
