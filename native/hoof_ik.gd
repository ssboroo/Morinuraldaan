extends RefCounted
## Two-bone analytic correction for horse lower/cannon joints. Source rig rotation
## is retained; only small stance corrections are permitted.
static func solve(sk:Skeleton3D,lower:int,cannon:int,hoof:int,target_world:Vector3,weight:float)->bool:
	if lower<0 or cannon<0 or hoof<0:return false
	var a=sk.get_bone_global_pose(lower)
	var b=sk.get_bone_global_pose(cannon)
	var c=sk.get_bone_global_pose(hoof)
	var l1=a.origin.distance_to(b.origin)
	var l2=b.origin.distance_to(c.origin)
	if minf(l1,l2)<.001:return false
	var target=sk.to_local(target_world)
	target=c.origin.lerp(target,clampf(weight,0,1))
	var delta=target-a.origin
	if delta.length()<.001:return false
	var direction=delta.normalized()
	var d=clampf(delta.length(),absf(l1-l2)+.001,l1+l2-.001)
	var side=(b.origin-a.origin).slide(direction)
	if side.length()<.001:return false
	side=side.normalized()
	var along=(l1*l1-l2*l2+d*d)/(2*d)
	var bend=sqrt(maxf(0,l1*l1-along*along))
	var joint=a.origin+direction*along+side*bend
	var end=a.origin+direction*d
	var q=Quaternion((b.origin-a.origin).normalized(),(joint-a.origin).normalized())
	a.basis=Basis(q)*a.basis
	sk.set_bone_global_pose(lower,a)
	b=sk.get_bone_global_pose(cannon)
	c=sk.get_bone_global_pose(hoof)
	if c.origin.distance_to(b.origin)<.001 or end.distance_to(b.origin)<.001:return false
	var q2=Quaternion((c.origin-b.origin).normalized(),(end-b.origin).normalized())
	b.basis=Basis(q2)*b.basis
	sk.set_bone_global_pose(cannon,b)
	return true
