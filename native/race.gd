extends Node3D
const Horse = preload("res://horse.gd")
const Scale=preload("res://model_scale.gd")
const DerbyHUD=preload("res://derby_hud.gd")
const RIDER_NAMES=["ТҮМЭН · ХӨХ","САРУУЛ · УЛААН","БААТАР · НОГООН","АЛТАН · ШАРГАЛ"]
const RIDER_COLORS=[Color("#124990"),Color("#a62229"),Color("#165f36"),Color("#b77321")]
var rider_variant:=0
var rider_choice:OptionButton
var game_hud:Control
var pause_button:Button
var race_audio:AudioStreamPlayer
var hoof_recording:AudioStreamPlayer
var crowd_recording:AudioStreamPlayer
var finish_recording:AudioStreamPlayer
var spectator_body_mm:MultiMesh
var spectator_head_mm:MultiMesh
var spectator_arm_mm:MultiMesh
var spectator_body_base: Array[Transform3D]=[]
var spectator_head_base: Array[Transform3D]=[]
var spectator_arm_base: Array[Transform3D]=[]
var spectator_phase: PackedFloat32Array=PackedFloat32Array()
const ROCK_MODEL=preload("res://assets/rock/rock_07_1k.gltf")
const PINE_MODEL=preload("res://assets/pine.glb")
const LOG_MODEL=preload("res://assets/log.glb")
const GER_MODEL=preload("res://assets/ger.glb")
const CROWD_MODEL=preload("res://assets/mongol-crowd.glb")
const HORSE_NAMES=["Хүрэн","Хээр","Хонгор","Хар"]
const HORSE_STATS=["Хурд +++  |  Тэсвэр ++","Хурд ++  |  Тэсвэр +++","Хурд ++++  |  Тэсвэр +","Хурд ++  |  Үсрэлт +++"]
var horse_variant:=0
var horse_choice: OptionButton
var horse_details: Label
var jump_buffer:=0.0
var jump_held:=false
var jumps_cleared:=0
const LENGTHS := [900.0,1200.0,1500.0,1800.0,2300.0]
const MAX_SPEED := 15.0
const JUMP_SPEED := 4.8
const GRAVITY := 9.81
const RACE_COUNTS := [8,10,12,14,16]
var unlock:=0
var career:=true
var free_ride:=false
var course_choice:OptionButton
var mode_choice:OptionButton
var advance_pending:=false
var custom_cache:Dictionary={}

func custom_scene(name:String)->PackedScene:
	if custom_cache.has(name):
		return custom_cache[name]
	var path:="res://assets/custom/"+name+".glb"
	if not FileAccess.file_exists(path):
		return load(path) if ResourceLoader.exists(path) else null
	var doc:=GLTFDocument.new()
	var gs:=GLTFState.new()
	var err:=doc.append_from_buffer(FileAccess.get_file_as_bytes(path),"",gs)
	if err!=OK:
		push_error("Model import failed: "+name)
		return null
	var node:=doc.generate_scene(gs)
	var packed:=PackedScene.new()
	packed.pack(node)
	node.free()
	custom_cache[name]=packed
	return packed
const NAMES := ["СУМЫН НААДАМ","АЙМГИЙН НААДАМ","БҮСИЙН ХУРД","ИХ ХУРД","УЛСЫН НААДАМ"]
var track := 0
var state := "menu"
var course: Node3D
var player: Node3D
var rivals: Array[Node3D] = []
var obstacles: Array[Dictionary] = []
var camera: Camera3D
var sun_light: DirectionalLight3D
var quality_choice: OptionButton
var quality_index:=1
var hud: Label
var notice: Label
var panel: PanelContainer
var home:Control
var home_bg:TextureRect
var menu_back:Button
var menu_section:="home"
var settings_box:VBoxContainer
var menu_font:Font
var menu_gold:=Color("#d4b16a")
var home_buttons:Array[Button]=[]
var home_index:=0
var section_controls:Array[Control]=[]
var menu_emblem:TextureRect
var menu_title: Label
var menu_sub: Label
var track_row: HBoxContainer
var play_button: Button
var speed := 0.0
var energy := 100.0
var distance := 0.0
var lateral := 0.0
var air := 0.0
var vert := 0.0
var clock := 0.0
var countdown := 3.0
var penalty := 0.0
var jump_cooldown := 0.0
var score := 0
var toast_time := 0.0
var rng := RandomNumberGenerator.new()
var grass: StandardMaterial3D
var rock: StandardMaterial3D
var path_mat: StandardMaterial3D
var sky_env: Environment
var dust: GPUParticles3D
var screen: CanvasLayer
const NET_PORT := 27844
var online := false
var connected := false
var net_status: Label
var difficulty_hint: Label
var progress_bar: ProgressBar
var fuel_bar: ProgressBar
var address: LineEdit
var online_row: HBoxContainer
var host_btn: Button
var join_btn: Button
var leave_btn: Button
var remote_horses: Dictionary = {}
var remote_snapshots: Dictionary = {}
var net_tick := 0.0
var peer_ids: Array[int] = []
var race_id := 0
var online_started := false
var network_test := false

func apply_graphics_quality(save_setting:bool=true)->void:
	# 0 = Low, 1 = Optimized, 2 = High. All modes keep the Compatibility renderer.
	var shadow_sizes: Array[int]=[1024,2048,4096]
	var shadow_ranges: Array[float]=[65.0,115.0,155.0]
	var camera_ranges: Array[float]=[500.0,900.0,1200.0]
	var fps_caps: Array[int]=[45,60,120]
	if is_instance_valid(sun_light):
		sun_light.shadow_enabled=quality_index>0
		sun_light.directional_shadow_max_distance=shadow_ranges[quality_index]
		RenderingServer.directional_shadow_atlas_set_size(shadow_sizes[quality_index],true)
	if is_instance_valid(camera):
		camera.far=camera_ranges[quality_index]
	Engine.max_fps=fps_caps[quality_index]
	if save_setting:
		var cfg:=ConfigFile.new()
		cfg.set_value("graphics","quality",quality_index)
		cfg.save("user://settings.cfg")
	if is_instance_valid(quality_choice) and quality_choice.selected!=quality_index:
		quality_choice.select(quality_index)

func build_race_audio()->void:
	# Procedural, dependency-free hoof rhythm and soft steppe wind loop.
	var rate:=22050
	var frames:=26460
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=rate
	wav.stereo=false
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin=0
	wav.loop_end=frames
	var bytes:=PackedByteArray()
	bytes.resize(frames*2)
	for i in range(frames):
		var t:=float(i)/rate
		var wind:float=(sin(t*2.1)+sin(t*3.7)*0.45+sin(t*7.2)*0.18)*0.018
		var hoof:=0.0
		for beat_value in [0.04,0.27,0.53,0.79]:
			var phase:float=t-float(beat_value)
			if phase>=0.0 and phase<0.13:
				var envelope:=exp(-phase*34.0)
				var thud:=sin(TAU*(72.0+phase*110.0)*phase)*envelope*0.24
				var snap:=sin(TAU*620.0*phase)*exp(-phase*92.0)*0.055
				hoof+=thud+snap
		var sample:=clampf(wind+hoof,-0.9,0.9)
		bytes.encode_s16(i*2,roundi(sample*32767.0))
	wav.data=bytes
	race_audio=AudioStreamPlayer.new()
	race_audio.name="ProceduralRaceAmbience"
	race_audio.stream=wav
	race_audio.volume_db=-19.0
	add_child(race_audio)
	# Optional CC0 field recordings are loaded when the user supplies the files.
	var audio_dir:="res://assets/audio/"
	if FileAccess.file_exists(audio_dir+"horse-gallop.ogg"):
		hoof_recording=AudioStreamPlayer.new()
		hoof_recording.name="RecordedHorseGallop"
		hoof_recording.stream=load(audio_dir+"horse-gallop.ogg")
		hoof_recording.volume_db=-14.0
		add_child(hoof_recording)
		hoof_recording.finished.connect(_loop_hoof_recording)
	if FileAccess.file_exists(audio_dir+"naadam-crowd.ogg"):
		crowd_recording=AudioStreamPlayer.new()
		crowd_recording.name="RecordedOutdoorCrowd"
		var crowd_stream:=load(audio_dir+"naadam-crowd.ogg") as AudioStreamOggVorbis
		if crowd_stream:
			crowd_stream.loop=true
			crowd_recording.stream=crowd_stream
			crowd_recording.volume_db=-23.0
			add_child(crowd_recording)
	if FileAccess.file_exists(audio_dir+"crowd-cheer.ogg"):
		finish_recording=AudioStreamPlayer.new()
		finish_recording.name="RecordedFinishCheer"
		finish_recording.stream=load(audio_dir+"crowd-cheer.ogg")
		finish_recording.volume_db=-8.0
		add_child(finish_recording)

func _loop_hoof_recording()->void:
	if state=="race" and is_instance_valid(hoof_recording):
		hoof_recording.play()

func start_race_audio()->void:
	if is_instance_valid(hoof_recording):
		hoof_recording.play()
	elif is_instance_valid(race_audio):
		race_audio.play()
	if is_instance_valid(crowd_recording) and not crowd_recording.playing:
		crowd_recording.play()

func stop_race_audio()->void:
	for player_audio in [race_audio,hoof_recording,crowd_recording]:
		if is_instance_valid(player_audio) and player_audio.playing:
			player_audio.stop()

func mat(c: Color, rough := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func mesh_node(parent: Node3D, mesh: Mesh, p: Vector3, material: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material
	parent.add_child(n)
	n.position = p
	return n

func box(parent:Node3D,p:Vector3,size:Vector3,m:Material) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return mesh_node(parent,b,p,m)

func ball(parent:Node3D,p:Vector3,size:Vector3,m:Material) -> MeshInstance3D:
	var b := SphereMesh.new()
	b.radius=0.5
	b.height=1.0
	b.radial_segments=12
	b.rings=6
	var n := mesh_node(parent,b,p,m)
	n.scale=size
	return n

func curve(d:float) -> float:
	return 9.0*sin(d*0.007)+4.0*sin(d*0.021)+1.8*sin(d*0.044)
func height(d:float) -> float:
	return 1.4*sin(d*0.012)+0.65*sin(d*0.035)+0.24*sin(d*0.075)

func _ready() -> void:
	build_race_audio()
	var save:=ConfigFile.new()
	if save.load("user://career.cfg")==OK:
		unlock=clampi(int(save.get_value("career","unlocked",0)),0,4)
	var settings:=ConfigFile.new()
	if settings.load("user://settings.cfg")==OK:
		quality_index=clampi(int(settings.get_value("graphics","quality",1)),0,2)
	camera = Camera3D.new()
	add_child(camera)
	camera.fov=73
	camera.far=900
	camera.current=true
	var sun:=DirectionalLight3D.new()
	sun_light=sun
	add_child(sun)
	sun.rotation_degrees=Vector3(-41,-36,0)
	sun.light_color=Color("#fff0cf")
	sun.light_energy=0.83
	sun.light_angular_distance=0.65
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=115
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	var world:=WorldEnvironment.new()
	add_child(world)
	sky_env=Environment.new()
	sky_env.background_mode=Environment.BG_SKY
	var sky:=Sky.new()
	var sky_mat:=ShaderMaterial.new()
	sky_mat.shader=preload("res://sky.gdshader")
	sky_mat.set_shader_parameter("panorama",preload("res://assets/alps.hdr"))
	sky.sky_material=sky_mat
	sky_env.sky=sky
	sky_env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky_env.ambient_light_color=Color("#d1e6f1")
	sky_env.ambient_light_energy=0.33
	sky_env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	sky_env.tonemap_exposure=0.94
	sky_env.tonemap_white=1.25
	sky_env.ssao_enabled=RenderingServer.get_current_rendering_method()=="forward_plus"
	sky_env.ssao_radius=1.35
	sky_env.ssao_intensity=1.25
	sky_env.fog_enabled=true
	sky_env.fog_light_color=Color("#9db9d1")
	sky_env.fog_sky_affect=0.0
	sky_env.fog_density=0.0018
	world.environment=sky_env
	apply_graphics_quality(false)
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_failed)
	multiplayer.server_disconnected.connect(_failed)
	build_ui()
	build_course()
	place_camera(0.0, true)
	if "--race-flow-test" in OS.get_cmdline_user_args():
		start()
		assert(state=="race" and countdown>3.0 and rivals.size()==RACE_COUNTS[track]-1)
		assert(game_hud.countdown>3.0 and game_hud.race_name==NAMES[track] and game_hud.horse_name==HORSE_NAMES[horse_variant])
		assert(camera.fov==52.0,"Starting-grid cinematic camera FOV was not applied")
		var start_lanes:Dictionary={}
		for h in rivals:
			var lane:=snappedf(float(h.get_meta("x")),0.01)
			start_lanes[lane]=true
		assert(start_lanes.size()>=mini(4,rivals.size()))
		race_step(0.5)
		assert(notice.text=="3")
		race_step(1.0)
		assert(notice.text=="2")
		race_step(1.0)
		assert(notice.text=="1")
		race_step(0.6)
		assert(notice.text=="ЯВ!")
		race_step(0.2)
		race_step(0.2)
		assert(clock>0 and countdown<=0)
		print("RACE FLOW TEST OK  grid=",start_lanes.size()," rivals=",rivals.size())
		get_tree().quit(0)
	if "--audio-test" in OS.get_cmdline_user_args():
		assert(race_audio!=null and race_audio.stream is AudioStreamWAV,"Procedural fallback audio missing")
		var has_hoof:=is_instance_valid(hoof_recording) and hoof_recording.stream!=null
		var has_crowd:=is_instance_valid(crowd_recording) and crowd_recording.stream!=null
		var has_finish:=is_instance_valid(finish_recording) and finish_recording.stream!=null
		print("AUDIO ROUTING TEST OK | recorded_hoof=",has_hoof," recorded_crowd=",has_crowd," recorded_finish=",has_finish," | fallback=true")
		get_tree().quit(0)
	if "--rig-test" in OS.get_cmdline_user_args():
		var all_horses:Array[Node3D]=[player]
		all_horses.append_array(rivals)
		for mount_node in all_horses:
			assert(mount_node.horse_skeleton!=null,"Horse model missing Skeleton3D")
			assert(mount_node.anim!=null and mount_node.anim.has_animation("Gallop"),"Horse model missing Gallop clip")
		assert(player.human_skeleton!=null,"Mounted rider missing Skeleton3D")
		assert(player.rider_anim!=null and player.rider_clips.has("gallop"),"Mounted rider missing Gallop animation")
		assert(player.rider_clips.has("idle"),"Mounted rider missing Idle animation")
		print("RIG VALIDATION OK | horses=",all_horses.size()," | horse and rider skeletons + animation clips verified")
		get_tree().quit(0)
	if "--crowd-test" in OS.get_cmdline_user_args():
		assert(is_instance_valid(spectator_body_mm) and is_instance_valid(spectator_head_mm) and is_instance_valid(spectator_arm_mm))
		assert(spectator_phase.size()>0 and (spectator_arm_base.is_empty() or spectator_arm_base.size()==spectator_phase.size()*2))
		assert(not (spectator_body_mm.mesh is CapsuleMesh),"Naadam crowd should use the textured Mongolian character asset")
		var before:=spectator_body_mm.get_instance_transform(0)
		animate_spectators(0.37)
		var after:=spectator_body_mm.get_instance_transform(0)
		assert(before.origin.distance_to(after.origin)>0.00001 or before.basis.get_euler().distance_to(after.basis.get_euler())>0.00001,"Spectator instance did not animate")
		print("CROWD ANIMATION TEST OK | people=",spectator_phase.size())
		get_tree().quit(0)
	if "--finish-test" in OS.get_cmdline_user_args():
		start()
		countdown=0.0
		distance=LENGTHS[track]-0.2
		speed=12.0
		race_step(0.1)
		assert(state=="result" and menu_section=="result")
		assert(is_instance_valid(course.get_node_or_null("NaadamFinishConfetti")))
		assert(menu_sub.text.contains("МЕДАЛЬ") or menu_sub.text.contains("БАРИА АМЖИЛТТАЙ"))
		place_camera(0.2)
		assert(camera.fov<61.0)
		print("FINISH PRESENTATION TEST OK  result=",menu_title.text)
		get_tree().quit(0)
	if "--performance-test" in OS.get_cmdline_user_args():
		start()
		countdown=0.0
		var memory_before:=OS.get_static_memory_usage()
		var started:=Time.get_ticks_usec()
		for i in range(600):
			race_step(1.0/60.0)
		var elapsed_ms:=float(Time.get_ticks_usec()-started)/1000.0
		var memory_after:=OS.get_static_memory_usage()
		assert(distance>40.0 and player!=null and rivals.size()>0)
		print("SIMULATION BENCH 600 ticks | wall_ms=",snappedf(elapsed_ms,0.1)," | avg_ms_per_tick=",snappedf(elapsed_ms/600.0,0.001)," | static_memory_delta_bytes=",memory_after-memory_before)
		print("NOTE: headless simulation benchmark; not a GPU/rendered FPS measurement.")
		get_tree().quit(0)
	if "--free-ride-test" in OS.get_cmdline_user_args():
		start_free_ride()
		assert(state=="race" and free_ride and rivals.size()>0)
		for h in rivals:
			assert(not h.visible)
		for i in range(600):
			race_step(0.016)
		assert(state=="race" and free_ride and distance>20 and clock>5)
		for o in obstacles:
			assert(o.used)
		print("FREE RIDE TEST OK  distance=",distance)
		get_tree().quit(0)
	if "--quality-test" in OS.get_cmdline_user_args():
		quality_index=0
		apply_graphics_quality(false)
		assert(not sun_light.shadow_enabled and camera.far==500.0 and Engine.max_fps==45)
		quality_index=1
		apply_graphics_quality(false)
		assert(sun_light.shadow_enabled and camera.far==900.0 and Engine.max_fps==60)
		quality_index=2
		apply_graphics_quality(false)
		assert(sun_light.shadow_enabled and camera.far==1200.0 and Engine.max_fps==120)
		quality_index=1
		apply_graphics_quality(false)
		print("GRAPHICS PRESET TEST OK")
		get_tree().quit()
	if "--scale-test" in OS.get_cmdline_user_args():
		var checked:=0
		for n in course.find_children("*","Node3D",true,false):
			if n.has_meta("size_m"):
				var b:=Scale.bounds(n)
				var expected:Vector3=n.get_meta("size_m")
				assert((b.size*n.scale-expected).length()<0.02)
				assert(n.scale.x>0 and absf(n.scale.x-n.scale.y)<0.0001 and absf(n.scale.y-n.scale.z)<0.0001)
				checked+=1
		start()
		countdown=0
		for i in range(140):race_step(0.016)
		for h in [player]+rivals:
			h.anim.advance(0.05)
			h.rider_anim.advance(0.05)
			h.animate(0.016,8.0,false,0.0)
			var sk:Skeleton3D=h.human_skeleton
			var hip:Vector3=h.trunk.to_local(sk.to_global(sk.get_bone_global_pose(sk.find_bone("Hips")).origin))
			assert(hip.distance_to(h.mount.position)<0.13)
			assert(hip.y>1.55)
			for name in ["Foot_L","Foot_R"]:
				var foot:Vector3=h.trunk.to_local(sk.to_global(sk.get_bone_global_pose(sk.find_bone(name)).origin))
				assert(absf(foot.x)>0.22 and foot.y>0.5 and foot.y<1.5)
		print("SCALE TEST: ",checked," calibrated props, ",rivals.size()+1," mounted riders")
		get_tree().quit(0 if checked>50 else 5)
	if "--ui-test" in OS.get_cmdline_user_args():
		assert(home.visible and not panel.visible)
		assert(home_bg.texture!=null)
		for name in ["fallen_log","broken_fence","naadam_banner"]:
			assert(custom_scene(name)!=null)
		for i in range(5):
			open_gold_section(i)
			assert(panel.visible and not home.visible)
			show_home()
		open_gold_section(0)
		start()
		assert(not home.visible and not panel.visible and game_hud.visible)
		toggle_pause()
		assert(state=="paused" and panel.visible)
		request_start()
		assert(state=="race" and not panel.visible)
		print("GOLD UI + THREE MODELS + PAUSE TEST OK")
		get_tree().quit()
	if "--visual-run" in OS.get_cmdline_user_args():
		start()
		countdown=0
		notice.text=""
	if "--smoke-test" in OS.get_cmdline_user_args():
		start()
		countdown=0.0
		for i in range(380):
			race_step(0.02)
		print("KHULEG SMOKE: distance=",distance," player=",is_instance_valid(player)," dust=",is_instance_valid(dust)," anim=",player.anim!=null," obstacles=",obstacles.size())
		get_tree().quit(0 if distance>20 and is_instance_valid(player) and is_instance_valid(dust) and player.anim!=null and obstacles.size()>=80 else 1)
	if "--jump-test" in OS.get_cmdline_user_args():
		start()
		countdown=0
		var log_d:=0.0
		for o in obstacles:
			if o.kind=="log":
				log_d=o.d
				break
		distance=log_d-4.2
		speed=10
		energy=0
		var e:=InputEventKey.new()
		e.physical_keycode=KEY_SPACE
		e.pressed=true
		_input(e)
		var peak:=0.0
		for i in range(75):
			race_step(0.016)
			peak=maxf(peak,air)
		print("JUMP TEST peak=",peak," clear=",jumps_cleared," distance=",distance)
		get_tree().quit(0 if peak>0.8 and peak<1.25 and jumps_cleared>0 else 3)
	if "--ai-test" in OS.get_cmdline_user_args():
		start()
		countdown=0
		for i in range(1600):
			race_step(0.025)
		var hits:=0
		var clears:=0
		for h in rivals:
			hits+=int(h.get_meta("ai_hits",0))
			clears+=int(h.get_meta("ai_jumps",0))
		print("AI TEST collisions=",hits," jumps=",clears)
		get_tree().quit(0 if hits>0 and clears>0 else 4)
	if "--net-host-test" in OS.get_cmdline_user_args():
		network_test=true
		host_online()
	if "--net-client-test" in OS.get_cmdline_user_args():
		network_test=true
		address.text="127.0.0.1"
		join_online()

func build_course() -> void:
	if is_instance_valid(course):
		remove_child(course)
		course.queue_free()
	course=Node3D.new()
	add_child(course)
	rivals.clear()
	remote_horses.clear()
	remote_snapshots.clear()
	obstacles.clear()
	rng.seed=4829+track*719
	var ground_colors: Array[Color]=[Color("#74894d"),Color("#b39a66"),Color("#b7d0dc"),Color("#74894d"),Color("#718090")]
	var road_colors: Array[Color]=[Color("#c1a477"),Color("#d4b389"),Color("#a9b9c5"),Color("#c6a077"),Color("#626b73")]
	grass=mat(ground_colors[track])
	path_mat=mat(road_colors[track])
	rock=mat(Color("#77796c"))
	var pine:=mat(Color("#314f35"))
	var bark:=mat(Color("#72583e"))
	var felt:=mat(Color("#e6ddc4"))
	var roof:=mat(Color("#b94f39"))
	var boundary:=mat(road_colors[track].lightened(0.32))
	# Long continuous terrain mesh, sculpted hills and a separate smooth curved road.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rt:=SurfaceTool.new()
	rt.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-10,int(LENGTHS[track]/3)+45):
		var a:=float(i)*3.0
		var b:=a+3.0
		var h_a:=height(a)
		var h_b:=height(b)
		for j in range(-28,28):
			var x:=float(j)*5.0
			var x2:=x+5.0
			var v0:=Vector3(x,h_a+land_height(x-curve(a),a),-a)
			var v1:=Vector3(x2,h_a+land_height(x2-curve(a),a),-a)
			var v2:=Vector3(x,h_b+land_height(x-curve(b),b),-b)
			var v3:=Vector3(x2,h_b+land_height(x2-curve(b),b),-b)
			st.set_color(ground_colors[track].lightened(0.08*sin(a*0.06+j)))
			for v in [v0,v2,v1,v1,v2,v3]:
				st.set_uv(Vector2(v.x,v.z)/2.0)
				st.add_vertex(v)
		var c1:=curve(a)
		var c2:=curve(b)
		for v in [Vector3(c1-7.4,h_a+0.11,-a),Vector3(c2-7.4,h_b+0.11,-b),Vector3(c1+7.4,h_a+0.11,-a),Vector3(c1+7.4,h_a+0.11,-a),Vector3(c2-7.4,h_b+0.11,-b),Vector3(c2+7.4,h_b+0.11,-b)]:
			rt.set_uv(Vector2(v.x,v.z)/2.0)
			rt.add_vertex(v)
	st.generate_normals()
	rt.generate_normals()
	st.generate_tangents()
	rt.generate_tangents()
	var terrain_mat:=ShaderMaterial.new()
	terrain_mat.shader=preload("res://land.gdshader")
	terrain_mat.set_shader_parameter("base_color",[Color("#bdce97"),Color("#e6b77b"),Color("#e0eaf1"),Color("#c5d4a0"),Color("#a9b5bd")][track])
	terrain_mat.set_shader_parameter("ground_texture",preload("res://assets/meadow-grass.jpg") if track!=1 else preload("res://assets/grass.jpg"))
	terrain_mat.set_shader_parameter("normal_texture",preload("res://assets/meadow-normal.jpg"))
	terrain_mat.set_shader_parameter("use_normal",track!=1)
	terrain_mat.set_shader_parameter("tile_size",2.9)
	terrain_mat.set_shader_parameter("snow",0.82 if track==2 else 0.0)
	var road_surface:=ShaderMaterial.new()
	road_surface.shader=preload("res://land.gdshader")
	road_surface.set_shader_parameter("base_color",[Color("#fff2d8"),Color("#f3d1a0"),Color("#f0f3f8"),Color("#fff2ce"),Color("#959ca2")][track])
	road_surface.set_shader_parameter("ground_texture",preload("res://assets/gravel-road.jpg"))
	road_surface.set_shader_parameter("normal_texture",preload("res://assets/gravel-road-normal.jpg"))
	road_surface.set_shader_parameter("road_mode",true)
	road_surface.set_shader_parameter("tile_size",4.3)
	road_surface.set_shader_parameter("use_normal",true)
	road_surface.set_shader_parameter("grain",0.28)
	mesh_node(course,st.commit(),Vector3.ZERO,terrain_mat)
	mesh_node(course,rt.commit(),Vector3.ZERO,road_surface)
	# Roadside pennants and scenic objects.
	for d in range(-5,int(LENGTHS[track])+140,18):
		var z:=float(d)
		for side in [-1,1]:
			var x:float=curve(z)+side*8.3
			box(course,Vector3(x,height(z)+0.52,-z),Vector3(0.11,1.05,0.11),bark)
			box(course,Vector3(x,height(z)+1.1,-z),Vector3(0.32,0.32,0.10),boundary)
			if int(d/18)%5==0:
				var xx:float=curve(z)+side*rng.randf_range(15,27)
				var p:=Vector3(xx,height(z)+land_height(xx-curve(z),z),-z)
				if track==2 or track==0:
					build_tree(p,pine,bark)
				elif track==3 or int(d/18)%10==0 and track!=4:
					build_ger(p,felt,roof,bark)
				else:
					real_rock(p,Vector3(2.1,1.4,1.6))
	# Textured rolling steppe in the foreground; photographic HDR sky contains
	# naturally detailed mountain ridgelines rather than flat colored polygons.
	build_meadow()
	# Authored procedural challenge sections: narrow alternating openings, logs,
	# water crossings, moving hazards and risky stamina pickups.
	var water:=ShaderMaterial.new()
	water.shader=preload("res://water.gdshader")
	var logmat:=mat(Color("#5c4026"))
	for d in range(65,int(LENGTHS[track])-60,32-track*3):
		var section:=int(d/23)%8
		var safe_x:= -4.6 if section%2==0 else 4.6
		if section==0 or section==1 or section==4:
			for lane in [-5,-2.5,0,2.5,5]:
				if absf(float(lane)-safe_x)>2.25:
					var p:=Vector3(curve(d)+lane,height(d)+0.48,-d)
					var n:=real_rock(p-Vector3(0,0.48,0),Vector3(2.3,1.35,1.9))
					n.rotation.y=rng.randf_range(0,TAU)
					obstacles.append({"d":float(d),"x":float(lane),"kind":"rock","node":n,"used":false,"width":1.45})
		elif section==2 or section==5:
			var p:=Vector3(curve(d),height(d)+0.26,-d)
			var n:=real_log(p-Vector3(0,0.26,0),section==5)
			obstacles.append({"d":float(d),"x":0.0,"kind":"log","node":n,"used":false,"width":8.0})
		elif section==3:
			var n:=box(course,Vector3(curve(d),height(d)+0.15,-d),Vector3(14.6,0.10,4.3),water)
			obstacles.append({"d":float(d),"x":0.0,"kind":"water","node":n,"used":false,"width":8.0})
		elif section==6:
			var n:=real_rock(Vector3(curve(d),height(d),-d),Vector3(2.85,1.45,2.0))
			obstacles.append({"d":float(d),"x":0.0,"kind":"moving","node":n,"used":false,"width":1.7})
		else:
			var x:=rng.randf_range(-5.4,5.4)
			var n:=box(course,Vector3(curve(d)+x,height(d)+0.1,-d),Vector3(1.6,0.17,2),mat(Color("#42bba4")))
			obstacles.append({"d":float(d),"x":x,"kind":"boost","node":n,"used":false,"width":1.05})
		for i in range(2):
			var td:=float(d+7+i*4)
			var tx:=safe_x
			var coin:Node3D
			var shagai:=custom_scene("shagai")
			if shagai:
				coin=shagai.instantiate()
				course.add_child(coin)
				Scale.fit(coin,Vector3(curve(td)+tx,height(td)+0.38,-td),Vector3(0.12,0.18,0.24))
			else:
				var token:=TorusMesh.new()
				token.inner_radius=0.13
				token.outer_radius=0.27
				coin=mesh_node(course,token,Vector3(curve(td)+tx,height(td)+0.65,-td),mat(Color("#eab951"),0.27))
			set_model_range(coin,65.0)
			coin.rotation.x=0.0
			obstacles.append({"d":td,"x":tx,"kind":"coin","node":coin,"used":false,"width":0.78})
	build_gate(12.0,felt,roof,bark,false)
	build_gate(LENGTHS[track],felt,roof,bark,true)
	build_festival(felt,bark)
	for d in range(100,int(LENGTHS[track]),250):
		for side in [-1,1]:
			var ridge_scene:=custom_scene("mountain")
			if not ridge_scene:
				continue
			var ridge:Node3D=ridge_scene.instantiate()
			course.add_child(ridge)
			Scale.fit(ridge,Vector3(side*190,height(d)+land_height(side*190,float(d))-9,-d),Vector3(185 if track!=2 else 235,0,0),rng.randf_range(-0.3,0.3),0)
			set_model_range(ridge,720.0)

	player=Horse.new()
	course.add_child(player)
	player.build(Color("#9c6037"),RIDER_COLORS[rider_variant],8,horse_variant)
	for i in range(0 if online else RACE_COUNTS[track]-1):
		var h:=Horse.new()
		course.add_child(h)
		var colors: Array[Color]=[Color("#4b3a32"),Color("#c1a17c"),Color("#a54d2f"),Color("#d1c6ab"),Color("#43474a")]
		h.build(colors[i%colors.size()],RIDER_COLORS[(i+1)%4],i+1,i%4)
		h.set_meta("d",-float(i/4)*2.8)
		h.set_meta("current_v",0.0)
		h.set_meta("x",[-5.35,-2.75,2.75,5.35][i%4])
		h.set_meta("v",11.4+track*0.55+float(i%5)*0.35)
		h.set_meta("ai_skill",0.55+0.07*track+0.025*(i%5))
		h.set_meta("ai_air",0.0)
		h.set_meta("ai_vert",0.0)
		h.set_meta("ai_energy",100.0)
		h.set_meta("ai_penalty",0.0)
		h.set_meta("ai_hits",0)
		h.set_meta("ai_jumps",0)
		h.set_meta("ai_passed",{})
		rivals.append(h)
	var particle:=GPUParticles3D.new()
	particle.amount=50
	particle.lifetime=0.65
	particle.position=Vector3(0,0.16,0.8)
	var pm:=ParticleProcessMaterial.new()
	pm.direction=Vector3(0,0.4,1)
	pm.spread=38
	pm.initial_velocity_min=1
	pm.initial_velocity_max=3
	pm.gravity=Vector3(0,-1.2,0)
	pm.scale_min=0.5
	pm.scale_max=1.4
	particle.process_material=pm
	var dp:=SphereMesh.new()
	dp.radius=0.14
	dp.height=0.28
	var dm:=mat(Color(0.68,0.54,0.36,0.35))
	dm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	dp.material=dm
	particle.draw_pass_1=dp
	particle.emitting=false
	player.add_child(particle)
	dust=particle
	distance=0
	lateral=0
	air=0
	vert=0
	speed=0
	energy=100
	clock=0
	score=0
	penalty=0
	jump_cooldown=0
	jump_buffer=0
	jump_held=false
	jumps_cleared=0
	position_horses(0.0,0.0)

func land_height(x:float,d:float)->float:
	var edge:=maxf(0,absf(x)-8.0)
	var fade:=smoothstep(0.0,20.0,edge)
	var far:=smoothstep(22.0,110.0,edge)
	var h:=1.1*sin(x*0.067+d*0.018)+0.72*sin(x*0.14-d*0.064)+0.32*sin(x*0.38+d*0.15)
	var hill:=4.2+3.5*sin(d*0.010+x*0.031)+2.0*sin(d*0.024-x*0.062)
	return fade*h+far*hill

func mountain_height(x:float,d:float)->float:
	var t:=clampf((absf(x)-55)/110,0,1)
	var ridge:=sin(d*0.013+x*0.05)*0.55+sin(d*0.036-x*0.1)*0.20+sin(d*0.08+x*0.15)*0.10
	return t*(21.0+ridge*29.0)*(1.55 if track==2 else 1.0)+land_height(x,d)


func build_meadow()->void:
	if track in [1,2,4]:
		return
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(9):
		var a:=float(i)*2.39996
		var root:=Vector3(cos(a)*0.10,0,sin(a)*0.10)
		var dir:=Vector3(cos(a),0,sin(a))
		var side:=Vector3(-sin(a),0,cos(a))
		var h:=0.28+0.10*sin(i*3.2)
		var mid:=root+Vector3(0,h*0.56,0)+dir*0.055
		var tip:=root+Vector3(0,h,0)+dir*0.13
		for v in [root-side*0.019,mid-side*0.012,root+side*0.019,root+side*0.019,mid-side*0.012,mid+side*0.012,mid-side*0.012,tip,mid+side*0.012]:
			st.set_color(Color.WHITE)
			st.add_vertex(v)
	st.generate_normals()
	var mesh:=st.commit()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://meadow.gdshader")
	material.set_shader_parameter("green",Color("#77923e"))
	for start_d in range(-30,int(LENGTHS[track])+60,40):
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=1350
		for i in range(mm.instance_count):
			var d:=float(start_d)+rng.randf_range(0,40)
			var x:=rng.randf_range(8.5,34.0)*(-1 if i%2==0 else 1)
			var k:=rng.randf_range(0.40,1.15)
			var y:=height(d)+land_height(x,d)+0.02
			var p:=Vector3(curve(d)+x,y,-d)
			mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*k),p-Vector3(0,0,-float(start_d))))
			var tint:=rng.randf_range(0.70,1.15)
			mm.set_instance_color(i,Color(tint,tint,rng.randf_range(0.62,1.0)))
		var inst:=MultiMeshInstance3D.new()
		inst.multimesh=mm
		inst.position=Vector3(0,0,-float(start_d))
		inst.material_override=material
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end=95
		inst.visibility_range_end_margin=18
		course.add_child(inst)

func build_tree(p:Vector3,_pine:Material,_bark:Material)->void:
	var n:=PINE_MODEL.instantiate() as Node3D
	course.add_child(n)
	var tall:=rng.randf_range(4.5,7.5)
	Scale.fit(n,p,Vector3(tall*0.57,tall,tall*0.57),rng.randf_range(0,TAU))
	set_model_range(n,190.0)

func set_model_range(n:Node,limit:float)->void:
	if n is GeometryInstance3D:
		n.visibility_range_end=limit
		n.visibility_range_end_margin=12.0
	for c in n.get_children():
		set_model_range(c,limit)

func real_rock(p:Vector3,size:Vector3)->Node3D:
	var n:=ROCK_MODEL.instantiate() as Node3D
	course.add_child(n)
	Scale.fit(n,p,size)
	set_model_range(n,135.0)
	return n

func real_log(p:Vector3,broken:bool=false)->Node3D:
	var prefab:=custom_scene("broken_fence" if broken else "fallen_log")
	if prefab:
		var group:=Node3D.new()
		course.add_child(group)
		group.position=p
		var count:=9 if broken else 6
		var pitch:=14.6/float(count)
		for i in range(count):
			var piece:Node3D=prefab.instantiate()
			group.add_child(piece)
			Scale.fit(piece,Vector3(-7.3+pitch*(i+0.5),0,0),Vector3(pitch,0,0),0.0,0)
			set_model_range(piece,145.0)
		return group
	var holder:=Node3D.new()
	course.add_child(holder)
	holder.position=p
	for i in range(10):
		var n:=LOG_MODEL.instantiate() as Node3D
		holder.add_child(n)
		Scale.fit(n,Vector3(-6.57+i*1.46,0,0),Vector3(1.46,0,0),0.0,0)
		set_model_range(n,150.0)
	return holder

func build_ger(p:Vector3,_felt:Material,_roof:Material,_bark:Material)->void:
	var custom:=ResourceLoader.exists("res://assets/custom/ger.glb")
	var prefab:PackedScene=load("res://assets/custom/ger.glb") if custom else GER_MODEL
	var n:=prefab.instantiate() as Node3D
	course.add_child(n)
	var diameter:=rng.randf_range(5.2,6.2)
	Scale.fit(n,p,Vector3(diameter,0,0),rng.randf_range(-0.6,0.6),0)
	set_model_range(n,220.0)


func flag(parent:Node3D,p:Vector3,c:Color,height_m:=3.6)->void:
	var pole:=mat(Color("#ad7b38"),0.42)
	box(parent,p+Vector3(0,height_m/2,0),Vector3(0.09,height_m,0.09),pole)
	var plane:=PlaneMesh.new()
	plane.size=Vector2(0.96,1.7)
	plane.orientation=PlaneMesh.FACE_Z
	plane.subdivide_width=10
	plane.subdivide_depth=10
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://pennant.gdshader")
	cloth.set_shader_parameter("cloth_color",c)
	mesh_node(parent,plane,p+Vector3(0.48,height_m-0.93,0),cloth)
	ball(parent,p+Vector3(0,height_m,0),Vector3(0.24,0.24,0.24),mat(Color("#efbd52"),0.3))

func build_gate(d:float,_felt:Material,_roof:Material,_bark:Material,finish:bool=true)->void:
	var x:=curve(d)
	var y:=height(d)
	if ResourceLoader.exists("res://assets/custom/gate.glb"):
		var prefab:PackedScene=load("res://assets/custom/gate.glb")
		var gate:=prefab.instantiate() as Node3D
		course.add_child(gate)
		Scale.fit(gate,Vector3(x,y,-d),Vector3(16.2+track*0.65,0,0),0.0,0)
		var label:=Label3D.new()
		label.text="БАРИА" if finish else "ГАРАА"
		label.font_size=90
		label.pixel_size=0.008
		var gate_size:Vector3=gate.get_meta("size_m")
		label.position=Vector3(x,y+gate_size.y*0.72,-d+gate_size.z/2+0.04)
		label.modulate=Color("#fff2a2")
		course.add_child(label)
		return
	var blue:=mat(Color("#154d96"),0.48)
	var gold:=mat(Color("#e5b24b"),0.40)
	var red:=mat(Color("#b5292a"),0.62)
	for side in [-1,1]:
		var xx:float=x+side*7.2
		box(course,Vector3(xx,y+2.75,-d),Vector3(0.65,5.5,0.65),red)
		box(course,Vector3(xx,y+0.3,-d),Vector3(1.1,0.6,1.0),gold)
		for i in range(1,6):
			box(course,Vector3(xx,y+0.76*i,-d),Vector3(0.73,0.105,0.73),gold)
		flag(course,Vector3(xx+side*0.6,y,-d),Color("#b92c2c"),7.2)
	# Architectural timber race arch with blue panel and geometric golden adornment.
	box(course,Vector3(x,y+5.05,-d),Vector3(15.4,1.25,0.48),blue)
	box(course,Vector3(x,y+5.71,-d),Vector3(15.8,0.19,0.56),gold)
	box(course,Vector3(x,y+4.39,-d),Vector3(15.8,0.19,0.56),gold)
	for side in [-1,1]:
		for i in range(4):
			var xx:float=x+side*(4.5+i*0.60)
			var gem:=box(course,Vector3(xx,y+5.04,-d+0.27),Vector3(0.30,0.30,0.09),gold)
			gem.rotation.z=PI/4
	var lab:=Label3D.new()
	lab.text="ХҮЛЭГ  •  БАРИА" if finish else "ХҮЛЭГ  •  ГАРАА"
	lab.font_size=100
	lab.pixel_size=0.013
	lab.position=Vector3(x,y+5.05,-d+0.28)
	lab.modulate=Color("#ffd36a")
	course.add_child(lab)

func finish_burst()->void:
	if not is_instance_valid(player) or not is_instance_valid(course):
		return
	var burst:=GPUParticles3D.new()
	burst.name="NaadamFinishConfetti"
	burst.one_shot=true
	burst.amount=72
	burst.lifetime=2.1
	burst.explosiveness=0.94
	var process:=ParticleProcessMaterial.new()
	process.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius=1.15
	process.direction=Vector3(0,1,0)
	process.spread=180.0
	process.initial_velocity_min=2.8
	process.initial_velocity_max=6.5
	process.gravity=Vector3(0,-4.2,0)
	process.angular_velocity_min=-5.0
	process.angular_velocity_max=5.0
	burst.process_material=process
	var confetti:=QuadMesh.new()
	confetti.size=Vector2(0.11,0.19)
	var gold:=StandardMaterial3D.new()
	gold.albedo_color=Color("#e9bd61")
	gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	confetti.material=gold
	burst.draw_pass_1=confetti
	course.add_child(burst)
	burst.position=player.position+Vector3(0,1.5,0)
	burst.emitting=true
	player.rider.rotation.x=-0.24
	player.rider.rotation.z=0.04

func build_course_spectators()->void:
	# Lightweight instanced spectator silhouettes keep long Naadam courses lively.
	var fallback_body:=CapsuleMesh.new()
	fallback_body.radius=0.16
	fallback_body.height=0.82
	fallback_body.radial_segments=8
	fallback_body.rings=3
	var head:=SphereMesh.new()
	head.radius=0.15
	head.height=0.30
	head.radial_segments=8
	head.rings=4
	# Use the decimated Mongolian character asset when available; capsules remain
	# a safe fallback for editor/test runs where the optional model is absent.
	var crowd_source:=CROWD_MODEL.instantiate()
	var crowd_mesh_node:=find_first_mesh_instance(crowd_source)
	var use_character_mesh:=crowd_mesh_node!=null and crowd_mesh_node.mesh!=null
	var body_mesh:Mesh=crowd_mesh_node.mesh if use_character_mesh else fallback_body
	var character_height:=body_mesh.get_aabb().size.y if use_character_mesh else 1.0
	var character_scale:=1.55/maxf(0.1,character_height) if use_character_mesh else 1.0
	crowd_source.free()
	var palette: Array[Color]=[Color("#a72e32"),Color("#174f8d"),Color("#d4a64f"),Color("#315c3c"),Color("#e5dfce")]
	var body_material:=StandardMaterial3D.new()
	body_material.vertex_color_use_as_albedo=true
	body_material.roughness=0.92
	var head_material:=StandardMaterial3D.new()
	head_material.vertex_color_use_as_albedo=true
	head_material.roughness=0.88
	var count:=0
	for d in range(90,int(LENGTHS[track])-70,180):
		count+=10
	if count<=0:return
	var bodies:=MultiMesh.new()
	bodies.transform_format=MultiMesh.TRANSFORM_3D
	bodies.use_colors=not use_character_mesh
	bodies.mesh=body_mesh
	bodies.instance_count=count
	var heads:=MultiMesh.new()
	heads.transform_format=MultiMesh.TRANSFORM_3D
	heads.use_colors=true
	heads.mesh=head
	heads.instance_count=0 if use_character_mesh else count
	var arm_mesh:=CapsuleMesh.new()
	arm_mesh.radius=0.055
	arm_mesh.height=0.43
	arm_mesh.radial_segments=6
	arm_mesh.rings=2
	var arms:=MultiMesh.new()
	arms.transform_format=MultiMesh.TRANSFORM_3D
	arms.use_colors=true
	arms.mesh=arm_mesh
	arms.instance_count=0 if use_character_mesh else count*2
	spectator_body_base.clear()
	spectator_head_base.clear()
	spectator_arm_base.clear()
	spectator_phase.resize(count)
	var index:=0
	for d in range(90,int(LENGTHS[track])-70,180):
		for side in [-1,1]:
			for j in range(5):
				var z:=float(d)+float(j-2)*2.0
				var x:=curve(float(d))+side*(10.5+rng.randf_range(0.0,1.8))
				var y:=height(float(d))+land_height(x-curve(float(d)),float(d))
				var p:=Vector3(x,y+(0.0 if use_character_mesh else 0.48),-z)
				var basis:=Basis(Vector3.UP,float(side)*PI*0.5).scaled(Vector3.ONE*character_scale) if use_character_mesh else Basis.IDENTITY
				var pose:=Transform3D(basis,p)
				var head_pose:=Transform3D(Basis.IDENTITY,p+Vector3(0,0.58,0))
				bodies.set_instance_transform(index,pose)
				spectator_body_base.append(pose)
				if not use_character_mesh:
					heads.set_instance_transform(index,head_pose)
					spectator_head_base.append(head_pose)
				var tint:=palette[(j+int(d/180)+side+1)%palette.size()]
				if not use_character_mesh:
					bodies.set_instance_color(index,tint)
					heads.set_instance_color(index,tint.darkened(0.12))
					for arm_side in [-1,1]:
						var arm_pos:=p+Vector3(float(arm_side)*0.19,0.12,0.0)
						var arm_pose:=Transform3D(Basis.IDENTITY,arm_pos)
						arms.set_instance_transform(index*2+(0 if arm_side<0 else 1),arm_pose)
						arms.set_instance_color(index*2+(0 if arm_side<0 else 1),tint.darkened(0.08))
						spectator_arm_base.append(arm_pose)
				spectator_phase[index]=rng.randf_range(0.0,TAU)
				index+=1
	var body_node:=MultiMeshInstance3D.new()
	body_node.multimesh=bodies
	body_node.material_override=null if use_character_mesh else body_material
	course.add_child(body_node)
	var head_node:=MultiMeshInstance3D.new()
	head_node.multimesh=heads
	head_node.material_override=head_material
	course.add_child(head_node)
	var arm_node:=MultiMeshInstance3D.new()
	arm_node.multimesh=arms
	arm_node.material_override=body_material
	course.add_child(arm_node)
	spectator_body_mm=bodies
	spectator_head_mm=heads
	spectator_arm_mm=arms

func find_first_mesh_instance(n:Node)->MeshInstance3D:
	if n is MeshInstance3D and n.mesh:
		return n
	for child in n.get_children():
		var found:=find_first_mesh_instance(child)
		if found:
			return found
	return null

func animate_spectators(time_override:float=-1.0)->void:
	if not is_instance_valid(spectator_body_mm) or spectator_phase.is_empty():
		return
	var t:=float(Time.get_ticks_msec())*0.001 if time_override<0.0 else time_override
	for i in range(spectator_phase.size()):
		var phase:=t*2.2+spectator_phase[i]
		var bob:=absf(sin(phase))*0.055
		var sway:=sin(phase*0.5)*0.035
		var body_pose:=spectator_body_base[i]
		body_pose.origin.y+=bob
		body_pose.basis=Basis(Vector3.FORWARD,sway)*spectator_body_base[i].basis
		spectator_body_mm.set_instance_transform(i,body_pose)
	if spectator_head_mm and spectator_head_mm.instance_count>0:
		for i in range(spectator_head_base.size()):
			var phase:=t*2.2+spectator_phase[i]
			var head_pose:=spectator_head_base[i]
			head_pose.origin.y+=absf(sin(phase))*0.055+sin(phase+0.7)*0.018
			spectator_head_mm.set_instance_transform(i,head_pose)
	if spectator_arm_mm and spectator_arm_mm.instance_count>0:
		for i in range(spectator_arm_base.size()):
			var phase:=t*2.2+spectator_phase[i >> 1]
			var side_index:=i%2
			var arm_pose:=spectator_arm_base[i]
			var wave:=sin(phase*1.7+float(side_index)*PI)*0.42
			arm_pose.origin.y+=maxf(0.0,wave)*0.25
			arm_pose.basis=Basis(Vector3.FORWARD,wave)
			spectator_arm_mm.set_instance_transform(i,arm_pose)

func build_festival(felt:Material,bark:Material)->void:
	var red:=mat(Color("#bc292b"))
	var blue:=mat(Color("#0752a4"))
	var gold:=mat(Color("#eaba52"))
	var white:=mat(Color("#f3e9d3"))
	var crowd_colors:=[red,blue,gold,mat(Color("#177644")),white]
	# Naadam pennants, safety rail and Mongolian ger villages along each stage.
	for d in range(0,int(LENGTHS[track])+1,9):
		var z:=float(d)
		for side in [-1,1]:
			var xx:float=curve(z)+side*7.85
			var yy:=height(z)
			if d<130 or d>LENGTHS[track]-100 or track in [3,4]:
				var rail:=box(course,Vector3(xx,yy+0.43,-z),Vector3(0.13,0.32,7.5),red if int(d/9)%2==0 else white)
				rail.rotation.y=-atan2(curve(z+2)-curve(z),2)
				box(course,Vector3(xx,yy+0.45,-z),Vector3(0.13,0.9,0.13),bark)
			if d%36==0:
				flag(course,Vector3(xx+side*1.0,yy,-z),Color("#cf292d") if int(d/36)%2==0 else Color("#0753b5"))
	build_course_spectators()
	# User-made ornate horse banner flanking the start and finish gates.
	var banner:=custom_scene("naadam_banner")
	if banner:
		for d in [4.0,18.0,LENGTHS[track]-16.0,LENGTHS[track]-3.0]:
			for side in [-1,1]:
				var b:Node3D=banner.instantiate()
				course.add_child(b)
				Scale.fit(b,Vector3(curve(d)+side*10.0,height(d),-d),Vector3(1.75,3.25,0.65),0.20*side)
				set_model_range(b,220.0)
	# Grandstands at start and finish, colored spectator silhouettes.
	for z in [8.0,LENGTHS[track]-24.0]:
		for side in [-1,1]:
			var center:=Vector3(curve(z)+side*12.5,height(z),-z)
			var stand_scene:=custom_scene("grandstand")
			if stand_scene:
				for segment in range(2 if track<4 else 3):
					var stand:Node3D=stand_scene.instantiate()
					course.add_child(stand)
					var dz:=float(segment-1)*13.2
					Scale.fit(stand,Vector3(curve(z-dz)+side*15.0,height(z-dz),-z+dz),Vector3(13.0,0,0),-side*PI/2,0)
					set_model_range(stand,240.0)
			else:
				for tier in range(3):
					box(course,center+Vector3(side*tier*1.4,0.35+tier*0.6,0),Vector3(1.65,0.7,16.0),blue if tier%2==0 else red)
					for j in range(13):
						var p:=center+Vector3(side*tier*1.4,0.7+tier*0.6,-7.0+j*1.1)
						var crowd_custom:=ResourceLoader.exists("res://assets/custom/crowd.glb")
						var crowd_scene:PackedScene=load("res://assets/custom/crowd.glb") if crowd_custom else CROWD_MODEL
						var attendee:=crowd_scene.instantiate() as Node3D
						course.add_child(attendee)
						var tall:=rng.randf_range(1.55,1.78)
						Scale.fit(attendee,p,Vector3(0.62,tall,0.42),-side*PI/2+rng.randf_range(-0.23,0.23))
						set_model_range(attendee,60.0)

				for zz in [-7.5,7.5]:
					box(course,center+Vector3(side*1.4,2.7,zz),Vector3(0.13,5.4,0.13),gold)
				box(course,center+Vector3(side*1.4,5.2,0),Vector3(5.2,0.18,17.0),blue)
				box(course,center+Vector3(side*1.4,5.12,0),Vector3(5.3,0.10,17.1),gold)
			if track!=4:
				build_ger(center+Vector3(side*9.0,0,-10),felt,red,bark)
				for j in range(3):
					build_ger(center+Vector3(side*(12.0+j*6.4),0,6.0+j*4.2),felt,red,bark)
	if track==4:
		# Stylized Ulaanbaatar skyline and windows, original geometry.
		var concrete:=mat(Color("#8a9aaa"))
		var glass:=mat(Color("#2d658f"),0.22)
		for d in range(40,int(LENGTHS[track]),45):
			for side in [-1,1]:
				var xx:float=curve(d)+side*rng.randf_range(25,55)
				var h:=rng.randf_range(8,29)
				box(course,Vector3(xx,h/2,-d),Vector3(8,h,10),concrete)
				for j in range(1,int(h/3)):
					box(course,Vector3(xx,3.0*j,-d+5.02),Vector3(7.2,1.25,0.04),glass)

func build_ui()->void:
	screen=CanvasLayer.new()
	add_child(screen)
	var film:=ColorRect.new()
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var grade:=ShaderMaterial.new()
	grade.shader=preload("res://cinema.gdshader")
	film.material=grade
	screen.add_child(film)
	var root:=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	screen.add_child(root)
	hud=Label.new()
	hud.position=Vector2(28,20)
	hud.add_theme_font_size_override("font_size",23)
	hud.add_theme_color_override("font_shadow_color",Color("#142723"))
	hud.add_theme_constant_override("shadow_offset_x",2)
	hud.add_theme_constant_override("shadow_offset_y",2)
	root.add_child(hud)
	hud.hide()
	game_hud=DerbyHUD.new()
	game_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(game_hud)
	game_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_hud.hide()
	pause_button=Button.new()
	pause_button.text="Ⅱ"
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left=-74
	pause_button.offset_right=-25
	pause_button.offset_top=112
	pause_button.offset_bottom=150
	pause_button.pressed.connect(toggle_pause)
	root.add_child(pause_button)
	pause_button.hide()
	progress_bar=ProgressBar.new()
	progress_bar.position=Vector2(30,88)
	progress_bar.size=Vector2(272,10)
	progress_bar.show_percentage=false
	root.add_child(progress_bar)
	progress_bar.hide()
	fuel_bar=ProgressBar.new()
	fuel_bar.position=Vector2(30,104)
	fuel_bar.size=Vector2(272,9)
	fuel_bar.show_percentage=false
	fuel_bar.value=100
	root.add_child(fuel_bar)
	fuel_bar.hide()
	difficulty_hint=Label.new()
	difficulty_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	difficulty_hint.position+=Vector2(-270,-80)
	difficulty_hint.size=Vector2(540,50)
	difficulty_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	difficulty_hint.add_theme_font_size_override("font_size",23)
	difficulty_hint.add_theme_color_override("font_shadow_color",Color("#152d27"))
	difficulty_hint.add_theme_constant_override("shadow_offset_y",2)
	root.add_child(difficulty_hint)
	notice=Label.new()
	notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notice.position+=Vector2(-230,140)
	notice.size=Vector2(460,90)
	notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size",42)
	notice.add_theme_color_override("font_shadow_color",Color("#16342b"))
	notice.add_theme_constant_override("shadow_offset_y",3)
	root.add_child(notice)
	var center:=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	center.offset_left=25
	center.offset_right=550
	center.offset_top=-355
	center.offset_bottom=355
	root.add_child(center)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel=PanelContainer.new()
	panel.custom_minimum_size=Vector2(510,0)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0.035,0.030,0.025,0.79)
	style.border_color=Color("#6e5732")
	style.set_border_width_all(0)
	style.set_corner_radius_all(0)
	style.content_margin_left=40
	style.content_margin_right=40
	style.content_margin_top=18
	style.content_margin_bottom=18
	panel.add_theme_stylebox_override("panel",style)
	center.add_child(panel)
	var col:=VBoxContainer.new()
	col.add_theme_constant_override("separation",5)
	panel.add_child(col)
	var eyebrow:=Label.new()
	eyebrow.text="ХҮЛЭГ  /  CINEMATIC GOLD"
	eyebrow.modulate=Color("#e9bb79")
	eyebrow.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(eyebrow)
	menu_title=Label.new()
	menu_title.text="ХҮЛЭГ"
	menu_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var headline:=SystemFont.new()
	headline.font_names=PackedStringArray(["Arial Black","Arial","DejaVu Sans"])
	headline.font_weight=900
	headline.font_italic=true
	menu_title.add_theme_font_override("font",headline)
	menu_title.add_theme_font_size_override("font_size",57)
	menu_title.add_theme_color_override("font_color",Color("#e5c784"))
	menu_title.add_theme_color_override("font_shadow_color",Color("#20160c"))
	menu_title.add_theme_constant_override("shadow_offset_y",4)
	col.add_child(menu_title)
	var emblem:=TextureRect.new()
	menu_emblem=emblem
	var logo_image:=Image.new()
	if logo_image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://logo.png"))==OK:
		emblem.texture=ImageTexture.create_from_image(logo_image)
	elif ResourceLoader.exists("res://logo.png"):
		emblem.texture=load("res://logo.png")
	emblem.custom_minimum_size=Vector2(0,72)
	emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(emblem)
	col.move_child(emblem,1)
	menu_title.hide()
	menu_sub=Label.new()
	menu_sub.text="НААДМАА СОНГОНО УУ"
	menu_sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	menu_sub.add_theme_font_size_override("font_size",20)
	col.add_child(menu_sub)
	horse_choice=OptionButton.new()
	horse_choice.custom_minimum_size=Vector2(0,44)
	for i in range(HORSE_NAMES.size()):
		horse_choice.add_item(HORSE_NAMES[i],i)
	horse_choice.select(horse_variant)
	horse_choice.item_selected.connect(select_horse)
	col.add_child(horse_choice)
	horse_details=Label.new()
	horse_details.text=HORSE_STATS[horse_variant]
	horse_details.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	horse_details.modulate=Color("#e9bb79")
	col.add_child(horse_details)
	rider_choice=OptionButton.new()
	rider_choice.custom_minimum_size=Vector2(0,42)
	for i in range(RIDER_NAMES.size()):
		rider_choice.add_item(RIDER_NAMES[i],i)
	rider_choice.select(rider_variant)
	rider_choice.item_selected.connect(select_rider)
	col.add_child(rider_choice)
	mode_choice=OptionButton.new()
	mode_choice.add_item("КАРЬЕР · Сумаас улс хүртэл")
	mode_choice.add_item("ШУУД УРАЛДААН · Бүх зам")
	mode_choice.item_selected.connect(func(i:int):
		career=i==0
		refresh_career()
		if career and track>unlock:
			course_choice.select(unlock)
			select_track(unlock))
	col.add_child(mode_choice)
	course_choice=OptionButton.new()
	course_choice.custom_minimum_size=Vector2(0,42)
	for i in range(NAMES.size()):
		course_choice.add_item(NAMES[i],i)
	course_choice.select(track)
	course_choice.item_selected.connect(select_track)
	col.add_child(course_choice)
	refresh_career()
	play_button=Button.new()
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	play_button.custom_minimum_size=Vector2(0,60)
	play_button.add_theme_font_size_override("font_size",22)
	var primary:=StyleBoxFlat.new()
	primary.bg_color=Color("#d4b16a")
	primary.set_corner_radius_all(2)
	primary.set_border_width_all(2)
	primary.border_color=Color("#ffe3a0")
	play_button.add_theme_stylebox_override("normal",primary)
	play_button.add_theme_stylebox_override("hover",primary)
	play_button.add_theme_color_override("font_color",Color("#191511"))
	play_button.add_theme_color_override("font_hover_color",Color("#191511"))
	play_button.pressed.connect(request_start)
	col.add_child(play_button)
	online_row=HBoxContainer.new()
	col.add_child(online_row)
	address=LineEdit.new()
	address.placeholder_text="Host IP / domain"
	address.text="127.0.0.1"
	address.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	online_row.add_child(address)
	host_btn=Button.new()
	host_btn.text="HOST"
	host_btn.pressed.connect(host_online)
	online_row.add_child(host_btn)
	join_btn=Button.new()
	join_btn.text="JOIN"
	join_btn.pressed.connect(join_online)
	online_row.add_child(join_btn)
	leave_btn=Button.new()
	leave_btn.text="ГАРАХ"
	leave_btn.disabled=true
	leave_btn.pressed.connect(leave_online)
	online_row.add_child(leave_btn)
	net_status=Label.new()
	net_status.text="КАРЬЕР  /  ОНЛАЙН ХОЛБОЛТ"
	net_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	net_status.modulate=Color("#e9bb79")
	col.add_child(net_status)
	var credits:=Label.new()
	credits.text="ХҮЛЭГ  •  CUSTOM 3D ASSETS  •  RAINY STUDIO" if ResourceLoader.exists("res://assets/custom/horse.glb") else "Horse & rider: vinish.dev CC BY 4.0  •  Poly Haven / Mint CC0"
	credits.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	credits.add_theme_font_size_override("font_size",12)
	col.add_child(credits)
	var help:=Label.new()
	help.text="← → Чиглэл    ↑ Хурд    SPACE / J Үсрэлт    SHIFT Эрч    ESC Түр зогсоох"
	help.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size",15)
	col.add_child(help)
	help.hide()
	credits.hide()
	mode_choice.hide()
	settings_box=VBoxContainer.new()
	settings_box.add_theme_constant_override("separation",12)
	col.add_child(settings_box)
	var fs:=Button.new()
	fs.text="ДЭЛГЭЦ  /  БҮТЭН ДЭЛГЭЦ СОЛИХ"
	fs.pressed.connect(func():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN))
	settings_box.add_child(fs)
	var quality_label:=Label.new()
	quality_label.text="ГРАФИКИЙН ЧАНАР  /  ДАХИН АСААХ ШААРДАХГҮЙ"
	settings_box.add_child(quality_label)
	quality_choice=OptionButton.new()
	quality_choice.add_item("БАГА  ·  45 FPS",0)
	quality_choice.add_item("ОНОВЧТОЙ  ·  60 FPS",1)
	quality_choice.add_item("ӨНДӨР  ·  120 FPS",2)
	quality_choice.select(quality_index)
	quality_choice.item_selected.connect(func(index:int):
		quality_index=clampi(index,0,2)
		apply_graphics_quality())
	settings_box.add_child(quality_choice)
	var audio:=HSlider.new()
	audio.min_value=0
	audio.max_value=100
	audio.value=80
	audio.value_changed.connect(func(v:float):AudioServer.set_bus_volume_db(0,linear_to_db(maxf(v/100.0,0.001))))
	var audio_label:=Label.new()
	audio_label.text="ДУУНЫ ТҮВШИН"
	settings_box.add_child(audio_label)
	settings_box.add_child(audio)
	var controls:=Label.new()
	controls.text="← →  Чиглэл   /   ↑ Хурд
SPACE  Үсрэх   /   SHIFT Эрч
ESC  Түр зогсоох"
	settings_box.add_child(controls)
	menu_back=Button.new()
	menu_back.text="‹  ҮНДСЭН ЦЭС"
	menu_back.custom_minimum_size=Vector2(0,40)
	menu_back.pressed.connect(show_home)
	col.add_child(menu_back)
	# Restrained typography and consistent button states across submenus.
	menu_font=SystemFont.new()
	menu_font.font_names=PackedStringArray(["Georgia","DejaVu Serif"])
	var th:=Theme.new()
	th.default_font=menu_font
	th.default_font_size=19
	for kind in ["Button","OptionButton","LineEdit"]:
		for key in ["normal","hover","pressed","focus","disabled"]:
			var sb:=StyleBoxFlat.new()
			sb.bg_color=Color(0.07,0.06,0.045,0.85) if key=="normal" else Color(0.19,0.14,0.07,0.9)
			sb.border_color=menu_gold if key in ["hover","focus","pressed"] else Color("#60503a")
			sb.set_border_width_all(1)
			sb.content_margin_top=8
			sb.content_margin_bottom=8
			sb.content_margin_left=14
			sb.content_margin_right=14
			th.set_stylebox(key,kind,sb)
		th.set_color("font_color",kind,Color("#f5f1e8"))
		th.set_color("font_hover_color",kind,menu_gold)
	panel.theme=th
	build_gold_home(root)
	show_home()

func build_gold_home(root:Control)->void:
	home=Control.new()
	root.add_child(home)
	home.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_bg=TextureRect.new()
	home_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_bg.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	home_bg.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	home_bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var bg:=Image.new()
	if FileAccess.file_exists("res://gold_menu.jpg") and bg.load_jpg_from_buffer(FileAccess.get_file_as_bytes("res://gold_menu.jpg"))==OK:
		home_bg.texture=ImageTexture.create_from_image(bg)
	elif ResourceLoader.exists("res://gold_menu.jpg"):
		home_bg.texture=load("res://gold_menu.jpg")
	home.add_child(home_bg)
	var fade:=TextureRect.new()
	var g:=Gradient.new()
	g.colors=PackedColorArray([Color(0.025,0.019,0.014,0.91),Color(0.03,0.025,0.02,0.6),Color(0,0,0,0)])
	g.offsets=PackedFloat32Array([0,0.26,0.6])
	var gt:=GradientTexture2D.new()
	gt.gradient=g
	gt.fill_from=Vector2(0,0.5)
	gt.fill_to=Vector2(1,0.5)
	fade.texture=gt
	fade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	home.add_child(fade)
	var brand:=TextureRect.new()
	var img:=Image.new()
	if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://logo.png"))==OK:
		brand.texture=ImageTexture.create_from_image(img)
	elif ResourceLoader.exists("res://logo.png"):
		brand.texture=load("res://logo.png")
	brand.position=Vector2(55,42)
	brand.size=Vector2(330,170)
	brand.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	brand.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand.mouse_filter=Control.MOUSE_FILTER_IGNORE
	home.add_child(brand)
	var menu:=VBoxContainer.new()
	menu.position=Vector2(48,240)
	menu.size=Vector2(410,335)
	menu.add_theme_constant_override("separation",5)
	home.add_child(menu)
	var words:=["КАРЬЕР","ШУУД УРАЛДААН","ОНЛАЙН","МОРЬ СОНГОХ","ТОХИРГОО","ЧӨЛӨӨТ УНАЛГА","ГАРАХ"]
	for i in range(words.size()):
		var b:=Button.new()
		b.text=words[i]
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size=Vector2(390,48)
		b.add_theme_font_override("font",menu_font)
		b.add_theme_font_size_override("font_size",26)
		b.add_theme_color_override("font_color",Color("#f5f1e8"))
		b.add_theme_color_override("font_hover_color",menu_gold)
		b.add_theme_color_override("font_focus_color",menu_gold)
		for key in ["normal","hover","pressed","focus"]:
			var sb:=StyleBoxFlat.new()
			sb.bg_color=Color(0,0,0,0) if key=="normal" else Color(0.12,0.09,0.04,0.42)
			sb.border_color=menu_gold
			sb.border_width_left=0 if key=="normal" else 4
			sb.border_width_bottom=1 if key in ["hover","focus"] else 0
			sb.content_margin_left=22
			b.add_theme_stylebox_override(key,sb)
		b.pressed.connect(open_gold_section.bind(i))
		b.focus_entered.connect(func():home_index=i)
		menu.add_child(b)
		home_buttons.append(b)
	var footer:=Label.new()
	footer.text="ENTER   Сонгох     ·     ↑ ↓   Шилжих     ·     ESC   Буцах"
	footer.position=Vector2(55,680)
	footer.add_theme_font_size_override("font_size",14)
	footer.modulate=Color("#e0cdac")
	home.add_child(footer)
	var edition:=Label.new()
	edition.text="CINEMATIC GOLD  /  V9"
	edition.position=Vector2(1005,28)
	edition.add_theme_font_size_override("font_size",15)
	edition.modulate=menu_gold
	home.add_child(edition)

func show_home()->void:
	stop_race_audio()
	if online:
		leave_online()
	state="menu"
	menu_section="home"
	panel.hide()
	home.show()
	home.modulate.a=0.0
	create_tween().tween_property(home,"modulate:a",1.0,0.26)
	menu_title.hide()
	notice.text=""
	difficulty_hint.text=""
	pause_button.hide()
	home_buttons[home_index].grab_focus()

func open_gold_section(i:int)->void:
	if i==6:
		get_tree().quit()
		return
	if i==5:
		start_free_ride()
		return
	home.hide()
	panel.show()
	menu_section=["career","quick","online","horse","settings"][i]
	career=i==0
	refresh_career()
	if career and track>unlock:
		course_choice.select(unlock)
		select_track(unlock)
	menu_title.hide()
	menu_sub.text=["КАРЬЕР  /  НААДАМ СОНГОХ","ШУУД УРАЛДААН","ОНЛАЙН  /  HOST & JOIN","МОРЬ, УНААЧ СОНГОХ","ТОХИРГОО"][i]
	horse_choice.visible=i in [0,1,2,3]
	horse_details.visible=horse_choice.visible
	rider_choice.visible=horse_choice.visible
	course_choice.visible=i in [0,1,2]
	play_button.visible=i in [0,1,2]
	online_row.visible=i==2
	net_status.visible=i==2
	settings_box.visible=i==4
	menu_back.show()
	if i!=2:play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	if i==4:settings_box.get_child(0).grab_focus()
	elif i==2:address.grab_focus()
	else:horse_choice.grab_focus()

func select_rider(i:int)->void:
	rider_variant=clampi(i,0,3)
	if state in ["menu","result"] and not online_started:
		build_course()
		place_camera(0,true)

func toggle_pause()->void:
	if online:
		return
	if state=="race":
		state="paused"
		notice.text="ТҮР ЗОГССОН"
		pause_button.text="▶"
		menu_section="paused"
		panel.show()
		menu_title.hide()
		menu_sub.text="ТҮР ЗОГССОН"
		for c in [horse_choice,horse_details,rider_choice,course_choice,online_row,settings_box,net_status]:c.hide()
		play_button.show()
		play_button.text="ҮРГЭЛЖЛҮҮЛЭХ  →"
	elif state=="paused":
		state="race"
		for player_audio in [race_audio,hoof_recording,crowd_recording]:
			if is_instance_valid(player_audio):
				player_audio.stream_paused=false
		notice.text=""
		pause_button.text="Ⅱ"
		panel.hide()

func select_horse(i:int)->void:
	horse_variant=clampi(i,0,HORSE_NAMES.size()-1)
	horse_details.text=HORSE_STATS[horse_variant]
	if state in ["menu","result"] and not online_started:
		build_course()
		place_camera(0,true)

func refresh_career()->void:
	if not is_instance_valid(course_choice):
		return
	for i in range(NAMES.size()):
		course_choice.set_item_disabled(i,career and i>unlock and not online)
		course_choice.set_item_text(i,NAMES[i]+("  ·  ТҮГЖЭЭТЭЙ" if career and i>unlock and not online else ""))

func select_track(i:int)->void:
	if online and not multiplayer.is_server():
		return
	if career and not online and i>unlock:
		return
	track=i
	advance_pending=false
	game_hud.route_offsets.clear()
	build_course()
	place_camera(0,true)
	menu_sub.text=NAMES[i]+"  •  Талын салхийг гүйц."

func request_start()->void:
	free_ride=false
	if state=="paused":
		toggle_pause()
		return
	if not online:
		if advance_pending:
			track=mini(track+1,4)
			course_choice.select(track)
			advance_pending=false
		start()
	elif multiplayer.is_server() and not peer_ids.is_empty():
		race_id+=1
		online_started=true
		_begin_online.rpc(track,race_id)
	else:
		net_status.text="Өөр тоглогч холбогдохыг хүлээж байна."

func start()->void:
	free_ride=false
	game_hud.route_offsets.clear()
	build_course()
	state="race"
	home.hide()
	start_race_audio()
	countdown=3.2
	game_hud.countdown=countdown
	game_hud.race_name=NAMES[track]
	game_hud.horse_name=HORSE_NAMES[horse_variant]
	game_hud.horse_tag=HORSE_STATS[horse_variant]
	panel.hide()
	for h in rivals:
		h.show()
	game_hud.show()
	pause_button.visible=not online
	pause_button.text="Ⅱ"
	get_viewport().gui_release_focus()
	notice.text="3"
	notice.add_theme_color_override("font_color",Color("#f5d27a"))
	notice.scale=Vector2.ONE*1.18
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	menu_title.text="ХҮЛЭГ"
	menu_title.hide()
	place_camera(0.0,true)

func start_free_ride()->void:
	if online:
		return
	free_ride=true
	career=false
	game_hud.route_offsets.clear()
	build_course()
	for h in rivals:
		h.hide()
	for o in obstacles:
		o.used=true
		if is_instance_valid(o.node):
			o.node.hide()
	state="race"
	start_race_audio()
	countdown=0.0
	clock=0.0
	distance=0.0
	speed=0.0
	energy=100.0
	lateral=0.0
	air=0.0
	vert=0.0
	penalty=0.0
	jump_buffer=0.0
	jump_held=false
	jump_cooldown=0.0
	jumps_cleared=0
	score=0
	home.hide()
	panel.hide()
	game_hud.show()
	pause_button.visible=true
	pause_button.text="Ⅱ"
	play_button.text="ЧӨЛӨӨТ УНАЛГА  →"
	menu_title.hide()
	notice.text="ЧӨЛӨӨТ УНАЛГА  ·  САЛХИ, ТАЛ ХЭЭРЭЭ МЭДЭР"
	difficulty_hint.text="W / ↑ Хурд   ·   A D / ← → Чиглэл   ·   SPACE Үсрэх   ·   ESC Цэс"
	get_viewport().gui_release_focus()
	place_camera(0.0,true)

func place_camera(delta:float,instant:bool=false)->void:
	var steering:=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	var speed_factor:=clampf(speed/MAX_SPEED,0.0,1.0)
	var p:=player.position+Vector3(-steering*0.72,2.45-air,4.9+speed_factor*0.35)
	var start_shot:=state=="race" and countdown>0.0
	if start_shot:
		# Front-facing broadcast shot reveals the full Naadam starting grid.
		p=player.position+Vector3(0,3.0,-11.5)
	elif state=="menu":
		p=player.position+Vector3(-3.8,1.8,-3.4)
	elif state=="result":
		# Post-finish broadcast angle: low three-quarter hero shot of horse and rider.
		p=player.position+Vector3(6.4,2.7,5.8)
	if instant:
		camera.position=p
	else:
		camera.position=camera.position.lerp(p,clampf(delta*(4.2 if state=="result" else 6.0),0,1))
	if start_shot:
		camera.look_at(player.position+Vector3(0,1.15,1.4),Vector3.UP)
	elif state=="menu":
		camera.look_at(player.position+Vector3(1.90,1.40,-1.75),Vector3.UP)
	elif state=="result":
		camera.look_at(player.position+Vector3(0,1.25,-0.25),Vector3.UP)
	else:
		camera.look_at(player.position+Vector3(steering*0.30,1.48-air,-9.8),Vector3.UP)
		camera.rotation.z=lerpf(camera.rotation.z,-steering*0.018,clampf(delta*4.5,0,1))
	var target_fov:=52.0 if start_shot else (58.0 if state=="menu" else (48.0 if state=="result" else 61+speed*0.52))
	camera.fov=lerpf(camera.fov,target_fov,clampf(delta*(2.0 if state=="result" else 3.2),0,1))
	if instant and start_shot:
		camera.fov=52.0
	elif instant and state=="menu":
		camera.fov=58.0

func position_horses(delta:float,turn:float)->void:
	player.position=Vector3(curve(distance)+lateral,height(distance)+0.12+air,-distance)
	player.rotation.y=-atan2(curve(distance+2)-curve(distance),2.0)-turn*0.17
	player.animate(delta,speed,air>0,turn,vert)
	for h in rivals:
		h.visible=state!="menu" and not free_ride
		var d:float=h.get_meta("d")
		var x:float=h.get_meta("x")
		h.position=Vector3(curve(d)+x,height(d)+0.12+float(h.get_meta("ai_air",0.0)),-d)
		h.rotation.y=-atan2(curve(d+2)-curve(d),2.0)
		h.animate(delta,float(h.get_meta("current_v",0.0)) if state=="race" else 0.0,float(h.get_meta("ai_air",0.0))>0.01,float(h.get_meta("ai_turn",0.0)),float(h.get_meta("ai_vert",0.0)))

func _input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo:
		if state=="race" and (event.keycode in [KEY_SPACE,KEY_J] or event.physical_keycode in [KEY_SPACE,KEY_J]):
			jump_buffer=0.25
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_ESCAPE:
			if state=="race" and not online:
				if free_ride:
					free_ride=false
					show_home()
				else:
					toggle_pause()
			elif state=="paused":
				toggle_pause()
			elif state=="result" or (state=="menu" and menu_section!="home"):
				show_home()
		elif event.keycode==KEY_ENTER and state=="menu" and menu_section=="home":
			open_gold_section(home_index)
			get_viewport().set_input_as_handled()

	if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A and state=="race":
		jump_buffer=0.25

func _physics_process(delta:float)->void:
	if state=="race":
		race_step(delta)
	elif state=="paused":
		for player_audio in [race_audio,hoof_recording,crowd_recording]:
			if is_instance_valid(player_audio) and player_audio.playing:
				player_audio.stream_paused=true

func _process(delta:float)->void:
	if game_hud:
		game_hud.visible=state in ["race","paused"]
		game_hud.countdown=countdown if state=="race" else 0.0
		game_hud.horse_name=HORSE_NAMES[horse_variant]
		game_hud.horse_tag=HORSE_STATS[horse_variant]
		game_hud.free_ride=free_ride
		game_hud.queue_redraw()
	
	if online and connected and online_started and state in ["race","result"]:
		net_tick+=delta
		if net_tick>=0.065:
			net_tick=0
			if multiplayer.is_server():
				_receive_snapshot.rpc(multiplayer.get_unique_id(),race_id,distance,lateral,air,speed,state=="result",horse_variant,rider_variant)
			else:
				_submit_snapshot.rpc_id(1,race_id,distance,lateral,air,speed,state=="result",horse_variant,rider_variant)
		update_remote(delta)
	place_camera(delta)
	if state=="race":
		animate_spectators()
	for o in obstacles:
		if o.kind=="coin" and not o.used and absf(o.d-distance)<100:
			o.node.rotate_y(delta*2)

# Each AI horse sees the same hazards and has independent collision, energy,
# jump and avoidance state. Player pickup visibility does not remove AI hazards.
func rival_step(h:Node3D,dt:float)->void:
	var d:float=h.get_meta("d")
	var x:float=h.get_meta("x")
	var v:float=h.get_meta("current_v",0.0)
	var skill:float=h.get_meta("ai_skill",0.8)
	var e:float=h.get_meta("ai_energy",100.0)
	var y:float=h.get_meta("ai_air",0.0)
	var vy:float=h.get_meta("ai_vert",0.0)
	var stun:float=maxf(0.0,float(h.get_meta("ai_penalty",0.0))-dt)
	var passed:Dictionary=h.get_meta("ai_passed",{})
	var near:float=INF
	var group:Array=[]
	var target_x:=x
	var jump_now:=false
	# Look ahead to next entire obstacle row, ignoring player-collected state.
	for o in obstacles:
		if o.kind in ["coin","boost"] or o.d<d-0.5 or o.d-d>maxf(24.0,v*1.5):
			continue
		if o.d<near-0.5:
			near=o.d
			group=[o]
		elif absf(o.d-near)<0.5:
			group.append(o)
	var best:=INF
	# Racecraft: choose a clear passing lane while leaving room for nearby horses.
	for candidate in [-5.5,-4.0,-2.5,-1.0,0.0,1.0,2.5,4.0,5.5]:
		var cost:float=absf(float(candidate)-x)*0.22
		for o in group:
			var ox:float=o.x
			if o.kind=="moving":
				ox=sin((clock+maxf(0.0,(near-d)/maxf(v,8.0)))*1.9+o.d)*5.15
			if absf(float(candidate)-ox)<float(o.get("width",0.95))+0.24:
				cost+=12.0
		for other in rivals:
			if other==h:
				continue
			var gap:=float(other.get_meta("d"))-d
			var side_gap:=absf(float(other.get_meta("x"))-float(candidate))
			if absf(gap)<13.0 and side_gap<2.25:
				cost+=4.5*(1.0-absf(gap)/13.0)
				if gap>0.0 and gap<6.0:
					cost+=1.8
		if cost<best:
			best=cost
			target_x=float(candidate)
	if not group.is_empty():
		# Jump across full-width hazards, or when a safe lane is unreachable.
		var travel:float=(near-d)/maxf(v,8.0)
		var need_jump:=best>=10.0 or absf(target_x-x)>maxf(0.0,travel)*7.2+0.6
		if need_jump and travel>0.15 and travel<0.62 and y<=0.01 and stun<=0.0:
			var mistake:=sin(near*0.073+float(h.get_meta("v"))*1.57)>skill
			jump_now=not mistake
	var turn:=clampf((target_x-x)*1.25,-1.0,1.0)
	if group.is_empty():
		turn=clampf(turn+sin(clock*0.8+float(h.get_meta("v")))*0.06,-1.0,1.0)
	# Rivals manage stamina and spend it to attack when trailing or approaching the finish.
	var base_pace:float=float(h.get_meta("v"))+sin(clock*0.65+x)*0.7
	var chase:=d<distance-7.0
	var final_sprint:=d>LENGTHS[track]-140.0
	var ai_boost:=e>30.0 and stun<=0.0 and (chase or final_sprint)
	var target:float=minf(MAX_SPEED,base_pace+(2.0 if ai_boost else 0.0))
	if stun>0:
		target=minf(target,5.5)
	v=move_toward(v,target,dt*(3.0 if ai_boost else 2.3))
	x=clampf(x+turn*dt*(2.5+v*0.10),-7.0,7.0)
	e=clampf(e+dt*(-10.5 if ai_boost else 3.2),0,100)
	var prev_y:=y
	if jump_now:
		e=maxf(0.0,e-3.0)
		vy=JUMP_SPEED
		y=0.01
	if y>0.0:
		vy-=GRAVITY*dt
		y=maxf(0.0,y+vy*dt)
		if y<=0.0:
			vy=0
	var old:=d
	d+=v*dt
	var hit_this_row:=false
	for i in range(obstacles.size()):
		var o:Dictionary=obstacles[i]
		if passed.has(i) or o.kind in ["coin","boost"] or o.d<old-0.8 or o.d>d+0.8 or absf(o.x-x)>float(o.get("width",0.95)):
			continue
		passed[i]=true
		var required:=0.45 if o.kind=="water" else (0.65 if o.kind=="log" else 1.30)
		if maxf(prev_y,y)<required:
			if not hit_this_row:
				v*=0.27
				e=maxf(0.0,e-15.0)
				stun=1.8
				h.set_meta("ai_hits",int(h.get_meta("ai_hits",0))+1)
				hit_this_row=true
		else:
			h.set_meta("ai_jumps",int(h.get_meta("ai_jumps",0))+1)
	h.set_meta("d",d)
	h.set_meta("x",x)
	h.set_meta("current_v",v)
	h.set_meta("ai_air",y)
	h.set_meta("ai_vert",vy)
	h.set_meta("ai_penalty",stun)
	h.set_meta("ai_energy",e)
	h.set_meta("ai_turn",turn)
	h.set_meta("ai_passed",passed)

func race_step(delta:float)->void:
	if countdown>0:
		countdown-=delta
		if countdown>2.2:
			notice.text="3"
		elif countdown>1.2:
			notice.text="2"
		elif countdown>0.2:
			notice.text="1"
		else:
			notice.text="ЯВ!"
		notice.scale=Vector2.ONE*(1.0+maxf(0.0,0.2-fposmod(countdown,1.0))*0.55)
		if countdown<=0:
			notice.text=""
			notice.scale=Vector2.ONE
		return
	clock+=delta
	var turn:=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	var boost:=Input.is_physical_key_pressed(KEY_SHIFT) and energy>1
	var target:=MAX_SPEED if boost else (13.0 if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W) else 10.0)
	if not online:
		target+=float([0, -0.3, 0.5,-0.4][horse_variant])
	penalty=maxf(0,penalty-delta)
	if penalty>0:
		target=minf(target,5.5)
	if Input.is_physical_key_pressed(KEY_DOWN):
		target=4.0
	speed=move_toward(speed,minf(target,MAX_SPEED),delta*(2.2 if target>speed else 3.8))
	energy=clampf(energy+delta*(-10.0 if boost else (2.8 if horse_variant==1 and not online else 2.0)),0,100)
	if race_audio:
		race_audio.volume_db=lerpf(-25.0,-17.0,clampf(speed/MAX_SPEED,0.0,1.0))
	if hoof_recording:
		hoof_recording.pitch_scale=lerpf(0.82,1.16,clampf(speed/MAX_SPEED,0.0,1.0))
	if boost and speed>10.5:
		notice.text="ЭРЧ ХҮЧ!"
		toast_time=maxf(toast_time,0.18)
	lateral=clampf(lateral+turn*delta*(2.5+speed*0.10),-7,7)
	if absf(lateral)>6.6:
		speed*=1-delta
	jump_cooldown=maxf(0,jump_cooldown-delta)
	var holding:=Input.is_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_J)
	if holding and not jump_held:
		jump_buffer=0.25
	jump_held=holding
	jump_buffer=maxf(0,jump_buffer-delta)
	var prev_air:=air
	if jump_buffer>0 and air<=0.01 and jump_cooldown<=0 and speed>=3.0:
		jump_buffer=0
		# Jump is always available, even if stamina has reached zero.
		energy=maxf(0,energy-3)
		jump_cooldown=1.15
		vert=JUMP_SPEED
		air=0.01
	if air>0:
		vert-=GRAVITY*delta
		air=maxf(0,air+vert*delta)
		if air<=0:
			vert=0
	var old:=distance
	distance+=speed*delta
	for o in obstacles:
		if free_ride:
			continue
		if o.kind=="moving":
			o.x=sin(clock*1.9+o.d)*5.15
			o.node.position.x=curve(o.d)+o.x
		if o.used or o.d<old-0.8 or o.d>distance+0.8 or absf(o.x-lateral)>float(o.get("width",0.95)):
			continue
		if o.kind=="coin":
			score+=1
			energy=minf(100,energy+3)
			notice.text="+1 ШАГАЙ"
		elif o.kind=="boost":
			energy=minf(100,energy+38)
			speed=minf(speed+1.0,MAX_SPEED)
			notice.text="ЭРЧ ХҮЧ!"
		elif maxf(prev_air,air)<(0.45 if o.kind=="water" else (0.65 if o.kind=="log" else 1.30)):
			speed*=0.27
			energy=maxf(0,energy-15)
			penalty=1.8
			notice.text="СААД!  −15 ЭРЧ"
		else:
			jumps_cleared+=1
			notice.text="САЙН ҮСРЭЛТ!"
		o.used=true
		if o.kind in ["coin","boost"]:
			o.node.hide()
		toast_time=1.0
	var rank:=1
	if not free_ride:
		for h in rivals:
			rival_step(h,delta)
			if float(h.get_meta("d"))>distance:
				rank+=1
	if online:
		for id in remote_snapshots:
			if float(remote_snapshots[id].d)>distance:
				rank+=1
	position_horses(delta,turn)
	dust.emitting=speed>10 and air<0.05
	toast_time-=delta
	if toast_time<=0 and clock>0.8:
		notice.text=""
	hud.text=("ХҮЛЭГ  /  ЧӨЛӨӨТ УНАЛГА\n%02d КМ/Ц    ЗАМ %d М    ЭРЧ %d%%"%[roundi(speed*3.6),roundi(distance),roundi(energy)]) if free_ride else "ХҮЛЭГ  /  %s\n%02d КМ/Ц    БАЙР %d/%d    ЗАМ %d%%    ЭРЧ %d%%    ШАГАЙ %d"%[NAMES[track],roundi(speed*3.6),rank,(remote_horses.size()+1 if online else rivals.size()+1),mini(100,roundi(distance/LENGTHS[track]*100)),roundi(energy),score]
	game_hud.rank=rank
	game_hud.racers=1 if free_ride else (remote_horses.size()+1 if online else rivals.size()+1)
	game_hud.elapsed=clock
	game_hud.speed=speed
	game_hud.energy=energy
	game_hud.tokens=score
	game_hud.jumping=air>0.03
	game_hud.race_name=NAMES[track]
	game_hud.horse_name=HORSE_NAMES[horse_variant]
	game_hud.horse_tag=HORSE_STATS[horse_variant]
	game_hud.countdown=countdown
	game_hud.free_ride=free_ride
	game_hud.online=online
	game_hud.progress=clampf(distance/LENGTHS[track],0.0,1.0)
	game_hud.remaining=maxf(0,LENGTHS[track]-distance)
	game_hud.marker_data.clear()
	if game_hud.route_offsets.size()==0:
		for i in range(81):
			game_hud.route_offsets.append(curve(LENGTHS[track]*float(i)/80.0)*4.6)
	for h in rivals:
		game_hud.marker_data.append(clampf(float(h.get_meta("d"))/LENGTHS[track],0,1))
	for id in remote_snapshots:
		game_hud.marker_data.append(clampf(float(remote_snapshots[id].d)/LENGTHS[track],0,1))
	progress_bar.value=clampf(distance/LENGTHS[track]*100,0,100)
	fuel_bar.value=energy
	difficulty_hint.text=""
	if not free_ride:
		for o in obstacles:
			if o.d>distance+5 and o.d<distance+45 and o.kind in ["rock","moving","log","water"]:
				difficulty_hint.text=("ҮСРЭХ!" if o.kind in ["log","water"] else "СААД ТОЙР!")+"   %d м"%roundi(o.d-distance)
				break
	if free_ride and distance>=LENGTHS[track]:
		distance=fposmod(distance,LENGTHS[track]-80.0)
		for o in obstacles:
			o.used=true
	elif distance>=LENGTHS[track] and not free_ride:
		finish_burst()
		state="result"
		stop_race_audio()
		if is_instance_valid(finish_recording):
			finish_recording.play()
		game_hud.hide()
		pause_button.hide()
		dust.emitting=false
		panel.show()
		home.hide()
		menu_section="result"
		for c in [horse_choice,horse_details,rider_choice,course_choice,online_row,settings_box]:c.hide()
		play_button.show()
		net_status.visible=online
		menu_back.show()
		menu_title.show()
		menu_title.text="ТҮРҮҮ МОРЬ!" if rank==1 else "%d-Р БАЙР"%rank
		menu_title.add_theme_font_size_override("font_size",54)
		var medal:="АЛТАН МЕДАЛЬ" if rank==1 else ("МӨНГӨН МЕДАЛЬ" if rank==2 else ("ХҮРЭЛ МЕДАЛЬ" if rank==3 else "БАРИА АМЖИЛТТАЙ"))
		menu_sub.text="%s  •  %s  •  %.1f СЕК  •  %d ШАГАЙ"%[NAMES[track],medal,clock,score]
		var records:=ConfigFile.new()
		records.load("user://records.cfg")
		var record_key:="track_%d_best"%track
		var previous:=float(records.get_value("records",record_key,0.0))
		if previous<=0.0 or clock<previous:
			records.set_value("records",record_key,clock)
			records.save("user://records.cfg")
			menu_sub.text+="  •  ШИНЭ ДЭЭД АМЖИЛТ"
		play_button.text="ДАХИН УРАЛДАХ  →"
		if career and not online and rank<=3 and track<4:
			unlock=maxi(unlock,track+1)
			var save:=ConfigFile.new()
			save.set_value("career","unlocked",unlock)
			save.save("user://career.cfg")
			refresh_career()
			advance_pending=true
			play_button.text="ДАРААГИЙН НААДАМ  →"
			menu_sub.text+="  •  ШАТ АХИЛАА"
		if online and not multiplayer.is_server():
			play_button.disabled=true
			net_status.text="Host дахин эхлүүлэхийг хүлээж байна."


func host_online()->void:
	if online:
		return
	var peer:=ENetMultiplayerPeer.new()
	var err:=peer.create_server(NET_PORT,7)
	if err!=OK:
		net_status.text="HOST ERROR: "+error_string(err)
		return
	multiplayer.multiplayer_peer=peer
	online=true
	connected=true
	online_started=false
	peer_ids.clear()
	host_btn.disabled=true
	join_btn.disabled=true
	leave_btn.disabled=false
	play_button.text="START ONLINE RACE"
	net_status.text="HOST  :27844 UDP   •   Тоглогч хүлээж байна"

func join_online()->void:
	if online:
		return
	var host:=address.text.strip_edges()
	if host.is_empty():
		net_status.text="Host IP эсвэл domain оруулна уу."
		return
	var peer:=ENetMultiplayerPeer.new()
	var err:=peer.create_client(host,NET_PORT)
	if err!=OK:
		net_status.text="JOIN ERROR: "+error_string(err)
		return
	multiplayer.multiplayer_peer=peer
	online=true
	connected=false
	host_btn.disabled=true
	join_btn.disabled=true
	leave_btn.disabled=false
	play_button.disabled=true
	net_status.text="Холбогдож байна…"

func _connected()->void:
	connected=true
	net_status.text="CONNECTED  •  Host эхлүүлэхийг хүлээж байна."

func _failed()->void:
	leave_online()
	net_status.text="Холболт тасарсан / амжилтгүй."

func leave_online()->void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	online=false
	connected=false
	online_started=false
	peer_ids.clear()
	remote_horses.clear()
	remote_snapshots.clear()
	state="menu"
	game_hud.hide()
	pause_button.hide()
	difficulty_hint.text=""
	panel.show()
	notice.text=""
	host_btn.disabled=false
	join_btn.disabled=false
	leave_btn.disabled=true
	play_button.disabled=false
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	menu_title.text="ХҮЛЭГ"
	menu_sub.text="НААДМАА СОНГОНО УУ"
	net_status.text="SINGLE PLAYER  •  HARD MODE"
	build_course()

func _peer_connected(id:int)->void:
	if multiplayer.is_server():
		if online_started:
			multiplayer.multiplayer_peer.disconnect_peer(id)
			return
		peer_ids.append(id)
		net_status.text="HOST  •  %d тоглогч бэлэн"%(peer_ids.size()+1)
		if network_test:
			await get_tree().create_timer(0.8).timeout
			request_start()

func _peer_disconnected(id:int)->void:
	peer_ids.erase(id)
	if remote_horses.has(id):
		remote_horses[id].queue_free()
		remote_horses.erase(id)
	remote_snapshots.erase(id)
	if multiplayer.is_server():
		_remove_racer.rpc(id)
		net_status.text="HOST  •  %d тоглогч"%(peer_ids.size()+1)

@rpc("authority","call_local","reliable")
func _remove_racer(id:int)->void:
	if remote_horses.has(id):
		remote_horses[id].queue_free()
		remote_horses.erase(id)
	remote_snapshots.erase(id)

@rpc("authority","call_local","reliable")
func _begin_online(selected_track:int,round_id:int)->void:
	if selected_track<0 or selected_track>=NAMES.size():
		return
	track=selected_track
	game_hud.route_offsets.clear()
	race_id=round_id
	online_started=true
	play_button.disabled=false
	start()
	if network_test:
		countdown=0
		await get_tree().create_timer(4.0).timeout
		print("NETWORK TEST remote racers: ",remote_horses.size()," distance: ",distance)
		get_tree().quit(0 if remote_horses.size()>0 else 2)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func _submit_snapshot(round_id:int,d:float,x:float,j:float,v:float,finished:bool,variant:int,character:int)->void:
	if not multiplayer.is_server() or not online_started or round_id!=race_id:
		return
	var id:=multiplayer.get_remote_sender_id()
	if id not in peer_ids or not is_finite(d) or not is_finite(x) or not is_finite(j) or not is_finite(v):
		return
	if d<0 or d>LENGTHS[track]+10 or absf(x)>7.2 or j<0 or j>1.3 or v<0 or v>MAX_SPEED+0.1:
		return
	if remote_snapshots.has(id):
		var old:Dictionary=remote_snapshots[id]
		if d<float(old.d)-1.0 or d-float(old.d)>90:
			return
	_receive_snapshot.rpc(id,round_id,d,x,j,v,finished and d>=LENGTHS[track],clampi(variant,0,3),clampi(character,0,3))

@rpc("authority","call_local","unreliable_ordered",1)
func _receive_snapshot(id:int,round_id:int,d:float,x:float,j:float,v:float,finished:bool,variant:int,character:int)->void:
	if round_id!=race_id or id==multiplayer.get_unique_id() or not online_started:
		return
	if not remote_horses.has(id):
		var h:=Horse.new()
		course.add_child(h)
		h.build(Color("#a06c43"),RIDER_COLORS[clampi(character,0,3)],id%99,clampi(variant,0,3))
		h.position=Vector3(curve(d)+x,height(d)+j+0.12,-d)
		remote_horses[id]=h
	remote_snapshots[id]={"d":d,"x":x,"j":j,"v":v,"finished":finished}

func update_remote(delta:float)->void:
	for id in remote_horses:
		if not remote_snapshots.has(id):
			continue
		var p:Dictionary=remote_snapshots[id]
		var h:Node3D=remote_horses[id]
		var d:float=p.d
		var dest:=Vector3(curve(d)+float(p.x),height(d)+float(p.j)+0.12,-d)
		h.position=h.position.lerp(dest,clampf(delta*15.0,0,1))
		h.rotation.y=-atan2(curve(d+2)-curve(d),2)
		h.animate(delta,float(p.v),float(p.j)>0,0.0)
