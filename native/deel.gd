extends RefCounted
## Original Mongolian garment geometry, mounted to the humanoid's own bones.
## No foreign costume or imported headwear is used.
static func mat(c:Color,rough:=0.62,metal:=0.0)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=c
	m.roughness=rough
	m.metallic=metal
	return m

static func part(parent:Node3D,m:Mesh,p:Vector3,material:Material)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=m
	n.material_override=material
	parent.add_child(n)
	n.position=p
	return n

static func sphere(parent:Node3D,p:Vector3,scale:Vector3,material:Material)->MeshInstance3D:
	var mesh:=SphereMesh.new()
	mesh.radius=0.5
	mesh.height=1.0
	mesh.radial_segments=24
	mesh.rings=12
	var n:=part(parent,mesh,p,material)
	n.scale=scale
	return n

static func tube(parent:Node3D,a:Vector3,b:Vector3,r1:float,r2:float,m:Material)->MeshInstance3D:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=r2
	mesh.bottom_radius=r1
	mesh.height=a.distance_to(b)
	mesh.radial_segments=20
	var n:=part(parent,mesh,(a+b)*0.5,m)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

static func strip(parent:Node3D,a:Vector3,b:Vector3,m:Material,width:=0.011)->void:
	tube(parent,a,b,width,width,m)

static func ring_mesh(parent:Node3D,rings:Array,material:Material)->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=32
	for k in range(rings.size()-1):
		var r:Vector3=rings[k]
		var t:Vector3=rings[k+1]
		for i in range(n):
			var a:=TAU*float(i)/n
			var b:=TAU*float(i+1)/n
			var v0:=Vector3(cos(a)*r.x,r.y,sin(a)*r.z)
			var v1:=Vector3(cos(b)*r.x,r.y,sin(b)*r.z)
			var v2:=Vector3(cos(a)*t.x,t.y,sin(a)*t.z)
			var v3:=Vector3(cos(b)*t.x,t.y,sin(b)*t.z)
			for v in [v0,v2,v1,v1,v2,v3]:
				st.add_vertex(v)
	st.generate_normals()
	var mm:=material.duplicate() as BaseMaterial3D
	if mm:
		mm.cull_mode=BaseMaterial3D.CULL_DISABLED
		return part(parent,st.commit(),Vector3.ZERO,mm)
	return part(parent,st.commit(),Vector3.ZERO,material)

static func attach(skeleton:Skeleton3D,bone:String)->BoneAttachment3D:
	var a:=BoneAttachment3D.new()
	a.bone_name=bone
	skeleton.add_child(a)
	return a

static func recolor(n:Node,c:Color)->void:
	if n is MeshInstance3D and n.mesh:
		for i in range(n.mesh.get_surface_count()):
			var base:Material=n.mesh.surface_get_material(i)
			if base is StandardMaterial3D:
				var key:=base.resource_name.to_lower()
				if "tee" in key or "denim" in key or "sneaker" in key or "sole" in key:
					var m:=base.duplicate() as StandardMaterial3D
					m.albedo_color=c if "tee" in key else Color("#25211d")
					n.set_surface_override_material(i,m)
	for child in n.get_children():
		recolor(child,c)

static func mount(skeleton:Skeleton3D,human:Node3D,c:Color)->void:
	if not skeleton:
		return
	recolor(human,c)
	var silk:=mat(c,0.47)
	var trim:=mat(Color("#e8bb57"),0.32,0.24)
	var dark:=mat(Color("#171b25"),0.58)
	var boot:=mat(Color("#382a24"),0.59)
	var sash:=mat(Color("#ce8b31"),0.48)
	var red:=mat(Color("#b62b24"),0.40)
	# Deel body, high collar, asymmetric overlapping front and gold piping.
	var torso:=attach(skeleton,"Spine")
	ring_mesh(torso,[Vector3(0.225,-0.14,0.149),Vector3(0.218,0.00,0.151),Vector3(0.245,0.17,0.155),Vector3(0.253,0.34,0.145),Vector3(0.145,0.45,0.108),Vector3(0.086,0.51,0.089)],silk)
	ring_mesh(torso,[Vector3(0.096,0.43,0.09),Vector3(0.091,0.50,0.087)],dark)
	ring_mesh(torso,[Vector3(0.096,0.49,0.09),Vector3(0.096,0.505,0.09)],trim)
	# Front and back edges: Mongolian right-fold fastening, not Chinese-style closures.
	strip(torso,Vector3(-0.075,0.46,0.105),Vector3(0.19,0.30,0.126),trim)
	strip(torso,Vector3(0.19,0.30,0.126),Vector3(0.18,-0.08,0.105),trim)
	for i in range(4):
		sphere(torso,Vector3(0.18,0.25-i*0.073,0.14),Vector3(0.025,0.025,0.018),trim)
	# Broad woven sash and rows of repeated geometric 'alkhan khee' trim.
	ring_mesh(torso,[Vector3(0.228,-0.12,0.155),Vector3(0.228,-0.035,0.155)],sash)
	for y in [-0.12,-0.04]:
		ring_mesh(torso,[Vector3(0.233,y,0.159),Vector3(0.233,y+0.014,0.159)],trim)
	for i in range(7):
		var x:float=-0.15+i*0.045
		strip(torso,Vector3(x,-0.10,0.163),Vector3(x+0.025,-0.075,0.163),dark,0.004)
		strip(torso,Vector3(x+0.025,-0.075,0.163),Vector3(x+0.038,-0.10,0.163),dark,0.004)
	# Sleeves rotate with the individual arm bones; wide cuffs with gilded edging.
	for side in ["L","R"]:
		var sign_side:=1.0 if side=="L" else -1.0
		var upper:=attach(skeleton,"UpperArm_"+side)
		var lower:=attach(skeleton,"LowerArm_"+side)
		var arm_tip:=Vector3(sign_side*0.193,-0.230,0)
		var fore_tip:=Vector3(sign_side*0.167,-0.199,0)
		tube(upper,Vector3.ZERO,arm_tip,0.105,0.080,silk)
		tube(lower,Vector3.ZERO,fore_tip*0.88,0.081,0.064,silk)
		tube(lower,fore_tip*0.82,fore_tip*1.04,0.069,0.069,dark)
		tube(lower,fore_tip*0.99,fore_tip*1.05,0.072,0.072,trim)
		# Deel skirts cover the thighs, separate panels permit a riding pose.
		var thigh:=attach(skeleton,"UpperLeg_"+side)
		var shin:=attach(skeleton,"LowerLeg_"+side)
		tube(thigh,Vector3(0,0.04,0),Vector3(0,-0.31,0.012),0.151,0.123,silk)
		tube(thigh,Vector3(0,-0.30,0.012),Vector3(0,-0.335,0.014),0.126,0.126,trim)
		tube(shin,Vector3(0,-0.02,0),Vector3(0,-0.43,-0.025),0.101,0.083,boot)
		tube(shin,Vector3(0,-0.025,0),Vector3(0,-0.065,0),0.105,0.105,trim)
		var foot:=attach(skeleton,"Foot_"+side)
		sphere(foot,Vector3(0,-0.012,0.055),Vector3(0.17,0.13,0.25),boot)
		sphere(foot,Vector3(0,0.018,0.15),Vector3(0.16,0.12,0.12),boot)
	# Traditional Mongolian toortsog: close-fitting rounded fabric crown,
	# small red knot, gold border. No Qing/Chinese mandarin hat or winged hat.
	var head:=attach(skeleton,"Head")
	sphere(head,Vector3(0,0.145,0),Vector3(0.239,0.17,0.237),silk)
	ring_mesh(head,[Vector3(0.117,0.089,0.12),Vector3(0.119,0.12,0.12)],dark)
	ring_mesh(head,[Vector3(0.121,0.115,0.122),Vector3(0.121,0.126,0.122)],trim)
	for i in range(8):
		var a:=float(i)*TAU/8
		var p:=Vector3(cos(a)*0.108,0.143,sin(a)*0.108)
		strip(head,p,Vector3(cos(a)*0.058,0.211,sin(a)*0.058),trim,0.004)
	sphere(head,Vector3(0,0.23,0),Vector3(0.043,0.047,0.043),red)
