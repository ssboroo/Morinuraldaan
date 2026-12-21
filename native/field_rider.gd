extends Node3D
# Share the imported meshes and textures, but keep animation clocks independent.
const Horse=preload("res://horse.gd")
var ground_patch:MeshInstance3D
var horse_anim:AnimationPlayer
var mounted_anim:AnimationPlayer
var rider:Node3D
var phase:=0.0
var tick:=0.0
var saddle:=1.5
var ride_clip:=""
var tint:Color
var coat_color:Color
var interval:=.033
var horse_clip:=""
func prepare(node:Node,human:bool)->void:
	if node is AnimationPlayer:
		node.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if human:
			mounted_anim=node
			for key in node.get_animation_list():
				if "Gallop" in key:ride_clip=key
		else:horse_anim=node
	if node is MeshInstance3D and node.mesh:
		node.lod_bias=.22
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not human:
			for i in range(node.mesh.get_surface_count()):
				var part=node.mesh.surface_get_material(i)
				if part is StandardMaterial3D:node.set_surface_override_material(i,Horse.finish_surface(part,coat_color))
		if human:
			for i in range(node.mesh.get_surface_count()):
				var source=node.mesh.surface_get_material(i)
				if source is StandardMaterial3D and source.albedo_texture:
					var mat=ShaderMaterial.new()
					mat.shader=preload("res://rider_pbr.gdshader")
					mat.set_shader_parameter("coat_tex",source.albedo_texture)
					mat.set_shader_parameter("coat_normal",source.normal_texture)
					mat.set_shader_parameter("coat_orm",source.roughness_texture)
					mat.set_shader_parameter("rider_color",tint)
					node.set_surface_override_material(i,mat)
	for c in node.get_children():prepare(c,human)
func build(_coat:Color,shirt:Color,number:int,_variant:int)->void:
	tint=shirt
	coat_color=_coat
	phase=fmod(float(number)*.618,1.0)
	var index=number%4
	var horse=Horse.HORSES[index].instantiate()
	add_child(horse)
	horse.rotation.y=PI
	horse.scale=Vector3.ONE*.90
	prepare(horse,false)
	rider=Horse.HUMAN.instantiate()
	add_child(rider)
	rider.rotation.y=PI
	rider.scale=Vector3.ONE*.94
	saddle=[1.53,1.55,1.43,1.57][index]
	rider.position=Vector3(0,saddle-.8554,.2)
	prepare(rider,true)
	if mounted_anim and not ride_clip.is_empty():mounted_anim.play(ride_clip)
	var shadow=MeshInstance3D.new()
	shadow.mesh=PlaneMesh.new()
	shadow.mesh.size=Vector2(1.32,2.22)
	var material=ShaderMaterial.new()
	material.shader=preload("res://contact_shadow.gdshader")
	shadow.material_override=material
	ground_patch=shadow
	shadow.position.y=.041
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)
	tick=phase*.04
	animate(.04,0,false,0)
func animate(dt:float,speed:float,airborne:bool,turn:float,_vertical:float=0)->void:
	tick+=dt
	if tick<interval:return
	phase=fmod(phase+tick*(speed/6.6 if speed>0 else .3),1.0)
	tick=0
	if horse_anim:
		var key="Gallop" if speed>6 or airborne else ("Trot" if speed>1 else "Idle")
		if not horse_anim.has_animation(key):key="Gallop"
		if horse_anim.has_animation(key):
			if key!=horse_clip:
				horse_anim.play(key)
				horse_clip=key
			horse_anim.seek(phase*horse_anim.current_animation_length,true)
	if mounted_anim and not ride_clip.is_empty():
		mounted_anim.seek(fmod(phase+.12,1.0)*mounted_anim.current_animation_length,true)
	rider.position.y=saddle-.8554+sin(phase*TAU)*.044*clampf(speed/10,0,1)
	rider.rotation.z=turn*.085
func contact_shadow(air:float)->void:
	ground_patch.position.y=.041-air
	ground_patch.visible=air<.28
