extends RefCounted
# Poses act on the imported skeletons. Directions below use character-local axes.
const RIG={
	"henry":[6,7,21,22,14,15,25,26,4],
	"ordinaryMan":["upperArml","lowerArml","upperLegl","lowerLegl","upperArmr","lowerArmr","upperLegr","lowerLegr","head"],
	"masked":["UpperArmL","LowerArmL","UpperLegL","LowerLegL","UpperArmR","LowerArmR","UpperLegR","LowerLegR","Head"]
}
var masks={}

func cloth(black=false):
	var key="veil" if black else "robe"
	if masks.has(key):return masks[key]
	var m
	if black:
		m=StandardMaterial3D.new()
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color.BLACK
	else:
		m=ShaderMaterial.new()
		m.shader=preload("res://charcoal.gdshader")
		m.set_shader_parameter("charcoal",Color("0a0a0c"))
		m.set_shader_parameter("cloth",preload("res://library/denim_fabric_Diffuse.jpg"))
		m.set_shader_parameter("folds",preload("res://library/denim_fabric_nor_gl.jpg"))
		m.set_shader_parameter("weave",preload("res://library/denim_fabric_Rough.jpg"))
	masks[key]=m
	return m

func turn(s,bone,axis,angle):
	var i=bone if bone is int else s.find_bone(bone)
	if i<0:return
	var p=s.get_bone_global_pose(i)
	var dir=s.global_basis.inverse()*axis
	p.basis=p.basis.rotated(dir.normalized(),deg_to_rad(angle))
	s.set_bone_global_pose(i,p)

func pose(s,rig,seated):
	var parts=RIG[rig]
	for j in 2:
		var side=1 if j==0 else -1
		var arm=parts[4*j]
		var forearm=parts[4*j+1]
		var drop=29 if rig=="henry" else 74 if rig=="ordinaryMan" else 52
		turn(s,arm,Vector3.BACK,-side*drop)
		turn(s,arm,Vector3.RIGHT,-14 if seated else -4)
		turn(s,forearm,Vector3.RIGHT,(-12 if rig=="henry" else -64) if seated else -9)
		if seated:
			turn(s,forearm,Vector3.UP,-side*18)
			turn(s,parts[4*j+2],Vector3.RIGHT,-84)
			turn(s,parts[4*j+3],Vector3.RIGHT,91)
	s.set_meta("rig",rig)
	var head=parts[8] if parts[8] is int else s.find_bone(parts[8])
	s.set_meta("head",head)
	s.set_meta("rest",s.get_bone_pose_rotation(head))
	if rig=="masked":
		var base={}
		for key in ["UpperLegL","UpperLegR","UpperArmL","UpperArmR","LowerLegL","LowerLegR"]:
			var n=s.find_bone(key)
			base[n]=s.get_bone_pose_rotation(n)
		s.set_meta("stride",base)

func walk(t,amount):
	var s=t.get_meta("rig")
	var base=s.get_meta("stride")
	for n in base:s.set_bone_pose_rotation(n,base[n])
	var axis=t.global_basis.x
	for side in ["L","R"]:
		var step=amount if side=="L" else -amount
		turn(s,"UpperLeg"+side,axis,step*20)
		turn(s,"LowerLeg"+side,axis,maxf(0.,-step)*26)
		turn(s,"UpperArm"+side,axis,-step*12)

func idle(t,time):
	var s=t.get_meta("rig")
	if s.get_meta("rig")=="masked":return
	var rot=Quaternion(Vector3.UP,.055*sin(time*.71))*Quaternion(Vector3.RIGHT,.038*sin(time*1.9))
	s.set_bone_pose_rotation(s.get_meta("head"),s.get_meta("rest")*rot)

func costume(stage,t,key,at,size):
	var m=stage.asset(key,at,t)
	m.scale=size
	m.find_children("*","MeshInstance3D")[0].material_override=cloth()
	return m

func make(stage,p,angle,style,parent):
	var t=stage.group(p,parent)
	var robe=style in ["hood","white"]
	var covered=robe or style=="suit"
	var id=("YoungMan" if style=="suit" else "AdultMan") if covered else ("ordinaryMan" if style=="leo" else "henry")
	var person=stage.asset(id,Vector3.ZERO,t)
	var s=person.find_children("*","Skeleton3D")[0]
	t.set_meta("rig",s)
	pose(s,"masked" if covered else id,p.y<0 and not parent)
	for mesh in person.find_children("*","MeshInstance3D"):
		mesh.custom_aabb=AABB(Vector3(-2,-2,-2),Vector3(4,4,4))
		for i in mesh.mesh.get_surface_count():
			var mat=mesh.mesh.surface_get_material(i)
			if covered:
				# The entire imported head is a separate opaque, unlit black surface.
				if style=="white" and mat.resource_name=="Footwear":
					var shoes=StandardMaterial3D.new()
					shoes.albedo_color=Color("dfdcd2")
					shoes.roughness=.91
					mesh.set_surface_override_material(i,shoes)
				elif style=="suit" and i<2:
					var jacket=cloth().duplicate()
					jacket.set_shader_parameter("tailored",true)
					mesh.set_surface_override_material(i,jacket)
				else:mesh.set_surface_override_material(i,cloth(i==2 or mat.resource_name.begins_with("Veil")))
			else:
				var skin=mat.duplicate()
				skin.roughness=.92
				skin.metallic_specular=.13
				skin.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
				mesh.set_surface_override_material(i,skin)
	if robe:
		costume(stage,t,"cowl",Vector3(0,1.421,-.024),Vector3(.296,.364,.38))
		# A second piece of imported drapery covers the full opening, including the lining.
		var veil=costume(stage,t,"mantle",Vector3(0,1.689,.122),Vector3(.229,.178,.098))
		veil.find_children("*","MeshInstance3D")[0].material_override=cloth(true)
	if robe:
		costume(stage,t,"vestment",Vector3(0,-.394,.006),Vector3(.753,1.432,.811))
		costume(stage,t,"mantle",Vector3(0,1.442,-.087),Vector3(.62,1.18,.59))
	elif covered:
		var mask=costume(stage,t,"mantle",Vector3(0,1.636,.094),Vector3(.16,.131,.086))
		mask.find_children("*","MeshInstance3D")[0].material_override=cloth(true)
		person.scale.x=1.173
	t.rotation_degrees.y=angle
	return t
