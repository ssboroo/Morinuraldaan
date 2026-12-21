extends RefCounted
# Branches and tuft meshes are generated once and shared across both world modes.
static var pines:Array[ArrayMesh]=[]
static var sward:ArrayMesh
static var pebbles:ArrayMesh
static var boards:Dictionary={}

static func wood(tint:Color)->ShaderMaterial:
	if not boards.has(tint):
		var m=ShaderMaterial.new()
		m.shader=preload("res://cedar.gdshader")
		m.set_shader_parameter("stain",tint)
		boards[tint]=m
	return boards[tint]

static func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,tint:Color,n:Vector3)->void:
	st.set_normal(n)
	st.set_color(tint.darkened(.22))
	st.add_vertex(a)
	st.set_color(tint)
	st.add_vertex(b)
	st.set_color(tint.lightened(.035))
	st.add_vertex(c)

static func pine_mesh(index:int)->ArrayMesh:
	var r=RandomNumberGenerator.new()
	r.seed=786+index*57
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark=Color("#644731")
	var axis=Vector3(r.randf_range(-.28,.28),8,.08)
	for i in range(10):
		var a=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/10)
		var b=Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/10)
		tri(st,a*.14-Vector3.UP*.3,axis,b*.14-Vector3.UP*.3,bark,a)
	var hue=[Color("#314933"),Color("#4c5930"),Color("#284338"),Color("#465837")][index]
	for j in range(106):
		var t=j/106.0
		var start=axis*(.17+t*.82)
		var ray=Vector3.RIGHT.rotated(Vector3.UP,j*2.399+r.randf_range(-.31,.31))
		var side=ray.cross(Vector3.UP)
		var length=(1.0-t)*r.randf_range(1.1,2.25)+.08
		var tip=start+ray*length+Vector3.UP*(t*.61-.32+r.randf_range(-.18,.14))
		var c=hue.lerp(Color("#858949"),r.randf_range(.02,.24)+t*.15)
		tri(st,start+Vector3.UP*.04,start-Vector3.UP*.04,tip,bark,side)
		for k in range(14):
			var u=k/14.0
			var root=start.lerp(tip,u)-Vector3.UP*.12*sin(u*PI)
			var branch=ray*.41+side*(1.0 if k%2 else -1.0)*(.65-u*.35)
			var end=root+branch*(.42+length*.27)*(1.0-u*.45)+Vector3.UP*r.randf_range(-.18,.12)
			var width=ray*(.085+.11*(1.0-u))
			var normal=(branch+Vector3.UP*1.7).normalized()
			tri(st,root-width,end,root+width,c,normal)
			tri(st,root-Vector3.UP*.16,end+Vector3.UP*.03,root+Vector3.UP*.13,c.darkened(.15),normal)
			for v in range(3):
				var q=root.lerp(end,v*.25)
				tri(st,q-width*.55,q+branch*.29+Vector3.UP*r.randf_range(.08,.28),q+width*.6,c,normal)
	var mesh=st.commit()
	var m=StandardMaterial3D.new()
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo=true
	m.vertex_color_is_srgb=true
	m.roughness=.89
	mesh.surface_set_material(0,m)
	return mesh

static func tree(parent:Node3D,p:Vector3,tall:float,yaw:float)->MeshInstance3D:
	if pines.is_empty():
		for j in range(4):pines.append(pine_mesh(j))
	var n=MeshInstance3D.new()
	n.mesh=pines[absi(int(p.x*17+p.z*5))%4]
	n.position=p
	n.rotation.y=yaw
	n.scale=Vector3.ONE*tall/8.0
	n.visibility_range_end=210
	parent.add_child(n)
	return n

static func grass()->ArrayMesh:
	if sward:return sward
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(24):
		var dir=Vector3.RIGHT.rotated(Vector3.UP,j*2.39996)
		var root=dir*(.09+.14*sin(j*3.35))-Vector3.UP*.04
		var tip=root+Vector3.UP*(.32+sin(j*8.14)*.13)+dir*.14
		var mid=root.lerp(tip,.6)+Vector3.UP*.073
		var dx=dir.cross(Vector3.UP)*(.009+.005*cos(j))
		var c=Color.WHITE.lerp(Color("#f4b454"),.26+.25*sin(j*3.4))
		var normal=(Vector3.UP+dir*.64).normalized()
		tri(st,root-dx,root+dx,mid+dx*.57,c,normal)
		tri(st,root-dx,mid+dx*.57,mid-dx*.57,c,normal)
		tri(st,mid-dx*.57,mid+dx*.57,tip,c,normal)
	sward=st.commit()
	return sward

static func gravel()->ArrayMesh:
	if pebbles:return pebbles
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(7):
		var a=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/7)
		var b=Vector3.RIGHT.rotated(Vector3.UP,TAU*(j+1)/7)
		tri(st,a,b,Vector3(.18,.72,.21),Color("#958572"),(a+Vector3.UP).normalized())
	pebbles=st.commit()
	var m=StandardMaterial3D.new()
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo=true
	m.vertex_color_is_srgb=true
	m.roughness=.95
	pebbles.surface_set_material(0,m)
	return pebbles

static var fieldstone:StandardMaterial3D
static func stone()->StandardMaterial3D:
	if not fieldstone:
		fieldstone=StandardMaterial3D.new()
		fieldstone.albedo_texture=preload("res://assets/rock/textures/rock_07_diff_1k.jpg")
		fieldstone.normal_enabled=true
		fieldstone.normal_texture=preload("res://assets/rock/textures/rock_07_nor_gl_1k.jpg")
		fieldstone.normal_scale=.65
		fieldstone.roughness=.94
		fieldstone.metallic_specular=.17
	return fieldstone
