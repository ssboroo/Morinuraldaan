extends Node3D
# A single draw batch per additional racer. Geometry is shared across the field.
static var sphere:SphereMesh
var batch:MultiMesh
var phase:=0.0
var tick:=0.0
func part(i:int,p:Vector3,s:Vector3,angle:float=0.0)->void:
	batch.set_instance_transform(i,Transform3D(Basis(Vector3.RIGHT,angle)*Basis.from_scale(s),p))
func build(coat:Color,shirt:Color,number:int,_variant:int)->void:
	phase=number*2.4
	if not sphere:
		sphere=SphereMesh.new()
		sphere.radius=1
		sphere.height=2
		sphere.radial_segments=8
		sphere.rings=4
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.86
		sphere.material=mat
	batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	batch.mesh=sphere
	batch.instance_count=20
	batch.custom_aabb=AABB(Vector3(-1,-.4,-2),Vector3(2,3.5,4))
	var view=MultiMeshInstance3D.new()
	view.multimesh=batch
	add_child(view)
	for i in range(20):
		var c=coat
		if i in [3,4,5,9,11,13,15,16,17]:c=coat.darkened(.58)
		if i in [6,18,19]:c=shirt
		if i==7:c=Color("#c98d61")
		batch.set_instance_color(i,c)
	part(0,Vector3(0,1,0),Vector3(.34,.39,.86))
	part(1,Vector3(0,1.33,-.68),Vector3(.21,.54,.27),-.68)
	part(2,Vector3(0,1.62,-1.05),Vector3(.16,.18,.33),-.44)
	part(3,Vector3(0,1.44,-.61),Vector3(.14,.47,.135),-.68)
	part(4,Vector3(0,1.34,0),Vector3(.35,.10,.4))
	part(5,Vector3(0,.77,.9),Vector3(.09,.45,.10),-.4)
	for side in [-1,1]:
		part(16 if side<0 else 17,Vector3(side*.32,1.12,0),Vector3(.08,.33,.1),.28)
		part(18 if side<0 else 19,Vector3(side*.16,1.59,-.34),Vector3(.07,.075,.3),-.42)
	animate(.1,0,false,0)
func animate(dt:float,speed:float,airborne:bool,_turn:float,_vertical:float=0)->void:
	tick+=dt
	if tick<.032:return
	phase+=tick*speed*1.18
	tick=0
	var k=clampf(speed/8,0,1)
	var bob=sin(phase)*.05*k
	part(6,Vector3(0,1.62+bob,-.13),Vector3(.19,.32,.16),-.46)
	part(7,Vector3(0,1.98+bob,-.31),Vector3(.13,.16,.14))
	for i in range(4):
		var front=i<2
		var hip=Vector3(.19 if i%2 else -.19,.92,-.51 if front else .51)
		var swing=phase+(0.0 if front else PI)+float(i%2)*.85
		var a=(-.95 if front else .85) if airborne else sin(swing)*.72*k
		var b=a+(.95 if front else -.65)*maxf(0,cos(swing))*k
		var knee=hip+Vector3(0,-.45,0).rotated(Vector3.RIGHT,a)
		part(8+i*2,(hip+knee)*.5,Vector3(.105,.29,.125),a)
		part(9+i*2,knee+Vector3(0,-.23,0).rotated(Vector3.RIGHT,b),Vector3(.064,.245,.069),b)
func contact_shadow(_air:float)->void:
	pass
