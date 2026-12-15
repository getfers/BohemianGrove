extends "res://props.gd"

func booth(x,z):
	var t=group(v(x,0,z))
	box(v(0,.728,0),v(2.42,.085,1.32),0xe9c291,t)
	box(v(0,.67,0),v(2.437,.039,1.335),0xb6b8ad,t)
	rod(v(0,.35,0),.19,.7,DARK,t)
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
	lamp(v(0,2.066,0),0xffcf89,4.2,1.34,t)

func diner(outro=false):
	sky(0x392730,0xc0a284,.021,.64)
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
	if not outro:
		for j in range(-1,2):booth(0,3.08*j)
	booth(3.47,3.08)
	box(v(4,1.21,5.63),v(10,.093,.87),CREAM)
	box(v(4,.59,5.63),v(10,1.18,.61),RED)
	box(v(6.12,1.62,0),v(.18,3.3,12),WOOD)
	for j in 7:
		rod(v(.8*j,.392,4.83),.105,.781,0xa59575)
		rod(v(.8*j,.812,4.83),.46,.158,RED)
		box(v(.81*j,2.2,6.85),v(.756,1,.072),0x282525)
		words(labels["board"+str(j)],v(.81*j,2.29,6.79),.527,CREAM)
		words("$ "+str(j+2)+".99",v(.81*j,2.04,6.79),.396,0xf5ab71)
	for j in 6:
		box(v(j*1.27-1.11,3.105,2),v(.135,.18,12),0x5c3c2b)
	lamp(v(2.1,2.4,5.45),0xffd484,6,2)
	human(v(1.59,0,6.24),155,"leo")
	human(v(3.41,-.41,4),12)
	if outro:
		box(v(0,1.52,1.5),v(3.1,1.834,.11),WOOD)
		for j in range(-3,4):
			box(v(.36*j,1.467+(j%3)*.125,1.429),v(.332,.58,.01),CREAM if j%2==0 else 0xe9a94c).rotation_degrees.z=j*7
		flyer(v(0,1.5,1.396))
		return
	friend=human(v(0,-.344,.989))
	for i in [-1,1]:friend.get_node("Sleeve"+str(i)).rotation_degrees.x=-71
	lamp(v(.56,1.535,.12),0xffdbaa,1.96,.51)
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
	rod(v(0,.039,0),.187,.074,CREAM,mug)
	for j in 16:
		var a=j*PI/8
		box(v(.09*sin(a),.106,.09*cos(a)),v(.039,.181,.012),CREAM,mug).rotation.y=-a
	ball(v(.119,.106,0),v(.114,.1,.036),CREAM,mug)
	coffee=rod(v(0,.177,0),.174,.009,0x341e11,mug)
	box(v(-.375,.784,-.377),v(.024,.018,.329),0x9d8c79)
	for i in 4:box(v(-.401+.015*i,.783,-.187),v(.009,.013,.072),0x9d8c79)
	box(v(.449,.782,.236),v(.163,.022,.28),DARK).rotation_degrees.y=16
	box(v(.449,.794,.236),v(.146,.008,.224),0x517591,null,4).rotation_degrees.y=16

func house(late):
	sky(0x131e30 if late else 0x57383c,0x7584a4 if late else 0xbb9987,.018,.55)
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
	lamp(v(1,2.4,8),0xffae68,7,1.5)
	lamp(v(4.2,4,3),0xfccb83,7,1.16)
	lamp(v(-2,5.41,-1.44),0xffbb75,7,.62 if late else 1.65)
	box(v(-3.55,3.4,-3.36),v(3.44,.8,1.1),0x4c4944)
	box(v(-3.55,3.81,-3.88),v(3.44,1.16,.19),0x79604c)
	for j in 3:box(v(-4.6+j*1.05,3.85,-3.45),v(.958,.226,.92),0x7d6855)
	box(v(-2.87,3.424,.53),v(4.66,.848,1.05),WOOD)
	box(v(-2.87,3.835,.53),v(4.77,.046,1.11),0x845d43)
	box(v(.2,3.008,-2.05),v(3.08,.013,2.46),0x6a2a27)
	for j in 6:box(v(.2,3.018,-3.13+j*.42),v(3.08,.006,.045),0xb37653)
	rod(v(-5.09,4.13,.77),.045,.58,DARK)
	cone(v(-5.09,4.34,.77),.55,.307,.52,1,0xffdd97,null,4)
	lamp(v(-4.55,4.36,.35),0xffbe6e,3.7,1.07)
	friend=human(v(2.06,3,-1.59),-50)
	if not late:
		for j in 3:
			var page=item(["map","letter","print"][j],group(v(-3.24+.733*j,3.882,.46)))
			box(Vector3.ZERO,v(.612,.032,.697),CREAM,page)
			for n in 6:
				box(v(.02*sin(n),.019,-.223+n*.085),v(.469 if j==2 else .28+.04*n,.005,.083 if j==2 else .022),RED if j==0 else DARK,page).rotation.y=.38*sin(n) if j==0 else 0.
		var torch=item("lamp",group(v(-.902,3.954,.436)))
		box(Vector3.ZERO,v(.174,.169,.525),DARK,torch)
		rod(v(0,0,-.245),.222,.143,0xeac362,torch).rotation_degrees.x=90
		var cloth=item("cloth",group(v(-4.302,4.037,.501)))
		box(Vector3.ZERO,v(1.007,.339,.766),0x24202a,cloth)
		box(v(0,.174,0),v(.079,.021,.765),0xa07d50,cloth)
	else:
		box(v(1.34,3.224,-2.77),v(.763,.421,.51),0x261e28)
	street(late)

func street(parked):
	box(v(0,-.11,23),v(97,.19,26),0x3f4939)
	box(v(0,.01,17),v(97,.033,8.48),0x292a30)
	for j in range(-4,5):
		box(v(j*5,.042,17),v(2.91,.02,.145),0x9e894a)
		box(v(j*8,2.16,29),v(6.92,4.32,7.56),0x5b4b42 if j%2==0 else 0x545365)
		for i in [-1,0,1]:box(v(j*8+i*2,2.5,25.17),v(1.15,1.61,.07),0x866336 if i==0 else 0x292334,null,4 if i==0 else 0)
		rod(v(j*9+4,4.4,21.64),.365,8.8,WOOD)
		box(v(j*9+4,8,21.64),v(.15,.14,2.1),WOOD)
		box(v(j*9,8.09,20.86),v(9,.04,.04),DARK)
	lamp(v(4,5.4,19),0xffce88,14,2.82)
	if parked:sedan=vehicle(v(0,0,19),-90,false)

func flyer(p):
	var f=group(p)
	box(Vector3.ZERO,v(.88,1.16,.013),CREAM,f,4)
	words(labels.missing,v(0,.436,-.017),.681,RED,f)
	words(labels.names,v(0,-.278,-.023),.749,DARK,f)
	words(labels.last,v(0,-.437,-.024),.737,DARK,f)
	for i in [-1,1]:
		box(v(i*.19,.061,-.024),v(.335,.435,.01),0x544e45,f,4)
		var portrait=human(v(i*.19,-.803,-.065),-9*i,"leo" if i<0 else "marcus",f)
		portrait.scale=Vector3.ONE*.54
		for node in portrait.get_children():
			if node.position.y<1.38:node.hide()
	ball(v(0,.548,-.021),Vector3.ONE*.047,RED,f)

func outside():
	sky(0x726865,0xd3b89f,.026,.81)
	street(false)
	for j in range(-3,4):flyer(v(j*9+4,1.66,21.437))
	lamp(v(4,2,20.38),CREAM,3,1.1)
