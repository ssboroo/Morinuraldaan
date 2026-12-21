extends SceneTree
func _initialize():
	call_deferred("capture")
func frame(key):
	for i in range(2):await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_jpg("res://"+key+".jpg",.88)
func capture():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.screen.hide()
	g.camera.current=true
	g.state="menu"
	g.start_exploration()
	g.camera.position=g.exploration.mount.position+Vector3(2.3,3,5.7)
	g.camera.look_at(g.exploration.mount.position+Vector3(0,1,-6))
	g.camera.fov=52
	await frame("camp")
	g.end_exploration()
	g.start()
	g.camera.current=true
	g.camera.fov=43
	for index in range(4):
		var h=g.rivals[index]
		var sk=h.horse_skeleton
		if sk:print("RIG ",index," ",sk.get_bone_count())
		for m in h.visual.find_children("*","MeshInstance3D",true,false):
			for j in range(m.mesh.get_surface_count()):
				var mat=m.mesh.surface_get_material(j)
				if mat is StandardMaterial3D and mat.resource_name=="Coat":
					var surface=m.get_active_material(j)
					var cols=m.mesh.surface_get_arrays(j)[Mesh.ARRAY_COLOR]
					if cols:
						var total=Color(0.,0.,0.,0.)
						for c in cols:total+=c
						print("PAINT ",index," ",total/float(cols.size())," ",m.mesh.get_aabb())
		if sk:
			for k in range(sk.get_bone_count()):
				if "Head" in sk.get_bone_name(k) or "Jaw" in sk.get_bone_name(k) or "Nose" in sk.get_bone_name(k):
					print("AXIS ",index," ",sk.get_bone_name(k)," ",h.trunk.global_transform.affine_inverse()*sk.global_transform*sk.get_bone_global_pose(k))
	for key in ["rider","road","portrait","field","variants"]:
		g.distance=36 if key!="road" else 53
		g.speed=10
		for i in range(g.rivals.size()):
			var h=g.rivals[i]
			h.set_meta("d",g.distance+((i%3)*1.4 if key=="field" else 0.))
			h.set_meta("x",(-4.8+i*1.93) if key=="field" else (i-1.5)*2.1)
			h.set_meta("current_v",10.)
		for j in range(9):g.position_horses(.032,0.)
		for i in range(g.rivals.size()):g.rivals[i].visible=i<(6 if key=="field" else (4 if key=="variants" else 0))
		g.player.visible=key!="variants"
		var p=g.player.position
		g.camera.position=p+(Vector3(3.2,1.7,-2.65) if key=="rider" else Vector3(1.6,3.1,5.2))
		g.camera.look_at(p+(Vector3(0,1.24,0) if key=="rider" else Vector3(0,1,-10)),Vector3.UP)
		if key=="portrait":
			g.camera.position=p+Vector3(1.14,2.22,-1.47)
			g.camera.look_at(p+Vector3(0,1.79,-.25))
			g.camera.fov=37
		if key in ["field","variants"]:
			g.camera.position=p+Vector3(3,2.28,-8.7)
			g.camera.look_at(p+Vector3(0,1.32,0))
			g.camera.fov=39
		await frame(key)
	quit()
