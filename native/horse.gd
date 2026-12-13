extends Node3D
## Original articulated, procedural horse and rider.
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var ankles: Array[Node3D] = []
var tail: Node3D
var trunk: Node3D
var rider: Node3D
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
	# Contoured chest, barrel, rump, shoulder and flank.
	ball(trunk,Vector3(0,1.32,0.05),Vector3(0.88,0.96,1.78),body_material)
	ball(trunk,Vector3(0,1.36,0.66),Vector3(0.91,1.00,0.99),body_material)
	ball(trunk,Vector3(0,1.44,-0.66),Vector3(0.87,1.02,0.94),light)
	ball(trunk,Vector3(0,1.13,-0.25),Vector3(0.78,0.72,1.0),body_material)
	# Neck and elongated equine head, facing -Z.
	shape(trunk,Vector3(0,1.45,-0.48),Vector3(0,2.24,-1.04),0.60,body_material,0.83)
	shape(trunk,Vector3(0,1.78,-0.75),Vector3(0,2.39,-1.14),0.46,light,0.89)
	shape(trunk,Vector3(0,2.38,-1.12),Vector3(0,2.06,-1.76),0.46,body_material,0.77)
	ball(trunk,Vector3(0,2.06,-1.70),Vector3(0.43,0.31,0.38),dark)
	ball(trunk,Vector3(0,2.25,-1.30),Vector3(0.43,0.39,0.51),body_material)
	for side in [-1,1]:
		var ear := shape(trunk,Vector3(side*0.15,2.48,-1.11),Vector3(side*0.22,2.81,-1.10),0.14,body_material,0.57)
		ball(trunk,Vector3(side*0.195,2.37,-1.34),Vector3(0.065,0.083,0.085),hoof)
		ball(trunk,Vector3(side*0.197,2.39,-1.36),Vector3(0.019,0.019,0.023),white)
		ball(trunk,Vector3(side*0.16,2.10,-1.81),Vector3(0.06,0.08,0.045),hoof)
	# Mane: smooth overlapping locks with different lengths.
	for i in range(13):
		var t := float(i)/12.0
		var a := Vector3(0,2.51-0.95*t,-1.12+0.67*t)
		shape(trunk,a,a+Vector3(-0.12-0.10*sin(i*2),-0.22,-0.03+0.12*t),0.14,dark,0.7)
	ball(trunk,Vector3(0,2.45,-1.46),Vector3(0.22,0.43,0.20),dark)
	tail = joint(trunk,Vector3(0,1.61,1.04))
	for i in range(5):
		var t := float(i)
		shape(tail,Vector3(0,-t*0.15,t*0.11),Vector3(0,-(t+1)*0.16,(t+1)*0.12),0.22-t*0.025,dark)
	# Four independent three-segment legs, hooves and fetlocks.
	for z in [-0.64,0.68]:
		for side in [-1,1]:
			var h := joint(trunk,Vector3(side*0.29,1.28,z))
			var k := joint(h,Vector3(0,-0.49,0.07 if z>0 else 0))
			var a := joint(k,Vector3(0,-0.43,0))
			shape(h,Vector3.ZERO,k.position,0.30 if z>0 else 0.24,body_material)
			ball(h,Vector3(0,-0.11,0),Vector3(0.31,0.48,0.34),body_material)
			ball(k,Vector3.ZERO,Vector3(0.19,0.19,0.19),dark)
			shape(k,Vector3.ZERO,a.position,0.135,dark)
			shape(a,Vector3.ZERO,Vector3(0,-0.19,-0.035),0.13,dark)
			ball(a,Vector3(0,-0.25,-0.055),Vector3(0.18,0.19,0.24),hoof)
			legs.append(h)
			knees.append(k)
			ankles.append(a)
	# Traditional saddle blanket and leather saddle.
	ball(trunk,Vector3(0,1.75,0.10),Vector3(0.97,0.15,0.78),gold)
	ball(trunk,Vector3(0,1.82,0.08),Vector3(0.68,0.21,0.59),leather)
	for side in [-1,1]:
		ball(trunk,Vector3(side*0.45,1.50,0.03),Vector3(0.09,0.46,0.64),cloth)
		shape(trunk,Vector3(side*0.24,2.29,-1.31),Vector3(side*0.35,1.97,-0.10),0.035,leather)
		ball(trunk,Vector3(side*0.53,1.24,-0.02),Vector3(0.13,0.11,0.23),gold)
	rider = joint(trunk,Vector3(0,1.82,0.05))
	ball(rider,Vector3(0,0.37,-0.09),Vector3(0.47,0.66,0.34),cloth)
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

func animate(delta: float, speed: float, airborne: bool, turn: float) -> void:
	var intensity := clampf(speed/25.0,0.0,1.0)
	elapsed += delta*(2.0+speed*0.37)
	for i in range(4):
		var phase: float = elapsed + [0.0,0.7,2.5,3.2][i]
		legs[i].rotation.x = sin(phase)*0.68*intensity if not airborne else -0.48
		knees[i].rotation.x = -maxf(0.0,sin(phase+0.6))*1.15*intensity if not airborne else -0.8
		ankles[i].rotation.x = maxf(0.0,sin(phase+1.2))*0.25*intensity
	trunk.position.y = absf(sin(elapsed))*0.10*intensity
	trunk.rotation.z = lerpf(trunk.rotation.z,-turn*0.14,delta*7.0)
	trunk.rotation.x = sin(elapsed)*0.045*intensity
	rider.rotation.x = -0.12-intensity*0.15+sin(elapsed)*0.04
	tail.rotation.x = -0.15-intensity*0.35
	tail.rotation.z = sin(elapsed*0.7)*0.12
