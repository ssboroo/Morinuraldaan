extends Node3D
## Original articulated, procedural horse and rider.
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var ankles: Array[Node3D] = []
var tail: Node3D
var rest_width:=1.0
var mane_ids:Array[int]=[]
var mane_ready:=false
var trunk: Node3D
var rider: Node3D
var mount: Node3D
var stirrups:Array[MeshInstance3D]=[]
var stirrup_leathers:Array[MeshInstance3D]=[]
var mount_z:=0.20
var seat_rest_world:=Vector3.ZERO
const HORSES = [
	preload("res://assets/bay-horse.glb"),
	preload("res://assets/race-horse.glb"),
	preload("res://assets/arabian-horse.glb"),
	preload("res://assets/friesian-horse.glb")
]
const HUMAN = preload("res://assets/mongol-rider-rig.glb")
const Deel=preload("res://deel.gd")
const MotionImport=preload("res://motion_import.gd")
var external_motion_clips:int=0
var visual: Node3D
var user_horse:=false
var human: Node3D
var human_skeleton: Skeleton3D
var rider_anim:AnimationPlayer
var rider_clips:Dictionary={}
var headgear:Array[MeshInstance3D]=[]
var fittings:Array[MeshInstance3D]=[]
var reins:Array[MeshInstance3D]=[]
var reins_material:StandardMaterial3D
var horse_skeleton: Skeleton3D
var seat_rest := Vector3.ZERO
var seat_height := 1.63
var seat_bone := -1
var anim: AnimationPlayer
var elapsed := 0.0
var coat: Color
var saddle_visual:Node3D
var equipment_ornaments:Node3D
var horse_color_index:=0
var shadow_mesh:MeshInstance3D
var phase_offset:=0.0
var gait_phase:float=0.0
var last_gait:String="Idle"
var ground_pitch:float=0.0
var ground_roll:float=0.0
var landing_compression:float=0.0
var previous_airborne=false
var animation_speed:float=1.0
var dynamics=preload("res://mount_physics.gd").new()
var roster_index:int=0
var is_dismounted=false
var care_pose:float=0.0
var dynamic_coat_materials:Array[ShaderMaterial]=[]
var dynamic_standard_materials:Array[StandardMaterial3D]=[]
func set_ground_pose(slope:float,cross:float,dt:float)->void:
	ground_pitch=lerpf(ground_pitch,atan(clampf(slope,-.34,.34)),clampf(dt*7,0,1))
	ground_roll=lerpf(ground_roll,clampf(cross,-.18,.18),clampf(dt*7,0,1))
var unique_horse:=false
static var horse_asset_cache:Dictionary={}
static var horse_variant_meta:Dictionary={}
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

func build(c: Color, shirt: Color, number: int, variant: int=0) -> void:
	coat = c
	phase_offset=float(number%7)*0.093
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
	create_contact_shadow()
	# Licensed, fully rigged 119k triangle horse with racing tack.
	roster_index=clampi(variant,0,29)
	horse_color_index=roster_index%5
	variant=clampi(horse_color_index,0,HORSES.size()-1)
	var custom_horse_path:="res://assets/custom/horse.glb"
	var custom_horse:=ResourceLoader.exists(custom_horse_path)
	user_horse=custom_horse
	var horse_scene:PackedScene=load(custom_horse_path) if custom_horse else HORSES[variant]
	var unique_path:="res://assets/custom/horse_variant_%d.glb"%horse_color_index
	if horse_color_index>0 and FileAccess.file_exists(unique_path):
		if not horse_asset_cache.has(horse_color_index):
			var doc:=GLTFDocument.new()
			var gs:=GLTFState.new()
			if doc.append_from_buffer(FileAccess.get_file_as_bytes(unique_path),"",gs)==OK:
				var node:=doc.generate_scene(gs)
				var scene:=PackedScene.new()
				scene.pack(node)
				node.free()
				horse_asset_cache[horse_color_index]=scene
		if horse_asset_cache.has(horse_color_index):
			horse_scene=horse_asset_cache[horse_color_index]
			user_horse=true
			unique_horse=true
			if horse_variant_meta.is_empty() and FileAccess.file_exists("res://assets/custom/horse_variants.json"):
				horse_variant_meta=JSON.parse_string(FileAccess.get_file_as_string("res://assets/custom/horse_variants.json"))
	visual = horse_scene.instantiate()
	trunk.add_child(visual)
	visual.rotation.y = PI
	visual.scale = Vector3(1.35/0.96,1.35/1.50,1.35/1.33) if user_horse else Vector3.ONE * 0.90
	if unique_horse and horse_variant_meta.has(str(horse_color_index)):
		var a:Array=horse_variant_meta[str(horse_color_index)].scale
		visual.scale=Vector3(float(a[0]),float(a[1]),float(a[2]))
	rest_width=visual.scale.x
	refine_horse_material(visual)
	anim = find_animation(visual)
	if anim:
		anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for an in anim.get_animation_list():
			if an != "RESET":
				anim.get_animation(an).loop_mode = Animation.LOOP_LINEAR
		if anim.has_animation("Gallop") and not anim.has_animation("Canter"):
			var lib=AnimationLibrary.new()
			var canter=anim.get_animation("Gallop").duplicate(true) as Animation
			canter.resource_name="Canter"
			for t in range(canter.get_track_count()):
				if canter.track_get_type(t)!=Animation.TYPE_ROTATION_3D:continue
				var path=str(canter.track_get_path(t))
				if "Front_" in path or "Hind_" in path:
					var base=canter.track_get_key_value(t,0) as Quaternion
					for k in range(canter.track_get_key_count(t)):
						var q=canter.track_get_key_value(t,k) as Quaternion
						canter.track_set_key_value(t,k,base.slerp(q,.72))
			if anim.has_animation_library(""):anim.get_animation_library("").add_animation("Canter",canter)
			else:
				lib.add_animation("Canter",canter)
				anim.add_animation_library("",lib)
		if anim.has_animation("Idle"):
			anim.play("Idle")
	horse_skeleton=find_skeleton(visual)
	if horse_skeleton:
		seat_bone=horse_skeleton.find_bone("Spine")
		if seat_bone>=0:
			seat_rest=horse_skeleton.get_bone_global_rest(seat_bone).origin
			seat_rest_world=trunk.to_local(horse_skeleton.to_global(seat_rest))
	seat_height=[1.53,1.55,1.43,1.57][variant]
	if custom_horse:
		seat_height=1.70
	if unique_horse and horse_variant_meta.has(str(horse_color_index)):
		seat_height=float(horse_variant_meta[str(horse_color_index)].seat)
	mount=joint(trunk,Vector3(0,seat_height,mount_z))
	rider=joint(mount,Vector3.ZERO)
	var rider_scene:PackedScene=load("res://assets/custom/rider.glb") if ResourceLoader.exists("res://assets/custom/rider.glb") else HUMAN
	human=rider_scene.instantiate()
	rider.add_child(human)
	human.rotation.y=PI
	human.scale=Vector3.ONE*0.94
	human.position=Vector3(0,-0.8554,0)
	rider_anim=find_animation(human)
	if rider_anim:
		rider_anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for an in rider_anim.get_animation_list():
			if "Gallop" in an:
				rider_clips["gallop"]=an
				rider_anim.get_animation(an).loop_mode=Animation.LOOP_LINEAR
			elif "Idle" in an:
				rider_clips["idle"]=an
				rider_anim.get_animation(an).loop_mode=Animation.LOOP_LINEAR
		if rider_clips.has("idle"):
			rider_anim.play(rider_clips.idle)
	human_skeleton=find_skeleton(human)
	# Optional, user-provided licensed in-place motion on an identical rig.
	external_motion_clips=MotionImport.install_local("user://motion/horse.glb",anim,horse_skeleton,PackedStringArray(["Idle","Walk","Trot","Gallop"]))
	external_motion_clips+=MotionImport.install_local("user://motion/rider.glb",rider_anim,human_skeleton,PackedStringArray(["Mounted_Idle","Mounted_Gallop"]))
	recolor_rider(human,shirt)
	# Thin draped saddle textile with curving profile, gold border,
	# straps and antiqued brass ornaments.
	var saddle:=joint(mount,Vector3(0,-0.15,0))
	if ResourceLoader.exists("res://assets/custom/saddle.glb"):
		var saddle_scene:PackedScene=load("res://assets/custom/saddle.glb")
		var handcraft:Node3D=saddle_scene.instantiate()
		saddle.add_child(handcraft)
		saddle_visual=handcraft
		handcraft.rotation.y=-PI/2
		handcraft.scale=Vector3.ONE*0.49
		handcraft.position=Vector3(0,-0.54,0.0) if user_horse else Vector3(0,-0.32,0.0)
	else:
		# Hand-carved wood bows, leather seat and brass edge welt.
		ball(saddle,Vector3(0,-.03,0),Vector3(.47,.117,.64),leather)
		for end in [-1,1]:
			var z=end*.30
			var last=Vector3.ZERO
			var carved=SurfaceTool.new()
			carved.begin(Mesh.PRIMITIVE_TRIANGLES)
			for k in range(11):
				var t=k*PI/10
				var point=Vector3(.211*cos(t),-.023+.178*sin(t),z+end*.047*sin(t))
				if k>0:
					var base_a=Vector3(last.x,-.056,z)
					var base_b=Vector3(point.x,-.056,z)
					var inset=Vector3(0,0,-end*.045)
					for v in [last,point,base_a,base_a,point,base_b,point+inset,last+inset,base_a+inset,point+inset,base_a+inset,base_b+inset,last,last+inset,point,point,last+inset,point+inset]:
						carved.add_vertex(v)
					Deel.tube(saddle,last,point,.011,.011,gold)
					if k%2 and k<10:
						Deel.sphere(saddle,point+Vector3(0,-.042,end*.005),Vector3(.012,.012,.012),gold)
				last=point
			carved.generate_normals()
			var bow=leather.duplicate() as StandardMaterial3D
			bow.cull_mode=BaseMaterial3D.CULL_DISABLED
			bow.albedo_color=Color("#572911")
			Deel.part(saddle,carved.commit(),Vector3.ZERO,bow)
		for side in [-1,1]:
			var surf:=SurfaceTool.new()
			surf.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in range(10):
				var t:=float(j)/10.0
				var tt:=float(j+1)/10.0
				var x0:float=side*(0.18+sin(t*PI/2)*0.24)
				var x1:float=side*(0.18+sin(tt*PI/2)*0.24)
				var a:=Vector3(x0,-t*0.43,-0.39+0.06*t)
				var b:=Vector3(x0,-t*0.43,0.39-0.06*t)
				var c0:=Vector3(x1,-tt*0.43,-0.39+0.06*tt)
				var d:=Vector3(x1,-tt*0.43,0.39-0.06*tt)
				for v in [a,c0,b,b,c0,d]:
					var u:float=-v.y/.43
					surf.set_uv(Vector2(.5+v.z/(.78-.12*u),u))
					surf.add_vertex(v)
			surf.generate_normals()
			var panel_mesh:=MeshInstance3D.new()
			panel_mesh.mesh=surf.commit()
			var fabric:=ShaderMaterial.new()
			fabric.shader=preload("res://textile.gdshader")
			fabric.set_shader_parameter("textile_color",shirt)
			panel_mesh.material_override=fabric
			saddle.add_child(panel_mesh)
			for z in [-0.32,0.32]:
				for j in range(8):
					var t:=float(j)/8
					var tt:=float(j+1)/8
					Deel.strip(saddle,Vector3(side*(0.18+sin(t*PI/2)*0.243),-t*0.43,z),Vector3(side*(0.18+sin(tt*PI/2)*0.243),-tt*0.43,z),gold,0.007)
			Deel.strip(saddle,Vector3(side*0.425,-0.43,-0.32),Vector3(side*0.425,-0.43,0.32),gold,0.009)
			for j in range(5):
				var z0:float=-0.26+j*0.13
				Deel.sphere(saddle,Vector3(side*0.425,-0.34,z0),Vector3(0.014,0.045,0.045),gold)
	reins_material=mat(Color("#55341f"),0.75)
	for i in range(4):
		var m:=CylinderMesh.new()
		m.top_radius=0.008
		m.bottom_radius=0.008
		m.height=1
		m.radial_segments=7
		var strip:=MeshInstance3D.new()
		strip.mesh=m
		strip.material_override=reins_material
		trunk.add_child(strip)
		reins.append(strip)
	# Real-scale steel stirrups and leather straps follow the mounted foot bones.
	for side in [-1,1]:
		var frame:=TorusMesh.new()
		frame.inner_radius=0.057
		frame.outer_radius=0.083
		frame.rings=18
		frame.ring_segments=10
		var ring:=MeshInstance3D.new()
		ring.mesh=frame
		ring.material_override=mat(Color("#b5a796"),0.38)
		trunk.add_child(ring)
		ring.rotation.z=PI/2
		ring.scale=Vector3(1.22,0.85,1.15)
		stirrups.append(ring)
		var strap:=MeshInstance3D.new()
		var strap_mesh:=BoxMesh.new()
		strap_mesh.size=Vector3(0.025,1.0,0.011)
		strap.mesh=strap_mesh
		strap.material_override=leather
		trunk.add_child(strap)
		stirrup_leathers.append(strap)
	if variant!=1 and not user_horse:
		for side in range(2):
			for piece in range(3):
				var strap=Deel.tube(trunk,Vector3.ZERO,Vector3.UP,.010,.010,reins_material)
				headgear.append(strap)
			var brass=Deel.sphere(trunk,Vector3.ZERO,Vector3(.044,.057,.057),gold)
			fittings.append(brass)
	var bib := Label3D.new()
	bib.text=str(number)
	bib.font_size=48
	bib.outline_size=4
	bib.pixel_size=0.0031
	bib.position=Vector3(0,0.31,0.18)
	bib.modulate=Color("#f6dea0")
	rider.add_child(bib)

func update_reins()->void:
	if not human_skeleton or not horse_skeleton or reins.size()!=4:
		return
	var jaw:=horse_skeleton.find_bone("Jaw")
	if jaw<0:
		jaw=horse_skeleton.find_bone("Head")
	if jaw<0:
		return
	var jaw_pose:=trunk.global_transform.affine_inverse()*horse_skeleton.global_transform*horse_skeleton.get_bone_global_pose(jaw)
	var face:=jaw_pose.basis.orthonormalized()*Basis(Vector3.UP,PI)
	var size:float=[1.,1.,.91,1.02][mini(horse_color_index,3)]
	for i in range(2):
		var side:float=-1.0 if i==0 else 1.0
		var hand:=human_skeleton.find_bone("Hand_L" if i==0 else "Hand_R")
		if hand<0:
			continue
		var a:=trunk.to_local(human_skeleton.to_global(human_skeleton.get_bone_global_pose(hand).origin))
		if not rider.visible:a=mount.position+Vector3(side*0.14,-0.10,-0.22)
		var b:=jaw_pose.origin+Vector3(side*.12,-.16,-.13) if user_horse else jaw_pose.origin+face*Vector3(side*.087,-.294,-.294)*size
		if headgear.size()==6:
			var crown=horse_skeleton.find_bone("Head")
			if crown>=0:
				var poll=trunk.to_local(horse_skeleton.to_global(horse_skeleton.get_bone_global_pose(crown).origin))
				var high=poll+face*Vector3(side*.105,.018,-.06)*size
				var low=b+face*Vector3(side*.005,.012,.0)*size
				var mid=low.lerp(high,.75)+face*Vector3(side*.032,-.025,.022)*size
				var front=b+face*Vector3(-side*.087,.054,-.056)*size
				var pts=[high,mid,low,front]
				for k in range(3):
					var band=headgear[3*i+k]
					var diff:Vector3=pts[k+1]-pts[k]
					band.position=pts[k]+diff*.5
					band.quaternion=Quaternion(Vector3.UP,diff.normalized())
					band.scale.y=diff.length()
				fittings[i].position=mid
				fittings[i].scale=Vector3.ONE*.044
		var middle:=(a+b)*0.5+Vector3(side*.059,-0.048,0)
		if not user_horse:middle.x=side*maxf(absf(middle.x),.211*size)
		for j in range(2):
			var start:=a if j==0 else middle
			var finish:=middle if j==0 else b
			var strap:=reins[i*2+j]
			strap.position=(start+finish)*0.5
			strap.quaternion=Quaternion(Vector3.UP,(finish-start).normalized())
			strap.scale=Vector3(1,maxf(0.01,start.distance_to(finish)),1)

static func finish_surface(source:StandardMaterial3D,tint:Color)->Material:
	var key=source.resource_name.to_lower()
	if key=="coat" and source.albedo_texture:
		var m=ShaderMaterial.new()
		m.shader=preload("res://horse_coat.gdshader")
		m.set_shader_parameter("coat_tex",source.albedo_texture)
		m.set_shader_parameter("coat_normal",source.normal_texture)
		m.set_shader_parameter("dye",tint)
		m.set_shader_parameter("painted",source.vertex_color_use_as_albedo)
		return m
	var surface=source.duplicate() as StandardMaterial3D
	# Shoes, bits and dark leather retain their own pigments.
	if key=="hair":
		surface.roughness=.56
		surface.rim_enabled=true
		surface.rim=.21
		surface.rim_tint=.6
	elif "eye" in key:
		surface.roughness=.13
		surface.metallic_specular=.62
	elif key in ["hoof","sole"]:
		surface.roughness=.75
	elif key in ["steel","shoe"]:
		surface.metallic=.72
		surface.roughness=.37
	return surface

func refine_horse_material(n:Node)->void:
	if n is MeshInstance3D and n.mesh:
		for i in range(n.mesh.get_surface_count()):
			var original:Material=n.mesh.surface_get_material(i)
			if original is StandardMaterial3D:
				if not user_horse:
					var finish=finish_surface(original,coat)
					n.set_surface_override_material(i,finish)
					if finish is ShaderMaterial:dynamic_coat_materials.append(finish)
				elif (not unique_horse or roster_index>=5) and original.albedo_texture:
					var shader:=ShaderMaterial.new()
					shader.shader=preload("res://horse_coat.gdshader")
					shader.set_shader_parameter("coat_tex",original.albedo_texture)
					shader.set_shader_parameter("coat_normal",original.normal_texture)
					shader.set_shader_parameter("variant_tint",1.0 if roster_index>=5 else 0.0)
					shader.set_shader_parameter("dye",coat)
					n.set_surface_override_material(i,shader)
					dynamic_coat_materials.append(shader)
				else:
					var m:=original.duplicate() as StandardMaterial3D
					m.metallic=0.0
					m.albedo_color=original.albedo_color
					m.rim_enabled=true
					m.rim=.36
					m.rim_tint=.45
					m.roughness=maxf(m.roughness,0.64)
					n.set_surface_override_material(i,m)
					if user_horse:dynamic_standard_materials.append(m)
	for child in n.get_children():
		refine_horse_material(child)

func recolor_rider(n:Node,c:Color)->void:
	if n is MeshInstance3D and n.mesh:
		for i in range(n.mesh.get_surface_count()):
			var original:Material=n.mesh.surface_get_material(i)
			if original is StandardMaterial3D and original.albedo_texture:
				var m:=ShaderMaterial.new()
				m.shader=preload("res://rider_pbr.gdshader")
				m.set_shader_parameter("coat_tex",original.albedo_texture)
				m.set_shader_parameter("coat_normal",original.normal_texture)
				m.set_shader_parameter("coat_orm",original.roughness_texture)
				m.set_shader_parameter("rider_color",c)
				n.set_surface_override_material(i,m)
	for child in n.get_children():
		recolor_rider(child,c)

func find_skeleton(n:Node)->Skeleton3D:
	if n is Skeleton3D:
		return n
	for child in n.get_children():
		var sk:=find_skeleton(child)
		if sk:
			return sk
	return null

func set_bone(n:String,angles:Vector3)->void:
	if not human_skeleton:
		return
	var id:=human_skeleton.find_bone(n)
	if id>=0:
		human_skeleton.set_bone_pose_rotation(id,Quaternion.from_euler(angles))

func pose_human(intensity:float,airborne:float)->void:
	# A-pose skeleton converted into a mounted crouch. Hands extend toward reins.
	set_bone("Spine",Vector3(0.16+intensity*0.12,0,0))
	set_bone("Chest",Vector3(0.16+intensity*0.12,0,0))
	set_bone("Head",Vector3(-0.16,0,0))
	for side in ["L","R"]:
		var sign_side:=1.0 if side=="L" else -1.0
		set_bone("UpperLeg_"+side,Vector3(-0.99,0,sign_side*0.62))
		set_bone("LowerLeg_"+side,Vector3(1.40,0,0))
		set_bone("Foot_"+side,Vector3(-0.28,0,0))
		set_bone("UpperArm_"+side,Vector3(-0.61,0,-sign_side*0.62))
		set_bone("LowerArm_"+side,Vector3(-0.77-airborne*0.1,0,sign_side*0.13))
		set_bone("Hand_"+side,Vector3(0.15,0,0))

func find_animation(n:Node)->AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for child in n.get_children():
		var a:=find_animation(child)
		if a:
			return a
	return null

func animate(delta: float, speed: float, airborne: bool, turn: float, vertical_speed:float=0.0) -> void:
	var intensity := clampf(speed/15.0,0.0,1.0)
	elapsed += delta*(2.0+speed*0.37)
	# Preserve phase on gait transitions and use stride-relative playback rate.
	# The source clips are authored rig animation, not motion-capture recordings.
	var clip:String="Idle" if speed<.65 else ("Walk" if speed<2.4 else ("Trot" if speed<6.5 else ("Canter" if speed<10.0 else "Gallop")))
	if last_gait=="Walk" and speed>=.65 and speed<2.7:clip="Walk"
	if last_gait=="Trot" and speed>=2.1 and speed<6.8:clip="Trot"
	if airborne:clip="Gallop"
	if previous_airborne and not airborne:landing_compression=.085
	previous_airborne=airborne
	landing_compression=move_toward(landing_compression,0.0,delta*.48)
	if anim and anim.has_animation(clip):
		var length:float=anim.get_animation(clip).length
		var stride:float=1.8 if clip=="Walk" else (3.4 if clip=="Trot" else (4.8 if clip=="Canter" else 6.6))
		var desired:float=1.0 if clip=="Idle" or airborne else clampf(speed*length/stride,.48,1.75)
		animation_speed=lerpf(animation_speed,desired,clampf(delta*9,0,1))
		if anim.current_animation!=clip:
			var phase:float=gait_phase if last_gait!="Idle" and clip!="Idle" else fmod(phase_offset,1.0)
			anim.play(clip,0.20)
			anim.seek(phase*length,true)
		anim.speed_scale=animation_speed
		anim.advance(delta)
		gait_phase=fmod(anim.current_animation_position/maxf(length,.001),1.0)
		stabilize_tail()
		if airborne:pose_jump(vertical_speed)
	last_gait=clip
	var beat:float=sin(gait_phase*TAU)
	visual.scale.x=rest_width*(1.0+.011*intensity*cos(gait_phase*TAU*2))
	if horse_skeleton and not mane_ready:
		mane_ready=true
		for i in range(horse_skeleton.get_bone_count()):
			if "mane" in horse_skeleton.get_bone_name(i).to_lower():mane_ids.append(i)
	for i in mane_ids:
		var rest=horse_skeleton.get_bone_rest(i).basis.get_rotation_quaternion()
		horse_skeleton.set_bone_pose_rotation(i,rest*Quaternion(Vector3.FORWARD,intensity*.13*sin(gait_phase*TAU+i*.57)-turn*.08))
	trunk.position.y=absf(beat)*.024*intensity-landing_compression
	trunk.rotation.z=lerpf(trunk.rotation.z,-turn*.13+ground_roll,clampf(delta*8,0,1))
	var pitch:=clampf(vertical_speed*.035,-.28,.28) if airborne else ground_pitch+beat*.017*intensity
	trunk.rotation.x=lerpf(trunk.rotation.x,pitch,clampf(delta*12,0,1))
	rider.rotation.x=lerpf(rider.rotation.x,-.03-intensity*.10+beat*.035-ground_pitch*.25,clampf(delta*12,0,1))
	rider.rotation.z=lerpf(rider.rotation.z,turn*.085-ground_roll*.25,clampf(delta*7,0,1))
	rider.rotation.y=lerpf(rider.rotation.y,-turn*.12,clampf(delta*6,0,1))
	if airborne:rider.rotation.x=-.22
	if rider_anim and not is_dismounted:
		var key:="gallop" if speed>4 else "idle"
		if rider_clips.has(key):
			if rider_anim.current_animation!=rider_clips[key]:rider_anim.play(rider_clips[key],.20)
			if key=="gallop" and anim:
				var rider_length:float=rider_anim.get_animation(rider_clips[key]).length
				rider_anim.seek(fmod(gait_phase+.12,1.0)*rider_length,true)
			else:
				rider_anim.speed_scale=.8
				rider_anim.advance(delta)
	if horse_skeleton and seat_bone>=0:
		var shift:=trunk.to_local(horse_skeleton.to_global(horse_skeleton.get_bone_global_pose(seat_bone).origin))-seat_rest_world
		mount.position=Vector3(0,seat_height+clampf(shift.y,-0.13,0.13),mount_z+clampf(shift.z,-0.10,0.10))
	dynamics.update(self,delta,speed,turn,airborne)
	if is_dismounted:
		rider.rotation=Vector3.ZERO
		rider.position=rider.position.lerp(Vector3(.80,-seat_height+.86,0),clampf(delta*7,0,1))
		if human_skeleton:
			for id in range(human_skeleton.get_bone_count()):
				human_skeleton.set_bone_pose_rotation(id,human_skeleton.get_bone_pose_rotation(id).slerp(human_skeleton.get_bone_rest(id).basis.get_rotation_quaternion(),clampf(delta*5,0,1)))
	else:rider.position=rider.position.lerp(Vector3.ZERO,clampf(delta*8,0,1))
	if horse_skeleton:
		care_pose=move_toward(care_pose,0.0,delta*.45)
		var neck=horse_skeleton.find_bone("Neck2")
		if neck>=0:
			var q=horse_skeleton.get_bone_pose_rotation(neck)
			horse_skeleton.set_bone_pose_rotation(neck,q*Quaternion(Vector3.RIGHT,care_pose*.22+sin(elapsed*.72)*.012))
		var jaw=horse_skeleton.find_bone("Jaw")
		if jaw>=0:
			var q=horse_skeleton.get_bone_pose_rotation(jaw)
			horse_skeleton.set_bone_pose_rotation(jaw,q*Quaternion(Vector3.RIGHT,care_pose*.045*(1+sin(elapsed*3.0))))
	update_reins()
	update_stirrups()

func update_stirrups()->void:
	if not human_skeleton or stirrups.size()!=2:return
	for i in range(2):
		var bone:=human_skeleton.find_bone("Foot_L" if i==0 else "Foot_R")
		if bone<0:continue
		var foot:=trunk.to_local(human_skeleton.to_global(human_skeleton.get_bone_global_pose(bone).origin))
		var side:= (-1.0 if i==0 else 1.0) if is_dismounted else (-1.0 if foot.x<0 else 1.0)
		var pos:=foot+Vector3(side*0.015,-0.055,-0.035)
		if not rider.visible or is_dismounted:pos=mount.position+Vector3(side*0.32,-0.65,0.06)
		stirrups[i].position=pos
		var from:=mount.position+Vector3(side*0.26,-0.25,0.02)
		var to:=pos+Vector3(0,0.06,0)
		var strap:=stirrup_leathers[i]
		strap.position=(from+to)*0.5
		strap.quaternion=Quaternion(Vector3.UP,(to-from).normalized())
		strap.scale=Vector3(1,from.distance_to(to),1)

func stabilize_tail()->void:
	if not horse_skeleton or not user_horse:return
	# Prevent extreme tail flick from pulling the merged rump skin.
	for i in range(1,6):
		var id:=horse_skeleton.find_bone("Tail%d"%i)
		if id<0:continue
		var rest:=horse_skeleton.get_bone_rest(id).basis.get_rotation_quaternion()
		var current:=horse_skeleton.get_bone_pose_rotation(id)
		var angle:=rest.angle_to(current)
		if angle>0.22:
			horse_skeleton.set_bone_pose_rotation(id,rest.slerp(current,0.22/angle))

# Jump-specific leg articulation layered over the retargeted gallop.
# Bone-local axis is derived from the bind pose instead of assuming its roll.
func pose_jump(vertical_speed:float)->void:
	if not horse_skeleton:return
	var tuck:=clampf(1.0-absf(vertical_speed)/4.8,0.0,1.0)
	tuck=smoothstep(0.0,1.0,tuck)*0.72
	for side in ["L","R"]:
		jump_joint("Front_Upper_"+side,-0.58,tuck)
		jump_joint("Front_Lower_"+side,0.98,tuck)
		jump_joint("Front_Cannon_"+side,0.32,tuck)
		jump_joint("Hind_Upper_"+side,0.22,tuck)
		jump_joint("Hind_Lower_"+side,-0.52,tuck)
		jump_joint("Hind_Cannon_"+side,0.26,tuck)
func jump_joint(name:String,radians:float,weight:float)->void:
	var id:=horse_skeleton.find_bone(name)
	if id<0:return
	var axis:Vector3=horse_skeleton.get_bone_global_rest(id).basis.inverse()*Vector3.RIGHT
	var rest:=horse_skeleton.get_bone_rest(id).basis.get_rotation_quaternion()
	var desired:=rest*Quaternion(axis.normalized(),radians)
	var current:=horse_skeleton.get_bone_pose_rotation(id)
	horse_skeleton.set_bone_pose_rotation(id,current.slerp(desired,weight))

func apply_equipment(gear:Array)->void:
	if gear.size()!=3:return
	var saddle_tier:=clampi(int(gear[0]),0,2)
	if is_instance_valid(equipment_ornaments):
		equipment_ornaments.free()
	equipment_ornaments=Node3D.new()
	mount.add_child(equipment_ornaments)
	if saddle_tier>0:
		var ornament:=mat(Color("#d9d8d2") if saddle_tier==1 else Color("#e7b34d"),0.27)
		ornament.metallic=0.78
		for side in [-1,1]:
			for j in range(4 if saddle_tier==1 else 6):
				var studs:=ball(equipment_ornaments,Vector3(side*0.295,-0.31,-0.23+float(j)*0.083),Vector3(0.024,0.045,0.045),ornament)
				studs.rotation.z=side*0.12
	if is_instance_valid(saddle_visual):
		tint_saddle(saddle_visual,[Color.WHITE,Color("#83b6ec"),Color("#ffdc84")][saddle_tier])
	if is_instance_valid(reins_material):
		reins_material.albedo_color=[Color("#55341f"),Color("#a43b37"),Color("#d5ae55")][clampi(int(gear[1]),0,2)]
	for ring in stirrups:
		var tier:=clampi(int(gear[2]),0,2)
		ring.material_override=mat([Color("#8c8b82"),Color("#d7dee2"),Color("#e0b253")][tier],0.28)
		ring.material_override.metallic=0.7
func tint_saddle(n:Node,c:Color)->void:
	if n is MeshInstance3D and n.mesh:
		for i in range(n.mesh.get_surface_count()):
			var source:Material=n.mesh.surface_get_material(i)
			if source is StandardMaterial3D:
				var m:=source.duplicate() as StandardMaterial3D
				m.albedo_color=c
				n.set_surface_override_material(i,m)
	for child in n.get_children():tint_saddle(child,c)

func create_contact_shadow()->void:
	var mesh:=PlaneMesh.new()
	mesh.size=Vector2(1.35,2.25)
	var m:=ShaderMaterial.new()
	m.shader=preload("res://contact_shadow.gdshader")
	shadow_mesh=MeshInstance3D.new()
	shadow_mesh.mesh=mesh
	shadow_mesh.material_override=m
	shadow_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow_mesh)
	shadow_mesh.position=Vector3(0,.041,0.12)
func contact_shadow(air:float)->void:
	if not is_instance_valid(shadow_mesh):return
	shadow_mesh.position.y=-air+.041
	shadow_mesh.rotation=Vector3(ground_pitch,0,ground_roll)
	shadow_mesh.scale=Vector3(1+air*0.36,1,1+air*0.26)
	shadow_mesh.material_override.set_shader_parameter("strength",clampf(0.42-air*0.22,0.12,0.42))
