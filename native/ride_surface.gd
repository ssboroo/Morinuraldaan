extends Node3D
const IK=preload("res://hoof_ik.gd")
var solved_contacts:int=0
## Bounded footprint and impact pool; pressure events are sampled from four animated hoof bones.
const CAP=96
var world:Node
var horse:Node3D
var ids:Array[int]=[]
var previous:Array[float]=[]
var base_height:Array[float]=[]
var last_positions:Array[Vector3]=[]
var prints:Array[MeshInstance3D]=[]
var bursts:Array[Node3D]=[]
var cursor=0
var burst_cursor=0
var ripples:Array[Dictionary]=[]
var ripple_cursor=0
var total_contacts=0
var elapsed=0.0
var last_contact=-10.0
var last_phase=0.0
var body_lift:float=0.0
var dry:ShaderMaterial
var damp:ShaderMaterial
func setup(w:Node,h:Node3D)->void:
	world=w
	horse=h
	dry=ShaderMaterial.new()
	dry.shader=preload("res://hoofprint.gdshader")
	damp=dry.duplicate()
	damp.set_shader_parameter("tint",Color(.07,.05,.025,.69))
	for name in ["Front_Hoof_L","Front_Hoof_R","Hind_Hoof_L","Hind_Hoof_R"]:
		var id:int=horse.horse_skeleton.find_bone(name) if horse.horse_skeleton else -1
		if id>=0:
			ids.append(id)
			var p=hoof_position(id)
			var y=p.y-world.ground(p.x,p.z)
			previous.append(y)
			base_height.append(y)
			last_positions.append(p-Vector3(100,0,0))
	var plane=PlaneMesh.new()
	plane.size=Vector2(.15,.17)
	for i in range(CAP):
		var m=MeshInstance3D.new()
		m.mesh=plane
		m.material_override=dry
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.hide()
		add_child(m)
		prints.append(m)
	var ripple_mesh=PlaneMesh.new()
	ripple_mesh.size=Vector2(2.0,2.0)
	for i in range(12):
		var node=MeshInstance3D.new()
		node.mesh=ripple_mesh
		var material=ShaderMaterial.new()
		material.shader=preload("res://hoof_ripple.gdshader")
		node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		node.hide()
		ripples.append({"node":node,"age":2.0})
	for i in range(8):
		var gpu=RenderingServer.get_current_rendering_method()=="forward_plus" and DisplayServer.get_name()!="headless"
		var emitter:Node3D=GPUParticles3D.new() if gpu else CPUParticles3D.new()
		emitter.amount=10
		emitter.lifetime=.48
		emitter.one_shot=true
		emitter.explosiveness=.82
		emitter.local_coords=false
		if gpu:
			var p=ParticleProcessMaterial.new()
			p.direction=Vector3.UP
			p.spread=75
			p.initial_velocity_min=.5
			p.initial_velocity_max=2.4
			p.gravity=Vector3(0,-2,0)
			p.scale_min=.045
			p.scale_max=.105
			emitter.process_material=p
			emitter.visibility_aabb=AABB(Vector3(-4,-2,-4),Vector3(8,6,8))
		else:
			emitter.direction=Vector3.UP
			emitter.spread=75
			emitter.initial_velocity_min=.5
			emitter.initial_velocity_max=2.4
			emitter.gravity=Vector3(0,-2,0)
			emitter.scale_amount_min=.045
			emitter.scale_amount_max=.105
		var mesh=QuadMesh.new()
		mesh.size=Vector2(1,1)
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(.58,.43,.25,.5)
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var gradient=Gradient.new()
		gradient.colors=PackedColorArray([Color(1,1,1,.85),Color(1,1,1,0)])
		var tex=GradientTexture2D.new()
		tex.gradient=gradient
		tex.fill=GradientTexture2D.FILL_RADIAL
		tex.fill_from=Vector2(.5,.5)
		tex.fill_to=Vector2(1,.5)
		mat.albedo_texture=tex
		mesh.material=mat
		var water_mesh=SphereMesh.new()
		water_mesh.radius=.5
		water_mesh.height=1.0
		water_mesh.radial_segments=6
		water_mesh.rings=3
		var water_material=StandardMaterial3D.new()
		water_material.albedo_color=Color(.69,.86,.91,.65)
		water_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		water_material.roughness=.18
		water_mesh.material=water_material
		emitter.set_meta("dust_mesh",mesh)
		emitter.set_meta("water_mesh",water_mesh)
		if gpu:emitter.draw_pass_1=mesh
		else:emitter.mesh=mesh
		emitter.emitting=false
		add_child(emitter)
		bursts.append(emitter)
func hoof_position(id:int)->Vector3:
	return horse.horse_skeleton.to_global(horse.horse_skeleton.get_bone_global_pose(id).origin)
func update(dt:float,speed:float,air:float)->bool:
	elapsed+=dt
	for ripple in ripples:
		if ripple.age<1:
			ripple.age+=dt/.9
			ripple.node.material_override.set_shader_parameter("age",ripple.age)
			if ripple.age>=1:ripple.node.hide()
	var hit=false
	if speed>.8 and air<.04:
		for i in range(ids.size()):
			var p=hoof_position(ids[i])
			var h=p.y-world.ground(p.x,p.z)
			var threshold=base_height[i]+.075
			if previous[i]>threshold and h<=threshold and p.distance_to(last_positions[i])>.23:
				emit_contact(p,speed)
				last_positions[i]=p
				hit=true
			previous[i]=h
		# Some authored rigs use hoof pivots well above contact. Phase fallback
		# avoids silent gallop while retaining projected bone locations.
		var phase:float=horse.gait_phase
		if elapsed-last_contact>.25 and floori(phase*4)!=floori(last_phase*4) and not hit:
			var i=floori(phase*4)%maxi(ids.size(),1)
			var p:Vector3=hoof_position(ids[i]) if ids.size()>0 else horse.global_position
			emit_contact(p,speed)
			hit=true
		last_phase=phase
	else:
		for i in range(ids.size()):
			var p=hoof_position(ids[i])
			previous[i]=p.y-world.ground(p.x,p.z)
	return hit
func emit_contact(p:Vector3,speed:float)->void:
	total_contacts+=1
	last_contact=elapsed
	var height:float=world.ground(p.x,p.z)
	var wet=height<.28
	var rainy=world.weather_mode==2 or world.wetness>.25
	var normal:Vector3=world.surface_normal(p.x,p.z)
	if not wet:
		var stamp=prints[cursor]
		cursor=(cursor+1)%CAP
		var forward=(-horse.global_transform.basis.z).slide(normal).normalized()
		var right=normal.cross(-forward).normalized()
		stamp.global_transform=Transform3D(Basis(right,normal,-forward),Vector3(p.x,height+.024,p.z))
		stamp.material_override=damp if rainy else dry
		stamp.show()
	else:
		var ripple=ripples[ripple_cursor]
		ripple_cursor=(ripple_cursor+1)%ripples.size()
		ripple.age=0.0
		ripple.node.global_position=Vector3(p.x,.292,p.z)
		ripple.node.material_override.set_shader_parameter("age",0.0)
		ripple.node.show()
	var burst=bursts[burst_cursor]
	burst_cursor=(burst_cursor+1)%bursts.size()
	burst.global_position=Vector3(p.x,maxf(height,.28) if wet else height+.025,p.z)
	var selected=burst.get_meta("water_mesh") if wet else burst.get_meta("dust_mesh")
	var material:StandardMaterial3D=selected.material
	material.albedo_color=Color(.69,.86,.91,.65) if wet else (Color(.24,.17,.10,.62) if rainy else Color(.58,.43,.25,.45))
	if burst is GPUParticles3D:
		burst.draw_pass_1=selected
		var pp=burst.process_material
		pp.scale_min=.024 if wet else .07
		pp.scale_max=.060 if wet else .19
		pp.initial_velocity_max=clampf(speed*.18,.8,2.8)
		pp.gravity=Vector3(0,-8.5 if wet else -2.2,0)
	else:
		burst.mesh=selected
		burst.scale_amount_min=.024 if wet else .07
		burst.scale_amount_max=.060 if wet else .19
		burst.initial_velocity_max=clampf(speed*.18,.8,2.8)
		burst.gravity=Vector3(0,-8.5 if wet else -2.2,0)
	burst.restart()
	burst.emitting=true


# Bounded vertical fit of the grounded pose to the lowest two hoof pivots.
# This is stance correction, not a full inverse-kinematics solver.
func fit_ground(dt:float,air:float)->float:
	if air>.02 or ids.size()<2:
		body_lift=lerpf(body_lift,0.0,clampf(dt*12,0,1))
		return 0.0 if air>.02 else body_lift
	var errors:Array[float]=[]
	for i in range(ids.size()):
		var p=hoof_position(ids[i])
		errors.append(world.ground(p.x,p.z)+base_height[i]-p.y)
	errors.sort()
	var support=(errors[-1]+errors[-2])*.5
	body_lift=lerpf(body_lift,clampf(support,-.10,.18),1.0-exp(-dt*8.0))
	return body_lift


func apply_ik(air:float)->void:
	if air>.015 or not is_instance_valid(horse.horse_skeleton):return
	var sk:Skeleton3D=horse.horse_skeleton
	for i in range(ids.size()):
		var p=hoof_position(ids[i])
		var surface:float=world.ground(p.x,p.z)+base_height[i]
		var offset=surface-p.y
		if absf(offset)>.25 or absf(offset)<.006:continue
		if previous[i]>base_height[i]+.18:continue
		var cannon=sk.get_bone_parent(ids[i])
		if cannon<0:continue
		var lower=sk.get_bone_parent(cannon)
		if IK.solve(sk,lower,cannon,ids[i],p+Vector3.UP*clampf(offset,-.14,.14),.65):solved_contacts+=1
