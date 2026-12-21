extends Node3D
## The gameplay camera is separate from the menu, intro, replay and photo camera.
var target:Node3D
var pivot:Node3D
var arm:SpringArm3D
var view:Camera3D
var active=false
var yaw_offset=0.0
var pitch=-.22
var idle=10.0
var roll=0.0
var shake=0.0
var elapsed=0.0
var was_boost=false
var noise=FastNoiseLite.new()
func setup()->void:
	pivot=Node3D.new()
	add_child(pivot)
	arm=SpringArm3D.new()
	arm.collision_mask=16
	arm.margin=.18
	arm.spring_length=5.6
	var sphere=SphereShape3D.new()
	sphere.radius=.20
	arm.shape=sphere
	pivot.add_child(arm)
	view=Camera3D.new()
	view.fov=70
	view.far=900
	arm.add_child(view)
	view.current=false
	noise.seed=431
	noise.frequency=.8
func activate(horse:Node3D,headless:bool)->void:
	target=horse
	global_position=target.global_position+Vector3.UP*1.7
	rotation.y=target.global_rotation.y
	pivot.rotation.x=-.22
	yaw_offset=0
	pitch=-.22
	idle=10
	roll=0
	shake=0
	was_boost=false
	active=true
	view.current=true
	if not headless:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func deactivate(fallback:Camera3D)->void:
	if not active:return
	active=false
	fallback.current=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
func mouse(event:InputEvent)->void:
	if not active:return
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw_offset=wrapf(yaw_offset-event.relative.x*.003,-PI,PI)
		pitch=clampf(pitch-event.relative.y*.003,-1.05,.1)
		idle=0
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func update(dt:float,speed:float,steer:float,boost:bool,impact:float,style:int)->void:
	if not active or not is_instance_valid(target):return
	elapsed+=dt
	idle+=dt
	if idle>=2:
		yaw_offset=lerp_angle(yaw_offset,0,1-exp(-dt*3.5))
		pitch=lerpf(pitch,-.22,1-exp(-dt*3.5))
	var goal=target.global_position+Vector3.UP*[1.7,2.5,1.45][style]
	global_position=global_position.lerp(goal,1-exp(-dt*11))
	rotation.y=lerp_angle(rotation.y,target.global_rotation.y+yaw_offset,1-exp(-dt*9))
	pivot.rotation.x=pitch
	var ratio=clampf(speed/15.0,0,1)
	view.fov=lerpf(view.fov,lerpf(56,71,smoothstep(0,1,ratio)),1-exp(-dt*5))
	arm.spring_length=lerpf(arm.spring_length,[5.25,7.6,3.55][style]+ratio*.39,1-exp(-dt*4))
	roll=lerpf(roll,-steer*deg_to_rad(1.9),1-exp(-dt*6))
	if boost and not was_boost:shake=.75
	was_boost=boost
	shake=maxf(shake,impact*.45)
	shake=move_toward(shake,0,dt*2.2)
	var dx=noise.get_noise_1d(elapsed*23)*shake
	var dy=noise.get_noise_1d(elapsed*27+100)*shake
	view.rotation=Vector3(dx*.018,dy*.012,roll+dy*.014)
