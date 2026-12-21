extends RefCounted
const IK=preload("res://hoof_ik.gd")
var initialized=false
var foot_targets:Array[Vector3]=[]
var hand_targets:Array[Vector3]=[]
var tail_angle:float=0
var tail_velocity:float=0
var prev_speed:float=0
var sweat:float=0
var solved:int=0
var race_hoof_offsets:Dictionary={}
var race_hoof_solves:int=0

func update(h:Node3D,dt:float,speed:float,turn:float,airborne:bool)->void:
	var sk:Skeleton3D=h.human_skeleton
	var horse:Skeleton3D=h.horse_skeleton
	if not is_instance_valid(sk) or not is_instance_valid(horse):return
	var step=clampf(dt,0.0,.05)
	var acceleration=(speed-prev_speed)/maxf(step,.01)
	prev_speed=speed
	# Damped secondary motion driven by steering, acceleration and gait.
	var goal=clampf(turn*.13+sin(h.gait_phase*TAU)*speed*.004,-.14,.14)
	tail_velocity+=(goal-tail_angle)*32.0*step
	tail_velocity*=exp(-7.5*step)
	tail_angle=clampf(tail_angle+tail_velocity*step,-.15,.15)
	for i in range(1,6):
		var bone=horse.find_bone("Tail%d"%i)
		if bone<0:continue
		var rest=horse.get_bone_rest(bone).basis.get_rotation_quaternion()
		var pose=rest*Quaternion(Vector3.UP,tail_angle*(.42+.1*i))*Quaternion(Vector3.RIGHT,clampf(-acceleration*.002,-.035,.035))
		horse.set_bone_pose_rotation(bone,horse.get_bone_pose_rotation(bone).slerp(pose,.55))
	# Persistent anchors relative to saddle, independently of the animation.
	if not initialized and not h.is_dismounted:
		foot_targets.clear()
		hand_targets.clear()
		for side in ["L","R"]:
			var f=sk.find_bone("Foot_"+side)
			var a=sk.find_bone("Hand_"+side)
			if f<0 or a<0:return
			foot_targets.append(h.mount.to_local(sk.to_global(sk.get_bone_global_pose(f).origin)))
			hand_targets.append(h.mount.to_local(sk.to_global(sk.get_bone_global_pose(a).origin)))
		initialized=true
	# Limbs converge on fixed stirrups and a small neck-following rein offset.
	if initialized and h.rider.visible and not h.is_dismounted:
		for i in range(2):
			var side=["L","R"][i]
			var f=sk.find_bone("Foot_"+side)
			var a=sk.find_bone("Hand_"+side)
			var fpos=sk.to_global(sk.get_bone_global_pose(f).origin)
			var apos=sk.to_global(sk.get_bone_global_pose(a).origin)
			var target=h.mount.to_global(foot_targets[i])
			var grip=h.mount.to_global(hand_targets[i]+Vector3(0,-.018*speed/15,-.025*speed/15))
			target=fpos+(target-fpos).limit_length(.12)
			grip=apos+(grip-apos).limit_length(.10)
			if IK.solve(sk,sk.find_bone("UpperLeg_"+side),sk.find_bone("LowerLeg_"+side),f,target,.52 if airborne else .78):solved+=1
			if IK.solve(sk,sk.find_bone("UpperArm_"+side),sk.find_bone("LowerArm_"+side),a,grip,.58):solved+=1
	sweat=move_toward(sweat,clampf(speed/15.0,0,1),step*.30)
	for m in h.dynamic_coat_materials:
		m.set_shader_parameter("effort",sweat)
		m.set_shader_parameter("stride_phase",h.gait_phase)
		m.set_shader_parameter("breath",sin(h.elapsed*(.6+sweat*.85)))
	for m in h.dynamic_standard_materials:
		m.roughness=lerpf(.73,.53,sweat)
	for name in ["Ear_L","Ear_R"]:
		var id=horse.find_bone(name)
		if id>=0:
			var q=horse.get_bone_pose_rotation(id)
			var rest=horse.get_bone_rest(id).basis.get_rotation_quaternion()
			horse.set_bone_pose_rotation(id,q.slerp(rest*Quaternion(Vector3.RIGHT,tail_angle*.35),.16))
	# Capture the grounded hoof bind offsets once from the first idle pose.
	if race_hoof_offsets.is_empty() and speed<.65:
		for name in ["Front_Hoof_L","Front_Hoof_R","Hind_Hoof_L","Hind_Hoof_R"]:
			var id=horse.find_bone(name)
			if id>=0:race_hoof_offsets[id]=horse.to_global(horse.get_bone_global_pose(id).origin).y-h.global_position.y

func race_ground(h:Node3D,game:Node,air:float)->void:
	if air>.015 or not is_instance_valid(h.horse_skeleton):return
	var sk:Skeleton3D=h.horse_skeleton
	for id in race_hoof_offsets:
		var p=sk.to_global(sk.get_bone_global_pose(id).origin)
		var target_y=game.road_height(-p.z,p.x-game.curve(-p.z))+.12+race_hoof_offsets[id]
		var diff=target_y-p.y
		if absf(diff)<.006 or absf(diff)>.16:continue
		var cannon=sk.get_bone_parent(id)
		var lower=sk.get_bone_parent(cannon)
		if IK.solve(sk,lower,cannon,id,p+Vector3.UP*clampf(diff,-.10,.10),.60):race_hoof_solves+=1
