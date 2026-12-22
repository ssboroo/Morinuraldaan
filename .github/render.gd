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
	g.show_startup(true)
	await frame("title")
	g.startup.activate(2)
	await frame("achievements")
	g.startup.reopen()
	g.startup.activate(0)
	await create_timer(.80).timeout
	await frame("menu")
	g.open_gold_section(4)
	await frame("settings")
	g.open_gold_section(1)
	await frame("quick")
	g.show_home()
	g.screen.hide()
	g.camera.current=true
	g.state="menu"
	g.start_exploration()
	g.camera.position=g.exploration.mount.position+Vector3(2.3,3,5.7)
	g.camera.look_at(g.exploration.mount.position+Vector3(0,1,-6))
	g.camera.fov=52
	await frame("camp")
	g.screen.show()
	await frame("explore")
	g.screen.hide()
	g.exploration.live_world.tick(.2)
	var flock=g.exploration.live_world.animals
	var center=flock[12].node.position
	g.camera.position=center+Vector3(-3.72,1.28,3.05)
	g.camera.look_at(center+Vector3(.67,.58,0))
	g.camera.fov=36
	await frame("herd")
	g.end_exploration()
	g.start()
	g.camera.current=true
	g.camera.fov=43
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
	# Capture an actual race with the normal follow camera, HUD and AI starting grid.
	g.screen.show()
	g.start()
	g.countdown=0.
	for i in range(168):
		g._physics_process(1./60.)
		g._process(1./60.)
	await physics_frame
	await frame("gameplay")
	var seen={}
	for o in g.hazards:
		var shot=o.kind
		if o.title=="СҮРЛЭН ХААЛГА":shot="slalom"
		if o.title=="СҮРЛЭН СААД":shot="brush"
		if seen.has(shot):continue
		seen[shot]=true
		g.distance=o.d-14.
		g.speed=11.
		g.lateral=0.
		g.gameplay_camera.deactivate(g.camera)
		for rival in g.rivals:rival.hide()
		for i in range(16):
			g.race_step(1./60.)
			g.place_camera(1./60.)
			g.game_hud._process(1./60.)
		await physics_frame
		await frame(shot)
		if seen.size()==6:break
	quit()
