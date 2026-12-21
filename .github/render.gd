extends SceneTree
func _initialize():
	call_deferred("capture")
func capture():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start()
	g.set_physics_process(false)
	g.set_process(false)
	g.screen.hide()
	g.camera.current=true
	g.camera.fov=43
	for h in g.rivals:h.hide()
	for key in ["rider","road"]:
		g.distance=36 if key=="rider" else 53
		g.speed=8
		g.position_horses(.08,0.0)
		for h in g.rivals:h.hide()
		var p=g.player.position
		g.camera.position=p+(Vector3(3.2,1.7,-2.65) if key=="rider" else Vector3(1.6,3.1,5.2))
		g.camera.look_at(p+(Vector3(0,1.24,0) if key=="rider" else Vector3(0,1,-10)),Vector3.UP)
		for i in range(3):await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg("res://"+key+".jpg",.84)
	quit()
