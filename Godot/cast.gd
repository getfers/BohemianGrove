extends RefCounted

# Ring sections describe height, width radius, depth radius, forward and lateral offsets.
var stage
var cache={}
static var faces={}
static var face_data

func mesh_data(pts,ids,colors=null):
	var normals=PackedVector3Array()
	normals.resize(pts.size())
	for k in range(0,ids.size(),3):
		var a=ids[k]
		var b=ids[k+1]
		var c=ids[k+2]
		var n=(pts[c]-pts[a]).cross(pts[b]-pts[a]).normalized()
		normals[a]+=n
		normals[b]+=n
		normals[c]+=n
	for i in normals.size():normals[i]=normals[i].normalized()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=pts
	arrays[Mesh.ARRAY_INDEX]=ids
	arrays[Mesh.ARRAY_NORMAL]=normals
	if colors!=null:arrays[Mesh.ARRAY_COLOR]=colors
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return m

func obj(parent,m,mat):
	var part=MeshInstance3D.new()
	parent.add_child(part)
	part.mesh=m
	part.material_override=mat
	return part

func rings(parent,rows,c,fold=.0,kind=6,segments=22,hood=false):
	var key=hash([rows,fold,segments,hood,kind])
	if not cache.has(key):
		var pts=PackedVector3Array()
		var ids=PackedInt32Array()
		for j in rows.size():
			var r=rows[j]
			var y=r[0]
			for i in segments:
				var a=i*TAU/segments
				var crease=cos(9*a+.39*sin(y*5))+.52*sin(16*a-y*2.7)+.33*cos(21*a+y*9)
				var factor=1.+fold*crease
				var x=r[1]*sin(a)*factor
				var z=r[2]*cos(a)*factor
				if kind==8:
					x=r[1]*sign(sin(a))*pow(abs(sin(a)),.28)
					z=r[2]*sign(cos(a))*pow(abs(cos(a)),.28)
				if hood and cos(a)>.28:z+=.053*cos(a)*sin(j*.52)
				pts.append(Vector3(x+(r[4] if r.size()>4 else 0.),y+fold*.076*sin(6*a+j*.9),z+(r[3] if r.size()>3 else 0.)))
				if j==0:continue
				if hood and j in [3,4,5,6,7] and cos(a+PI/segments)>.665:continue
				var u=(j-1)*segments+i
				var b=(j-1)*segments+(i+1)%segments
				ids.append_array(PackedInt32Array([u,u+segments,b,b,u+segments,b+segments]))
		for i in range(1,segments-1):
			var k=pts.size()-segments
			ids.append_array(PackedInt32Array([0,i,i+1,k,k+i+1,k+i]))
		cache[key]=mesh_data(pts,ids)
	return obj(parent,cache[key],stage.paint(c,kind))

func panel(parent,points,c):
	var pts=PackedVector3Array(points)
	var ids=PackedInt32Array()
	for i in range(1,pts.size()-1):ids.append_array(PackedInt32Array([0,i,i+1]))
	return obj(parent,mesh_data(pts,ids),stage.paint(c,6))

func make_face(style):
	if faces.has(style):return faces[style]
	if face_data==null:face_data=JSON.parse_string(FileAccess.get_file_as_string("res://models/face.json"))
	var old=style=="suit" or style=="hood"
	var age=.81 if old else .035
	var points=PackedVector3Array()
	var colors=PackedColorArray()
	var base=Color("c9b29f") if old else Color("e1b794") if style=="leo" else Color("d3a787")
	var arr=face_data.vertices
	for i in range(0,arr.size(),6):
		var p=Vector3(arr[i],arr[i+1],arr[i+2]).lerp(Vector3(arr[i+3],arr[i+4],arr[i+5]),age)*.000108
		# Taper the cropped bust inside the shirt collar.
		var collar=smoothstep(-.156,-.113,p.y)
		p.x*=lerpf(.52,1.,collar)
		p.z*=lerpf(.74,1.,collar)
		var x=absf(p.x)
		var y=p.y
		var c=base
		if p.z>.04:
			var eye=Vector2((x-.032)*34.,y*56.).length()
			c=c.darkened(.41*(1.-smoothstep(.35,1.3,eye)))
			var brow=absf(y-.018-.005*sin((x-.014)*83.))
			if x>.009 and x<.055:c=c.darkened(.66*(1.-smoothstep(.002,.009,brow)))
			if y<-.059 and y>-.089 and x<.031 and p.z>.096:
				var lip=Vector2(x*34,(y+.075)*78).length()
				c=c.lerp(Color("9a4f48"),.84*(1.-smoothstep(.62,1.08,lip)))
				c=c.darkened((1.-smoothstep(.0,.003,absf(y+.075)))*.5)
			c=c.darkened(.37*(1.-smoothstep(.0,.009,absf(y+.052)))*(1.-smoothstep(.012,.024,x)))
			if old:c=c.darkened((1-smoothstep(-.101,-.061,y))*.24)
		points.append(p)
		colors.append(c)
	faces[style]=mesh_data(points,PackedInt32Array(face_data.indices),colors)
	return faces[style]

func head(t,style):
	var h=stage.group(Vector3(0,1.647,.016),t)
	h.name="Head"
	var old=style=="suit" or style=="hood"
	if style=="leo":h.scale=Vector3(.961,1.029,.964)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	if style=="hood":
		mat.albedo_color=Color("908c8b")
	mat.roughness=.79
	mat.metallic_specular=.055 if style=="hood" else .26
	obj(h,make_face(style),mat)
	for i in [-1,1]:
		var center=Vector3(i*.0317,0,.085)
		stage.ball(center,Vector3.ONE*.033,0x9b8c76,h,9)
		stage.ball(center+Vector3(0,0,.0152),Vector3(.0127,.0127,.003),0x241d19,h,9)
		stage.ball(center+Vector3(-.001,.002,.017),Vector3.ONE*.0018,0x958c7c,h,9)
		var a=Vector3(i*.012,.016,.105)
		var b=Vector3(i*.035,.021,.099)
		var c=Vector3(i*.055,.015,.087)
		panel(h,[a,b,c,c+Vector3.UP*.002,b+Vector3.UP*.005,a+Vector3.UP*.005],0x3c2a22)
	var hair=0x59402a if style=="leo" else 0x28201c
	# Shaped hairline, temples and occipital contour follow the head mesh.
	var pts=PackedVector3Array()
	var ids=PackedInt32Array()
	for j in 12:
		var u=j/11.
		for i in 48:
			var a=i*TAU/48
			var start=lerpf(-1.06,.56,smoothstep(-.49,.78,cos(a)))+.051*sin(7*a)+.027*sin(17*a)
			if old:start+=.31*maxf(0,cos(a))
			var phi=lerpf(start,1.564,u)
			var lock=1.+.024*sin(a*22+u*3)+.036*sin(a*5+u*2)
			var p=Vector3(.092*sin(a)*cos(phi)*lock,.014+.124*sin(phi),.127*cos(a)*cos(phi)*lock-.002)
			if not old:p.x+=.016*u
			pts.append(p)
			if j:
				var a0=(j-1)*48+i
				var b0=(j-1)*48+(i+1)%48
				ids.append_array(PackedInt32Array([a0,a0+48,b0,b0,a0+48,b0+48]))
	obj(h,mesh_data(pts,ids),stage.paint(hair,10))
	return h

func shoe(leg,c):
	rings(leg,[[-.875,.048,.126,.031],[-.836,.054,.134,.037],[-.812,.054,.123,.032],[-.777,.051,.081,.003],[-.745,.042,.063,-.01]],c,0.,9)
	rings(leg,[[-.89,.051,.129,.034],[-.865,.055,.136,.036]],0xd7d1bb if c==0xeee7d8 else 0x161415,0.,9)

func arm(t,side,jacket,robe,suit,seated):
	var a=stage.group(Vector3(side*.193,1.404,.003),t)
	a.name="Sleeve"+str(side)
	a.rotation_degrees=Vector3(-22 if seated else -5,0,side*(9 if seated else 7))
	var skin=0xc89b7b
	var long_coat=robe or suit
	var elbow=stage.group(Vector3(0,-.294,0),a)
	elbow.rotation_degrees.x=-60 if seated else -13
	rings(a,[[-.315,.061,.061],[-.269,.069,.073],[-.221,.067,.077],[-.137,.079,.084],[-.069,.084,.093],[.001,.075,.076],[.038,.054,.059],[.056,.024,.032,0,-.023*side]],jacket,.03)
	if not long_coat:
		rings(a,[[-.256,.07,.08],[-.237,.072,.082]],0x263933)
	rings(elbow,[[-.292,.038,.033],[-.224,.043,.039],[-.115,.056,.055],[-.051,.059,.059],[.019,.051,.053],[.045,.032,.036]],skin,0.,9)
	if long_coat:
		rings(elbow,[[-.279,.102 if robe else .061,.11 if robe else .063],[-.201,.083,.077],[-.116,.073,.075],[-.046,.072,.079],[.027,.071,.066]],jacket,.047)
	var hand=stage.group(Vector3(0,-.274,0),elbow)
	if seated:hand.rotation_degrees=Vector3(4,side*76,side*-17)
	rings(hand,[[-.1,.022,.044,.008],[-.067,.027,.049,.004],[-.024,.024,.036],[.009,.028,.032]],skin,0.,9,12)
	for i in 4:
		var finger=stage.group(Vector3(0,-.088,.038-.022*i),hand)
		finger.rotation_degrees.z=-side*(6+i*3)
		var size=[.078,.086,.081,.062][i]
		rings(finger,[[-size,.006,.006],[-size*.68,.008,.008],[-.02,.01,.01],[.009,.011,.01]],skin,0.,9,8)
	var thumb=stage.group(Vector3(-side*.014,-.029,.024),hand)
	thumb.rotation_degrees=Vector3(-31,0,-side*24)
	rings(thumb,[[-.076,.008,.009],[-.041,.014,.014],[.014,.016,.021]],skin,0.,9,10)

func make(world,p,angle,style,parent):
	stage=world
	var t=stage.group(p,parent)
	t.rotation_degrees.y=angle
	var robe=style in ["hood","white"]
	var suit=style=="suit"
	var seated=p.y<0 and not parent
	var c=0x423b39 if robe else 0x171820 if suit else 0x314b43 if style=="marcus" else 0x704237
	for side in [-1,1]:
		var leg=stage.group(Vector3(.099*side,.89,0),t)
		leg.name="Left" if side<0 else "Right"
		var pants=0x202129 if suit or robe else 0x353942
		if seated:
			var thigh=stage.group(Vector3.ZERO,leg)
			thigh.rotation_degrees.x=-83
			rings(thigh,[[-.438,.074,.08],[-.364,.086,.093],[-.225,.099,.098],[-.063,.104,.125],[.064,.108,.107]],pants,.031)
			rings(leg,[[-.449,.061,.071,.386],[-.367,.07,.07,.396],[-.204,.074,.084,.423],[-.053,.082,.084,.411],[.007,.056,.072,.417]],pants,.028)
			shoe(stage.group(Vector3(0,.344,.384),leg),0xebe0cb)
		else:
			rings(leg,[[-.795,.071,.082],[-.732,.064,.073],[-.701,.073,.08],[-.668,.066,.071],[-.526,.079,.088,-.016],[-.432,.073,.081,.014],[-.395,.078,.079,.019],[-.37,.074,.084],[-.24,.088,.108],[-.112,.105,.119],[.051,.109,.127]],pants,.031)
			if robe:leg.get_child(0).hide()
			shoe(leg,0xeee7d8 if style in ["white","marcus"] else 0x1b1715)
		arm(t,side,c,robe,suit,seated)
	var torso=[[.832,.207,.139],[.88,.203,.142],[.94,.193,.133],[.956,.189,.13],[1.0,.193,.141],[1.045,.182,.123],[1.16,.184,.128],[1.279,.211,.141],[1.358,.225,.15],[1.41,.222,.145],[1.444,.209,.132],[1.474,.136,.099],[1.502,.076,.073]]
	if robe:torso=[[.14 if style=="white" else .091,.359,.287],[.327,.349,.27],[.588,.296,.243],[.83,.24,.188]]+torso.slice(1)
	if suit:torso=[[.5,.251,.213],[.646,.234,.184],[.8,.217,.152]]+torso.slice(1)
	rings(t,torso,c,.061 if robe else .024,6,48)
	if not robe:
		rings(t,[[1.437,.084,.081],[1.494,.069,.078],[1.55,.059,.058],[1.62,.065,.057]],0xba9076,0.,9)
	var h=head(t,"hood" if robe else style)
	h.scale*=1.067
	h.position.y+=.012
	if robe:
		h.position.z=-.029
		h.position.y-=.036
		h.scale*=.91
		h.rotation_degrees.x=6
		rings(t,[[1.361,.247,.184],[1.422,.195,.17],[1.495,.156,.173],[1.528,.174,.181],[1.579,.174,.192],[1.649,.172,.192],[1.713,.163,.199],[1.763,.137,.188],[1.808,.117,.141],[1.844,.069,.098,-.041],[1.863,.024,.039,-.067]],c,.037,6,36,true)
		rings(t,[[.961,.22,.165],[.994,.219,.164]],0x968667,.03)
		for i in [-1,1]:
			rings(t,[[.62,.009,.009,.22,.031*i],[.791,.011,.011,.187,.028*i],[.988,.011,.011,.157,.012*i]],0x7d6943)
	else:
		rings(t,[[1.458,.119,.113],[1.481,.101,.104],[1.503,.091,.092]],0x26272b if suit else 0x384d46,.016)
		var shirt=0xd6c6ad if suit else 0x27342f
		panel(t,[Vector3(-.079,1.487,.126),Vector3(.079,1.487,.126),Vector3(0,1.299,.181)],shirt)
		for side in [-1,1]:
			var a=Vector3(.073*side,1.516,.085)
			var b=Vector3(.115*side,1.437,.148)
			var d=Vector3(.078*side,1.36,.174)
			panel(t,[a,b,d,Vector3(.018*side,1.439,.17)],0x292a30 if suit else 0x46635a)
			if suit:panel(t,[b,Vector3(.132*side,1.384,.141),Vector3(.015*side,1.209,.151),d],0x282731)
		if suit:panel(t,[Vector3(-.025,1.465,.162),Vector3(.025,1.465,.162),Vector3(.018,1.273,.164),Vector3(0,1.221,.164),Vector3(-.018,1.273,.164)],0x27191c)
		for j in 3:stage.ball(Vector3(0,1.215-j*.085,.143),Vector3.ONE*.014,0x88847b,t)
	return t
