extends Node3D
## Low-detail procedural environmental fauna, distance culled. No photogrammetry claim.
var world:Node3D
var animals:Array[Dictionary]=[]
var birds:Array[Dictionary]=[]
var camp:Array[Node3D]=[]
var clock:float=0
func setup(w:Node3D)->void:
	world=w
	var rng=RandomNumberGenerator.new()
	rng.seed=3901+w.region
	for i in range(36):
		var deer=w.region==0 and i>=8 and i<12
		var goat=i%3==0 and not deer
		var p=[Vector2(-365,-330),Vector2(-172,49),Vector2(110,-105)][int(i/12)]+Vector2((i%4)*4,(i%12)/4.0*4)
		var n=Node3D.new()
		add_child(n)
		var wool=Color("#a87b54") if deer else (Color("#b8a88c") if goat else Color("#ded4be"))
		shape(n,Vector3(0,.84 if deer else .60,0),Vector3(.25 if deer else .35,.32,.57),wool)
		shape(n,Vector3(0,1.12 if deer else .76,-.49),Vector3(.15,.19,.22),wool.darkened(.3))
		if deer:shape(n,Vector3(0,.96,-.32),Vector3(.15,.29,.17),wool)
		for x in [-.20,.20]:
			for z in [-.29,.30]:shape(n,Vector3(x,.39 if deer else .23,z),Vector3(.05,.39 if deer else .23,.05),Color("#665e52"))
		if goat or deer:
			for x in [-.09,.09]:shape(n,Vector3(x,1.31 if deer else .95,-.43),Vector3(.045,.12,.045),Color("#887a63"))
		n.position=Vector3(p.x,w.ground(p.x,p.y),p.y)
		animals.append({"node":n,"center":p,"phase":rng.randf_range(0,TAU)})
	for i in range(7):
		var n=Node3D.new()
		add_child(n)
		var left=shape(n,Vector3(-.29,0,0),Vector3(.34,.025,.12),Color("#292e35"))
		var right=shape(n,Vector3(.29,0,0),Vector3(.34,.025,.12),Color("#292e35"))
		shape(n,Vector3.ZERO,Vector3(.11,.08,.24),Color("#363b40"))
		birds.append({"node":n,"left":left,"right":right,"phase":i*.65})
	for p in [Vector2(-151,43),Vector2(-340,-312)]:
		var n=Node3D.new()
		add_child(n)
		n.position=Vector3(p.x,w.ground(p.x,p.y),p.y)
		for i in range(5):
			var log=shape(n,Vector3(0,.12,0),Vector3(.06,.06,.35),Color("#493525"))
			log.rotation.y=i*TAU/5
		var fire=shape(n,Vector3(0,.36,0),Vector3(.16,.34,.16),Color("#ff9237"))
		var mat=fire.material_override as StandardMaterial3D
		mat.emission_enabled=true
		mat.emission=Color("#e66a21")
		var light=OmniLight3D.new()
		light.light_color=Color("#ff9a45")
		light.light_energy=1.2
		light.omni_range=5
		light.position.y=.6
		n.add_child(light)
		var smoke=CPUParticles3D.new()
		smoke.amount=22
		smoke.lifetime=3.8
		smoke.direction=Vector3(.1,1,0)
		smoke.initial_velocity_min=.45
		smoke.initial_velocity_max=.85
		smoke.gravity=Vector3(0,.08,0)
		smoke.position.y=.5
		var m=SphereMesh.new()
		m.radius=.18
		m.height=.36
		m.radial_segments=6
		m.rings=3
		var sm=StandardMaterial3D.new()
		sm.albedo_color=Color(.56,.57,.58,.20)
		sm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.material=sm
		smoke.mesh=m
		n.add_child(smoke)
		camp.append(n)
func shape(parent:Node3D,p:Vector3,s:Vector3,c:Color)->MeshInstance3D:
	var n=MeshInstance3D.new()
	var m=SphereMesh.new()
	m.radius=1
	m.height=2
	m.radial_segments=8
	m.rings=4
	n.mesh=m
	var mat=StandardMaterial3D.new()
	mat.albedo_color=c
	mat.roughness=.92
	n.material_override=mat
	parent.add_child(n)
	n.position=p
	n.scale=s
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
func tick(dt:float)->void:
	clock+=dt
	var focus:Vector3=world.mount.position
	for a in animals:
		var n:Node3D=a.node
		n.visible=Vector2(focus.x,focus.z).distance_to(a.center)<155
		if not n.visible:continue
		var phase=a.phase+clock*.12
		var p:Vector2=a.center+Vector2(sin(phase),cos(phase))*2.6
		n.position=Vector3(p.x,world.ground(p.x,p.y),p.y)
		n.rotation.y=-phase
	for b in birds:
		var phase=b.phase+clock*.17
		var position2=Vector2(focus.x+cos(phase)*48,focus.z+sin(phase)*48)
		b.node.position=Vector3(position2.x,maxf(focus.y,world.ground(position2.x,position2.y))+16+sin(phase*2)*3,position2.y)
		b.node.rotation.y=phase+PI/2
		b.left.rotation.z=sin(clock*8+b.phase)*.6
		b.right.rotation.z=-b.left.rotation.z
	for n in camp:n.visible=n.position.distance_to(focus)<150
