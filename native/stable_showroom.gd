extends SubViewportContainer
## A real, independently lit 3D showroom using the same models and equipment as races.
const Horse=preload("res://horse.gd")
var viewport3d:SubViewport
var horse:Node3D
var studio:Node3D
var camera3d:Camera3D
var yaw:float=0.9
var zoom:float=1.0
var focus_slot:int=-1
var drag=false
var mounted=false
var preview_gear:Array=[]
var variant:int=0
var env:Environment
var key_light:DirectionalLight3D
var fill_light:DirectionalLight3D
var rim_light:DirectionalLight3D
var auto_orbit=false
var gait_speed:float=0
var studio_day=false
var pitch:float=0.08
var model_target:Vector3=Vector3(0,1.10,0)
var model_dist:float=4.9
var target_zoom:float=1.0
var detail_material_count:int=0
func setup(game:Node)->void:
	stretch=true
	mouse_filter=Control.MOUSE_FILTER_STOP
	viewport3d=SubViewport.new()
	viewport3d.size=Vector2i(640,362)
	viewport3d.own_world_3d=true
	viewport3d.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport3d.msaa_3d=Viewport.MSAA_4X
	add_child(viewport3d)
	studio=Node3D.new()
	viewport3d.add_child(studio)
	var world=WorldEnvironment.new()
	env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#0d1c1a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#c4dad2")
	env.ambient_light_energy=0.40
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		env.ssao_enabled=true
		env.ssao_radius=0.6
		env.ssao_intensity=1.2
		env.ssil_enabled=true
		env.glow_enabled=true
		env.glow_intensity=0.12
	world.environment=env
	studio.add_child(world)
	key_light=add_light(Vector3(-5,6,-4),Color("#fff0d7"),1.65,true)
	fill_light=add_light(Vector3(5,3,-1),Color("#b9d2f2"),0.6,false)
	rim_light=add_light(Vector3(0,5,5),Color("#edbb79"),1.4,false)
	var base=MeshInstance3D.new()
	var mesh=CylinderMesh.new()
	mesh.top_radius=2.2
	mesh.bottom_radius=2.3
	mesh.height=0.15
	mesh.radial_segments=64
	base.mesh=mesh
	var material=StandardMaterial3D.new()
	material.albedo_color=Color("#263531")
	material.roughness=0.47
	material.metallic=0.18
	base.material_override=material
	studio.add_child(base)
	base.position.y=-0.15
	var ring=MeshInstance3D.new()
	var torus=TorusMesh.new()
	torus.inner_radius=2.07
	torus.outer_radius=2.11
	ring.mesh=torus
	var metal=StandardMaterial3D.new()
	metal.albedo_color=Color("#b78c54")
	metal.metallic=0.8
	metal.roughness=0.35
	ring.material_override=metal
	studio.add_child(ring)
	ring.position.y=-0.06
	# Real 3D stage detailing: nested brass tracks and radial inlay.
	for i in range(24):
		var inlay=MeshInstance3D.new()
		var strip=BoxMesh.new()
		strip.size=Vector3(0.025,0.009,0.12)
		inlay.mesh=strip
		inlay.material_override=metal
		studio.add_child(inlay)
		var angle=float(i)*TAU/24.0
		inlay.position=Vector3(sin(angle)*1.92,-0.069,cos(angle)*1.92)
		inlay.rotation.y=angle
	var floor_mesh=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(40,40)
	floor_mesh.mesh=plane
	var floor_mat=StandardMaterial3D.new()
	floor_mat.albedo_color=Color("#111e1c")
	floor_mat.roughness=0.82
	floor_mesh.material_override=floor_mat
	studio.add_child(floor_mesh)
	floor_mesh.position.y=-0.23
	camera3d=Camera3D.new()
	camera3d.fov=38
	studio.add_child(camera3d)
	camera3d.current=true
	variant=game.horse_variant
	horse=Horse.new()
	studio.add_child(horse)
	horse.build(game.HORSE_COATS[variant],game.RIDER_COLORS[game.rider_variant],8,variant)
	apply_studio_coat()
	horse.animate(0.01,0,false,0)
	horse.rider.visible=false
	preview_gear=game.profile.stable.horse(variant).equipped.duplicate()
	horse.apply_equipment(preview_gear)
	update_camera()
func add_light(location:Vector3,color:Color,energy:float,shadow:bool)->DirectionalLight3D:
	var n=DirectionalLight3D.new()
	studio.add_child(n)
	n.position=location
	n.look_at(Vector3(0,1,0))
	n.light_color=color
	n.light_energy=energy
	n.shadow_enabled=shadow
	n.directional_shadow_max_distance=12.0
	n.light_angular_distance=0.7
	return n
func try_gear(slot:int,tier:int)->void:
	if not is_instance_valid(horse):return
	focus_slot=slot
	preview_gear[slot]=tier
	horse.apply_equipment(preview_gear)
	# Tack on the actual horse, with a close-up angle rather than a stock image.
	horse.rider.visible=mounted
	yaw=1.52 if slot!=1 else 0.83
	zoom=1.0
	update_camera()
func set_mounted(value:bool)->void:
	mounted=value
	horse.rider.visible=value
	focus_slot=-1
	update_camera()
func update_camera()->void:
	if not is_instance_valid(camera3d):return
	var target=Vector3(0,1.12,0)
	var dist=4.65
	if mounted:
		target.y=1.45
		dist=5.25
	if focus_slot==0:
		target=horse.mount.position+Vector3(0,-0.32,0)
		dist=2.55
	elif focus_slot==1:
		target=Vector3(0,1.62,-0.80)
		dist=2.5
	elif focus_slot==2:
		target=Vector3(0,0.84,0.1)
		if horse.stirrups.size()>0:
			target=horse.stirrups[0].global_position
		dist=2.05
	camera3d.position=target+Vector3(sin(yaw)*dist*zoom,pitch*dist*zoom,-cos(yaw)*dist*zoom)
	camera3d.look_at(target)
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:drag=event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom=clampf(zoom*(0.9 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.11),0.72,1.6)
			update_camera()
		accept_event()
	elif event is InputEventMouseMotion and drag:
		yaw-=event.relative.x*0.009
		pitch=clampf(pitch+event.relative.y*0.003,-0.15,0.7)
		auto_orbit=false
		update_camera()
		accept_event()
func _process(delta:float)->void:
	if is_instance_valid(horse):
		horse.animate(delta,gait_speed,false,0)
		horse.contact_shadow(0)
		if auto_orbit:
			yaw+=delta*0.25
			update_camera()
		elif focus_slot>=0:
			update_camera()


func apply_studio_coat()->void:
	# Only the showroom uses this extra coat shading; no extra race shader load.
	for child in horse.visual.find_children("*","MeshInstance3D",true,false):
		if not child.mesh:continue
		for i in range(child.mesh.get_surface_count()):
			var source:Material=child.mesh.surface_get_material(i)
			if not source is StandardMaterial3D or not source.albedo_texture:continue
			var material=ShaderMaterial.new()
			material.shader=preload("res://showroom_coat.gdshader")
			material.set_shader_parameter("coat_tex",source.albedo_texture)
			material.set_shader_parameter("has_normal",source.normal_texture!=null)
			if source.normal_texture:material.set_shader_parameter("coat_normal",source.normal_texture)
			material.set_shader_parameter("has_rough",source.roughness_texture!=null)
			if source.roughness_texture:material.set_shader_parameter("coat_rough",source.roughness_texture)
			material.set_shader_parameter("use_dye",horse.user_horse and not horse.unique_horse)
			material.set_shader_parameter("dye",horse.coat)
			if horse.roster_index>=5:material.set_shader_parameter("use_dye",true)
			child.set_surface_override_material(i,material)
			detail_material_count+=1
func cycle_gait()->void:
	var speeds=[0.0,1.8,4.8,8.0,14.5]
	var index=speeds.find(gait_speed)
	gait_speed=speeds[(index+1)%speeds.size()]
func toggle_lighting()->void:
	studio_day=not studio_day
	env.background_color=Color("#4c615c") if studio_day else Color("#0d1c1a")
	env.ambient_light_energy=0.65 if studio_day else 0.40
	key_light.light_energy=1.9 if studio_day else 1.65
	rim_light.light_energy=0.55 if studio_day else 1.4
func face_view()->void:
	focus_slot=1
	yaw=0.74
	zoom=0.78
	pitch=0.08
	update_camera()
