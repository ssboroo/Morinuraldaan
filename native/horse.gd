extends Node3D
## Original articulated, procedural horse and rider.
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var ankles: Array[Node3D] = []
var tail: Node3D
var trunk: Node3D
var rider: Node3D
const HORSES = [
	preload("res://assets/race-horse.glb"),
	preload("res://assets/bay-horse.glb"),
	preload("res://assets/arabian-horse.glb"),
	preload("res://assets/friesian-horse.glb")
]
const HUMAN = preload("res://assets/rider.glb")
var visual: Node3D
var human: Node3D
var human_skeleton: Skeleton3D
var horse_skeleton: Skeleton3D
var seat_rest := Vector3.ZERO
var seat_height := 1.63
var seat_bone := -1
var anim: AnimationPlayer
var elapsed := 0.0
var coat: Color
var body_material: StandardMaterial3D
var dark: StandardMaterial3D
var hoof: StandardMaterial3D
var light: StandardMaterial3D

func mat(c: Color, rough := 0.78) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func ball(parent: Node3D, p: Vector3, size: Vector3, m: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 12
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = p
	n.scale = size
	parent.add_child(n)
	return n

func joint(parent: Node3D, p: Vector3) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func shape(parent: Node3D, a: Vector3, b: Vector3, width: float, m: Material, depth := 1.0) -> MeshInstance3D:
	var n := ball(parent,(a+b)*0.5,Vector3(width,a.distance_to(b)*1.18,width*depth),m)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return n

func build(c: Color, shirt: Color, number: int, variant: int=0) -> void:
	coat = c
	body_material = mat(c)
	dark = mat(c.darkened(0.65))
	hoof = mat(Color("#252321"))
	light = mat(c.lightened(0.13))
	var leather := mat(Color("#4a3025"))
	var cloth := mat(shirt)
	var gold := mat(Color("#d6ab5f"))
	var skin := mat(Color("#c68c64"))
	var white := mat(Color("#ddd6be"))
	trunk = joint(self,Vector3.ZERO)
	# Licensed, fully rigged 119k triangle horse with racing tack.
	variant=clampi(variant,0,HORSES.size()-1)
	visual = HORSES[variant].instantiate()
	trunk.add_child(visual)
	visual.rotation.y = PI
	visual.scale = Vector3.ONE * 0.96
	anim = find_animation(visual)
	if anim:
		for an in anim.get_animation_list():
			if an != "RESET":
				anim.get_animation(an).loop_mode = Animation.LOOP_LINEAR
		anim.play("Idle")
	horse_skeleton=find_skeleton(visual)
	if horse_skeleton:
		seat_bone=horse_skeleton.find_bone("Spine")
		if seat_bone>=0:
			seat_rest=horse_skeleton.get_bone_global_rest(seat_bone).origin
	seat_height=[1.55,1.53,1.43,1.57][variant]
	if variant!=0:
		ball(trunk,Vector3(0,seat_height-0.09,0.12),Vector3(0.66,0.13,0.62),leather)
		ball(trunk,Vector3(0,seat_height-0.17,0.12),Vector3(0.8,0.09,0.82),cloth)
	rider=joint(trunk,Vector3(0,seat_height,0.10))
	human=HUMAN.instantiate()
	rider.add_child(human)
	human.rotation.y=PI
	human.scale=Vector3.ONE*0.78
	human.position=Vector3(0,-0.75,0)
	var ha:=find_animation(human)
	if ha:
		ha.stop()
	human_skeleton=find_skeleton(human)
	pose_human(0,0)
	# Original riding cap, race bib and individual colors.
	ball(rider,Vector3(0,0.65,-0.02),Vector3(0.25,0.15,0.28),cloth)
	ball(rider,Vector3(0,0.60,-0.12),Vector3(0.23,0.045,0.25),gold)
	var bib := Label3D.new()
	bib.text=str(number)
	bib.font_size=52
	bib.pixel_size=0.004
	bib.position=Vector3(0,0.35,0.14)
	bib.modulate=Color.WHITE
	rider.add_child(bib)

func find_skeleton(n:Node)->Skeleton3D:
	if n is Skeleton3D:
		return n
	for child in n.get_children():
		var sk:=find_skeleton(child)
		if sk:
			return sk
	return null

func set_bone(n:String,angles:Vector3)->void:
	if not human_skeleton:
		return
	var id:=human_skeleton.find_bone(n)
	if id>=0:
		human_skeleton.set_bone_pose_rotation(id,Quaternion.from_euler(angles))

func pose_human(intensity:float,airborne:float)->void:
	# A-pose skeleton converted into a mounted crouch. Hands extend toward reins.
	set_bone("Spine",Vector3(0.16+intensity*0.12,0,0))
	set_bone("Chest",Vector3(0.16+intensity*0.12,0,0))
	set_bone("Head",Vector3(-0.16,0,0))
	for side in ["L","R"]:
		var sign_side:=1.0 if side=="L" else -1.0
		set_bone("UpperLeg_"+side,Vector3(-0.99,0,sign_side*0.62))
		set_bone("LowerLeg_"+side,Vector3(1.40,0,0))
		set_bone("Foot_"+side,Vector3(-0.28,0,0))
		set_bone("UpperArm_"+side,Vector3(-0.61,0,-sign_side*0.62))
		set_bone("LowerArm_"+side,Vector3(-0.77-airborne*0.1,0,sign_side*0.13))
		set_bone("Hand_"+side,Vector3(0.15,0,0))

func find_animation(n:Node)->AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for child in n.get_children():
		var a:=find_animation(child)
		if a:
			return a
	return null

func animate(delta: float, speed: float, airborne: bool, turn: float, vertical_speed:float=0.0) -> void:
	var intensity := clampf(speed/25.0,0.0,1.0)
	elapsed += delta*(2.0+speed*0.37)
	var clip := "Idle" if speed < 0.8 else ("Walk" if speed<7 else ("Trot" if speed<14 else "Gallop"))
	if airborne:
		clip="Gallop"
	if anim:
		if anim.current_animation != clip:
			anim.play(clip,0.16)
		anim.speed_scale = 1.0 if speed<0.8 or airborne else clampf(speed/22.0,0.7,1.6)
	trunk.position.y = absf(sin(elapsed))*0.04*intensity
	trunk.rotation.z = lerpf(trunk.rotation.z,-turn*0.18,delta*7.0)
	trunk.rotation.x = lerpf(trunk.rotation.x,clampf(vertical_speed*0.035,-0.28,0.28) if airborne else sin(elapsed)*0.02*intensity,clampf(delta*12,0,1))
	rider.rotation.x = -0.08-intensity*0.13+sin(elapsed)*0.04
	if airborne:
		rider.rotation.x=-0.38
	pose_human(intensity,1.0 if airborne else 0.0)
	if horse_skeleton and seat_bone>=0:
		var shift:=horse_skeleton.get_bone_global_pose(seat_bone).origin-seat_rest
		rider.position.y=seat_height+clampf(shift.y,-0.15,0.15)
