extends SceneTree
# Bake poses from the existing CC0 source models. Import the compact static geometry in Unity.
func _initialize():
	call_deferred("run")

func run():
	var stage=load("res://props.gd").new()
	root.add_child(stage)
	for style in ["marcus","seated","hood","white","suit","car","car2","fir","fern","lamp","mug","cowl","lantern","rock"]:
		var obj
		if style in ["marcus","seated","hood","white","suit"]:
			obj=stage.human(Vector3.DOWN*.34 if style=="seated" else Vector3.ZERO,0,"marcus" if style=="seated" else style)
		else:obj=stage.asset(style,Vector3.ZERO)
		await process_frame
		var file=FileAccess.open("res://../BohemianGrove_Unity/Assets/Resources/Models/"+style+".bytes",FileAccess.WRITE)
		var total=0
		for node in obj.find_children("*","MeshInstance3D",true,false):
			var mesh=node.mesh
			if node.skin:
				mesh=node.bake_mesh_from_current_skeleton_pose()
				assert(mesh!=null)
			var tr=obj.global_transform.affine_inverse()*node.global_transform
			for i in mesh.get_surface_count():
				var a=mesh.surface_get_arrays(i)
				var mat=node.get_active_material(i)
				var id=style
				if style in ["hood","white","suit"]:
					id="fabric"
					if mat is StandardMaterial3D:id="black" if mat.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED else "shoes"
					elif style=="suit":id="suit"
				if style=="fir":id="twig" if i==1 else "bark"
				if style=="lantern":id=["glass","lantern","bulb"][i]
				var v=a[Mesh.ARRAY_VERTEX]
				var n=a[Mesh.ARRAY_NORMAL]
				var uv=a[Mesh.ARRAY_TEX_UV]
				var idx=a[Mesh.ARRAY_INDEX]
				file.store_pascal_string(id)
				file.store_32(v.size())
				for j in v.size():
					var p=tr*v[j]
					var normal=(tr.basis.inverse().transposed()*n[j]).normalized() if n else Vector3.UP
					for f in [p.x,p.y,-p.z,normal.x,normal.y,-normal.z,uv[j].x if uv else p.x,1.-uv[j].y if uv else p.y]:file.store_float(f)
				var count=idx.size() if idx else v.size()
				file.store_32(count)
				for k in range(0,count,3):
					for l in [0,2,1]:file.store_32(idx[k+l] if idx else k+l)
				total+=count
		print(style," ",total)
		file.close()
		obj.free()
	quit()
