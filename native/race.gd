extends Node3D
const Trail=preload("res://race_obstacles.gd")
const Camp=preload("res://encampment.gd")
const Details=preload("res://steppe_details.gd")
const Horse = preload("res://horse.gd")
const Scale=preload("res://model_scale.gd")
const DerbyHUD=preload("res://race_hud_v23.tscn")
const Heritage=preload("res://heritage_theme.gd")
const HoverButton=preload("res://hover_button.gd")
const FinishBoard=preload("res://finish_leaderboard_v23.tscn")
const MainMenu=preload("res://main_menu_v23.tscn")
const HOME_ORDER=[1,3,0,6,2,4,5]
var finish_board:Control
var submenu_glass:ColorRect
var home_slots:Array[Control]=[]

const CinematicCamera=preload("res://cinematic_camera.gd")
var gameplay_camera:Node3D
var race_boost=false
var race_turn:float=0.0
var camera_colliders:int=0
const Presentation=preload("res://presentation.gd")
const OpenSteppe=preload("res://open_steppe.gd")
var exploration:Node3D
var presentation:Control
var loading_race=false
const RaceAudio=preload("res://race_audio.gd")
const CareerProfile=preload("res://career_profile.gd")
const WEATHER_NAMES=["ЦЭЛМЭГ ТАЛ","ГОВИЙН НАР","ЦАСТ АЛТАЙ","БОРООТОЙ ХАНГАЙ","АЛТАН ҮДЭШ"]
var profile=CareerProfile.new()
var sound:Node
var sun_light:DirectionalLight3D
var sky_material:ShaderMaterial
var weather_fx:CPUParticles3D
var profile_text:Label
var last_count:=4
var race_attempt:=0
var camera_style:=0
var strafe_velocity:=0.0
var camera_impact:=0.0
var last_rank:=1
var rank_flash:=0.0
var peak_speed:=0.0
var crashes:=0
var quality_mode:=1
var fsr_mode:=0
var master_volume:=80.0
var terrain_chunks:=0
var graphics_label:Label
var camera_dof:CameraAttributesPractical
var external_texture_cache:Dictionary={}
var replay_frames:Array[Dictionary]=[]
var replay_timer:=0.0
var replay_elapsed:=0.0
var replay_button:Button
var replay_label:Label
var river_centers:Array[float]=[]
var splash:GPUParticles3D
var boost_count:=0
var menu_motion:=0.0
const RIDER_NAMES=["ТҮМЭН · ХӨХ","САРУУЛ · УЛААН","БААТАР · НОГООН","АЛТАН · ШАРГАЛ"]
const RIDER_COLORS=[Color("#124990"),Color("#a62229"),Color("#165f36"),Color("#b77321")]
var rider_variant:=0
var rider_choice:OptionButton
var game_hud:Control
var pause_button:Button
const ROCK_MODEL=preload("res://assets/rock/rock_07_1k.gltf")
const PINE_MODEL=preload("res://assets/pine.glb")
const LOG_MODEL=preload("res://assets/log.glb")
const GER_MODEL=preload("res://assets/ger.glb")
const CROWD_MODEL=preload("res://assets/mongol-crowd.glb")
const HORSE_NAMES=["Хээр","Зээрд","Шарга","Хонгор","Хар","Халиун","Буурал","Хул","Бор","Хүрэн","Алаг хээр","Улаан зээрд","Мөнгөн шарга","Цайвар хонгор","Хөх хар","Хар хээр","Хүрэн зээрд","Алтан шарга","Цагаан хонгор","Бараан бор","Улаан хээр","Гал зээрд","Элсэн шарга","Сүүн хонгор","Үнсэн хар","Удам 01","Удам 02","Удам 03","Удам 04","Удам 05"]
const HORSE_COATS=[Color("#9a5528"),Color("#bd682d"),Color("#bd9147"),Color("#e4c57a"),Color("#29282b"),Color("#a58263"),Color("#b6aea3"),Color("#c59652"),Color("#76583e"),Color("#602e22"),Color("#684935"),Color("#d07b46"),Color("#d7c39f"),Color("#f2dfa7"),Color("#3c4651"),Color("#4d3024"),Color("#8c3823"),Color("#d3a23a"),Color("#e9e2d3"),Color("#4f4237"),Color("#b35631"),Color("#e08d45"),Color("#c2a878"),Color("#f4e8d2"),Color("#77797b"),Color("#815439"),Color("#be8250"),Color("#d4b064"),Color("#eed5a8"),Color("#4d4c4b")]
const Stable=preload("res://stable_profile.gd")
var stable_panel:VBoxContainer
var ranch_status:Label
var ranch_partner:OptionButton
var ranch_foal:OptionButton
var region_choice:int=0
var stable_name:LineEdit
var stable_status:Label
var training_bars:Array[ProgressBar]=[]
var training_buttons:Array[Button]=[]
var gear_choices:Array[OptionButton]=[]
var gear_buttons:Array[Button]=[]
var stable_tabs:TabContainer
var stable_header:Label
var stable_message:=""
const HORSE_STATS=["Тэнцвэртэй хүлэг","Хурдасгал сайтай","Тэсвэр сайтай","Удирдлага сайтай","Үсрэлт сайтай"]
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
const FieldRider=preload("res://field_rider.gd")
var sale:ConfirmationDialog
var sale_id:=-1
var host_copy:Button
var field_size:=0
var hazards:Array=[]
var crowded_lanes:Dictionary={}
const RACE_COUNTS := [8,10,12,14,16]
var unlock:=0
var career:=true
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
var hud: Label
var notice: Label
var panel: PanelContainer
var home:Control
var home_bg:TextureRect
var menu_back:Button
var menu_section:="home"
var settings_box:VBoxContainer
var menu_font:Font
var menu_gold:=Color("#ff783d")
var home_buttons:Array[Button]=[]
var home_index:=1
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
var startup:Control
var national_flag_texture:Texture2D
const Startup=preload("res://startup_screen.gd")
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
var course_profile:=PackedFloat32Array()
const REGIONS=["khui","gobi","altai","khentii","orkhon"]
# Sample the elevation of a central transect, smooth and cap the grade for racing.
func prepare_elevation()->void:
	var raw=FileAccess.get_file_as_bytes("res://assets/v28/%s_dem.f32"%REGIONS[track]).to_float32_array()
	course_profile.clear()
	if raw.size()!=385*385:return
	var base:=0.0
	for j in range(385):
		var row=clampi(j,2,382)
		var value:float=(raw[(row-2)*385+192]+2*raw[(row-1)*385+192]+3*raw[row*385+192]+2*raw[(row+1)*385+192]+raw[(row+2)*385+192])/9.0
		if j==0:base=value
		var last:float=0 if j==0 else course_profile[j-1]
		var limit:float=LENGTHS[track]*.103/384
		course_profile.append(clampf((value-base)*[.58,.72,.18,.46,.5][track],last-limit,last+limit))

func height(d:float) -> float:
	var terrain:=0.0
	if course_profile.size()==385:
		var u:float=clampf(d/LENGTHS[track]*384,0,384)
		var j=mini(383,int(u))
		terrain=lerpf(course_profile[j],course_profile[j+1],u-j)
	return terrain+1.4*sin(d*0.012)+0.65*sin(d*0.035)+0.24*sin(d*0.075)

func _ready() -> void:
	profile.load_file()
	var gfx:=ConfigFile.new()
	if gfx.load("user://graphics_v15.cfg")==OK:
		field_size=int(gfx.get_value("graphics","field",0))
		if field_size not in [0,50,100]:field_size=0
		quality_mode=clampi(int(gfx.get_value("graphics","quality",1)),0,2)
		fsr_mode=clampi(int(gfx.get_value("graphics","fsr",0)),0,4)
		master_volume=clampf(float(gfx.get_value("graphics","volume",80)),0,100)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(master_volume/100.0,0.001)))
	horse_variant=profile.stable.selected
	sound=RaceAudio.new()
	add_child(sound)
	var save:=ConfigFile.new()
	if save.load("user://career.cfg")==OK:
		unlock=clampi(int(save.get_value("career","unlocked",0)),0,4)
	camera = Camera3D.new()
	add_child(camera)
	camera.fov=73
	camera.far=900
	camera.current=true
	camera_dof=CameraAttributesPractical.new()
	camera.attributes=camera_dof
	gameplay_camera=CinematicCamera.new()
	add_child(gameplay_camera)
	gameplay_camera.setup()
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
	var bounce=DirectionalLight3D.new()
	bounce.rotation_degrees=Vector3(-29,-39,0)
	bounce.light_color=Color("#d1e6ff")
	bounce.light_energy=.17
	bounce.light_specular=.32
	bounce.shadow_enabled=false
	add_child(bounce)
	var world:=WorldEnvironment.new()
	add_child(world)
	sky_env=Environment.new()
	sky_env.background_mode=Environment.BG_SKY
	var sky:=Sky.new()
	var sky_mat:=ShaderMaterial.new()
	sky_mat.shader=preload("res://sky.gdshader")
	sky_material=sky_mat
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
	configure_graphics()
	create_weather_fx()
	weather_fx.amount=[100,220,360][quality_mode]
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_failed)
	multiplayer.server_disconnected.connect(_failed)
	build_ui()
	build_course()
	place_camera(0.0, true)
	if DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().is_empty():
		show_startup()
	if "--field-test" in OS.get_cmdline_user_args():
		var farm=Stable.new()
		var child= farm.breed(0,1,100)
		for k in range(3):farm.raise_foal(child,100)
		if price_for(farm,child)!=70:
			get_tree().quit(5)
			return
		farm.selected=child
		if price_for(farm,child)!=0:
			get_tree().quit(6)
			return
		for region_index in range(5):
			track=region_index
			prepare_elevation()
			if course_profile.size()!=385 or not is_finite(height(300)):
				get_tree().quit(8)
				return
		track=0
		for count in [50,100]:
			field_size=count
			start()
			countdown=0
			for step in range(420):race_step(.02)
			print("FIELD TEST ",rivals.size()+1," riders, last d=",rivals.back().get_meta("d"))
			if course_profile.size()!=385 or not rivals.back().horse_anim or not rivals.back().mounted_anim or rivals.back().ride_clip.is_empty() or rivals.size()!=count-1 or result_rows().size()!=count or float(rivals.back().get_meta("d"))<1 or game_hud.racers!=count:
				get_tree().quit(7)
				return
		get_tree().quit()
		return
	if "--package-test" in OS.get_cmdline_user_args():
		show_startup(true)
		var ok:bool=startup.title.texture!=null and startup.studio.texture!=null and startup.flag.texture!=null and startup.buttons.size()==4 and home_bg.texture!=null and sound.sounds.size()==16
		for key in ["khustai","orkhon","khuvsgul","gobi","khentii","altai","khui"]:
			var folder:="v25" if key=="khustai" else "v28"
			if FileAccess.get_file_as_bytes("res://assets/%s/%s_dem.f32"%[folder,key]).size()!=385*385*4:ok=false
		startup.activate(0)
		start()
		toggle_pause()
		if state!="paused":ok=false
		toggle_pause()
		countdown=0
		speed=10
		distance=LENGTHS[track]*0.25-0.05
		race_step(0.016)
		if state!="race" or game_hud.split_text.is_empty():ok=false
		print("PACKAGE TEST ",ok," audio=",sound.sounds.size())
		get_tree().quit(0 if ok else 4)
		return
	if "--title-test" in OS.get_cmdline_user_args():
		show_startup(true)
		assert(ProjectSettings.get_setting("application/boot_splash/image")=="res://assets/v28/studio_boot.png")
		assert(FileAccess.file_exists("res://assets/v28/studio_boot.png"))
		assert(startup.title.texture!=null and startup.studio.texture!=null and startup.flag.texture!=null and startup.buttons.size()==4)
		startup.activate(2)
		assert(is_instance_valid(startup.achievements))
		startup.activate(0)
		assert(not startup.visible and home.visible)
		print("TITLE: studio, concept art, accurate SVG flag, four actions and achievement panel OK")
		get_tree().quit()
	if "--v28-test" in OS.get_cmdline_user_args():
		var stable=Stable.new()
		assert(stable.horses.size()==30 and stable.available(24) and not stable.available(25))
		assert(stable.breed(0,0,100)==-1 and stable.breed(0,1,44)==-1)
		var child=stable.breed(0,1,80)
		assert(child==25 and not stable.available(child))
		for i in range(3):assert(stable.raise_foal(child,5))
		assert(stable.available(child) and not stable.raise_foal(child,5))
		var cfg=ConfigFile.new()
		stable.store(cfg)
		var loaded=Stable.new()
		loaded.restore(cfg)
		assert(loaded.available(25) and loaded.horse(25).parents==[0,1])
		horse_variant=24
		rebuild_preview_horse()
		player.animate(.05,8.0,false,0)
		assert(player.roster_index==24 and player.anim.has_animation("Canter") and player.last_gait=="Canter")
		horse_variant=0
		rebuild_preview_horse()
		for key in ["orkhon","khuvsgul","gobi","khentii","altai","khui"]:
			assert(FileAccess.get_file_as_bytes("res://assets/v28/"+key+"_dem.f32").size()==385*385*4)
		region_choice=1
		start_exploration()
		var w=exploration
		assert(w.region==1 and w.dem.size()==385*385 and w.live_world.animals.size()==36)
		w.toggle_mount()
		assert(not w.mounted and w.mount.is_dismounted)
		for i in range(10):w.step(.03,0,0,false)
		w.care_horse(0)
		w.toggle_mount()
		assert(w.mounted)
		w.cycle_season()
		w.cycle_day()
		w.cycle_day()
		assert(w.night and w.season==2)
		show_home()
		assert(state=="menu")
		print("V28: 25 adult entries, 5 growth slots, lineage restore, canter, 7 DEM tiles, regional scene, mount/care, season and night OK")
		get_tree().quit()
	if "--v25-test" in OS.get_cmdline_user_args() or "--v25-native-test" in OS.get_cmdline_user_args():
		start_exploration()
		var w=exploration
		assert(w.dem.size()==385*385)
		assert(w.dem_min>1000 and w.dem_min<2000)
		if "--v25-native-test" in OS.get_cmdline_user_args():
			assert(is_instance_valid(w.native_terrain))
			for x in [-512,0,512]:
				assert(absf(w.ground(x,128)-w.height_field(x,128))<.15)
			print("Terrain3D native loaded, regions: ",w.terrain_count)
		for i in range(12):w.step(.05,1,.2,true)
		assert(w.mount.dynamics.initialized and w.mount.dynamics.solved>0)
		assert(w.mount.dynamics.sweat>0)
		w.weather_mode=2
		for i in range(32):w.step(.05,1,0,false)
		if is_instance_valid(w.native_terrain):assert(w.native_terrain.assets.get_texture(0).roughness<0)
		assert(w.wetness>0 and w.weather_clock>0)
		w.weather_mode=0
		var wet=w.wetness
		w.step(.5,1,0,false)
		assert(w.wetness<wet)
		show_home()
		print("V25: actual DEM, mounted limb IK, tail spring, dynamic weather and return OK")
		get_tree().quit()
	if "--v24-test" in OS.get_cmdline_user_args():
		var old_quality=quality_mode
		quality_mode=2
		configure_graphics()
		for key in ["rock_ground_diff.jpg","rock_ground_normal.jpg","dirt_diff.jpg","dirt_normal.jpg","path_diff.jpg","path_normal.jpg"]:
			var actual=external_texture(key)
			assert(actual!=null and actual.get_width()==4096)
		quality_mode=old_quality
		configure_graphics()
		start_exploration()
		var w=exploration
		var sk:Skeleton3D=w.mount.horse_skeleton
		var foot:int=w.surface_fx.ids[0]
		var cannon:int=sk.get_bone_parent(foot)
		var lower:int=sk.get_bone_parent(cannon)
		var original=sk.to_global(sk.get_bone_global_pose(foot).origin)
		var target=original+Vector3.UP*.05
		var solver=preload("res://hoof_ik.gd")
		assert(solver.solve(sk,lower,cannon,foot,target,.65))
		var changed=sk.to_global(sk.get_bone_global_pose(foot).origin)
		assert(changed.distance_to(target)<original.distance_to(target)+.001)
		w.export_heightmap()
		assert(FileAccess.file_exists("user://terrain_export/khuleg_height.exr"))
		assert(FileAccess.file_exists("user://terrain_export/terrain.json"))
		show_home()
		print("V24: real 4K textures, analytic two-bone IK, terrain EXR export, renderer safeguards and world return OK")
		get_tree().quit()
	if "--v23-test" in OS.get_cmdline_user_args():
		assert(home_buttons.size()==7 and home_slots.size()==7)
		assert(is_instance_valid(game_hud.speed_ring) and game_hud.speed_ring.fill_mode==TextureProgressBar.FILL_CLOCKWISE)
		assert(is_instance_valid(game_hud.stamina_ring) and game_hud.glass_panels.size()==5)
		assert(home_buttons[0].has_meta("heritage_hover"))
		start()
		countdown=0
		game_hud.start_count=0
		game_hud.update_hud(12,18,2,.6,45.23)
		assert(game_hud.energy==18 and game_hud.rank==2 and absf(game_hud.progress-.6)<.001)
		game_hud.layout_hud()
		assert(game_hud.stamina_ring.tint_progress.r>.8)
		distance=LENGTHS[track]-.01
		speed=12
		race_step(.016)
		assert(state=="result" and finish_board.visible)
		assert(finish_board.rows.get_child_count()==rivals.size()+1)
		var data=result_rows()
		var mine_count=0
		for row in data:
			if row.me:mine_count+=1
		assert(mine_count==1 and not panel.visible)
		show_home()
		assert(not finish_board.visible and home.visible and Engine.time_scale==1.0)
		print("V23: heritage theme, blurred panels, radial gauges, stagger menu, real result rows and state restoration OK")
		get_tree().quit()
	if "--v22-test" in OS.get_cmdline_user_args():
		assert(sky_env.tonemap_mode==Environment.TONE_MAPPER_ACES)
		assert(absf(sky_env.volumetric_fog_density-.0018)<.0001)
		assert(camera_colliders>0)
		assert(is_instance_valid(sound.hoof3d) and sound.sounds.has("heartbeat") and sound.sounds.has("breathing"))
		start()
		countdown=0
		speed=15
		race_boost=true
		race_turn=.7
		place_camera(.1)
		assert(gameplay_camera.active and gameplay_camera.view.current)
		for i in range(80):gameplay_camera.update(.016,15,.7,true,0,0)
		assert(gameplay_camera.view.fov>68 and gameplay_camera.roll<0)
		gameplay_camera.yaw_offset=1
		gameplay_camera.idle=2.1
		gameplay_camera.update(.25,15,0,false,0,0)
		assert(absf(gameplay_camera.yaw_offset)<1)
		game_hud.set_boost(true)
		assert(game_hud.boost_state and is_instance_valid(game_hud.speed_lines))
		sound.update(.5,10,0,0,true,false,0,player.global_position)
		assert(sound.heart3d.volume_db>-60 and sound.breath3d.volume_db>-60)
		show_home()
		assert(not gameplay_camera.active and camera.current)
		print("V22: ACES preset, camera colliders, SpringArm FOV/roll/recenter, HUD boost and positional fatigue audio OK")
		get_tree().quit()
	if "--v21-test" in OS.get_cmdline_user_args():
		start_exploration()
		var w=exploration
		assert(w.surface_fx.ids.size()==4 and w.surface_fx.prints.size()==96)
		# Confirm the physical surface matches the mesh triangle itself.
		var h=(w.height_field(0,0)+w.height_field(4,0)+w.height_field(0,4))/3.0
		assert(absf(w.ground(4.0/3,4.0/3)-h)<.001)
		var base:Vector3=w.mount.position
		w.surface_fx.emit_contact(base,8.0)
		assert(w.surface_fx.total_contacts==1 and w.surface_fx.prints[0].visible)
		for i in range(110):w.surface_fx.emit_contact(base,8.0)
		assert(w.surface_fx.prints.size()==96 and w.surface_fx.cursor==111%96)
		w.surface_fx.emit_contact(Vector3(0,w.ground(0,0),0),4.0)
		assert(w.surface_fx.ripples.size()==12 and w.surface_fx.ripples[0].node.visible)
		w.stamina=100
		for i in range(45):w.step(.016,1,0,true)
		assert(w.velocity>0 and w.stamina<100)
		w.cycle_weather()
		w.cycle_weather()
		assert(w.weather_mode==2)
		w.camera_update(.016)
		show_home()
		assert(state=="menu" and course.visible)
		print("V21: terrain contact interpolation, four hoof bones, bounded effects, wet terrain, stamina and chase camera OK")
		get_tree().quit()
	if "--v20-test" in OS.get_cmdline_user_args():
		var p=CareerProfile.new()
		p.tokens=30
		var test_path="user://v20_quest_test.cfg"
		assert(p.claim_expedition(1,0,test_path)==-1)
		assert(p.claim_expedition(0,0,test_path)==15 and p.tokens==45)
		assert(p.claim_expedition(0,0,test_path)==-1 and p.tokens==45)
		var restored=CareerProfile.new()
		restored.load_file(test_path)
		assert(restored.expedition_stage==1 and restored.stable.horse(0).xp==10)
		for stage in range(1,6):assert(restored.claim_expedition(stage,0,test_path)>0)
		assert(restored.expedition_stage==6 and restored.claim_expedition(6,0,test_path)==-1)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		start_exploration()
		assert(exploration.herd.size()==4 and is_instance_valid(exploration.rain))
		var balance:int=profile.tokens
		assert(not exploration.interact() and profile.tokens==balance)
		var original_profile=profile
		profile=CareerProfile.new()
		var q=exploration.quest_target()
		exploration.mount.position=Vector3(q.pos.x,exploration.ground(q.pos.x,q.pos.y)+.12,q.pos.y)
		exploration.velocity=0.0
		assert(exploration.interact(test_path) and profile.expedition_stage==1 and profile.tokens==15)
		assert(not exploration.interact(test_path) and profile.tokens==15)
		profile=original_profile
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		exploration.cycle_weather()
		exploration.cycle_weather()
		assert(exploration.weather_mode==2 and exploration.rain.emitting)
		exploration.toggle_photo()
		assert(exploration.photo_mode and not exploration.hud.visible)
		var loc=exploration.mount.position
		exploration.step(.1,1,0,true)
		assert(exploration.mount.position==loc)
		exploration.toggle_photo()
		assert(exploration.hud.visible)
		show_home()
		assert(state=="menu" and course.visible)
		print("V20: persistent ordered expedition, duplicate claim rejection, live herd, weather, photo freeze and return OK")
		get_tree().quit()
	if "--v19-test" in OS.get_cmdline_user_args():
		var wallet:int=profile.tokens
		var races_before:int=profile.races
		var converted=Horse.MotionImport.convert_clip(player.anim.get_animation("Gallop"),player.horse_skeleton,player.horse_skeleton,NodePath("Skeleton3D"))
		assert(converted!=null and converted.get_track_count()>=6)
		start_exploration()
		assert(state=="explore" and exploration.terrain_count==144 and exploration.chunks.size()==9)
		assert(exploration.decor_assets.size()==3 and exploration.fixed_blockers.size()>=10)
		assert(absf(exploration.ground(0,0)-exploration.ground(exploration.river_x(0),0))<.01)
		var origin:Vector3=exploration.mount.position
		for i in range(350):exploration.step(.016,1.0,.0,true)
		print("V19 ride-out displacement: ", exploration.mount.position.distance_to(origin), " speed: ", exploration.velocity)
		assert(exploration.mount.position.distance_to(origin)>10)
		assert(exploration.velocity<=15 and exploration.mount.gait_phase>=0 and exploration.mount.gait_phase<=1)
		exploration.mount.position=Vector3(350,exploration.ground(350,350),350)
		exploration.stream_near()
		assert(exploration.pending.size()>0 and exploration.chunks.size()<=25)
		var cell=exploration.pending.pop_front()
		exploration.make_decor(cell)
		assert(exploration.chunks.has(cell))
		exploration.camera_update(.016,true)
		exploration.evening=true
		exploration.apply_sun()
		show_home()
		assert(not is_instance_valid(exploration) and state=="menu" and course.visible)
		assert(profile.tokens==wallet and profile.races==races_before)
		print("V19: 144 terrain cells, scanned vegetation, landmarks, ride, streamed decor, day/evening, phase sync and no career mutation OK")
		get_tree().quit()
	if "--v18-test" in OS.get_cmdline_user_args():
		open_gold_section(3)
		presentation._process(0.0)
		var shop= presentation.showroom
		assert(shop.detail_material_count>0 and shop.viewport3d.msaa_3d==Viewport.MSAA_4X)
		var money:int=profile.tokens
		shop.face_view()
		assert(shop.focus_slot==1)
		shop.toggle_lighting()
		assert(shop.studio_day)
		shop.cycle_gait()
		assert(shop.gait_speed==1.8)
		presentation.toggle_full_showroom()
		presentation._process(0.0)
		assert(presentation.full_showroom and not panel.visible and presentation.showroom.size.x>1000)
		presentation.shop(1)
		presentation.preview_tier(2)
		assert(profile.tokens==money and presentation.showroom.preview_gear[1]==2)
		presentation.toggle_full_showroom()
		presentation._process(0.0)
		assert(panel.visible and not presentation.full_showroom)
		var progress=CareerProfile.new()
		for i in range(5):progress.finish(i,1,50,0,10)
		assert(progress.achievement_count()==5 and progress.total_clears==50)
		var cfg_path="user://v18_achievement_test.cfg"
		assert(progress.save_file(cfg_path)==OK)
		var restored=CareerProfile.new()
		restored.load_file(cfg_path)
		assert(restored.best_rank.size()==5 and restored.total_clears==50)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
		print("V18: detailed coat, MSAA, full-screen showroom, tack preview, lighting and persistent achievements OK")
		get_tree().quit()
	if "--v17-test" in OS.get_cmdline_user_args():
		var initial:Transform3D=player.transform
		var tokens_before:int=profile.tokens
		presentation.play_intro()
		for i in range(400):presentation._process(0.025)
		assert(presentation.intro_active and presentation.intro_index==2)
		assert(player.transform!=initial and player.anim.current_animation=="Gallop")
		presentation.skip_intro()
		assert(player.transform==initial and profile.tokens==tokens_before and state=="menu")
		open_gold_section(3)
		presentation._process(0.0)
		assert(is_instance_valid(presentation.showroom))
		assert(is_instance_valid(presentation.showroom.horse.visual))
		assert(presentation.showroom.viewport3d.own_world_3d)
		assert(is_instance_valid(presentation.showroom.horse.saddle_visual))
		var original:Array=profile.stable.horse(horse_variant).equipped.duplicate()
		presentation.shop(0)
		presentation.preview_tier(2)
		assert(presentation.showroom.preview_gear[0]==2)
		assert(profile.stable.horse(horse_variant).equipped==original and profile.tokens==tokens_before)
		presentation.showroom.set_mounted(true)
		assert(presentation.showroom.horse.rider.visible)
		presentation.choose_horse((horse_variant+1)%5)
		presentation._process(0.0)
		assert(presentation.showroom.variant==horse_variant)
		show_home()
		presentation._process(0.0)
		assert(presentation.gallery.get_child_count()==0)
		print("V17: real cinematic movement, restored race state, independent 3D showroom, gear preview without charge OK")
		get_tree().quit()
	if "--v15-test" in OS.get_cmdline_user_args():
		assert(terrain_chunks>5)
		for name in ["scanned_grass","scanned_grass_02","scanned_rock"]:assert(custom_scene(name)!=null)
		for name in ["rock_ground_diff.jpg","rock_ground_normal.jpg","dirt_diff.jpg","dirt_normal.jpg","path_diff.jpg","path_normal.jpg"]:assert(external_texture(name)!=null)
		start()
		countdown=0
		for i in range(300):race_step(0.016)
		assert(replay_frames.size()>10 and replay_frames.size()<=160)
		var old_tokens:int=profile.tokens
		state="result"
		begin_replay()
		assert(state=="replay")
		play_replay(0.1)
		end_replay()
		assert(state=="result" and profile.tokens==old_tokens)
		print("V15: ",terrain_chunks," chunks, CC0 meshes/textures, replay, no duplicate reward OK")
		get_tree().quit()
	if "--stable-test" in OS.get_cmdline_user_args():
		var p=CareerProfile.new()
		p.tokens=100
		var cost:int=p.stable.train(0,0,p.tokens)
		assert(cost==12)
		p.tokens-=cost
		assert(p.stable.horse(0).levels[0]==1 and p.stable.horse(1).levels[0]==0)
		assert(p.stable.train(0,0,p.tokens)==-1)
		assert(p.stable.equip(0,0,2,p.tokens)==-1)
		cost=p.stable.equip(0,0,1,p.tokens)
		assert(cost==20)
		p.tokens-=cost
		assert(p.stable.equip(0,0,0,p.tokens)==0)
		assert(p.stable.equip(0,0,1,p.tokens)==0)
		p.stable.horse(0).name="Тэнгэр"
		p.stable.record(0,1,5)
		assert(p.stable.horse(0).xp==50 and p.stable.horse(0).wins==1)
		var path:="user://stable_test.cfg"
		assert(p.save_file(path)==OK)
		var q=CareerProfile.new()
		q.load_file(path)
		assert(q.stable.horse(0).name=="Тэнгэр" and q.stable.horse(0).equipped[0]==1 and q.tokens==68)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		open_gold_section(3)
		assert(stable_panel.visible and training_buttons.size()==4 and gear_choices.size()==3)
		show_home()
		print("STABLE TEST: 5 horses, training, wallet, gear ownership, XP, save and UI OK")
		get_tree().quit()
	if "--v12-test" in OS.get_cmdline_user_args():
		assert(sound.sounds.size()==14 and sound.sounds.has("heartbeat") and sound.sounds.has("breathing"))
		var test_profile=CareerProfile.new()
		assert(test_profile.finish(0,1,65.2,8))
		assert(test_profile.wins==1 and test_profile.tokens==38)
		assert(not test_profile.finish(0,4,80,2))
		assert(test_profile.best["0"]==65.2)
		var temp_path:="user://v12_test_profile.cfg"
		assert(test_profile.save_file(temp_path)==OK)
		var readback=CareerProfile.new()
		readback.load_file(temp_path)
		assert(readback.tokens==45 and readback.races==2)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		for i in range(5):
			track=i
			apply_weather()
			assert(sky_env.fog_density>0.0)
		track=0
		start()
		countdown=0.0
		for i in range(240):race_step(0.016)
		assert(speed<=MAX_SPEED and peak_speed>0.1)
		print("V12 TEST: audio 12, weather 5, career save/load, speed cap, race OK")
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
	if "--trail-test" in OS.get_cmdline_user_args():
		start()
		countdown=0.
		speed=10.
		var kinds={}
		for o in hazards:
			if o.kind=="rock":
				if absf(o.safe-o.x)<=o.width+.90:
					get_tree().quit(12)
					return
			if kinds.has(o.kind):continue
			kinds[o.kind]=true
			distance=o.d-5.5
			lateral=0.
			update_guidance()
			if game_hud.warning.is_empty() or (o.kind in ["log","water"] and game_hud.guidance!="ОДОО ҮСЭР"):
				get_tree().quit(13)
				return
			if o.kind=="rock":
				lateral=o.safe
				update_guidance()
				if game_hud.guidance!="ЗӨВ ЧИГЛЭЛ":
					get_tree().quit(14)
					return
		print("TRAIL TEST ",kinds.keys()," safe lines and jump prompts verified")
		get_tree().quit(0 if kinds.size()==4 else 15)
		return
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

func rut(x:float,d:float)->float:
	var lane:=absf(x-.38*sin(d*.081))
	return (1.0-smoothstep(.15,.89,absf(lane-2.4)))*(.6+.4*sin(d*.23))
func road_height(d:float,x:float)->float:
	var camber:float=.055*cos(x*.39)+.028*sin(d*.57+x*1.4)
	return height(d)+camber-.068*rut(x,d)

func build_course() -> void:
	prepare_elevation()
	if is_instance_valid(course):
		remove_child(course)
		course.queue_free()
	course=Node3D.new()
	add_child(course)
	rivals.clear()
	remote_horses.clear()
	remote_snapshots.clear()
	obstacles.clear()
	camera_colliders=0
	rng.seed=4829+track*719+(race_attempt*227 if not online else race_id*227)
	river_centers.clear()
	var course_seed:int=race_id if online else race_attempt
	var sections=range(65,int(LENGTHS[track])-60,32-track*3)
	for i in range(sections.size()):
		if Trail.row_kind(i,course_seed)==3:river_centers.append(float(sections[i]))
	apply_weather()
	var ground_colors: Array[Color]=[Color("#74894d"),Color("#b39a66"),Color("#b7d0dc"),Color("#74894d"),Color("#718090")]
	var road_colors: Array[Color]=[Color("#c1a477"),Color("#d4b389"),Color("#a9b9c5"),Color("#c6a077"),Color("#626b73")]
	grass=mat(ground_colors[track])
	path_mat=mat(road_colors[track])
	rock=mat(Color("#77796c"))
	var pine:=mat(Color("#314f35"))
	var bark:=Details.wood(Color("#65432c"))
	var felt:=mat(Color("#e6ddc4"))
	var roof:=mat(Color("#b94f39"))
	var boundary:=mat(road_colors[track].lightened(0.32))
	# Spatially bounded 90 m terrain and road chunks; frustum culling no longer draws the entire course.
	var terrain_meshes:Array[ArrayMesh]=[]
	var road_meshes:Array[ArrayMesh]=[]
	var end_row:=int(LENGTHS[track]/3)+45
	for first in range(-10,end_row,30):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rt:=SurfaceTool.new()
		rt.begin(Mesh.PRIMITIVE_TRIANGLES)
		var road_count:=0
		for i in range(first,mini(first+30,end_row)):
			var a:=float(i)*3.0
			var b:=a+3.0
			var h_a:=height(a)
			var h_b:=height(b)
			var depression_a:=0.35*river_factor(a)
			var depression_b:=0.35*river_factor(b)
			for j in range(-28,28):
				var x:=float(j)*5.0
				var x2:=x+5.0
				var v0:=Vector3(x,h_a+land_height(x-curve(a),a)-depression_a,-a)
				var v1:=Vector3(x2,h_a+land_height(x2-curve(a),a)-depression_a,-a)
				var v2:=Vector3(x,h_b+land_height(x-curve(b),b)-depression_b,-b)
				var v3:=Vector3(x2,h_b+land_height(x2-curve(b),b)-depression_b,-b)
				for v in [v0,v2,v1,v1,v2,v3]:
					st.set_uv(Vector2(v.x,v.z)/2.0)
					st.add_vertex(v)
			if river_factor((a+b)*0.5)>0.25:continue
			for k in range(24):
				var x0:float=-7.4+k*14.8/24
				var x1:float=-7.4+(k+1)*14.8/24
				var p0=Vector3(curve(a)+x0,road_height(a,x0)+.12,-a)
				var p1=Vector3(curve(b)+x0,road_height(b,x0)+.12,-b)
				var p2=Vector3(curve(a)+x1,road_height(a,x1)+.12,-a)
				var p3=Vector3(curve(b)+x1,road_height(b,x1)+.12,-b)
				for v in [p0,p1,p2,p2,p1,p3]:
					rt.set_uv(Vector2(v.x,v.z)/2.0)
					rt.add_vertex(v)
					road_count+=1
		st.index()
		st.generate_normals()
		st.generate_tangents()
		terrain_meshes.append(st.commit())
		if road_count>0:
			rt.index()
			rt.generate_normals()
			rt.generate_tangents()
			road_meshes.append(rt.commit())
	terrain_chunks=terrain_meshes.size()
	var terrain_mat:=ShaderMaterial.new()
	terrain_mat.shader=preload("res://land.gdshader")
	terrain_mat.set_shader_parameter("base_color",[Color("#879749"),Color("#e6b77b"),Color("#e0eaf1"),Color("#77904a"),Color("#a9b5bd")][track])
	terrain_mat.set_shader_parameter("ground_texture",preload("res://assets/meadow-grass.jpg") if track!=1 else preload("res://assets/grass.jpg"))
	terrain_mat.set_shader_parameter("normal_texture",preload("res://assets/meadow-normal.jpg"))
	terrain_mat.set_shader_parameter("use_normal",track!=1)
	terrain_mat.set_shader_parameter("tile_size",2.9)
	terrain_mat.set_shader_parameter("snow",0.82 if track==2 else 0.0)
	terrain_mat.set_shader_parameter("wetness",0.65 if track==3 else 0.0)
	var road_surface:=ShaderMaterial.new()
	road_surface.shader=preload("res://land.gdshader")
	road_surface.set_shader_parameter("base_color",[Color("#e5c398"),Color("#f3d1a0"),Color("#f0f3f8"),Color("#fff2ce"),Color("#959ca2")][track])
	road_surface.set_shader_parameter("ground_texture",preload("res://assets/gravel-road.jpg"))
	road_surface.set_shader_parameter("normal_texture",preload("res://assets/gravel-road-normal.jpg"))
	road_surface.set_shader_parameter("road_mode",true)
	road_surface.set_shader_parameter("tile_size",4.3)
	road_surface.set_shader_parameter("use_normal",true)
	road_surface.set_shader_parameter("grain",0.28)
	road_surface.set_shader_parameter("wetness",0.75 if track==3 else 0.0)
	var detail_ground:=external_texture("rock_ground_diff.jpg")
	road_surface.set_shader_parameter("detail_texture",preload("res://assets/dirt.jpg"))
	road_surface.set_shader_parameter("detail_normal",preload("res://assets/dirt-normal.jpg"))
	var detail_road:=external_texture("dirt_diff.jpg" if track in [1,2] else "path_diff.jpg")
	if detail_ground:
		terrain_mat.set_shader_parameter("detail_texture",detail_ground)
		terrain_mat.set_shader_parameter("detail_normal",external_texture("rock_ground_normal.jpg"))
		terrain_mat.set_shader_parameter("detail_mix",0.65 if track in [1,2] else 0.24)
	if detail_road:
		road_surface.set_shader_parameter("detail_texture",detail_road)
		road_surface.set_shader_parameter("detail_normal",external_texture("dirt_normal.jpg" if track in [1,2] else "path_normal.jpg"))
		road_surface.set_shader_parameter("detail_mix",0.48)
	for m in terrain_meshes:
		var n=mesh_node(course,m,Vector3.ZERO,terrain_mat)
		add_camera_collider(n)
	for m in road_meshes:
		var n=mesh_node(course,m,Vector3.ZERO,road_surface)
		add_camera_collider(n)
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
					real_rock(p,Vector3(2.1,1.4,1.6),true)
	# Textured rolling steppe in the foreground; photographic HDR sky contains
	# naturally detailed mountain ridgelines rather than flat colored polygons.
	build_meadow()
	# Isolate scenic variation from the obstacle random stream.
	var scenery=RandomNumberGenerator.new()
	scenery.seed=905+track
	var race_seed:int=rng.state
	for z in range(46,int(LENGTHS[track]),54):
		var side=1 if scenery.randf()>.5 else -1
		var offset=scenery.randf_range(23,52)*side
		for k in range(4):
			var along=z+scenery.randf_range(-13,13)
			var across=offset+scenery.randf_range(-6,6)
			var where=Vector3(curve(along)+across,height(along)+land_height(across,along)-.14,-along)
			if track in [0,3] and k<3:build_tree(where,pine,bark)
			else:real_rock(where,Vector3(2.8,scenery.randf_range(.9,2.4),2.2),true)
	rng.state=race_seed
	build_scanned_foliage("scanned_grass",0.65)
	build_scanned_foliage("scanned_grass_02",0.60)
	# Authored procedural challenge sections: narrow alternating openings, logs,
	# water crossings, moving hazards and risky stamina pickups.
	var water:=ShaderMaterial.new()
	water.shader=preload("res://water.gdshader")
	for index in range(sections.size()):
		var d:int=sections[index]
		var section:=Trail.row_kind(index,course_seed)
		var side:int=1 if (index/8+course_seed+track)%2==0 else -1
		if section==1:side=-side
		var safe_x:float=5.16*side if section in [0,1] else 0.
		var anchor=Vector3(curve(d),height(d),-d)
		if section in [0,1,4]:
			var lanes=[-5.,-2.5,0.,2.5,5.] if section!=4 else [-5.,-2.5,2.5,5.]
			for lane in lanes:
				if absf(lane-safe_x)<2.25:continue
				var p=Vector3(curve(d)+lane,road_height(d,lane),-d)
				var n:Node3D
				if section==1 or section==4:
					n=Trail.wall(course,p,signi(roundi(safe_x-lane)))
				else:
					n=real_rock(p,Vector3(2.22,1.4,1.71))
					n.rotation.y=rng.randf_range(-.22,.22)
				set_model_range(n,150.)
				obstacles.append({"d":float(d),"x":float(lane),"kind":"rock","node":n,"used":false,"width":1.42,"safe":safe_x,"title":"ХАДАН ГАРЦ" if section==0 else "СҮРЛЭН ХААЛГА"})
			var gate=Trail.cluster(course,anchor)
			for direction in [-1,1]:Trail.marker(gate,safe_x+direction*(1.34 if section==4 else 1.58),direction,true)
			set_model_range(gate,148.)
		elif section in [2,5]:
			var high:=section==5
			var n:=real_log(anchor,high)
			obstacles.append({"d":float(d),"x":0.0,"kind":"log","node":n,"used":false,"width":8.0,"clear":.78 if high else .59,"title":"СҮРЛЭН СААД" if high else "МОДОН СААД"})
		elif section==3:
			var n:=build_river(float(d),water)
			obstacles.append({"d":float(d),"x":0.0,"kind":"water","node":n,"used":false,"width":8.0,"clear":.45,"title":"ГОЛЫН ГАРЦ"})
		elif section==6:
			var x:=Trail.rolling_x(0.,d)
			var n:=Trail.roll(course,anchor+Vector3.RIGHT*x)
			set_model_range(n,165.)
			obstacles.append({"d":float(d),"x":x,"kind":"moving","node":n,"used":false,"width":1.20,"title":"ӨНХӨРЧ БУЙ БООДОЛ"})
		else:
			var x:=rng.randf_range(-5.4,5.4)
			safe_x=x
			var n:=build_boost(Vector3(curve(d)+x,height(d)+0.65,-d))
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
				token.inner_radius=0.155
				token.outer_radius=0.27
				coin=mesh_node(course,token,Vector3(curve(td)+tx,height(td)+0.65,-td),mat(Color("#eab951"),0.27))
			set_model_range(coin,65.0)
			if not shagai:
				coin.rotation.x=PI*.5
				var center=Label3D.new()
				center.text="✦"
				center.font_size=72
				center.pixel_size=.004
				center.rotation.x=-PI*.5
				center.modulate=Color("#f7c366")
				coin.add_child(center)
			obstacles.append({"d":td,"x":tx,"kind":"coin","node":coin,"used":false,"width":0.78})
	for o in obstacles:
		if o.kind not in ["rock","moving","log"]:continue
		var body=StaticBody3D.new()
		body.collision_layer=16
		body.collision_mask=0
		course.add_child(body)
		var shape=CollisionShape3D.new()
		var bounds=BoxShape3D.new()
		bounds.size=Vector3(float(o.width)*2,.85 if o.kind=="log" else 1.5,1.0 if o.kind=="log" else 1.6)
		shape.shape=bounds
		body.add_child(shape)
		body.position=Vector3(curve(o.d)+o.x,height(o.d)+bounds.size.y*.5,-o.d)
		o["camera_body"]=body
		camera_colliders+=1
	build_gate(12.0,felt,roof,bark,false)
	add_race_line(12.0,false)
	build_gate(LENGTHS[track],felt,roof,bark,true)
	add_race_line(LENGTHS[track],true)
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
	player.build(HORSE_COATS[horse_variant],RIDER_COLORS[rider_variant],8,horse_variant)
	player.apply_equipment(profile.stable.horse(horse_variant).equipped)
	hazards=obstacles.filter(func(o):return o.kind not in ["coin","boost"])
	hazards.sort_custom(func(a,b):return a.d<b.d)
	var total:int=field_size if field_size>0 and state=="race" else RACE_COUNTS[track]
	for i in range(0 if online else total-1):
		var h:Node3D=Horse.new() if i<7 or total<50 else FieldRider.new()
		course.add_child(h)
		var colors: Array[Color]=[Color("#4b3a32"),Color("#c1a17c"),Color("#a54d2f"),Color("#d1c6ab"),Color("#43474a")]
		h.build(HORSE_COATS[i%5],RIDER_COLORS[(i+1)%4],i+1,i%5)
		h.set_meta("d",-float(i/4)*2.8)
		h.set_meta("current_v",0.0)
		h.set_meta("x",float(i%4-2)*2.65+1.0)
		h.set_meta("v",11.4+track*0.55+float(i%5)*0.35)
		h.set_meta("ai_skill",0.55+0.07*track+0.025*(i%5))
		h.set_meta("ai_air",0.0)
		h.set_meta("ai_vert",0.0)
		h.set_meta("ai_energy",100.0)
		h.set_meta("ai_penalty",0.0)
		h.set_meta("ai_hits",0)
		h.set_meta("ai_jumps",0)
		h.set_meta("ai_passed",{})
		if total>=50:
			h.set_meta("d",-float(i/8)*3.25)
			h.set_meta("x",(i%8-3.5)*1.66)
			h.set_meta("v",10.9+track*.47+fmod(i*1.713,2.1))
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
	var dp:=QuadMesh.new()
	dp.size=Vector2(0.55,0.55)
	var dm:=mat(Color(0.68,0.54,0.36,0.35))
	dm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	dm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var cloud:=GradientTexture2D.new()
	var ramp:=Gradient.new()
	ramp.colors=PackedColorArray([Color(1,1,1,0.75),Color(1,1,1,0)])
	cloud.gradient=ramp
	cloud.fill=GradientTexture2D.FILL_RADIAL
	cloud.fill_from=Vector2(0.5,0.5)
	cloud.fill_to=Vector2(1,0.5)
	dm.albedo_texture=cloud
	dp.material=dm
	particle.draw_pass_1=dp
	particle.emitting=false
	player.add_child(particle)
	dust=particle
	create_splash()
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
	boost_count=0
	crashes=0
	peak_speed=0
	strafe_velocity=0
	last_count=4
	last_rank=1
	rank_flash=0
	position_horses(0.0,0.0)

func land_height(x:float,d:float)->float:
	var edge:=maxf(0,absf(x)-8.0)
	var fade:=smoothstep(0.0,20.0,edge)
	var far:=smoothstep(22.0,110.0,edge)
	var h:=1.1*sin(x*0.067+d*0.018)+0.72*sin(x*0.14-d*0.064)+0.32*sin(x*0.38+d*0.15)
	var hill:=4.2+3.5*sin(d*0.010+x*0.031)+2.0*sin(d*0.024-x*0.062)
	var shoulder:=smoothstep(18,92,edge)
	return fade*h+far*hill+shoulder*(6+4*sin(d*.028+x*.048)+3*cos(x*.064-d*.013))

func mountain_height(x:float,d:float)->float:
	var t:=clampf((absf(x)-55)/110,0,1)
	var ridge:=sin(d*0.013+x*0.05)*0.55+sin(d*0.036-x*0.1)*0.20+sin(d*0.08+x*0.15)*0.10
	return t*(21.0+ridge*29.0)*(1.55 if track==2 else 1.0)+land_height(x,d)


func build_meadow()->void:
	var mesh:=Details.grass()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://meadow.gdshader")
	material.set_shader_parameter("green",[Color("#7e873c"),Color("#cda460"),Color("#a79d69"),Color("#6c9046"),Color("#9b904c")][track])
	var plants=RandomNumberGenerator.new()
	plants.seed=128+track
	for start_d in range(-30,int(LENGTHS[track])+60,40):
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=int([1150,2100,3200][quality_mode]*(.34 if track in [1,2] else 1.0))
		for i in range(mm.instance_count):
			var d:=float(start_d)+plants.randf_range(0,40)
			var x:= (7.18+pow(plants.randf(),2)*24.0)*(-1 if i%2==0 else 1)
			var k:=plants.randf_range(.54,1.52)*(.82+.26*sin(d*.53+x*.91))
			var y:=height(d)+land_height(x,d)+.025-.35*river_factor(d)
			if absf(x)<7.9:
				y=road_height(d,x)+.09
				k*=.52
			var p:=Vector3(curve(d)+x,y,-d)
			mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,plants.randf_range(0,TAU)).scaled(Vector3.ONE*k),p-Vector3(0,0,-float(start_d))))
			var tint:=plants.randf_range(0.64,1.1)
			mm.set_instance_color(i,Color(tint,tint,plants.randf_range(0.62,1.0)))
		var inst:=MultiMeshInstance3D.new()
		inst.multimesh=mm
		inst.position=Vector3(0,0,-float(start_d))
		inst.material_override=material
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end=95
		inst.visibility_range_end_margin=18
		course.add_child(inst)
		var stones=MultiMesh.new()
		stones.transform_format=MultiMesh.TRANSFORM_3D
		stones.mesh=Details.gravel()
		stones.instance_count=[160,380,610][quality_mode]
		for i in range(stones.instance_count):
			var d=start_d+plants.randf_range(0,40)
			var x=(1 if i%2 else -1)*(7.35-pow(plants.randf(),3)*7.2)
			var size=plants.randf_range(.024,.125)*(.54 if absf(x)<5 else 1.0)
			var pos=Vector3(curve(d)+x,road_height(d,x)+.116-river_factor(d)*.28,start_d-d)
			stones.set_instance_transform(i,Transform3D(Basis(Vector3.UP,plants.randf()*TAU).scaled(Vector3(size,size*.58,size*.85)),pos))
		var scatter=MultiMeshInstance3D.new()
		scatter.multimesh=stones
		scatter.position.z=-start_d
		scatter.visibility_range_end=56
		scatter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		course.add_child(scatter)

func build_tree(p:Vector3,_pine:Material,_bark:Material)->void:
	var tall:=rng.randf_range(5.4,9.7)
	Details.tree(course,p,tall,rng.randf_range(0,TAU))

func set_model_range(n:Node,limit:float)->void:
	if n is GeometryInstance3D:
		n.visibility_range_end=limit*[0.68,1.0,1.18][quality_mode]
		n.visibility_range_end_margin=12.0
	for c in n.get_children():
		set_model_range(c,limit)

func real_rock(p:Vector3,size:Vector3,scenic:bool=false)->Node3D:
	var scanned:=custom_scene("scanned_rock") if scenic else null
	var n:Node3D=scanned.instantiate() if scanned else ROCK_MODEL.instantiate()
	course.add_child(n)
	for child in n.find_children("*","MeshInstance3D",true,false):
		child.material_override=Details.stone()
	Scale.fit(n,p-Vector3.UP*.13,size)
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
	var hurdle=Trail.jump(course,p,broken)
	set_model_range(hurdle,155.)
	return hurdle

func build_ger(p:Vector3,_felt:Material,_roof:Material,_bark:Material)->void:
	var custom:=ResourceLoader.exists("res://assets/custom/ger.glb")
	var prefab:PackedScene=load("res://assets/custom/ger.glb") if custom else GER_MODEL
	var n:Node3D=prefab.instantiate() if custom else Camp.ger()
	course.add_child(n)
	var diameter:=rng.randf_range(5.2,6.2)
	Scale.fit(n,p,Vector3(diameter,0,0),rng.randf_range(-0.6,0.6),0)
	set_model_range(n,220.0)


func flag(parent:Node3D,p:Vector3,c:Color,height_m:=3.6)->void:
	var pole:=mat(Color("#ad7b38"),0.42)
	box(parent,p+Vector3(0,height_m/2,0),Vector3(0.09,height_m,0.09),pole)
	var plane:=PlaneMesh.new()
	plane.size=Vector2(.72,1.95)
	plane.orientation=PlaneMesh.FACE_Z
	plane.subdivide_width=10
	plane.subdivide_depth=10
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://pennant.gdshader")
	cloth.set_shader_parameter("cloth_color",c)
	mesh_node(parent,plane,p+Vector3(0.36,height_m-1.02,0),cloth)
	ball(parent,p+Vector3(0,height_m,0),Vector3(0.24,0.24,0.24),mat(Color("#efbd52"),0.3))

func build_gate(d:float,_felt:Material,_roof:Material,_bark:Material,finish:bool=true)->void:
	var x:=curve(d)
	var y:=height(d)
	for side in [-1,1]:national_flag(course,Vector3(x+side*10.2,y,-d),5.0)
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
	var blue:=Details.wood(Color("#164154"))
	var gold:=mat(Color("#e5b24b"),0.40)
	var red:=Details.wood(Color("#8c3425"))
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
	for dir in [-1,1]:
		for j in range(-13,14):
			var tip=box(course,Vector3(x+j*.56,y+5.84,-d+dir*.14),Vector3(.49,.13,.52),red)
			tip.rotation.x=dir*.23
		for j in range(6):
			box(course,Vector3(x+dir*(7.15-.145*j),y+3.55+.134*j,-d),Vector3(.89+.28*j,.125,.70),blue if j%2 else gold)
	var lab:=Label3D.new()
	lab.text="ХҮЛЭГ  •  БАРИА" if finish else "ХҮЛЭГ  •  ГАРАА"
	lab.font_size=100
	lab.pixel_size=0.013
	lab.position=Vector3(x,y+5.05,-d+0.28)
	lab.modulate=Color("#ffd36a")
	course.add_child(lab)
	var back=lab.duplicate()
	back.position.z=-d-.28
	back.rotation.y=PI
	course.add_child(back)

func player_tint(n:Node,tint:Color)->void:
	if n is MeshInstance3D and n.mesh:
		for i in range(n.mesh.get_surface_count()):
			var m=n.mesh.surface_get_material(i)
			if m is StandardMaterial3D and m.albedo_texture:
				var cloth=ShaderMaterial.new()
				cloth.shader=preload("res://rider_pbr.gdshader")
				cloth.set_shader_parameter("coat_tex",m.albedo_texture)
				cloth.set_shader_parameter("coat_normal",m.normal_texture)
				cloth.set_shader_parameter("coat_orm",m.roughness_texture)
				cloth.set_shader_parameter("rider_color",tint)
				n.set_surface_override_material(i,cloth)
	for c in n.get_children():player_tint(c,tint)

func build_festival(felt:Material,bark:Material)->void:
	var red:=Details.wood(Color("#892e22"))
	var blue:=Details.wood(Color("#234451"))
	var gold:=mat(Color("#eaba52"))
	var white:=Details.wood(Color("#d9b982"))
	var crowd_colors:=[red,blue,gold,mat(Color("#177644")),white]
	# Naadam pennants, safety rail and Mongolian ger villages along each stage.
	for d in range(0,int(LENGTHS[track])+1,9):
		var z:=float(d)
		for side in [-1,1]:
			var xx:float=curve(z)+side*7.85
			var yy:=height(z)
			if d<95 or d>LENGTHS[track]-85:
				var start_post:=Vector3(xx,yy+.52,-z)
				var end_post:=Vector3(curve(z+9)+float(side)*7.85,height(z+9)+.52,-z-9)
				for i in range(3):
					var a=start_post.lerp(end_post,i/3.0)
					var b=start_post.lerp(end_post,(i+1)/3.0)
					box(course,a-Vector3.UP*.09,Vector3(.122,.99,.122),bark)
					box(course,a+Vector3.UP*.305,Vector3(.135,.088,.135),red if i==0 else white)
					for dy in [.16,-.17]:
						var rail=box(course,(a+b)*.5+Vector3(0,dy,0),Vector3(.064,.094,a.distance_to(b)+.02),Details.wood(Color("#90603f")))
						rail.look_at(b+Vector3(0,dy,0),Vector3.UP)
			if d%45==0:
				flag(course,Vector3(xx+side*1.0,yy,-z),Color("#cf292d") if int(d/36)%2==0 else Color("#0753b5"))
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
						var tall:=rng.randf_range(1.53,1.91)
						p.z+=sin(j*2.1+tier)*.21
						p.x+=cos(j*1.72+tier)*.18
						Scale.fit(attendee,p,Vector3(0.62,tall,0.42),-side*PI/2+rng.randf_range(-0.23,0.23))
						if not crowd_custom:player_tint(attendee,RIDER_COLORS[(tier*3+j)%4])
						set_model_range(attendee,85.0)

				Camp.canopy(course,center+Vector3(side*1.4,4.86,0))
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
	root.theme=Heritage.create()
	var backbuffer=BackBufferCopy.new()
	backbuffer.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	root.add_child(backbuffer)
	submenu_glass=Heritage.glass(.79)
	root.add_child(submenu_glass)
	submenu_glass.hide()
	hud=Label.new()
	hud.position=Vector2(28,20)
	hud.add_theme_font_size_override("font_size",23)
	hud.add_theme_color_override("font_shadow_color",Color("#142723"))
	hud.add_theme_constant_override("shadow_offset_x",2)
	hud.add_theme_constant_override("shadow_offset_y",2)
	root.add_child(hud)
	hud.hide()
	game_hud=DerbyHUD.instantiate()
	game_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(game_hud)
	replay_label=Label.new()
	replay_label.text="●  ДАХИН ҮЗЭЛТ   /   ESC БУЦАХ"
	replay_label.position=Vector2(44,42)
	replay_label.add_theme_font_size_override("font_size",23)
	replay_label.modulate=menu_gold
	root.add_child(replay_label)
	replay_label.hide()
	game_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_hud.hide()
	pause_button=Button.new()
	pause_button.text="Ⅱ"
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left=-74
	pause_button.offset_right=-25
	pause_button.offset_top=24
	pause_button.offset_bottom=68
	pause_button.theme=Heritage.create()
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
	notice.position+=Vector2(-230,111)
	notice.size=Vector2(460,90)
	notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size",25)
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
	style.bg_color=Color(.017,.077,.101,.84)
	style.border_color=Color("#ff783d")
	style.border_width_left=4
	style.set_corner_radius_all(4)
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
	eyebrow.text="Х Ү Л Э Г     /     Н А А Д А М"
	eyebrow.modulate=Color("#ff914f")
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
	emblem.texture=load("res://logo.png")
	emblem.custom_minimum_size=Vector2(0,72)
	emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(emblem)
	emblem.hide()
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
		horse_choice.set_item_disabled(i,not profile.stable.available(i))
	horse_choice.select(horse_variant)
	horse_choice.item_selected.connect(select_horse)
	col.add_child(horse_choice)
	horse_details=Label.new()
	horse_details.text=HORSE_STATS[horse_variant%5]+"  ·  "+profile.stable.temperament(horse_variant)
	horse_details.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	horse_details.modulate=Color("#a1e1d6")
	col.add_child(horse_details)
	profile_text=Label.new()
	profile_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	profile_text.add_theme_font_size_override("font_size",15)
	profile_text.modulate=Color("#a1e1d6")
	col.add_child(profile_text)
	profile_text.hide()
	build_stable(col)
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
	primary.bg_color=Color("#ff783d")
	primary.set_corner_radius_all(2)
	primary.set_border_width_all(2)
	primary.border_color=Color("#ff9355")
	play_button.add_theme_stylebox_override("normal",primary)
	play_button.add_theme_stylebox_override("hover",primary)
	play_button.add_theme_color_override("font_color",Color("#191511"))
	play_button.add_theme_color_override("font_hover_color",Color("#191511"))
	play_button.add_theme_color_override("font_focus_color",Color("#071c23"))
	play_button.add_theme_stylebox_override("focus",Heritage.style(Color("#ff9856"),Color.WHITE))
	play_button.pressed.connect(request_start)
	col.add_child(play_button)
	replay_button=Button.new()
	replay_button.text="▶  БАРИАНЫ ДАХИН ҮЗЭЛТ"
	replay_button.pressed.connect(begin_replay)
	col.add_child(replay_button)
	replay_button.hide()
	online_row=HBoxContainer.new()
	col.add_child(online_row)
	address=LineEdit.new()
	address.placeholder_text="Host IP / domain"
	address.text="127.0.0.1"
	address.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	online_row.add_child(address)
	host_copy=Button.new()
	host_copy.text="IP хуулах"
	host_copy.hide()
	host_copy.pressed.connect(copy_address)
	online_row.add_child(host_copy)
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
	net_status.modulate=Color("#a1e1d6")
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
	var field=OptionButton.new()
	for n in [0,50,100]:
		field.add_item("НААДАМ  /  %d МОРЬ"%n if n else "НААДАМ  /  ЗАМЫН ҮНДСЭН ТОО",n)
	field.select(field.get_item_index(field_size))
	field.item_selected.connect(func(index:int):
		field_size=field.get_item_id(index)
		save_graphics())
	settings_box.add_child(field)
	var quality:=OptionButton.new()
	for text in ["ГРАФИК  /  БАГА","ГРАФИК  /  ТЭНЦВЭРТЭЙ","ГРАФИК  /  ӨНДӨР"]:quality.add_item(text)
	quality.select(quality_mode)
	quality.item_selected.connect(func(i:int):
		quality_mode=i
		sun_light.shadow_enabled=i>0
		weather_fx.amount=[100,220,360][i]
		configure_graphics()
		save_graphics()
		build_course())
	settings_box.add_child(quality)
	var fsr=OptionButton.new()
	for item in ["FSR 2 / АВТО","FSR 2 / ЧАНАР 77%","FSR 2 / ТЭНЦВЭР 67%","FSR 2 / ХУРД 50%","FSR 2 / NATIVE 100%"]:fsr.add_item(item)
	fsr.select(fsr_mode)
	fsr.disabled=RenderingServer.get_current_rendering_method()!="forward_plus"
	fsr.item_selected.connect(func(i:int):
		fsr_mode=i
		configure_graphics()
		save_graphics())
	settings_box.add_child(fsr)
	graphics_label=Label.new()
	graphics_label.text="RENDERER  ·  "+RenderingServer.get_current_rendering_method().to_upper()
	graphics_label.modulate=menu_gold
	settings_box.add_child(graphics_label)
	var renderer_button:=Button.new()
	renderer_button.text="ULTRA  ·  VULKAN" if RenderingServer.get_current_rendering_method()!="forward_plus" else "COMPATIBILITY  ·  OPENGL"
	renderer_button.tooltip_text="Windows: өөр графикийн хөдөлгүүрээр дахин эхлүүлнэ"
	renderer_button.pressed.connect(restart_renderer)
	settings_box.add_child(renderer_button)
	var audio:=HSlider.new()
	audio.min_value=0
	audio.max_value=100
	audio.value=master_volume
	audio.value_changed.connect(func(v:float):
		master_volume=v
		AudioServer.set_bus_volume_db(0,linear_to_db(maxf(v/100.0,0.001)))
		save_graphics())
	var audio_label:=Label.new()
	audio_label.text="ДУУНЫ ТҮВШИН"
	settings_box.add_child(audio_label)
	settings_box.add_child(audio)
	var controls:=Label.new()
	controls.text="← →  Чиглэл   /   ↑ Хурд
SPACE  Үсрэх   /   SHIFT Эрч
ESC  Түр зогсоох   /   V  Камер"
	settings_box.add_child(controls)
	menu_back=Button.new()
	menu_back.text="‹  ҮНДСЭН ЦЭС"
	menu_back.custom_minimum_size=Vector2(0,40)
	menu_back.pressed.connect(show_home)
	col.add_child(menu_back)
	# Restrained typography and consistent button states across submenus.
	menu_font=SystemFont.new()
	menu_font.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	panel.theme=Heritage.create()
	build_gold_home(root)
	presentation=Presentation.new()
	root.add_child(presentation)
	presentation.setup(self)
	finish_board=FinishBoard.instantiate()
	root.add_child(finish_board)
	finish_board.retry.connect(func():finish_board.dismiss();request_start())
	finish_board.back.connect(show_home)
	finish_board.replay.connect(begin_replay)
	for b in root.find_children("*","Button",true,false):attach_hover(b)
	get_tree().node_added.connect(func(n:Node):
		if n is Button:call_deferred("maybe_attach_hover",n))
	show_home()

func build_gold_home(root:Control)->void:
	home=MainMenu.instantiate()
	root.add_child(home)
	home.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art=Startup.Front.new()
	art.mount(home,true)
	home_bg=art.background
	var words=["УЯАЧИЙН ЗАМ","ШУУД УРАЛДАХ","НАЙЗУУДТАЙ ТОГЛОХ","АДУУНЫ АЖ АХУЙ","ТОХИРГОО","ГАРАХ","ТАЛААР АЯЛАХ"]
	for i in range(words.size()):
		var row=HOME_ORDER.find(i)
		var slot=Control.new()
		slot.position=Vector2(73,240+row*50)
		slot.size=Vector2(354,46)
		art.add_child(slot)
		var b=Startup.Front.Action.new()
		b.init(words[i],row+1,true)
		b.pressed.connect(open_gold_section.bind(i))
		b.focus_entered.connect(func():home_index=i)
		slot.add_child(b)
		home_slots.append(slot)
		home_buttons.append(b)
	var cinematic=Button.new()
	cinematic.text="▷   НЭЭЛТИЙН КИНО"
	cinematic.position=Vector2(73,598)
	cinematic.size=Vector2(228,36)
	cinematic.theme=Heritage.create()
	cinematic.add_theme_font_size_override("font_size",15)
	cinematic.pressed.connect(func():presentation.play_intro())
	art.add_child(cinematic)
	var flag=TextureRect.new()
	flag.texture=Startup.national_flag()
	flag.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	flag.size=Vector2(47,23.5)
	flag.position=Vector2(1159,664)
	art.add_child(flag)
	var nav=HOME_ORDER.map(func(i):return home_buttons[i])
	nav.append(cinematic)
	for j in range(nav.size()):
		nav[j].focus_neighbor_bottom=nav[(j+1)%nav.size()].get_path()
		nav[j].focus_neighbor_top=nav[(j+nav.size()-1)%nav.size()].get_path()

func show_home()->void:
	if is_instance_valid(finish_board):finish_board.dismiss()
	if is_instance_valid(gameplay_camera):gameplay_camera.deactivate(camera)
	if is_instance_valid(exploration):end_exploration()
	if is_instance_valid(replay_label):replay_label.hide()
	if is_instance_valid(replay_button):replay_button.hide()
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
	animate_home_buttons()

func open_gold_section(i:int)->void:
	if i==6:
		if DisplayServer.get_name()=="headless":start_exploration()
		else:request_exploration()
		return
	if is_instance_valid(replay_button):replay_button.hide()
	if i==5:
		get_tree().quit()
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
	menu_sub.text=["КАРЬЕР  /  НААДАМ СОНГОХ","ШУУД УРАЛДААН","ОНЛАЙН  /  HOST & JOIN","МИНИЙ ХҮЛЭГ  /  ХӨГЖҮҮЛЭЛТ","ТОХИРГОО"][i]
	horse_choice.visible=i in [0,1,2,3]
	horse_details.visible=horse_choice.visible and i!=3
	stable_panel.visible=i==3
	if i==3:
		stable_message=""
		refresh_stable()
	profile_text.visible=i in [0,1]
	refresh_profile()
	rider_choice.visible=horse_choice.visible and i!=3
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
		jump_buffer=0.0
		notice.text="ТҮР ЗОГССОН"
		pause_button.text="▶"
		menu_section="paused"
		panel.show()
		menu_title.hide()
		menu_sub.text="ТҮР ЗОГССОН"
		for c in [horse_choice,horse_details,rider_choice,course_choice,online_row,settings_box,net_status,profile_text,stable_panel]:c.hide()
		play_button.show()
		play_button.text="ҮРГЭЛЖЛҮҮЛЭХ  →"
	elif state=="paused":
		state="race"
		notice.text=""
		pause_button.text="Ⅱ"
		panel.hide()

func select_horse(i:int)->void:
	if not profile.stable.available(i):return
	horse_variant=clampi(i,0,HORSE_NAMES.size()-1)
	profile.stable.selected=horse_variant
	profile.save_file()
	horse_details.text=HORSE_STATS[horse_variant%5]+"  ·  "+profile.stable.temperament(horse_variant)
	stable_message=""
	refresh_stable()
	if state in ["menu","result"] and not online_started:
		rebuild_preview_horse()
		place_camera(0,true)

func rebuild_preview_horse()->void:
	if not is_instance_valid(course) or not is_instance_valid(player):return
	var old_transform:Transform3D=player.transform
	course.remove_child(player)
	player.queue_free()
	player=Horse.new()
	course.add_child(player)
	player.build(HORSE_COATS[horse_variant],RIDER_COLORS[rider_variant],8,horse_variant)
	player.apply_equipment(profile.stable.horse(horse_variant).equipped)
	player.transform=old_transform
	player.animate(0.0,0.0,false,0.0)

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
	menu_sub.text=NAMES[i]+"  •  "+WEATHER_NAMES[i]
	refresh_profile()

func request_start()->void:
	if loading_race:return
	if state=="paused":
		toggle_pause()
		return
	if not online:
		race_attempt+=1
		if advance_pending:
			track=mini(track+1,4)
			course_choice.select(track)
			advance_pending=false
		if DisplayServer.get_name()=="headless":start()
		else:
			loading_race=true
			presentation.loading(track)
			await get_tree().create_timer(0.15).timeout
			start()
			await presentation.loaded()
			loading_race=false
	elif multiplayer.is_server() and not peer_ids.is_empty():
		race_id+=1
		online_started=true
		_begin_online.rpc(track,race_id)
	else:
		net_status.text="Өөр тоглогч холбогдохыг хүлээж байна."

func start()->void:
	if is_instance_valid(finish_board):finish_board.dismiss()
	gameplay_camera.deactivate(camera)
	race_boost=false
	race_turn=0
	replay_frames.clear()
	replay_timer=0
	if is_instance_valid(replay_button):replay_button.hide()
	game_hud.route_offsets.clear()
	state="race"
	build_course()
	home.hide()
	countdown=6
	game_hud.reset_display()
	game_hud.start_count=countdown
	game_hud.race_name=NAMES[track]
	game_hud.portrait=null
	panel.hide()
	for h in rivals:
		h.show()
	game_hud.show()
	pause_button.visible=not online
	pause_button.text="Ⅱ"
	get_viewport().gui_release_focus()
	notice.text=""
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	menu_title.text="ХҮЛЭГ"
	menu_title.hide()

func place_camera(delta:float,instant:bool=false)->void:
	if not is_instance_valid(player):return
	if state=="race" and countdown<=0:
		if not gameplay_camera.active:gameplay_camera.activate(player,DisplayServer.get_name()=="headless")
		gameplay_camera.update(delta,speed,race_turn,race_boost,camera_impact,camera_style)
		return
	gameplay_camera.deactivate(camera)
	var distances:=[4.9,7.0,3.45]
	var elevations:=[2.65,3.6,1.95]
	var p:=player.position+Vector3(-strafe_velocity*0.055,elevations[camera_style]-air,distances[camera_style]+speed*0.055)
	if state=="menu":
		p=player.position+Vector3(-4.2+sin(menu_motion*0.35)*0.25,1.9,-3.5)
	elif state=="race" and countdown>0:
		var t:=clampf((6.0-countdown)/6.0,0,1)
		p=player.position+Vector3(6.0,2.2,-7.0).lerp(Vector3(0,2.65,4.9),smoothstep(0.30,1.0,t))
	if instant:
		camera.position=p
	else:
		camera.position=camera.position.lerp(p,clampf(delta*6,0,1))
	if state=="menu":
		camera.look_at(player.position+Vector3(1.90,1.40,-1.75),Vector3.UP)
	else:
		var focus:=Vector3(strafe_velocity*0.16,1.5-air,-9.2)
		if countdown>0:focus=Vector3(-1.2,1.5,0).lerp(focus,smoothstep(0.35,1.0,clampf((6-countdown)/6,0,1)))
		camera.look_at(player.position+focus,Vector3.UP)
		if camera_impact>0.01:
			camera.position+=Vector3(sin(clock*59),cos(clock*43),0)*camera_impact*0.04
	camera.fov=lerpf(camera.fov,58.0 if state=="menu" else 62+speed*0.43,clampf(delta*4,0,1))
	if instant and state=="menu":
		camera.fov=58

func position_horses(delta:float,turn:float)->void:
	player.position=Vector3(curve(distance)+lateral,road_height(distance,lateral)+0.12+air,-distance)
	player.rotation.y=-atan2(curve(distance+2)-curve(distance),2.0)-turn*0.13
	player.set_ground_pose((road_height(distance+1,lateral)-road_height(distance-1,lateral))*.5,road_height(distance,lateral+.5)-road_height(distance,lateral-.5),delta)
	player.animate(delta,speed,air>0,turn,vert)
	if state=="race":player.dynamics.race_ground(player,self,air)
	player.contact_shadow(air)
	for h in rivals:
		h.visible=state!="menu"
		var d:float=h.get_meta("d")
		var x:float=h.get_meta("x")
		h.position=Vector3(curve(d)+x,road_height(d,x)+0.12+float(h.get_meta("ai_air",0.0)),-d)
		h.rotation.y=-atan2(curve(d+2)-curve(d),2.0)
		if h is FieldRider:
			h.visible=state!="menu" and absf(d-distance)<165
			h.contact_shadow(float(h.get_meta("ai_air")))
			h.interval=.033 if absf(d-distance)<24 else (.067 if absf(d-distance)<65 else .125)
			h.rotation.x=atan((height(d+1)-height(d-1))*.5)
			if h.visible:h.animate(delta,float(h.get_meta("current_v")),float(h.get_meta("ai_air"))>.01,float(h.get_meta("ai_turn",0)))
			continue
		h.set_ground_pose((height(d+1)-height(d-1))/2.0,0,delta)
		h.animate(delta,float(h.get_meta("current_v",0.0)) if state=="race" else 0.0,float(h.get_meta("ai_air",0.0))>0.01,float(h.get_meta("ai_turn",0.0)),float(h.get_meta("ai_vert",0.0)))
		if state=="race" and h.global_position.distance_to(player.global_position)<45: h.dynamics.race_ground(h,self,float(h.get_meta("ai_air",0.0)))
		h.contact_shadow(float(h.get_meta("ai_air",0.0)))

func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and state=="race" and not online:
		toggle_pause()

func _input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F11:
		var win=get_window()
		win.mode=Window.MODE_WINDOWED if win.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN] else Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START and state in ["race","paused"] and not online:
		toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(startup) and startup.visible:return
	if is_instance_valid(gameplay_camera) and gameplay_camera.active:gameplay_camera.mouse(event)
	if state=="explore" and is_instance_valid(exploration):
		if loading_race:return
		if exploration.photo_mode:exploration.photo_input(event)
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE:
					if exploration.photo_mode:exploration.toggle_photo()
					else:show_home()
				KEY_SPACE:exploration.jump_pending=not exploration.photo_mode
				KEY_V:exploration.camera_mode=(exploration.camera_mode+1)%3
				KEY_E:exploration.interact()
				KEY_B:exploration.cycle_weather()
				KEY_G:exploration.gait_mode=(exploration.gait_mode+1)%4
				KEY_M:exploration.toggle_mount()
				KEY_1:exploration.care_horse(0)
				KEY_2:exploration.care_horse(1)
				KEY_3:exploration.care_horse(2)
				KEY_F6:call_deferred("next_region")
				KEY_F7:exploration.cycle_season()
				KEY_P:exploration.toggle_photo()
				KEY_F12:exploration.capture_photo()
				KEY_F10:exploration.export_heightmap()
				KEY_N:exploration.cycle_day()
		if event is InputEventJoypadButton and event.pressed:
			match event.button_index:
				JOY_BUTTON_A:exploration.jump_pending=true
				JOY_BUTTON_X:exploration.interact()
				JOY_BUTTON_Y:exploration.camera_mode=(exploration.camera_mode+1)%3
				JOY_BUTTON_B:
					if exploration.photo_mode:exploration.toggle_photo()
					else:show_home()
		return
	if is_instance_valid(presentation) and presentation.intro_active:
		if event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:
			presentation.skip_intro()
			get_viewport().set_input_as_handled()
		return
	if loading_race:return
	if event is InputEventKey and event.pressed and not event.echo:
		if state=="race" and (event.keycode in [KEY_SPACE,KEY_J] or event.physical_keycode in [KEY_SPACE,KEY_J]):
			jump_buffer=0.25
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_V and state=="race":
			camera_style=(camera_style+1)%3
			return
		if event.keycode==KEY_ESCAPE:
			if is_instance_valid(presentation) and presentation.full_showroom:
				presentation.toggle_full_showroom()
				return
			if state=="replay":
				end_replay()
				return
			if state=="race" and not online:
				toggle_pause()
			elif state=="paused":
				toggle_pause()
			elif state=="result" or (state=="menu" and menu_section!="home"):
				show_home()
			elif state=="menu" and menu_section=="home" and is_instance_valid(startup):startup.reopen()
		elif event.keycode==KEY_ENTER and state=="menu" and menu_section=="home" and get_viewport().gui_get_focus_owner() in home_buttons:
			open_gold_section(home_index)
			get_viewport().set_input_as_handled()

	if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A and state=="race":
		jump_buffer=0.25

func _physics_process(delta:float)->void:
	if state=="explore" and is_instance_valid(exploration):
		var throttle=1.0 if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) else -1.0
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):throttle=-1.0
		var turn=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
		var boost=Input.is_physical_key_pressed(KEY_SHIFT)
		var joy=Input.get_connected_joypads()
		if joy.size()>0:
			var x=Input.get_joy_axis(joy[0],JOY_AXIS_LEFT_X)
			if absf(x)>.16:turn=clampf(turn+x,-1,1)
			if Input.get_joy_axis(joy[0],JOY_AXIS_TRIGGER_RIGHT)>.25:throttle=1.0
			if Input.get_joy_axis(joy[0],JOY_AXIS_TRIGGER_LEFT)>.25:throttle=-1.0
			boost=boost or Input.is_joy_button_pressed(joy[0],JOY_BUTTON_RIGHT_SHOULDER)
		exploration.step(delta,throttle,turn,boost)
		return
	if state=="race":
		race_step(delta)

func _process(delta:float)->void:
	if is_instance_valid(submenu_glass) and is_instance_valid(panel):
		submenu_glass.visible=panel.visible
		submenu_glass.global_position=panel.global_position
		submenu_glass.size=panel.size
	if state=="explore" and is_instance_valid(exploration):
		exploration.camera_update(delta)
		if not exploration.pending.is_empty():
			var cell=exploration.pending.pop_front()
			exploration.make_decor(cell)
		return
	if is_instance_valid(presentation) and presentation.intro_active:return
	if state=="replay":
		play_replay(delta)
		return
	if game_hud:
		game_hud.visible=state in ["race","paused"]
		if state!="race":game_hud.set_boost(false)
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
	if state=="result" and is_instance_valid(finish_board) and finish_board.slowed and is_instance_valid(player):
		player.animate(delta,speed,false,0)
	if state=="menu" and is_instance_valid(player):
		menu_motion+=delta
		player.animate(delta,0,false,0)
	place_camera(delta)
	camera_impact=move_toward(camera_impact,0.0,delta*5)
	if is_instance_valid(weather_fx):
		weather_fx.position=(gameplay_camera.view.global_position if gameplay_camera.active else camera.global_position)+Vector3(0,3,-8)
		weather_fx.emitting=state=="race" and track in [2,3]
	if is_instance_valid(sound):sound.update(delta,speed,air,track,state=="race" and countdown<=0,false,energy if state=="race" else 100.0,player.global_position if is_instance_valid(player) else Vector3.ZERO)
	for o in obstacles:
		if o.kind in ["coin","boost"] and not o.used and absf(o.d-distance)<100:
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
	for o in hazards:
		if o.d-d>maxf(24.0,v*1.5):break
		if o.d<d-0.5:
			continue
		if o.d<near-0.5:
			near=o.d
			group=[o]
		elif absf(o.d-near)<0.5:
			group.append(o)
	if not group.is_empty():
		var best:=INF
		for candidate in [-5.5,-4.0,-2.5,-1.0,0.0,1.0,2.5,4.0,5.5]:
			var cost:float=absf(float(candidate)-x)*0.25
			for o in group:
				var ox:float=o.x
				if o.kind=="moving":
					ox=Trail.rolling_x(clock+maxf(0.0,(near-d)/maxf(v,4.0)),o.d)
				if absf(float(candidate)-ox)<float(o.get("width",0.95))+0.24:
					cost+=12.0
			if cost<best:
				best=cost
				target_x=float(candidate)
		# Jump across full-width hazards, or when a safe lane is unreachable.
		var travel:float=(near-d-.8)/maxf(v,4.0)
		var need_jump:=best>=10.0 or absf(target_x-x)>maxf(0.0,travel)*7.2+0.6
		if need_jump and group[0].kind in ["water","log"] and travel>0.15 and travel<0.55 and y<=0.01 and stun<=0.0:
			var mistake:=sin(near*0.073+float(h.get_meta("v"))*1.57)>skill
			jump_now=not mistake
	var turn:=clampf((target_x-x)*1.25,-1.0,1.0)
	# Slight AI lane changes and reaction differences; same speed penalty as player.
	if group.is_empty():
		turn=sin(clock*0.8+float(h.get_meta("v")))*0.10
	if rivals.size()>40 and group.is_empty():
		var cell=Vector2i(roundi(x/1.55),floori(d/3.5))
		if crowded_lanes.has(cell+Vector2i.DOWN) or crowded_lanes.has(cell):
			var side=1 if x<0 else -1
			if not crowded_lanes.has(cell+Vector2i(side,1)):turn=side*.5
		crowded_lanes[cell]=true
	var target:float=float(h.get_meta("v"))+sin(clock*0.65+x)*0.7
	target-=(height(d+3)-height(d))*3
	if y<=.01:target-=rut(x,d)*(1.7 if track==3 else .65)
	if stun>0:
		target=minf(target,5.5)
	v=move_toward(v,minf(target,MAX_SPEED),dt*2.3)
	x=clampf(x+turn*dt*(2.5+v*0.10),-7.0,7.0)
	e=clampf(e+dt*4.0,0,100)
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
	for i in range(hazards.size()):
		var o:Dictionary=hazards[i]
		if o.d>d+.8:break
		if passed.has(i) or o.kind in ["coin","boost"] or o.d<old-0.8 or o.d>d+0.8 or absf(o.x-x)>float(o.get("width",0.95)):
			continue
		passed[i]=true
		var required:=Trail.clearance(o)
		if maxf(prev_y,y)<required:
			if not hit_this_row:
				v*=0.78 if o.kind=="water" else 0.27
				e=maxf(0.0,e-(4.0 if o.kind=="water" else 15.0))
				stun=0.55 if o.kind=="water" else 1.8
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

func update_guidance()->void:
	game_hud.warning=""
	game_hud.guidance=""
	# Choose the nearest complete row, not whichever block is loaded first.
	for o in hazards:
		var gap:float=o.d-distance
		if o.used or gap<=.8:continue
		var reach=clampf(speed*3.1,22.,44.)
		if gap>reach:break
		var eta=(gap-.8)/maxf(speed,1.)
		var hint=""
		if o.kind in ["water","log"]:
			hint="БЭЛДЭХ   /   A" if not Input.get_connected_joypads().is_empty() else "БЭЛДЭХ   /   SPACE"
			if air>.01:hint="АГААРТ"
			elif speed<3.:hint="ХУРД НЭМ"
			elif eta<.57 and eta>.13:hint="ОДОО ҮСЭР"
			elif eta<=.13:hint="ҮСЭР!"
		elif o.kind=="moving":
			var x=Trail.rolling_x(clock+eta,o.d)
			hint="ЗӨВ ЧИГЛЭЛ" if absf(lateral-x)>1.62 else ("←   ЗҮҮН ТИЙШ" if x>0 else "БАРУУН ТИЙШ   →")
		else:
			var diff:float=o.safe-lateral
			hint="ЗӨВ ЧИГЛЭЛ" if absf(diff)<.9 else ("БАРУУН ТИЙШ   →" if diff>0 else "←   ЗҮҮН ТИЙШ")
		game_hud.warning="%s   /   %d М"%[o.title,ceili(gap)]
		game_hud.urgency=gap/reach
		game_hud.guidance=hint
		break

func race_step(delta:float)->void:
	if countdown>0:
		countdown-=delta
		game_hud.start_count=maxf(0,countdown)
		position_horses(delta,0.0)
		var current:=maxi(0,ceili(countdown))
		if current<=3 and current<last_count:
			sound.effect("go" if current==0 else "count",-8)
			if current==0:sound.effect("giingoo",-15)
			last_count=current
		notice.text="" if countdown>0 else "ЯВ!"
		return
	game_hud.start_count=0
	clock+=delta
	var turn:=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	var joy:=Input.get_connected_joypads()
	var trigger:=0.0
	if joy.size()>0:
		var axis:=Input.get_joy_axis(joy[0],JOY_AXIS_LEFT_X)
		if absf(axis)>0.16:turn=clampf(turn+axis,-1,1)
		trigger=Input.get_joy_axis(joy[0],JOY_AXIS_TRIGGER_RIGHT)
	var braking:=Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S) or (joy.size()>0 and Input.get_joy_axis(joy[0],JOY_AXIS_TRIGGER_LEFT)>.35)
	var boost:bool=not braking and (Input.is_physical_key_pressed(KEY_SHIFT) or (joy.size()>0 and Input.is_joy_button_pressed(joy[0],JOY_BUTTON_RIGHT_SHOULDER))) and energy>1
	race_boost=boost
	race_turn=turn
	var target:=MAX_SPEED if boost else (13.0 if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W) or trigger>0.35 else 10.0)
	if not online:
		target+=float([0.0,0.35,-0.1,-0.15,-0.25][horse_variant%5])+float(profile.stable.horse(horse_variant).levels[0])*0.12
	penalty=maxf(0,penalty-delta)
	if penalty>0:
		target=minf(target,5.5)
	if braking:
		target=4.0
	var slope:=clampf((height(distance+3)-height(distance))/3.0,-0.25,0.25)
	target-=slope*9.0
	var drag:=rut(lateral,distance) if air<=.01 else 0.0
	target-=drag*(1.7 if track==3 else .65)
	var upgrades:Dictionary=profile.stable.horse(horse_variant)
	var accel_bonus:=0.0 if online else float(upgrades.levels[0])*0.12
	speed=move_toward(speed,minf(target,MAX_SPEED),delta*(2.2+accel_bonus if target>speed else 3.8))
	peak_speed=maxf(peak_speed,speed)
	var endurance:=0.0 if online else float(upgrades.levels[1])*0.55+float(upgrades.equipped[0])*0.65+(0.7 if horse_variant==2 else 0.0)
	energy=clampf(energy+delta*(-10.0+endurance if boost else 2.0+endurance*0.42),0,100)
	var handling:=0.0 if online else float(upgrades.levels[3])*0.35+float(upgrades.equipped[1])*0.55+(0.8 if horse_variant==3 else 0.0)
	strafe_velocity=move_toward(strafe_velocity,turn*(2.5+speed*0.10),delta*((9.0 if track!=3 else 6.5)+handling)*(1.0-drag*.29))
	lateral=clampf(lateral+strafe_velocity*delta,-7,7)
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
		vert=minf(4.98,JUMP_SPEED+(0.0 if online else float(upgrades.levels[2])*0.022+float(upgrades.equipped[2])*0.028))
		air=0.01
		sound.effect("jump",-10)
	if air>0:
		vert-=GRAVITY*delta
		air=maxf(0,air+vert*delta)
		if air<=0:
			vert=0
			sound.effect("land",-8)
			camera_impact=0.6
	var old:=distance
	distance+=speed*delta
	if not online and speed>0:
		for quarter in range(1,4):
			var mark:float=LENGTHS[track]*quarter/4.0
			if old<mark and distance>=mark:
				var split:float=clock-(distance-mark)/speed
				game_hud.show_split(quarter,split,float(profile.best.get(str(track),0)))
	var hit_row:float=-10.
	for o in obstacles:
		if o.kind=="moving":
			o.x=Trail.rolling_x(clock,o.d)
			o.node.position.x=curve(o.d)+o.x
			if o.has("camera_body"):o.camera_body.position.x=curve(o.d)+o.x
			o.node.rotation.z=-o.x/.77
			o.node.position.y=road_height(o.d,o.x)+.76
		if o.used or o.d<old-0.8 or o.d>distance+0.8 or absf(o.x-lateral)>float(o.get("width",0.95)):
			continue
		if o.kind=="rock":
			if hit_row==o.d:continue
			hit_row=o.d
			for other in hazards:
				if other.d==o.d:other.used=true
		if o.kind=="coin":
			score+=1
			energy=minf(100,energy+3)
			notice.text="+1 ШАГАЙ"
			sound.effect("pickup",-10)
		elif o.kind=="boost":
			energy=minf(100,energy+38)
			speed=minf(speed+1.0,MAX_SPEED)
			notice.text="ЭРЧ ХҮЧ!"
			boost_count+=1
			sound.effect("pickup",-7,0.77)
		elif o.kind=="water" and maxf(prev_air,air)<Trail.clearance(o):
			speed*=0.78
			energy=maxf(0,energy-4)
			penalty=0.55
			notice.text="ГОЛЫН ГАРЦ"
			sound.effect("hoof_wet",-6)
		elif maxf(prev_air,air)<(Trail.clearance(o)):
			speed*=0.27
			energy=maxf(0,energy-15)
			penalty=1.8
			notice.text="СААД!  −15 ЭРЧ"
			crashes+=1
			camera_impact=1.2
			sound.effect("impact",-6)
		else:
			jumps_cleared+=1
			notice.text="САЙН ҮСРЭЛТ!"
		o.used=true
		if o.kind in ["coin","boost"]:
			o.node.hide()
		toast_time=1.0
	var rank:=1
	crowded_lanes.clear()
	for h in rivals:
		rival_step(h,delta)
		if float(h.get_meta("d"))>=LENGTHS[track] and not h.has_meta("finish_clock"):h.set_meta("finish_clock",clock)
		if float(h.get_meta("d"))>distance:
			rank+=1
	if online:
		for id in remote_snapshots:
			if float(remote_snapshots[id].d)>distance:
				rank+=1
	position_horses(delta,turn)
	var wet:=river_factor(distance)>0.55 and air<0.20
	dust.emitting=speed>10 and air<0.05 and not wet
	if is_instance_valid(splash):splash.emitting=wet and speed>1.0
	toast_time-=delta
	if toast_time<=0 and clock>0.8:
		notice.text=""
	hud.text="ХҮЛЭГ  /  %s\n%02d КМ/Ц    БАЙР %d/%d    ЗАМ %d%%    ЭРЧ %d%%    ШАГАЙ %d"%[NAMES[track],roundi(speed*3.6),rank,(remote_horses.size()+1 if online else rivals.size()+1),mini(100,roundi(distance/LENGTHS[track]*100)),roundi(energy),score]
	if rank!=last_rank:
		rank_flash=1.2
		last_rank=rank
	rank_flash=maxf(0,rank_flash-delta)
	game_hud.set_boost(boost)
	game_hud.gait=player.last_gait
	game_hud.update_hud(speed,energy,rank,distance/LENGTHS[track],clock)
	game_hud.rank=rank
	game_hud.rank_flash=rank_flash
	game_hud.weather_name=WEATHER_NAMES[track]
	game_hud.racers=(remote_horses.size()+1 if online else rivals.size()+1)
	game_hud.elapsed=clock
	game_hud.speed=speed
	game_hud.energy=energy
	game_hud.tokens=score
	game_hud.boost_count=boost_count
	game_hud.jumping=air>0.03
	game_hud.race_name=NAMES[track]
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
	update_guidance()
	record_replay(delta)
	if distance>=LENGTHS[track]:
		state="result"
		replay_button.visible=not online and replay_frames.size()>2
		game_hud.hide()
		pause_button.hide()
		dust.emitting=false
		panel.show()
		home.hide()
		menu_section="result"
		for c in [horse_choice,horse_details,rider_choice,course_choice,online_row,settings_box,stable_panel]:c.hide()
		play_button.show()
		net_status.visible=online
		menu_back.show()
		menu_title.show()
		menu_title.text="ТҮРҮҮ МОРЬ!" if rank==1 else "%d-Р БАЙР"%rank
		menu_title.add_theme_font_size_override("font_size",54)
		menu_sub.text="%s  •  %.1f СЕК  •  %d ШАГАЙ"%[NAMES[track],clock,score]
		profile_text.show()
		profile_text.text="ДЭЭД ХУРД %.1f км/ц  ·  ҮСРЭЛТ %d  ·  СААД %d"%[peak_speed*3.6,jumps_cleared,crashes]
		sound.effect("go",-9,1.18)
		if not online:
			var record:bool=profile.finish(track,rank,clock,score,jumps_cleared)
			var xp:int=profile.stable.record(horse_variant,rank,jumps_cleared)
			if profile.save_file()!=OK:profile_text.text+="  ·  ХАДГАЛЖ ЧАДСАНГҮЙ"
			profile_text.text+="  ·  +%d XP"%xp
			profile_text.text+="
+%d ШАГАЙ  ·  НИЙТ %d%s"%[profile.last_reward,profile.tokens,"  ·  ШИНЭ РЕКОРД" if record else ""]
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
		show_finish_board(rank,true)


func copy_address()->void:
	for ip in IP.get_local_addresses():
		if not ip.contains(".") or ip.contains(":"):continue
		if ip.begins_with("10.") or ip.begins_with("192.168.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32)):
			DisplayServer.clipboard_set(ip)
			net_status.text="ДОТООД СҮЛЖЭЭ  ·  "+ip+"  ·  UDP 27844"
			return
	net_status.text="Дотоод сүлжээний IPv4 хаяг олдсонгүй"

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
	host_copy.show()
	host_btn.disabled=true
	join_btn.disabled=true
	leave_btn.disabled=false
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ"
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
	net_status.text="ХОЛБОГДЛОО  •  Гараа хүлээж байна."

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
	host_copy.hide()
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
	_receive_snapshot.rpc(id,round_id,d,x,j,v,finished and d>=LENGTHS[track],clampi(variant,0,29),clampi(character,0,3))

@rpc("authority","call_local","unreliable_ordered",1)
func _receive_snapshot(id:int,round_id:int,d:float,x:float,j:float,v:float,finished:bool,variant:int,character:int)->void:
	if round_id!=race_id or id==multiplayer.get_unique_id() or not online_started:
		return
	if not remote_horses.has(id):
		var h:=Horse.new()
		course.add_child(h)
		h.build(HORSE_COATS[clampi(variant,0,29)],RIDER_COLORS[clampi(character,0,3)],id%99,clampi(variant,0,29))
		h.position=Vector3(curve(d)+x,road_height(d,x)+j+0.12,-d)
		remote_horses[id]=h
	remote_snapshots[id]={"d":d,"x":x,"j":j,"v":v,"finished":finished,"variant":variant}

func update_remote(delta:float)->void:
	for id in remote_horses:
		if not remote_snapshots.has(id):
			continue
		var p:Dictionary=remote_snapshots[id]
		var h:Node3D=remote_horses[id]
		var d:float=p.d
		var dest:=Vector3(curve(d)+float(p.x),road_height(d,float(p.x))+float(p.j)+0.12,-d)
		h.position=h.position.lerp(dest,clampf(delta*15.0,0,1))
		h.rotation.y=-atan2(curve(d+2)-curve(d),2)
		h.animate(delta,float(p.v),float(p.j)>0,0.0)

func refresh_profile()->void:
	if not is_instance_valid(profile_text):return
	var record:="—"
	if profile.best.has(str(track)):record="%.1f с"%float(profile.best[str(track)])
	profile_text.text="ШАГАЙ %d   ·   ЦОМ %d   ·   РЕКОРД %s\nАМЖИЛТ %d/6"%[profile.tokens,profile.medals,record,profile.achievement_count()]

func create_weather_fx()->void:
	weather_fx=CPUParticles3D.new()
	add_child(weather_fx)
	weather_fx.amount=220
	weather_fx.lifetime=1.8
	weather_fx.local_coords=true
	weather_fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	weather_fx.emission_box_extents=Vector3(13,4,18)
	weather_fx.direction=Vector3(0.12,-1,0.04)
	weather_fx.spread=7
	weather_fx.gravity=Vector3(0,-2,0)
	weather_fx.emitting=false

func apply_weather()->void:
	if not is_instance_valid(sun_light):return
	var colors:=[Color("#fff0cf"),Color("#ffd29b"),Color("#d9eaff"),Color("#b4c8d6"),Color("#ffc17e")]
	var ambient:=[Color("#d1e6f1"),Color("#ebd5b5"),Color("#d4e3f2"),Color("#becbd4"),Color("#d9ad84")]
	sun_light.light_color=colors[track]
	sun_light.light_angular_distance=[.7,.45,.95,1.3,1.05][track]
	sun_light.light_energy=[.83,.94,.70,.42,.87][track]
	sun_light.rotation_degrees=Vector3([-34,-37,-32,-46,-16][track],81,0)
	sky_env.ambient_light_color=ambient[track]
	sky_env.ambient_light_energy=[0.49,0.46,0.47,0.58,0.43][track]
	sky_env.fog_density=[0.0020,0.0026,0.0035,0.006,0.0026][track]
	sky_env.fog_light_energy=.62
	sky_env.fog_light_color=Color("#889da0") if track==0 else ambient[track]
	sky_material.set_shader_parameter("weather_tint",colors[track])
	sky_material.set_shader_parameter("overcast",0.75 if track==3 else (0.34 if track==2 else 0.0))
	sky_material.set_shader_parameter("golden",0.75 if track==4 else 0.0)
	sound.weather(track)
	if track in [2,3]:
		var m:=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		m.albedo_color=Color(0.95,0.98,1,0.68 if track==2 else 0.42)
		var mesh:=QuadMesh.new()
		mesh.size=Vector2(0.055,0.055) if track==2 else Vector2(0.012,0.28)
		mesh.material=m
		weather_fx.mesh=mesh
		weather_fx.initial_velocity_min=1.6 if track==2 else 9.0
		weather_fx.initial_velocity_max=3.0 if track==2 else 12.0
	else:
		weather_fx.emitting=false

func add_race_line(d:float,finish:bool)->void:
	var gold:=mat(Color("#e1bf77"))
	var white:=mat(Color("#f6ead7"))
	var dark:=mat(Color("#45362b"))
	for row in range(2):
		for i in range(28):
			var x:=curve(d)+(float(i)-13.5)*0.52
			box(course,Vector3(x,height(d)+0.125,-d+float(row)*0.30),Vector3(0.52,0.018,0.30),white if (i+row)%2==0 else (dark if finish else gold))

func build_stable(parent:VBoxContainer)->void:
	stable_panel=VBoxContainer.new()
	stable_panel.add_theme_constant_override("separation",5)
	parent.add_child(stable_panel)
	stable_header=Label.new()
	stable_header.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stable_header.add_theme_font_size_override("font_size",15)
	stable_header.modulate=menu_gold
	stable_panel.add_child(stable_header)
	var identity:=HBoxContainer.new()
	stable_panel.add_child(identity)
	stable_name=LineEdit.new()
	stable_name.placeholder_text="Хүлэгтээ нэр өгөх"
	stable_name.max_length=24
	stable_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stable_name.text_submitted.connect(func(_value:String):save_horse_name())
	identity.add_child(stable_name)
	var save:=Button.new()
	save.text="ХАДГАЛАХ"
	save.pressed.connect(save_horse_name)
	identity.add_child(save)
	var rotate:=Button.new()
	rotate.text="↻"
	rotate.tooltip_text="Морь, тоноглолыг өөр талаас харах"
	rotate.pressed.connect(func():
		if is_instance_valid(player):player.rotate_y(PI/4))
	identity.add_child(rotate)
	stable_tabs=TabContainer.new()
	stable_tabs.custom_minimum_size=Vector2(0,255)
	stable_panel.add_child(stable_tabs)
	var training:=VBoxContainer.new()
	training.name="СУРГАЛТ"
	training.add_theme_constant_override("separation",7)
	stable_tabs.add_child(training)
	for i in range(4):
		var row:=HBoxContainer.new()
		training.add_child(row)
		var caption:=Label.new()
		caption.text=Stable.STATS[i]
		caption.custom_minimum_size.x=115
		caption.add_theme_font_size_override("font_size",13)
		row.add_child(caption)
		var bar:=ProgressBar.new()
		bar.min_value=0
		bar.max_value=5
		bar.show_percentage=false
		bar.custom_minimum_size=Vector2(115,18)
		bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var bg:=StyleBoxFlat.new()
		bg.bg_color=Color("#342c23")
		bar.add_theme_stylebox_override("background",bg)
		var fill:=StyleBoxFlat.new()
		fill.bg_color=menu_gold
		bar.add_theme_stylebox_override("fill",fill)
		row.add_child(bar)
		training_bars.append(bar)
		var button:=Button.new()
		button.custom_minimum_size.x=155
		button.add_theme_font_size_override("font_size",13)
		button.pressed.connect(train_stat.bind(i))
		row.add_child(button)
		training_buttons.append(button)
	var hint:=Label.new()
	hint.text="Уралдаж XP олно. Түвшин ахих тусам сургалтын үнэ нэмэгдэнэ."
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size",13)
	hint.modulate=Color("#d5c4a4")
	training.add_child(hint)
	var equipment:=VBoxContainer.new()
	equipment.name="ТОНОГЛОЛ"
	equipment.add_theme_constant_override("separation",6)
	stable_tabs.add_child(equipment)
	for i in range(3):
		var label:=Label.new()
		label.text=Stable.SLOTS[i]
		label.add_theme_font_size_override("font_size",13)
		label.modulate=menu_gold
		equipment.add_child(label)
		var row:=HBoxContainer.new()
		equipment.add_child(row)
		var choice:=OptionButton.new()
		choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		choice.add_theme_font_size_override("font_size",14)
		for j in range(3):choice.add_item(Stable.GEARS[i][j],j)
		choice.item_selected.connect(func(_n:int):refresh_gear_button(i))
		row.add_child(choice)
		gear_choices.append(choice)
		var button:=Button.new()
		button.custom_minimum_size.x=120
		button.add_theme_font_size_override("font_size",13)
		button.pressed.connect(equip_gear.bind(i))
		row.add_child(button)
		gear_buttons.append(button)
	var ranch=VBoxContainer.new()
	ranch.name="АДУУНЫ АЖ АХУЙ"
	stable_tabs.add_child(ranch)
	ranch_status=Label.new()
	ranch_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ranch.add_child(ranch_status)
	var care_row=HBoxContainer.new()
	ranch.add_child(care_row)
	for i in range(3):
		var btn=Button.new()
		btn.text=["ИЛЭХ","ХООЛЛОХ","УСЛАХ"][i]
		btn.pressed.connect(ranch_care.bind(i))
		care_row.add_child(btn)
	ranch_partner=OptionButton.new()
	ranch.add_child(ranch_partner)
	for i in range(25):ranch_partner.add_item(HORSE_NAMES[i],i)
	var breed_btn=Button.new()
	breed_btn.text="УДАМ ҮРЖҮҮЛЭХ  ◆45"
	breed_btn.pressed.connect(ranch_breed)
	ranch.add_child(breed_btn)
	ranch_foal=OptionButton.new()
	ranch.add_child(ranch_foal)
	var raise_btn=Button.new()
	raise_btn.text="УНАГА БОЙЖУУЛАХ  ◆5"
	raise_btn.pressed.connect(ranch_raise)
	ranch.add_child(raise_btn)
	var sell=Button.new()
	sell.text="СОНГОСОН ҮР ТӨЛӨӨ ХУДАЛДАХ"
	sell.pressed.connect(offer_sale)
	ranch.add_child(sell)
	sale=ConfirmationDialog.new()
	sale.title="Адууны худалдаа"
	sale.ok_button_text="Худалдах"
	sale.cancel_button_text="Буцах"
	sale.confirmed.connect(confirm_sale)
	add_child(sale)
	stable_status=Label.new()
	stable_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stable_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stable_status.add_theme_font_size_override("font_size",14)
	stable_status.modulate=Color("#e5c784")
	stable_panel.add_child(stable_status)
	stable_panel.hide()
	refresh_stable()

func refresh_stable()->void:
	if not is_instance_valid(stable_panel):return
	var h:Dictionary=profile.stable.horse(horse_variant)
	stable_header.text="%s  ·  XP %d  ·  ТҮРҮҮ %d  ·  ◆ %d"%[str(h.name) if not str(h.name).is_empty() else HORSE_NAMES[horse_variant],h.xp,h.wins,profile.tokens]
	stable_name.text=str(h.name)
	for i in range(4):
		var lv:int=h.levels[i]
		training_bars[i].value=lv
		var cost:int=profile.stable.training_cost(horse_variant,i)
		training_buttons[i].text="ДЭЭД ТҮВШИН" if lv>=5 else ("XP %d ШААРДЛАГАТАЙ"%(lv*30) if h.xp<lv*30 else "LV %d → %d  ◆%d"%[lv,lv+1,cost])
		training_buttons[i].disabled=lv>=5 or h.xp<lv*30 or profile.tokens<cost
	for i in range(3):
		for j in range(3):
			gear_choices[i].set_item_text(j,Stable.GEARS[i][j]+("  ✓" if j==h.equipped[i] else ("  · Авсан" if j<=h.owned[i] else "  ◆%d"%profile.stable.gear_cost(i,j))))
		gear_choices[i].select(h.equipped[i])
		refresh_gear_button(i)
	refresh_ranch()
	stable_status.text=stable_message if not stable_message.is_empty() else "ТОНОГЛОЛ, СУРГАЛТ НЬ ОНЛАЙНД ДАВУУ ТАЛ ӨГӨХГҮЙ"

func refresh_gear_button(slot:int)->void:
	if slot>=gear_buttons.size():return
	var h:Dictionary=profile.stable.horse(horse_variant)
	var tier:=gear_choices[slot].selected
	var button:=gear_buttons[slot]
	var price:int=profile.stable.gear_cost(slot,tier)
	button.text="ТОНОГЛОСОН" if tier==h.equipped[slot] else ("ТОНОГЛОХ" if tier<=h.owned[slot] else "АВАХ ◆%d"%price)
	button.disabled=tier==h.equipped[slot] or tier>h.owned[slot]+1 or (tier>h.owned[slot] and profile.tokens<price)

func save_horse_name()->void:
	profile.stable.horse(horse_variant).name=stable_name.text.strip_edges().substr(0,24)
	profile.save_file()
	stable_message="НЭР ХАДГАЛАГДЛАА"
	refresh_stable()

func train_stat(stat:int)->void:
	var cost:int=profile.stable.train(horse_variant,stat,profile.tokens)
	if cost<0:return
	profile.tokens-=cost
	profile.save_file()
	stable_message=Stable.STATS[stat]+" САЙЖИРЛАА!"
	sound.effect("pickup",-10)
	refresh_stable()

func equip_gear(slot:int)->void:
	var tier:=gear_choices[slot].selected
	var cost:int=profile.stable.equip(horse_variant,slot,tier,profile.tokens)
	if cost<0:return
	profile.tokens-=cost
	profile.save_file()
	stable_message="ТОНОГЛОЛ ШИНЭЧЛЭГДЛЭЭ"
	if is_instance_valid(player):player.apply_equipment(profile.stable.horse(horse_variant).equipped)
	sound.effect("pickup",-10)
	refresh_stable()

func river_factor(d:float)->float:
	var factor:=0.0
	for center in river_centers:
		factor=maxf(factor,1.0-smoothstep(2.2,7.5,absf(d-center)))
	return factor

func build_river(d:float,water:Material)->Node3D:
	var group:=Node3D.new()
	course.add_child(group)
	var prefab:=custom_scene("river_ford")
	if prefab:
		var ford:Node3D=prefab.instantiate()
		group.add_child(ford)
		var b:=Scale.bounds(ford)
		var k:=19.5/maxf(b.size.x,0.01)
		Scale.fit(ford,Vector3(curve(d),height(d)-b.size.y*k+0.20,-d),Vector3(19.5,0,0),0,0)
		set_model_range(ford,180.0)
	var surface:=PlaneMesh.new()
	surface.size=Vector2(19.5,5.2)
	surface.subdivide_width=36
	surface.subdivide_depth=16
	var wet=mesh_node(group,surface,Vector3(curve(d),height(d)+0.095,-d),water)
	wet.rotation.x=atan((height(d+1)-height(d-1))*.5)
	var edge=Trail.cluster(group,Vector3(curve(d),height(d),-d))
	for side in [-1,1]:
		for z in [-2.6,2.6]:
			Trail.marker(edge,7.05*side,side,true)
			edge.get_child(-1).position.z=z
	set_model_range(group,180.)
	return group

func build_boost(p:Vector3)->Node3D:
	var group:=Node3D.new()
	course.add_child(group)
	group.position=p
	var rim:=mat(Color("#d8ad54"),0.27)
	rim.metallic=0.8
	var blue:=mat(Color("#175593"),0.24)
	blue.metallic=0.3
	var disk:=CylinderMesh.new()
	disk.top_radius=0.23
	disk.bottom_radius=0.23
	disk.height=0.065
	var face:=mesh_node(group,disk,Vector3.ZERO,blue)
	face.rotation.x=PI/2
	var ring:=TorusMesh.new()
	ring.inner_radius=0.205
	ring.outer_radius=0.245
	var edge:=mesh_node(group,ring,Vector3.ZERO,rim)
	edge.rotation.x=PI/2
	var mark:=Label3D.new()
	mark.text="◆"
	mark.font_size=80
	mark.pixel_size=0.005
	mark.modulate=Color("#ffe7a3")
	mark.position.z=0.04
	group.add_child(mark)
	set_model_range(group,90)
	return group

func create_splash()->void:
	splash=GPUParticles3D.new()
	player.add_child(splash)
	splash.amount=90
	splash.lifetime=0.48
	splash.position=Vector3(0,0.12,0.3)
	var pm:=ParticleProcessMaterial.new()
	pm.direction=Vector3(0,0.92,0.45)
	pm.spread=65
	pm.initial_velocity_min=2.0
	pm.initial_velocity_max=5.0
	pm.gravity=Vector3(0,-9.81,0)
	pm.scale_min=0.45
	pm.scale_max=1.1
	splash.process_material=pm
	var bead:=SphereMesh.new()
	bead.radius=0.035
	bead.height=0.07
	var m:=mat(Color(0.75,0.91,1,0.70),0.12)
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	bead.material=m
	splash.draw_pass_1=bead
	splash.emitting=false

func external_texture(name:String)->Texture2D:
	var key=name+":"+str(quality_mode)
	if external_texture_cache.has(key):return external_texture_cache[key]
	var path:="res://assets/custom/"+name
	if quality_mode==2 and FileAccess.file_exists("res://assets/v24/"+name):path="res://assets/v24/"+name
	if not FileAccess.file_exists(path):return null
	var im:=Image.new()
	if im.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	im.generate_mipmaps()
	var tex:=ImageTexture.create_from_image(im)
	external_texture_cache[key]=tex
	return tex

func configure_graphics()->void:
	var advanced:=RenderingServer.get_current_rendering_method()=="forward_plus"
	var ultra:=advanced and quality_mode>0
	var vp=get_viewport()
	# FSR2 has its own temporal reconstruction; use standalone TAA at native resolution.
	var fsr_active=advanced and (fsr_mode>0 or quality_mode==1)
	vp.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR2 if fsr_active else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale=[.77,.77,.67,.50,1.0][fsr_mode] if fsr_active else 1.0
	vp.use_taa=advanced and quality_mode==2 and not fsr_active
	vp.msaa_3d=Viewport.MSAA_DISABLED if advanced and (quality_mode>0 or fsr_active) else Viewport.MSAA_2X
	sky_env.sdfgi_enabled=advanced and quality_mode==2
	sky_env.sdfgi_cascades=4
	sky_env.sdfgi_min_cell_size=.5
	sky_env.sdfgi_energy=.65
	sky_env.sdfgi_read_sky_light=true
	sky_env.sdfgi_use_occlusion=true
	sky_material.set_shader_parameter("cloud_quality",1.0 if advanced and quality_mode==2 else 0.0)
	sky_env.tonemap_mode=Environment.TONE_MAPPER_ACES
	sky_env.tonemap_exposure=.95
	sky_env.tonemap_white=6.5
	sky_env.ambient_light_sky_contribution=.75
	sky_env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	sky_env.fog_aerial_perspective=.19
	sky_env.fog_sun_scatter=.015
	sky_env.fog_sky_affect=.08
	sun_light.shadow_enabled=quality_mode>0
	sun_light.directional_shadow_max_distance=[70.0,135.0,180.0][quality_mode]
	sun_light.directional_shadow_split_1=.07
	sun_light.directional_shadow_split_2=.20
	sun_light.directional_shadow_split_3=.48
	sun_light.directional_shadow_blend_splits=quality_mode>0
	sun_light.directional_shadow_fade_start=.78
	sun_light.shadow_bias=.08
	sun_light.shadow_normal_bias=.70
	sun_light.light_angular_distance=.7
	sun_light.light_volumetric_fog_energy=1.0
	if DisplayServer.get_name()!="headless":
		RenderingServer.directional_shadow_atlas_set_size([2048,4096,8192 if advanced else 4096][quality_mode],quality_mode<2)
		if advanced:RenderingServer.environment_set_volumetric_fog_volume_size(96 if quality_mode==2 else 64,96 if quality_mode==2 else 64)
	sky_env.ssao_enabled=ultra
	sky_env.ssao_intensity=1.25
	sky_env.ssao_radius=.8
	sky_env.ssao_power=1.5
	sky_env.ssao_detail=.6
	sky_env.ssao_horizon=.06
	sky_env.ssao_sharpness=.95
	sky_env.ssil_enabled=ultra and quality_mode==2
	sky_env.ssr_enabled=ultra and quality_mode==2
	sky_env.ssr_max_steps=64
	sky_env.ssr_fade_in=.15
	sky_env.ssr_fade_out=2.0
	sky_env.ssr_depth_tolerance=.18
	sky_env.glow_enabled=ultra
	sky_env.glow_intensity=.22
	sky_env.glow_strength=.7
	sky_env.glow_bloom=0
	sky_env.glow_hdr_threshold=1.2
	sky_env.glow_hdr_scale=1.3
	sky_env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
	for i in range(1,8):sky_env.set("glow_levels/%d"%i,0.0)
	sky_env.set("glow_levels/3",.45)
	sky_env.set("glow_levels/5",.20)
	sky_env.volumetric_fog_enabled=ultra and quality_mode==2
	sky_env.volumetric_fog_density=.0018
	sky_env.volumetric_fog_albedo=Color("#d5e2ed")
	sky_env.volumetric_fog_anisotropy=.35
	sky_env.volumetric_fog_length=110
	sky_env.volumetric_fog_detail_spread=2.2
	sky_env.volumetric_fog_ambient_inject=.2
	sky_env.volumetric_fog_sky_affect=.12
	sky_env.adjustment_enabled=true
	sky_env.adjustment_contrast=1.05
	sky_env.adjustment_saturation=.92
	if is_instance_valid(camera_dof):
		camera_dof.dof_blur_far_enabled=false
		camera_dof.dof_blur_amount=.07

func add_camera_collider(n:MeshInstance3D)->void:
	n.create_trimesh_collision()
	for child in n.get_children():
		if child is StaticBody3D:
			child.collision_layer=16
			child.collision_mask=0
			camera_colliders+=1

func restart_renderer()->void:
	if OS.get_name()!="Windows":
		if is_instance_valid(graphics_label):graphics_label.text="UE биш · Windows build дээр солих боломжтой"
		return
	var target:="gl_compatibility" if RenderingServer.get_current_rendering_method()=="forward_plus" else "forward_plus"
	var driver:="opengl3" if target=="gl_compatibility" else "vulkan"
	var pid:=OS.create_process(OS.get_executable_path(),["--rendering-method",target,"--rendering-driver",driver])
	if pid>0:get_tree().quit()

func build_scanned_foliage(name:String,density:float)->void:
	if track in [1,2,4]:return
	var prefab:=custom_scene(name)
	if not prefab:return
	var src:Node3D=prefab.instantiate()
	var meshes:=src.find_children("*","MeshInstance3D",true,false)
	if meshes.is_empty():
		src.free()
		return
	var model:MeshInstance3D=meshes[0]
	var mesh:=model.mesh
	var material:Material=model.get_active_material(0)
	var measured:=mesh.get_aabb()
	var scale_factor:=0.36/maxf(measured.size.y,0.02)
	material=wind_grass(material,measured)
	src.free()
	var detail_rng:=RandomNumberGenerator.new()
	detail_rng.seed=17015+track*731+int(name.hash())
	for start_d in range(-30,int(LENGTHS[track])+60,34):
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=int([64,150,260][quality_mode]*density)
		for i in range(mm.instance_count):
			var d:=float(start_d)+detail_rng.randf_range(0,34)
			var x:=detail_rng.randf_range(8.1,20.0)*(-1 if i%2==0 else 1)
			var k:=scale_factor*detail_rng.randf_range(0.68,1.23)
			var p:=Vector3(curve(d)+x,height(d)+land_height(x,d)-river_factor(d)*0.35,-d)-Vector3(0,0,-float(start_d))
			var basis:=Basis(Vector3.UP,detail_rng.randf_range(0,TAU)).scaled(Vector3.ONE*k)
			mm.set_instance_transform(i,Transform3D(basis,p-basis*Vector3(measured.get_center().x,measured.position.y,measured.get_center().z)))
		var inst:=MultiMeshInstance3D.new()
		inst.multimesh=mm
		inst.position=Vector3(0,0,-float(start_d))
		inst.material_override=material
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end=[45,62,82][quality_mode]
		course.add_child(inst)

func record_replay(dt:float)->void:
	if online:return
	replay_timer+=dt
	if replay_timer<0.05:return
	replay_timer=0.0
	var poses:Array=[]
	for h in [player]+rivals:poses.append(h.transform)
	replay_frames.append({"poses":poses,"speed":speed,"air":air})
	if replay_frames.size()>160:replay_frames.pop_front()

func begin_replay()->void:
	if is_instance_valid(finish_board):finish_board.dismiss()
	if online or state!="result" or replay_frames.size()<2:return
	state="replay"
	replay_elapsed=0
	panel.hide()
	replay_label.show()
	dust.emitting=false
	if is_instance_valid(splash):splash.emitting=false

func play_replay(dt:float)->void:
	gameplay_camera.deactivate(camera)
	replay_elapsed+=dt*0.75
	var index:=int(replay_elapsed/0.05)
	if index>=replay_frames.size()-1:
		end_replay()
		return
	var t:=fmod(replay_elapsed/0.05,1.0)
	var a:Dictionary=replay_frames[index]
	var b:Dictionary=replay_frames[index+1]
	var horses:Array=[player]+rivals
	for i in range(horses.size()):
		horses[i].transform=a.poses[i].interpolate_with(b.poses[i],t)
		horses[i].animate(dt*0.75,float(a.speed),float(a.air)>0.02,0.0)
	camera.position=player.position+Vector3(5.2,2.3,3.1)
	camera.look_at(player.position+Vector3(0,1.2,-0.6),Vector3.UP)
	camera.fov=55

func end_replay()->void:
	if state!="replay":return
	state="result"
	replay_label.hide()
	if replay_frames.size()>0:
		var poses:Array=replay_frames[-1].poses
		var horses:Array=[player]+rivals
		for i in range(horses.size()):horses[i].transform=poses[i]
	panel.show()
	show_finish_board(last_rank,false)
	show_finish_board(last_rank,false)

func save_graphics()->void:
	var cfg:=ConfigFile.new()
	cfg.set_value("graphics","field",field_size)
	cfg.set_value("graphics","quality",quality_mode)
	cfg.set_value("graphics","fsr",fsr_mode)
	cfg.set_value("graphics","volume",master_volume)
	cfg.save("user://graphics_v15.cfg")

# In-engine cinematic: actual mounted animations and real terrain, no still-image overlays.
# Only visual transforms are changed; progression, opponent metadata and race timers are untouched.
func cinematic_step(t:float,dt:float,shot:int)->void:
	if not is_instance_valid(player):return
	var u:=clampf((t-float(shot)*4.5)/4.5,0.0,1.0)
	var d:float=[lerpf(-3.0,3.0,u),lerpf(4.0,60.0,u),lerpf(1.0,61.0,u),lerpf(2.0,60.0,u)][shot]
	var gait:float=1.35 if shot==0 else 14.5
	var horses:Array=[player]+rivals
	for i in range(horses.size()):
		var h:Node3D=horses[i]
		var row:=float((i-1)/4) if i>0 else 0.0
		var lane:float=0.0 if i==0 else [-5.1,-2.6,2.6,5.1][(i-1)%4]
		var hd:=d-(0.0 if i==0 else 2.4+row*4.2+float(i%4)*0.8)
		h.visible=i<9
		h.position=Vector3(curve(hd)+lane,height(hd)+0.12,-hd)
		h.rotation.y=-atan2(curve(hd+2)-curve(hd),2.0)
		h.animate(dt,gait,false,0)
		h.contact_shadow(0)
	var target:=player.position+Vector3(0,1.25,0)
	var offset:=Vector3.ZERO
	match shot:
		0:
			offset=Vector3(-3.8,1.2,-5.1).lerp(Vector3(-4.6,1.7,-2.4),u)
			camera.fov=43.0
		1:
			offset=Vector3(5.6,1.8,-6.8).lerp(Vector3(5.2,1.4,-3.6),u)
			camera.fov=53.0
		2:
			offset=Vector3(-5.6,0.75,1.0).lerp(Vector3(-4.4,0.85,-1.5),u)
			camera.fov=46.0
		3:
			offset=Vector3(8.5,6.6,10.0).lerp(Vector3(10.5,9.2,14.0),u)
			target+=Vector3(0,0,-5)
			camera.fov=60.0
	camera.position=player.position+offset
	camera.look_at(target)
	if is_instance_valid(dust):dust.emitting=shot>0
	if is_instance_valid(sound):sound.update(dt,gait,0,track,true)

func start_exploration()->void:
	gameplay_camera.deactivate(camera)
	if state!="menu" or online:return
	state="explore"
	menu_section="explore"
	home.hide()
	panel.hide()
	game_hud.hide()
	pause_button.hide()
	notice.text=""
	difficulty_hint.text=""
	course.hide()
	if is_instance_valid(dust):dust.emitting=false
	if is_instance_valid(weather_fx):weather_fx.emitting=false
	exploration=OpenSteppe.new()
	add_child(exploration)
	exploration.setup(self)
	camera.far=1700
	get_viewport().gui_release_focus()
func end_exploration()->void:
	if not is_instance_valid(exploration):return
	if is_instance_valid(exploration.hud):exploration.hud.hide()
	remove_child(exploration)
	exploration.queue_free()
	exploration=null
	camera.far=900
	course.show()
	apply_weather()
	state="menu"
	place_camera(0,true)


func request_exploration()->void:
	if loading_race or online or state!="menu":return
	loading_race=true
	presentation.loading(track)
	presentation.curtain_title.text="ТАЛ НУТГИЙН АЯЛАЛ"
	presentation.curtain_text.text="Хээрийн орчин, гол мөрөн, ой модыг бэлтгэж байна…"
	await get_tree().create_timer(.15).timeout
	start_exploration()
	await presentation.loaded()
	loading_race=false


func maybe_attach_hover(n:Node)->void:
	if is_instance_valid(n) and is_instance_valid(screen) and screen.is_ancestor_of(n):attach_hover(n)
func attach_hover(b:Button)->void:
	if b.has_meta("heritage_hover"):return
	b.set_meta("heritage_hover",true)
	var anim=HoverButton.new()
	b.add_child(anim)
	anim.bind(b)
func animate_home_buttons()->void:
	home.stagger(home_buttons,HOME_ORDER)
func format_finish_time(t:float)->String:
	return "%02d:%02d.%02d"%[int(t)/60,int(t)%60,int(fmod(t,1.0)*100)]
func result_rows()->Array:
	var mine=profile.stable.horse(horse_variant)
	var name=mine.name if not str(mine.name).is_empty() else HORSE_NAMES[horse_variant]
	var data:Array=[{"d":distance,"name":name+"  ·  ТА","time":format_finish_time(clock),"reward":"+"+str(profile.last_reward)+" ШАГАЙ" if not online else "—","me":true}]
	for i in range(rivals.size()):
		var h=rivals[i]
		data.append({"d":float(h.get_meta("d")),"name":HORSE_NAMES[i%5]+"  ·  №%02d"%(i+1),"time":format_finish_time(float(h.get_meta("finish_clock"))) if h.has_meta("finish_clock") else "ДУУСААГҮЙ","reward":"—","me":false})
	for id in remote_snapshots:
		var p=remote_snapshots[id]
		data.append({"d":float(p.d),"name":HORSE_NAMES[clampi(int(p.get("variant",0)),0,29)]+"  ·  №%d"%id,"time":"ДУУССАН" if p.finished else "ДУУСААГҮЙ","reward":"—","me":false})
	data.sort_custom(func(a:Dictionary,b:Dictionary):return a.d>b.d)
	for i in range(data.size()):data[i]["rank"]=i+1
	return data
func show_finish_board(rank:int,slow:bool)->void:
	if not is_instance_valid(finish_board):return
	panel.hide()
	finish_board.present(result_rows(),"БАРИА  /  %d-Р БАЙР"%rank,"%s  ·  %s  ·  %d ШАГАЙ  ·  %d ҮСРЭЛТ"%[NAMES[track],format_finish_time(clock),score,jumps_cleared],play_button.text,not play_button.disabled,replay_button.visible,slow and not online)


func wind_grass(source:Material,bounds:AABB)->Material:
	if not source is StandardMaterial3D or not source.albedo_texture:return source
	var m=ShaderMaterial.new()
	m.shader=preload("res://grass_wind.gdshader")
	m.set_shader_parameter("albedo_tex",source.albedo_texture)
	m.set_shader_parameter("tint",source.albedo_color)
	m.set_shader_parameter("blade_height",maxf(bounds.size.y,.001))
	m.set_shader_parameter("blade_bottom",bounds.position.y)
	return m


func refresh_ranch()->void:
	if not is_instance_valid(ranch_status):return
	var h=profile.stable.horse(horse_variant)
	ranch_status.text="ЗАН: %s  |  ХООЛ %d%%  УС %d%%  ИТГЭЛ %d%%"%[profile.stable.temperament(horse_variant),h.hunger,h.thirst,h.bond]
	if h.parents.size()==2:ranch_status.text+="\nУДАМ: "+HORSE_NAMES[h.parents[0]]+" × "+HORSE_NAMES[h.parents[1]]
	var old=ranch_foal.get_selected_id()
	ranch_foal.clear()
	for i in range(25,30):
		var f=profile.stable.horse(i)
		if f.parents.size()==2:
			ranch_foal.add_item("%s  ·  %d/3"%[f.name,f.growth],i)
			if old==i:ranch_foal.select(ranch_foal.item_count-1)
		if is_instance_valid(horse_choice):horse_choice.set_item_disabled(i,not profile.stable.available(i))
func price_for(stable,i:int)->int:
	if i<25 or i>=30 or not stable.available(i) or i==stable.selected:return 0
	for h in stable.horses:
		if i in h.parents:return 0
	var horse=stable.horse(i)
	return 70+mini(120,int(horse.xp/4))+mini(80,horse.wins*5)+int(horse.bond/5)

func offer_sale()->void:
	sale_id=ranch_foal.get_selected_id()
	var price=price_for(profile.stable,sale_id)
	if price==0:
		stable_message="НАС БИЕ ГҮЙЦСЭН, УНААГҮЙ, ҮР ТӨЛГҮЙ АДУУ СОНГОНО УУ"
		refresh_stable()
		return
	sale.dialog_text="%s адууг ◆%d-аар худалдах уу? Сургалт, тоноглол хамт шилжинэ."%[profile.stable.horse(sale_id).name,price]
	sale.popup_centered()

func confirm_sale()->void:
	var price=price_for(profile.stable,sale_id)
	if price==0:return
	var previous=profile.stable.horses[sale_id]
	profile.stable.horses[sale_id]=Stable.new().horse(sale_id)
	profile.tokens+=price
	if profile.save_file()!=OK:
		profile.tokens-=price
		profile.stable.horses[sale_id]=previous
		stable_message="ХАДГАЛАХАД АЛДАА ГАРЛАА"
	else:
		stable_message="ХУДАЛДЛАА  +◆%d"%price
	sale_id=-1
	refresh_stable()
	refresh_profile()

func ranch_care(i:int)->void:
	if profile.stable.care(horse_variant,i):
		profile.save_file()
		refresh_ranch()
func ranch_breed()->void:
	var id=profile.stable.breed(horse_variant,ranch_partner.get_selected_id(),profile.tokens)
	if id<0:stable_message="ӨӨР УДАМ, СУЛ БАЙР, ◆45 ШААРДЛАГАТАЙ"
	else:
		profile.tokens-=45
		profile.save_file()
		stable_message="ШИНЭ УНАГА ТӨРЛӨӨ"
	refresh_stable()
func ranch_raise()->void:
	var i=ranch_foal.get_selected_id()
	if profile.stable.raise_foal(i,profile.tokens):
		profile.tokens-=5
		profile.save_file()
		stable_message="УНАГА БОЙЖЛОО" if not profile.stable.available(i) else "ШИНЭ ХҮЛЭГ СОНГОХ БОЛОМЖТОЙ"
	else:stable_message="БОЙЖУУЛАХ УНАГА ЭСВЭЛ ◆5 ШААРДЛАГАТАЙ"
	refresh_stable()


func next_region()->void:
	if state!="explore":return
	region_choice=(region_choice+1)%7
	end_exploration()
	start_exploration()


func show_startup(skip_splash:bool=false)->void:
	if is_instance_valid(startup):startup.reopen();return
	startup=Startup.new()
	screen.add_child(startup)
	startup.setup(self,skip_splash)

func national_flag(parent:Node3D,p:Vector3,height_m:float=4.0)->void:
	if national_flag_texture==null:national_flag_texture=Startup.national_flag()
	var pole=mat(Color("#aa8c5c"),.45)
	box(parent,p+Vector3(0,height_m*.5,0),Vector3(.07,height_m,.07),pole)
	var plane=PlaneMesh.new()
	plane.size=Vector2(2.0,1.0)
	plane.orientation=PlaneMesh.FACE_Z
	plane.subdivide_width=24
	plane.subdivide_depth=8
	var cloth=ShaderMaterial.new()
	cloth.shader=preload("res://flag_cloth.gdshader")
	cloth.set_shader_parameter("flag_image",national_flag_texture)
	mesh_node(parent,plane,p+Vector3(1.0,height_m-.5,0),cloth)
