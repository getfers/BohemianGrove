extends SceneTree
# Drive the actual game state with accelerated time and both response branches.
var g
var shots=false
var failures=0
var branch=0

func _initialize():
	call_deferred("run")

func check(ok,msg):
	if not ok:
		failures+=1
		push_error("FAIL "+msg+" in "+g.state+" at "+str(g.feet)+" node "+g.node_id)

func has_veil(person):
	for mesh in person.find_children("*","MeshInstance3D",true,false):
		if mesh.skin==null or mesh.mesh.get_surface_count()<3:continue
		if mesh.mesh.surface_get_material(2).resource_name!="Veil":return false
		var m=mesh.get_active_material(2)
		return m is StandardMaterial3D and m.albedo_color==Color.BLACK and m.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED
	return false

func shot(tag):
	if not shots or branch!=0:return
	g.refresh()
	for step in 5:await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	pic.resize(960,540)
	pic.save_png("res://../Builds/Godot/"+tag+".png")

func point(key):
	var o=g.stage.things[key]
	var ray=o.global_position+o.get_meta("aim")-g.cam.position
	g.yaw=rad_to_deg(atan2(ray.x,-ray.z))
	g.pitch=rad_to_deg(asin(-ray.normalized().y))
	g.pose(0,true)
	g.tick(.02)
	check(g.hover==key,"Aim at "+key+" got "+g.hover)
	g.press(KEY_E)

func dialogue():
	for i in 200:
		if g.node_id=="":return
		g.press(KEY_SPACE)
		if g.meal():point(g.lines[g.node_id].action)
		elif g.has_choices():g.press(KEY_1 if branch==0 else KEY_2)
		elif g.node_id!="":g.press(KEY_SPACE)
	check(false,"Dialogue stalled")

func move_to(x,z,low=false,run_fast=false):
	var before=g.state
	for i in 5000:
		if g.state!=before or g.wait>0 or g.node_id!="":return
		var d=Vector2(x-g.feet.x,z+g.feet.z)
		if d.length()<.068:return
		g.yaw=rad_to_deg(atan2(d.x,d.y))
		var dt=min(.08,d.length()/(5.4 if run_fast else 1.86))
		g.walk(dt,Vector2.DOWN,low,run_fast)
		g.clock+=dt
		g.pose(dt)
		g.update_area(dt)
	check(false,"movement stalled toward "+str(Vector2(x,z)))

func stairs():
	move_to(4.,-1.6)
	move_to(4.,8.26)
	move_to(0.,8.26)
	check(g.feet.y<.03 and abs(g.feet.x)<.1,"stairs")

func run():
	shots=OS.get_cmdline_user_args().has("shots")
	g=load("res://game.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	await shot("title")
	g.legal()
	g.credits.hide()
	for index in 2:
		branch=index
		if index==1:
			g.menu_index=1
			g.menu_use()
		g.menu_index=0
		g.press(KEY_ENTER)
		check(g.state=="diner","start")
		g.press(KEY_SPACE)
		await shot("diner")
		g.press(KEY_ESCAPE)
		check(g.user_pause,"pause")
		g.press(KEY_ESCAPE)
		dialogue()
		check(g.promise==(branch==0) and g.stage.plates.is_empty(),"diner branches and food")
		g.tick(4)
		check(g.state=="house","act two")
		dialogue()
		g.tick(.02)
		await shot("desk")
		for item in ["map","letter","print","cloth","lamp"]:
			point(item)
			dialogue()
		check(g.ready_to_go(),"collected all items")
		stairs()
		point("out")
		dialogue()
		g.tick(4)
		dialogue()
		check(g.state=="gate","perimeter")
		if shots:
			g.pitch=-14
			g.yaw=-15
			g.pose(.1,true)
			await shot("tower")
			g.pitch=6
		move_to(g.GATE+6,-5,true)
		g.yaw=-44
		g.pose(.1,true)
		g.clock+=11.
		g.update_area(11.)
		await shot("gate")
		g.clock+=23.
		g.update_area(23.)
		dialogue()
		check(g.passed,"convoy")
		move_to(0,-5)
		move_to(0,1.5,true)
		check(g.state=="trail","act three")
		if g.state!="trail":break
		dialogue()
		g.tick(.04)
		await shot("trail")
		if shots:
			g.pitch=-39
			g.yaw=-51
			g.pose(.1,true)
			await shot("branches")
			g.pitch=0
			g.yaw=29
			g.pose(.1,true)
		for z in range(4,421,4):
			move_to(g.stage.path_x(z),z)
			if g.node_id!="":dialogue()
			if z>=404 and not g.dressed:
				g.press(KEY_R)
				dialogue()
		check(g.first and g.second and g.dressed and g.hover=="join","robe and row")
		g.press(KEY_E)
		check(g.state=="ritual","ceremony")
		check(has_veil(g.stage.witness),"witness face mask")
		for i in 115:
			g.tick(1.)
			if i==75:await shot("ritual")
			if i==108:
				await shot("witness")
				if shots and branch==0:
					var light=g.stage.lamp(g.cam.position,0xffffff,4,4.)
					await shot("veil_lit")
					light.free()
		check(g.node_id==("caughtWord" if branch==0 else "caughtShoe"),"dialogue callback")
		dialogue()
		check(g.state=="hunt" and g.stage.offering.visible,"chase")
		g.stress=1.
		g.update_area(.1)
		check(g.transition=="hunt" and g.wait>0,"retry")
		g.tick(2.2)
		for z in range(412,-1,-4):
			move_to(g.stage.path_x(z),z,z==0,true)
			if g.wait>0:break
		check(g.transition=="home","escaped")
		if g.transition!="home":break
		g.tick(5)
		dialogue()
		check(g.state=="home","act four")
		point("window")
		dialogue()
		await shot("sedan")
		g.tick(31)
		dialogue()
		check(g.ready_door,"watch car")
		stairs()
		point("open")
		g.tick(6.)
		await shot("porch")
		check(g.stage.visitors.size()==2,"visitors")
		for visitor in g.stage.visitors:check(has_veil(visitor),"visitor face mask")
		g.tick(3.)
		g.tick(4.)
		check(g.state=="credits","credits")
		for j in 3:
			await shot("outro"+str(j))
			g.tick(9.3)
		g.tick(5.)
		check(g.state=="title","back to title")
		print("Completed ",g.lang," failures=",failures)
		await process_frame
	g.audio.stop_all()
	await process_frame
	quit(1 if failures>0 else 0)
