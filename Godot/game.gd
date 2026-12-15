extends "res://interface.gd"

const Stage=preload("res://world.gd")
const Mixer=preload("res://mixer.gd")
const END=Stage.END
const GATE=Stage.GATE
const TIMES=[4.,23.,41.,57.,72.,93.,103.,112.]
const CUES=["first","second","third","fourth","fifth","sixth","seventh","shout"]
var stage
var audio
var cam
var torch
var state="title"
var feet=Vector3.ZERO
var yaw=0.
var pitch=0.
var eye=1.6
var seated=false
var crouch=false
var dist=0.
var stride=0.
var elapsed=0.
var clock=0.
var transition=""
var wait=0.
var node_id=""
var done=""
var shown=0
var delay=0.
var selected=0
var hover=""
var task=""
var caption=""
var carry_lamp=false
var robes=false
var papers=0
var promise=false
var convoy=false
var passed=false
var first=false
var second=false
var dressed=false
var looking=false
var ready_door=false
var cover=false
var exposure=0.
var stress=0.
var checkpoint=0.
var pulse=0.
var beat=0
var cut=0
var watching=0.
var day=0

func _ready():
	var smoke=OS.get_cmdline_user_args().has("--smoke-test")
	test_mode=test_mode or smoke
	Engine.max_fps=100
	if not test_mode:get_tree().auto_accept_quit=false
	cam=Camera3D.new()
	add_child(cam)
	cam.current=true
	cam.near=.025
	cam.far=139
	torch=SpotLight3D.new()
	add_child(torch)
	torch.spot_angle=26.
	torch.spot_angle_attenuation=1.9
	torch.spot_range=28
	torch.light_energy=5.1
	torch.light_color=Color(1,.919,.758)
	torch.shadow_enabled=true
	torch.shadow_bias=.046
	torch.shadow_blur=1.63
	torch.light_volumetric_fog_energy=3.2
	torch.hide()
	audio=Mixer.new()
	add_child(audio)
	make_ui()
	audio.volume(volume)
	go("title")
	if smoke:call_deferred("smoke_test")

func smoke_test():
	await get_tree().create_timer(.7).timeout
	press(KEY_ENTER)
	await get_tree().create_timer(.7).timeout
	if state!="diner" or node_id!="diner" or not dial.visible or audio.clip("diner",true).data.is_empty():
		get_tree().quit(1)
		return
	# Exercise the other material sets and environment shaders in the exported pack.
	for area in ["house","gate","trail","ritual","home"]:
		go(area)
		await get_tree().create_timer(.25).timeout
		if state!=area or not is_instance_valid(stage):
			get_tree().quit(1)
			return
	print("Last Refill startup OK")
	exit_game()

func v(x,y,z):return Vector3(x,y,-z)

func mouse(lock):
	if not test_mode:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if lock else Input.MOUSE_MODE_VISIBLE

func pause_game(value):
	user_pause=value
	menu_open=value
	menu_canvas.visible=value
	menu_index=0
	menu_update()
	audio.pause(value)
	mouse(not value)

func menu_use(dir=1):
	var key=menu_items[menu_index]
	match key:
		"start":go("diner")
		"resume":pause_game(false)
		"menu":go("title")
		"quit":
			exit_game()
		"credits":legal()
		"fullscreen":toggle_fullscreen()
		"language":
			lang="en" if lang=="ru" else "ru"
			read_language()
			if state=="title":
				go("title")
				menu_index=1
		"noise":
			level=clampf(snappedf(level+.1*dir,.1),0.,1.)
			fx.set_shader_parameter("strength",level)
		"volume":
			volume=clampf(snappedf(volume+.1*dir,.1),0.,1.)
			audio.volume(volume)
	save_options()
	menu_update()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		press(e.physical_keycode if e.physical_keycode!=0 else e.keycode)
	elif e is InputEventMouseMotion:
		if menu_open:
			if not credits.visible and Rect2(91,197,563,343).has_point(e.position):
				menu_index=clampi(int((e.position.y-197)/49),0,6)
				menu_update()
		elif has_choices():
			if Rect2(198,551,883,108).has_point(e.position):
				selected=clampi(int((e.position.y-551)/54.),0,1)
		elif can_look() and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
			yaw+=e.relative.x*.119
			pitch=clampf(pitch+e.relative.y*.119,-76,78)
			if seated:yaw=clampf(yaw,-84,84)
			if state=="ritual":
				yaw=clampf(yaw,-65,65)
				pitch=clampf(pitch,-33,54)
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if credits.visible:return
		if menu_open:
			if Rect2(91,197,563,343).has_point(e.position):
				menu_index=clampi(int((e.position.y-197)/49),0,6)
				menu_use(-1 if e.position.x<274 else 1)
		elif node_id!="":
			if has_choices() and Rect2(198,551,883,108).has_point(e.position):selected=clampi(int((e.position.y-551)/54.),0,1)
			press(KEY_SPACE)
		else:mouse(true)

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not test_mode:exit_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not test_mode and not menu_open:pause_game(true)

func exit_game():
	if not is_processing():return
	set_process(false)
	set_process_input(false)
	save_options()
	audio.stop_all()
	await get_tree().create_timer(.16).timeout
	get_tree().quit()

func press(key):
	if key==KEY_F11:
		toggle_fullscreen()
		return
	if credits.visible:
		if key==KEY_ESCAPE:credits.hide()
		return
	if key==KEY_ESCAPE:
		if state!="title":pause_game(not user_pause)
		return
	if menu_open:
		if key in [KEY_UP,KEY_W]:menu_index=posmod(menu_index-1,7)
		if key in [KEY_DOWN,KEY_S]:menu_index=(menu_index+1)%7
		if key in [KEY_LEFT,KEY_RIGHT] and menu_index in [1,2,3]:menu_use(-1 if key==KEY_LEFT else 1)
		elif key in [KEY_ENTER,KEY_SPACE]:menu_use()
		menu_update()
		return
	if wait>0:return
	if node_id!="":
		var n=lines[node_id]
		if shown<n.text.length():
			if key in [KEY_SPACE,KEY_ENTER]:shown=n.text.length()
		elif n.action!="":
			if key==KEY_E and hover==n.action:
				audio.play(hover)
				if hover=="bite":stage.plates.pop_back().hide()
				else:stage.coffee.position.y-=.034
				yaw=0
				pitch=4
				pose(0,true)
				next(n.next)
		elif has_choices():
			if key in [KEY_UP,KEY_DOWN,KEY_S,KEY_W]:selected=1-selected
			if key in [KEY_1,KEY_2,KEY_SPACE,KEY_ENTER]:
				if key==KEY_1:selected=0
				if key==KEY_2:selected=1
				var choice=n.choices[selected].next
				if choice=="promise":promise=true
				next(choice)
		elif key in [KEY_SPACE,KEY_ENTER]:next(n.next)
		return
	if key==KEY_F and carry_lamp and not dressed and state in ["house","gate","trail","hunt"]:
		torch.visible=not torch.visible
		audio.play("click")
	if key==KEY_R and state=="trail" and -feet.z>=END-18 and robes and not dressed:
		dressed=true
		torch.hide()
		audio.play("paper")
		talk("worn")
	if key==KEY_E and hover!="":use_item(hover)

func talk(id,after=""):
	done=after
	next(id)

func next(id):
	node_id=id
	shown=0
	delay=0
	selected=0
	hover=""
	task=""
	if id=="":
		var action=done
		done=""
		match action:
			"week":card("later","house")
			"leave":card("road","gate")
			"run":
				checkpoint=END-4
				go("hunt")
			"watch":looking=true
			"down":
				ready_door=true
				cam.fov=66

func has_choices():
	return node_id!="" and shown>=lines[node_id].text.length() and lines[node_id].choices.size()>0

func meal():
	return node_id!="" and shown>=lines[node_id].text.length() and lines[node_id].action!=""

func can_look():
	return wait<=0 and (node_id=="" or meal()) and state in ["diner","house","gate","trail","ritual","hunt","home"]

func card(key,destination,duration=3.6):
	wait=duration
	transition=destination
	card_label.text=t(key)
	hover=""
	caption=""

func load_place():
	if is_instance_valid(stage):
		remove_child(stage)
		stage.queue_free()
	stage=Stage.new()
	add_child(stage)
	stage.labels=ui
	torch.hide()
	fx.set_shader_parameter("stress",0.)
	cover=false
	exposure=0
	stress=0
	task=""

func place(x,y,z,a=0.,b=0.,sit=false):
	feet=v(x,y,z)
	yaw=a
	pitch=b
	seated=sit
	crouch=false
	dist=0.
	stride=0.
	cam.fov=32 if sit else 66
	pose(0,true)

func pose(dt,snap=false):
	var target=1.291 if seated else .836 if crouch else 1.605
	eye=target if snap else move_toward(eye,target+.018*sin(dist*8),dt*4)
	cam.position=feet+Vector3.UP*eye
	cam.rotation_degrees=Vector3(-pitch,-yaw,0)
	torch.position=cam.position+cam.basis.x*.16-cam.basis.y*.17
	torch.quaternion=cam.quaternion if snap else torch.quaternion.slerp(cam.quaternion,1.-exp(-dt*13))

func go(destination):
	state=destination
	clock=0.
	beat=0
	wait=0.
	caption=""
	task=""
	hover=""
	node_id=""
	done=""
	if state in ["title","diner","house","gate","trail","home"]:
		audio.stop_all()
		load_place()
	match state:
		"title":
			menu_open=true
			user_pause=false
			menu_index=0
			menu_canvas.show()
			menu_update()
			mouse(false)
			dressed=false
			stage.diner()
			place(2.49,.04,-2.14,-33,6)
			audio.loop("diner",.59)
		"diner":
			pause_game(false)
			promise=false
			carry_lamp=false
			robes=false
			papers=0
			stage.diner()
			place(0,0,-1.035,0,4,true)
			audio.loop("diner",.81)
			talk("diner","week")
		"house","home":
			var late=state=="home"
			carry_lamp=false
			looking=false
			ready_door=false
			watching=0.
			stage.house(late)
			audio.loop("room",.58)
			if late:
				place(.22,3,-2.72,34,3)
				audio.loop("engine",.33)
			else:place(-2.51,3,-1.61,0,22)
			talk("night" if late else "week")
		"gate":
			convoy=false
			passed=false
			stage.perimeter()
			place(GATE+6,0,-10.51,-8,6)
			audio.loop("wind",.57)
			talk("arrival")
		"trail":
			first=false
			second=false
			stage.grove()
			place(0,0,1.66,29)
			audio.loop("wind",.54)
			audio.loop("chant",.041)
			torch.show()
			talk("inside")
		"ritual":
			place(0,.045,END,0,-5)
			cam.fov=48
			audio.play("horn")
			audio.loop("chant",.95)
		"hunt":
			stress=.12
			exposure=0.
			dressed=false
			cover=false
			pulse=0.
			for g in stage.guards:g.show()
			var x=stage.path_x(checkpoint)
			var a=rad_to_deg(atan2(stage.path_x(checkpoint-5)-x,-5))
			place(x,0,checkpoint,a,6)
			torch.show()
			audio.play("twig")
		"porch":
			torch.hide()
			place(0,0,8.17,0,3)
			cam.fov=57
			audio.play("door")
		"black":
			stage.hide()
			audio.stop_all()
			audio.play("sting")
			cut=0
			card("","credits",3.1)
		"credits":
			load_place()
			if cut==0:audio.play("outro")
			if cut==1:
				stage.diner(true)
				place(0,0,-.076,0,4)
			else:
				stage.outside()
				if cut==0:place(-3,0,13,31,-5)
				else:place(4,0,19.89)
			cam.fov=57 if cut==0 else 47
			caption=t(["street","dinerboard","pole"][cut])
	refresh()

func use_item(key):
	hover=""
	match key:
		"map","print","letter":
			papers+=1
			stage.things.erase(key)
			audio.play("paper")
			talk(key)
		"cloth","lamp":
			if key=="lamp":carry_lamp=true
			else:robes=true
			stage.things[key].hide()
			stage.things.erase(key)
			audio.play("click" if key=="lamp" else "paper")
			talk(key)
		"out":
			audio.play("door")
			talk("out","leave")
		"window":
			stage.things.erase(key)
			place(0,3,1.32,0,27)
			# Cut to the far edge of the porch roof while watching the car.
			cam.position.z=-12.16

			cam.fov=46
			talk("car","watch")
		"open":go("porch")
		"join":go("ritual")

func ready_to_go():
	return papers==3 and carry_lamp and robes

func aim(only=""):
	var best=1.2
	var result=""
	for key in stage.things:
		if only!="" and key!=only:continue
		if key=="out" and not ready_to_go():continue
		if key=="open" and not ready_door:continue
		var o=stage.things[key]
		var point=o.global_position+o.get_meta("aim")
		var ray=point-cam.global_position
		var d=ray.length()
		if d>3.1 and key!="window":continue
		if key=="window" and (d>5.6 or feet.y<2.8):continue
		if key in ["out","open"] and feet.y>.31:continue
		if key in ["lamp","cloth","map","print","letter"] and feet.y<2.95:continue
		var a=rad_to_deg((-cam.basis.z).angle_to(ray))
		var radius=.233 if only!="" else .391
		if key in ["window","out","open"]:radius=1.27
		var score=a/(5.+rad_to_deg(atan2(radius,d)))
		if score<best:
			result=key
			best=score
	return result

func _process(dt):
	tick(minf(.1,dt))

func tick(dt):
	if menu_open:return
	elapsed+=dt
	if wait>0:
		wait-=dt
		if wait<=0:go(transition)
		refresh()
		return
	stage.animate(elapsed,dt)
	if node_id!="":
		var n=lines[node_id]
		if shown<n.text.length():
			delay-=dt
			var sound=false
			while delay<=0 and shown<n.text.length():
				var ch=n.text[shown]
				shown+=1
				delay+=.0294
				if ch in [".","!","?",",","…"]:delay+=.099
				elif ch!=" ":sound=true
			if sound:audio.play("tick",.52,1.08 if n.who=="M" else .89)
		if seated:cam.fov=lerpf(cam.fov,57. if meal() else 32.,1.-exp(-dt*5))
		if meal():
			task=n.action
			pose(dt)
			hover=aim(n.action)
		refresh()
		return
	clock+=dt
	hover=""
	match state:
		"house","home","gate","trail","hunt":
			var move=Vector2.ZERO
			if not looking:
				move=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_W))-float(Input.is_physical_key_pressed(KEY_S)))
				walk(dt,move,Input.is_key_pressed(KEY_CTRL),Input.is_key_pressed(KEY_SHIFT))
			pose(dt)
			update_area(dt)
		"ritual":ceremony(dt)
		"porch":porch()
		"credits":
			if clock>=9:
				cut+=1
				if cut==3:card("end","title",4.6)
				else:go("credits")
	refresh()

func walk(dt,axis,low,run):
	crouch=low or (state=="gate" and feet.z<.24)
	var speed=1.28 if crouch else 5.4 if state=="hunt" and run else 1.86
	var delta=axis.limit_length()*speed*dt
	var old=feet
	var p=feet+Basis(Vector3.UP,-deg_to_rad(yaw))*v(delta.x,0,delta.y)
	var x=p.x
	var z=-p.z
	if state in ["home","house"]:
		# Two connected landings and 18 steps. The landing wall prevents walking through the window.
		x=clampf(x,-5.68,5.68)
		z=clampf(z,-5.57,9.52)
		if -feet.z>=7.639 and x<2.96:z=maxf(z,7.64)
		if -feet.z<7.639 and z<7.64:
			if -feet.z<2 and x<2.96:z=minf(z,1.66)
			elif -feet.z>=2 or z>=1.68:x=maxf(x,2.96)
		if z>=2 and z<7.64:x=maxf(x,2.96)
		if z<2:
			if x<-.31 and z>-.24 and z<1.31:
				if feet.x>=-.31:x=-.31
				elif -feet.z>=1.31:z=1.31
				else:z=-.24
			if x< -1.62 and z< -2.54 and z> -4.18:
				if feet.x>=-1.62:x=-1.62
				elif -feet.z< -4.17:z=-4.18
				else:z=-2.54
		p.y=3.-clampf((z-2.15)/5.25,0,1)*3.
	elif state=="gate":
		x=clampf(x,GATE-8,6)
		z=clampf(z,-11.8,2. if passed and crouch and abs(x)<1.46 else -.52)
	else:
		z=clampf(z,.03,END+.61)
		x=clampf(x,stage.path_x(z)-3.36,stage.path_x(z)+3.36)
		if state=="hunt":
			stress=clampf(stress+dt*(-.22 if cover else .025)+(z+old.z)*.009,0,1)
	feet=v(x,p.y,z)
	var step=feet.distance_to(old)
	dist+=step
	stride+=step
	if stride>.81:
		stride=0.
		audio.play(("wood" if state in ["house","home"] else "needles")+str(randi()%4),.28 if low else .72,randf_range(.91,1.09))

func update_area(dt):
	var z=-feet.z
	if state in ["house","home"]:
		if looking:
			task="watch"
			cam.position.z=-12.16

			yaw=clampf(yaw,-30,30)
			pitch=clampf(pitch,4,36)
			if rad_to_deg((-cam.basis.z).angle_to(stage.sedan.position+Vector3.UP-cam.position))<17:watching+=dt
			if watching>=30:
				looking=false
				yaw=55
				pitch=12
				pose(0,true)
				talk("waited","down")
		else:
			task=("door" if ready_door else "look") if state=="home" else ("ready" if ready_to_go() else "prep")
			hover=aim()
		return
	cover=false
	if crouch:
		for b in stage.bushes:
			if abs(feet.x-b.x)<1.85 and abs(feet.z-b.z)<1.85:
				cover=true
				break
	if state=="gate":
		var g=stage.guards[0]
		g.rotation_degrees=Vector3(-11,-(135+sin(clock*.95)*19 if convoy else 177+sin(clock)*9),0)
		if cover and not convoy:
			convoy=true
			clock=0
		task="hole" if passed else "convoy" if convoy else "hide"
		if convoy and not passed:
			if not cover:
				lost()
				return
			var gain=.0
			for i in 4:
				var c=stage.cars[i]
				c.position.z=26.+16*i-clock*3.1
				gain=maxf(gain,clampf(1.-c.position.distance_to(feet)/32.,0,1))
			audio.loop("engine",gain)
			if clock>=31.:
				passed=true
				g.hide()
				audio.loop("engine",0.)
				for c in stage.cars:c.hide()
				talk("passed")
		if passed and z>1.15:
			go("trail")
			return
		detect(dt)
		return
	audio.loop("chant",.033+.86*pow(z/END,2.4))
	audio.loop("fire",.69*clampf((z-END+66)/66.,0,1))
	if state=="hunt":
		task="chase"
		for g in stage.guards:g.rotation_degrees=Vector3(-11,32-sin(clock*1.72+g.position.z)*37,0)
		detect(dt)
		if wait>0:return
		if checkpoint-z>98 and checkpoint>127:checkpoint-=98
		pulse-=dt
		if pulse<=0:
			audio.play("pulse",.67)
			pulse=1.04-stress*.39
		fx.set_shader_parameter("stress",.31+maxf(exposure,stress)*.59)
		if z<1.38 and abs(feet.x)<1.58 and crouch:card("tonight","home",4.4)
		return
	task="woods"
	if z>116 and not first:
		first=true
		audio.play("horn")
		talk("hollow")
	elif z>354 and not second:
		second=true
		talk("ridge")
	elif z>END-18 and not dressed:task="robe"
	elif dressed:
		task="row"
		if feet.distance_to(v(0,0,END))<2.66:hover="join"

func detect(dt):
	var lit=false
	if not cover:
		for g in stage.guards:
			if not g.visible:continue
			var ray=cam.position-g.global_position
			if ray.length()<g.spot_range and ray.angle_to(-g.global_basis.z)<deg_to_rad(g.spot_angle):
				lit=true
				break
	exposure=clampf(exposure+dt*((.72 if state=="hunt" else 1.15) if lit else -1.46),0,1)
	if maxf(stress,exposure)>=1:lost()

func lost():
	audio.play("sting",.61)
	card("lost","hunt" if state=="hunt" else "gate",1.94)

func ceremony(dt):
	var z=END
	var a=smoothstep(20,44,clock)
	var b=smoothstep(44,50,clock)
	var c=smoothstep(61,102,clock)
	var p=v(lerpf(-5,0,a),.78-.771*b+.031*sin(2*clock),z+6+2.42*a)
	stage.raft.position=p+Vector3.FORWARD*c*23
	stage.raft.rotation_degrees=Vector3(sin(clock),c*34,1.4*cos(clock*2))
	for j in 2:
		var side=1-2*j
		stage.carry[j].position=v(p.x+side*1.121,0,-p.z-.65)
		stage.carry[j].rotation_degrees=Vector3(17*b,180+side*64*b,0)
	stage.witness.rotation_degrees.y=lerpf(188,323,smoothstep(94,99,clock))
	var near=smoothstep(98,108,clock)
	stage.witness.position=v(1.94-.964*near,0,z+2.7-1.42*near)
	if clock>=103:
		var reveal=smoothstep(105.4,107.3,clock)
		yaw=lerpf(-39,37,reveal)
		pitch=lerpf(44,4,reveal)
		cam.fov=lerpf(68,39,reveal)
	stage.friend.position.x=-.994+.231*smoothstep(92,94,clock)
	fx.set_shader_parameter("stress",clampf(.11+clock*.005+.14*sin(clock*.2),0,1))
	if clock<103:cam.fov=lerpf(48,34,smoothstep(0,40,clock))
	if beat<TIMES.size() and clock>=TIMES[beat]:
		match beat:
			1:audio.play("horn")
			3:
				stage.offering.show()
				audio.loop("fire",1.)
			5:audio.play("twig")
			6:
				yaw=-39
				pitch=44
			7:audio.play("sting",.58)
		caption=t(CUES[beat])
		beat+=1
	if beat>0 and clock-TIMES[beat-1]>6:caption=""
	pose(dt)
	if clock>=114:
		caption=""
		talk("caughtWord" if promise else "caughtShoe","run")

func porch():
	stage.door.rotation_degrees.y=101*smoothstep(0,1.1,clock)
	cam.fov=lerpf(57,36,smoothstep(0,7,clock))
	for j in 2:
		stage.hinges[j].rotation_degrees.y=(1-2*j)*71*smoothstep(1.62+j*.19,2.34+j*.19,clock)
	if clock>1.65:
		if beat==0:
			beat=1
			audio.play("door",.66,.72)
			for i in [-1,1]:
				var man=stage.human(v(.74*i,0,18.42),0,"suit")
				stage.visitors.append(man)
				man.scale=Vector3(1.09,1.136,1.09)
		var time=clock-1.65
		var z=18.41-minf(1.05,time*1.21)-maxf(0,time-.86)*1.13
		var x=lerpf(.74,.57,clampf(time/6.,0,1))
		for j in 2:
			var man=stage.visitors[j]
			var k=sin(time*6+j*2)
			man.position=v(x*(2*j-1),-.69+.69*smoothstep(0,.84,time)+.037*abs(k),z+j*.28)
			man.rotation_degrees=Vector3(0,k*4,k*2)
			man.get_node("Left").rotation_degrees.x=k*18
			man.get_node("Right").rotation_degrees.x=-k*18
			man.get_node("Sleeve-1").rotation_degrees.x=-4-k*12
			man.get_node("Sleeve1").rotation_degrees.x=-4+k*12
		fx.set_shader_parameter("stress",time*.13)
	if clock>=8.33:go("black")

func refresh():
	menu_canvas.visible=menu_open
	black_card.visible=wait>0
	dial.visible=node_id!="" and not meal() and wait<=0
	film.visible=not dial.visible and not menu_open and wait<=0
	if dial.visible:draw_line(lines[node_id],shown,selected)
	fx.set_shader_parameter("hood",1. if dressed else 0.)
	if not film.visible:return
	objective.text=t(task)
	if task=="prep":objective.text+="    "+str(papers)+"/3  ·  "+str(int(carry_lamp)+int(robes))+"/2"
	if task=="watch":objective.text+="    "+str(int(watching))+"/30"
	if task=="convoy":objective.text+="    "+str(clampi(1+floori((clock*3.1-26)/16),0,4))+"/4"
	reticle.visible=task!=""
	prompt.text=("[E]   "+t(hover)) if hover!="" else ""
	cloak.text=t("hidden") if cover else ""
	danger.visible=maxf(stress,exposure)>.045
	meter.size.x=268*maxf(stress,exposure)
	sub_back.visible=caption!=""
	sub_back.position.y=622 if state=="credits" else 562
	subtitle.text=caption
