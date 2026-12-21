extends RefCounted
const Details=preload("res://steppe_details.gd")
static var shells:Dictionary={}
static var cloth:ShaderMaterial

static func add_piece(parent:Node3D,mesh:Mesh,p:Vector3,m:Material)->MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=m
	node.position=p
	parent.add_child(node)
	return node

static func box(parent:Node3D,p:Vector3,size:Vector3,m:Material)->MeshInstance3D:
	var mesh=BoxMesh.new()
	mesh.size=size
	return add_piece(parent,mesh,p,m)

static func ring(parent:Node3D,bottom:float,top:float,y:float,h:float,m:Material)->MeshInstance3D:
	var mesh=CylinderMesh.new()
	mesh.radial_segments=64
	mesh.top_radius=top
	mesh.bottom_radius=bottom
	mesh.height=h
	return add_piece(parent,mesh,Vector3(0,y,0),m)

static func felt()->ShaderMaterial:
	if not cloth:
		cloth=ShaderMaterial.new()
		cloth.shader=preload("res://felt.gdshader")
	return cloth

static func ger()->Node3D:
	var parent=Node3D.new()
	if not shells.is_empty():
		for piece in shells.values():
			add_piece(parent,piece[0],piece[1],piece[2]).rotation=piece[3]
		return parent
	var red=Details.wood(Color("#9d3721"))
	var blue=Details.wood(Color("#16444a"))
	var leather=Details.wood(Color("#492c20"))
	var gold=Details.wood(Color("#d99240"))
	ring(parent,3.04,3.0,.73,1.91,felt())
	ring(parent,3.08,3.05,.035,.26,leather)
	for y in [.26,.94,1.53]:ring(parent,3.057,3.057,y,.056,leather)
	ring(parent,3.085,3.085,1.67,.155,red)
	ring(parent,3.09,3.09,1.742,.032,gold)
	ring(parent,3.13,.69,2.245,1.00,felt())
	ring(parent,.74,.68,2.77,.105,red)
	ring(parent,.58,.58,2.81,.046,leather)
	for j in range(10):
		var t=TAU*j/10
		var strap=box(parent,Vector3(sin(t)*1.91,2.255,cos(t)*1.91),Vector3(.055,.023,2.63),leather)
		strap.rotation=Vector3(.39,t,0)
	ring(parent,.073,.07,3.13,1.47,leather).position.x=.9
	box(parent,Vector3(0,.92,3.03),Vector3(1.37,1.84,.19),red)
	box(parent,Vector3(0,.845,3.132),Vector3(1.10,1.57,.055),blue)
	for side in [-1,1]:
		for y in [.47,1.212]:
			box(parent,Vector3(side*.26,y,3.17),Vector3(.445,.67,.048),gold)
			box(parent,Vector3(side*.26,y,3.20),Vector3(.392,.605,.033),red)
			box(parent,Vector3(side*.26,y,3.23),Vector3(.197,.197,.025),gold).rotation.z=PI/4
			box(parent,Vector3(side*.26,y,3.25),Vector3(.128,.128,.023),blue).rotation.z=PI/4
	for n in parent.get_children():
		shells[n.get_index()]=[n.mesh,n.position,n.material_override,n.rotation]
	return parent

static func canopy(parent:Node3D,p:Vector3)->void:
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(36):
		for j in range(12):
			for step in [Vector2(0,0),Vector2(0,1),Vector2(1,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]:
				var u=(j+step.x)/12.
				var v=(i+step.y)/36.
				st.set_uv(Vector2(u,v))
				st.add_vertex(Vector3((u-.5)*5.91,1.08*absf(sin(u*PI))-.42*absf(sin(v*3*PI))+.045*sin(v*TAU*17),(v-.5)*17.1))
	st.generate_normals()
	add_piece(parent,st.commit(),p,felt())
	for side in [-1,1]:
		box(parent,p+Vector3(side*2.9,-.12,0),Vector3(.13,.23,17.1),Details.wood(Color("#874723")))
		for z in [-8.45,-2.82,2.82,8.45]:
			box(parent,p+Vector3(side*2.88,-2.43,z),Vector3(.13,4.86,.14),Details.wood(Color("#6e3522")))
