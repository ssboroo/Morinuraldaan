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
func setup(game:Node)->void:
	stretch=true
	mouse_filter=Control.MOUSE_FILTER_STOP
	viewport3d=SubViewport.new()
	viewport3d.size=Vector2i(640,362)
	viewport3d.own_world_3d=true
	viewport3d.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(viewport3d)
	studio=Node3D.new()
	viewport3d.add_child(studio)
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#182a25")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#c4dad2")
	env.ambient_light_energy=0.48
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	world.environment=env
	studio.add_child(world)
	add_light(Vector3(-5,6,-4),Color("#ffe3b8"),2.2,true)
	add_light(Vector3(5,3,-1),Color("#a5cbef"),1.3,false)
	add_light(Vector3(0,5,5),Color("#e6ba78"),2.5,false)
	var base=MeshInstance3D.new()
	var mesh=CylinderMesh.new()
	mesh.top_radius=2.35
	mesh.bottom_radius=2.42
	mesh.height=0.15
	mesh.radial_segments=64
	base.mesh=mesh
	var material=StandardMaterial3D.new()
	material.albedo_color=Color("#263732")
	material.roughness=0.67
	base.material_override=material
	studio.add_child(base)
	base.position.y=-0.15
	var ring=MeshInstance3D.new()
	var torus=TorusMesh.new()
	torus.inner_radius=2.24
	torus.outer_radius=2.28
	ring.mesh=torus
	var metal=StandardMaterial3D.new()
	metal.albedo_color=Color("#b78c54")
	metal.metallic=0.8
	metal.roughness=0.35
	ring.material_override=metal
	studio.add_child(ring)
	ring.position.y=-0.06
	camera3d=Camera3D.new()
	camera3d.fov=40
	studio.add_child(camera3d)
	camera3d.current=true
	variant=game.horse_variant
	horse=Horse.new()
	studio.add_child(horse)
	horse.build(game.HORSE_COATS[variant],game.RIDER_COLORS[game.rider_variant],8,variant)
	horse.animate(0.01,0,false,0)
	horse.rider.visible=false
	preview_gear=game.profile.stable.horse(variant).equipped.duplicate()
	horse.apply_equipment(preview_gear)
	update_camera()
func add_light(location:Vector3,color:Color,energy:float,shadow:bool)->void:
	var n=DirectionalLight3D.new()
	studio.add_child(n)
	n.position=location
	n.look_at(Vector3(0,1,0))
	n.light_color=color
	n.light_energy=energy
	n.shadow_enabled=shadow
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
	var dist=5.45
	if mounted:target.y=1.48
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
	camera3d.position=target+Vector3(sin(yaw)*dist*zoom,0.42*zoom,-cos(yaw)*dist*zoom)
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
		update_camera()
		accept_event()
func _process(delta:float)->void:
	if is_instance_valid(horse):
		horse.animate(delta,0,false,0)
		horse.contact_shadow(0)
