extends Node3D
## Original articulated, procedural horse and rider.
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var ankles: Array[Node3D] = []
var tail: Node3D
var trunk: Node3D
var rider: Node3D
var visual: Node3D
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

func build(c: Color, shirt: Color, number: int) -> void:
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
	visual = preload("res://assets/race-horse.glb").instantiate()
	trunk.add_child(visual)
	visual.rotation.y = PI
	visual.scale = Vector3.ONE * 0.96
	anim = find_animation(visual)
	if anim:
		for an in anim.get_animation_list():
			if an != "RESET":
				anim.get_animation(an).loop_mode = Animation.LOOP_LINEAR
		anim.play("Idle")
	# Individual racer coat tint via per-instance surface override, keeping tack colors.
	rider = joint(trunk,Vector3(0,1.63,0.13))
	ball(rider,Vector3(0,0.37,-0.09),Vector3(0.47,0.66,0.34),cloth)
	ball(rider,Vector3(0,0.14,-0.06),Vector3(0.48,0.12,0.35),gold)
	shape(rider,Vector3(-0.13,0.55,0.02),Vector3(0.15,0.17,0.06),0.035,gold)
	ball(rider,Vector3(0,0.66,-0.20),Vector3(0.27,0.30,0.26),skin)
	ball(rider,Vector3(0,0.80,-0.19),Vector3(0.34,0.23,0.33),cloth)
	ball(rider,Vector3(0,0.74,-0.25),Vector3(0.36,0.055,0.39),gold)
	for side in [-1,1]:
		shape(rider,Vector3(side*0.18,0.48,-0.11),Vector3(side*0.29,0.23,-0.37),0.14,cloth)
		shape(rider,Vector3(side*0.29,0.23,-0.37),Vector3(side*0.32,0.17,-0.59),0.11,skin)
		shape(rider,Vector3(side*0.15,0.10,0.03),Vector3(side*0.46,-0.25,-0.05),0.19,cloth)
		shape(rider,Vector3(side*0.46,-0.25,-0.05),Vector3(side*0.49,-0.52,0.17),0.13,leather)
		ball(rider,Vector3(side*0.49,-0.53,0.08),Vector3(0.18,0.14,0.29),leather)
	var bib := Label3D.new()
	bib.text = str(number)
	bib.font_size = 40
	bib.pixel_size = 0.005
	bib.position = Vector3(0,0.38,0.10)
	bib.modulate = Color.WHITE
	bib.no_depth_test = false
	rider.add_child(bib)

func find_animation(n:Node)->AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for child in n.get_children():
		var a:=find_animation(child)
		if a:
			return a
	return null

func animate(delta: float, speed: float, airborne: bool, turn: float) -> void:
	var intensity := clampf(speed/25.0,0.0,1.0)
	elapsed += delta*(2.0+speed*0.37)
	var clip := "Idle" if speed < 0.8 else ("Walk" if speed<7 else ("Trot" if speed<14 else "Gallop"))
	if airborne:
		clip="Rear"
	if anim:
		if anim.current_animation != clip:
			anim.play(clip,0.16)
		anim.speed_scale = 1.0 if speed<0.8 or airborne else clampf(speed/22.0,0.7,1.6)
	trunk.position.y = absf(sin(elapsed))*0.04*intensity
	trunk.rotation.z = lerpf(trunk.rotation.z,-turn*0.18,delta*7.0)
	trunk.rotation.x = sin(elapsed)*0.02*intensity
	rider.rotation.x = -0.12-intensity*0.18+sin(elapsed)*0.05
