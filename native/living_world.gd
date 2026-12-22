extends Node3D
## Articulated livestock, birds and camps within the active region.
const Parts=preload("res://deel.gd")
var coats:Dictionary={}

func torso(kind:int)->ArrayMesh:
	if coats.has(kind):return coats[kind]
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for ring in range(17):
		var angle=lerpf(-PI*.49,PI*.49,ring/16.0)
		var r=pow(cos(angle),.64)
		var row=[]
		for i in range(17):
			var t=i*TAU/16.
			var curl=1.0+(.048 if kind==0 else .012)*sin(7*t+ring*2.3)
			var girth=r*curl*(.94+.07*cos(angle*5))
			row.append(Vector3(cos(t)*girth*[.29,.218,.195][kind],sin(t)*girth*.305+.016*cos(angle*4),sin(angle)*.55))
		if ring>0:
			for j in range(16):
				for v in [prev[j],row[j],prev[j+1],row[j],row[j+1],prev[j+1]]:st.add_vertex(v)
		prev=row
	st.index()
	st.generate_normals()
	coats[kind]=st.commit()
	return coats[kind]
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
		var p=[Vector2(-365,-330),Vector2(-172,49),Vector2(110,-105)][int(i/12)]+Vector2((i%4)*3.6,(i%12)/4.0*4)+Vector2(rng.randf_range(-1.2,1.2),rng.randf_range(-1.,1.))
		var n=Node3D.new()
		add_child(n)
		var kind=2 if deer else (1 if goat else 0)
		var wool=[Color("#e5d7bd"),Color("#a48a70"),Color("#99623e")][kind].darkened(rng.randf_range(0,.21))
		var dark=Color("#453327") if i%4 else Color("#79614d")
		var y=[.575,.595,.88][kind]
		var fleece=ShaderMaterial.new()
		fleece.shader=preload("res://fleece.gdshader")
		fleece.set_shader_parameter("wool",wool)
		fleece.set_shader_parameter("curly",kind==0)
		var fur=Parts.mat(dark,.88)
		var horn=Parts.mat(Color("#b29a72"))
		Parts.part(n,torso(kind),Vector3(0,y,0),fleece)
		var neck=Node3D.new()
		n.add_child(neck)
		neck.position=Vector3(0,y+.06,-.36)
		var head=Vector3(0,.35 if deer else .175,-.298)
		Parts.tube(neck,Vector3.ZERO,head,.162,.105,fleece)
		if goat:Parts.tube(neck,head+Vector3(0,-.1,-.093),head+Vector3(0,-.253,-.104),.048,.006,fur)
		shape(neck,head,Vector3(.126,.144,.16),dark)
		shape(neck,head+Vector3(0,-.08,-.135),Vector3(.083,.084,.124),dark.lightened(.12))
		shape(neck,head+Vector3(0,-.104,-.226),Vector3(.072,.048,.043),Color("#211917"))
		var legs=[]
		for sign_x in [-1,1]:
			var side=Vector3.RIGHT*sign_x
			shape(neck,head+side*.103+Vector3(0,.025,-.073),Vector3(.02,.022,.019),Color("#160e0a"))
			shape(neck,head+side*.155+Vector3(0,.09,.02),Vector3(.093,.026,.044),dark).rotation.z=sign_x*.44
			if goat or deer:
				var start=head+side*.064+Vector3.UP*.09
				var end=start+side*.065+Vector3(0,.174,.044)
				Parts.tube(neck,start,end,.032,.02,horn)
				Parts.tube(neck,end,end+side*.024+Vector3(0,.078,.105),.02,.005,horn)
				if deer:Parts.tube(neck,end,end+side*.093+Vector3(0,.103,-.041),.018,.004,horn)
			for z in [-.316,.316]:
				var joint=Node3D.new()
				n.add_child(joint)
				joint.position=Vector3(sign_x*(.128 if kind==0 else .104),y-.045,z)
				var knee=Vector3(0,-y*.45,signf(z)*.048)
				var foot=Vector3(0,.09-y,0)
				var thigh=Parts.sphere(joint,knee*.32,Vector3(.183,.29+y*.26,.238 if z>0 else .176),fleece)
				thigh.quaternion=Quaternion(Vector3.DOWN,knee.normalized())
				Parts.tube(joint,knee*.65,knee,.061,.039,fleece)
				shape(joint,knee,Vector3(.045,.055,.049),dark.lightened(.07))
				Parts.tube(joint,knee,foot,.041,.031,fur)
				shape(joint,foot+Vector3(0,-.009,-.016),Vector3(.047,.047,.072),Color("#30241b"))
				legs.append(joint)
		shape(n,Vector3(0,y+.079,.524),Vector3(.065,.122,.07),wool).rotation.x=.82 if goat else -.32
		n.position=Vector3(p.x,w.ground(p.x,p.y),p.y)
		n.scale=Vector3.ONE*rng.randf_range(.79,1.12)
		animals.append({"node":n,"center":p,"phase":rng.randf_range(0,TAU),"neck":neck,"legs":legs})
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
		n.rotation.y=phase-PI/2
		a.neck.rotation.x=-.27-.45*sin(clock*.88+a.phase)
		a.neck.rotation.y=.14*cos(clock*.74+a.phase)
		for k in range(4):a.legs[k].rotation.x=sin(clock*3.3+a.phase)*.19*(1 if k in [0,3] else -1)
	for b in birds:
		var phase=b.phase+clock*.17
		var position2=Vector2(focus.x+cos(phase)*48,focus.z+sin(phase)*48)
		b.node.position=Vector3(position2.x,maxf(focus.y,world.ground(position2.x,position2.y))+16+sin(phase*2)*3,position2.y)
		b.node.rotation.y=phase+PI/2
		b.left.rotation.z=sin(clock*8+b.phase)*.6
		b.right.rotation.z=-b.left.rotation.z
	for n in camp:n.visible=n.position.distance_to(focus)<150
