extends RefCounted
const Camp=preload("res://encampment.gd")
const Details=preload("res://steppe_details.gd")
const ORANGE=Color("#f14d19")
const PALE=Color("#ffe8ae")
const TEAL=Color("#086d6d")
static var mats={}
static var straw:ShaderMaterial
static var fixtures:Dictionary={}

# Bake rigid parts in the obstacle's local coordinates, keeping one surface per material.
# A whole bale can still roll. Individual flags at river crossings remain separate.
static func instance(parent:Node3D,p:Vector3,key:String)->Node3D:
	var node=MeshInstance3D.new()
	node.mesh=fixtures[key]
	node.position=p
	parent.add_child(node)
	return node
static func bake(group:Node3D,key:String)->Node3D:
	var batch={}
	for child in group.find_children("*","MeshInstance3D",true,false):
		var mat=child.material_override
		if not batch.has(mat):
			var surface=SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			batch[mat]=surface
		var relative=child.transform
		var up=child.get_parent()
		while up!=group:
			relative=up.transform*relative
			up=up.get_parent()
		batch[mat].append_from(child.mesh,0,relative)
	var mesh=ArrayMesh.new()
	for mat in batch:
		batch[mat].set_material(mat)
		batch[mat].commit(mesh)
	fixtures[key]=mesh
	var copy=instance(group.get_parent(),group.position,key)
	group.free()
	return copy

static func tint(c:Color)->StandardMaterial3D:
	if not mats.has(c):
		var m=StandardMaterial3D.new()
		m.albedo_color=c
		m.roughness=.72
		mats[c]=m
	return mats[c]
static func hay()->ShaderMaterial:
	if not straw:
		straw=ShaderMaterial.new()
		straw.shader=preload("res://straw.gdshader")
	return straw
static func row_kind(index:int,seed_value:int)->int:
	# Introduce one low jump, then mirror the passing line on consecutive attempts.
	var plan=[2,0,3,1,7,5,4,6]
	return plan[(index+2*posmod(seed_value,4))%8]
static func clearance(obstacle:Dictionary)->float:
	return float(obstacle.get("clear",1.32))
static func rolling_x(time:float,d:float)->float:
	return sin(time*.94+d)*4.85
static func cluster(parent:Node3D,p:Vector3)->Node3D:
	var group=Node3D.new()
	parent.add_child(group)
	group.position=p
	return group
static func marker(parent:Node3D,x:float,side:int,water:bool=false)->void:
	var root=cluster(parent,Vector3(x,0,0))
	var c=tint(TEAL if water else ORANGE)
	var cream=tint(PALE)
	Camp.box(root,Vector3(0,.78,0),Vector3(.084,1.76,.084),Details.wood(Color("#60391e")))
	Camp.box(root,Vector3(0,1.53,0),Vector3(.096,.31,.096),cream)
	Camp.box(root,Vector3(.255*side,1.36,0),Vector3(.51,.37,.04),c)
	for k in [-1,1]:
		var stripe=Camp.box(root,Vector3(.26*side,1.36+k*.065,.027),Vector3(.158,.048,.02),cream)
		stripe.rotation.z=side*k*.66
static func jump(parent:Node3D,p:Vector3,high:bool)->Node3D:
	var key="brush" if high else "timber"
	if fixtures.has(key):return instance(parent,p,key)
	var n=cluster(parent,p)
	var post=Details.wood(Color("#69361e"))
	var pale=tint(PALE)
	var paint=tint(ORANGE)
	for sign_x in [-1,1]:
		marker(n,sign_x*7.15,sign_x)
		for x in [2.48,6.03]:
			var brace=Camp.box(n,Vector3(x*sign_x,.25,-.16),Vector3(.16,.73,.19),post)
			brace.rotation.x=-.36
	for j in range(2):
		var bar=Camp.ring(n,.127,.128,.145+j*(.41 if high else .25),14.5,post)
		bar.rotation.z=PI/2
		for x in [-6,-3,0,3,6]:
			var sleeve=Camp.ring(n,.132,.132,bar.position.y,.89,paint if (j==1) else pale)
			sleeve.position.x=x
			sleeve.rotation.z=PI/2
	if high:
		for i in range(9):
			var cut=Camp.box(n,Vector3((i-4)*1.59,.27,.062),Vector3(1.575,.55+.07*sin(i*4.),.55),hay())
			cut.rotation.z=.025*cos(i*7.)
	for x in [-4.5,-1.5,1.5,4.5]:
		var panel=Camp.box(n,Vector3(x,.33,.21 if not high else .36),Vector3(.47,.43,.05),paint)
		for side in [-1,1]:
			var v=Camp.box(n,panel.position+Vector3(.082*side,0,.035),Vector3(.078,.28,.023),pale)
			v.rotation.z=side*.74
	return bake(n,key)
static func wall(parent:Node3D,p:Vector3,direction:int)->Node3D:
	var key="straw"+str(direction)
	if fixtures.has(key):return instance(parent,p,key)
	var n=cluster(parent,p)
	for j in range(2):
		var base=Camp.box(n,Vector3(0,.32+.59*j,0),Vector3(2.26,.6,1.08),hay())
		base.rotation.y=.06*sin(j*3.+direction)
		for sign_x in [-1,1]:Camp.box(n,Vector3(.71*sign_x,base.position.y,0),Vector3(.048,.624,1.21),tint(Color("#674426")))
	Camp.box(n,Vector3(0,.76,.623),Vector3(1.12,.57,.046),tint(TEAL))
	for x in [-.25,.16]:
		for side in [-1,1]:
			var arrow=Camp.box(n,Vector3(x,.76+side*.094,.656),Vector3(.32,.088,.028),tint(PALE))
			arrow.rotation.z=-side*direction*.7
	return bake(n,key)
static func roll(parent:Node3D,p:Vector3)->Node3D:
	var key="roll"
	if fixtures.has(key):return instance(parent,p+Vector3.UP*.76,key)
	var n=cluster(parent,p+Vector3.UP*.76)
	var bale=Camp.ring(n,.77,.77,0,1.26,hay())
	bale.rotation.x=PI/2
	for s in [-1,1]:
		var band=Camp.ring(n,.787,.787,0,.098,tint(ORANGE))
		band.position.z=.416*s
		band.rotation.x=PI/2
		var stripe=Camp.box(n,Vector3(0,0,.64*s),Vector3(1.31,.092,.024),tint(ORANGE))
	return bake(n,key)
