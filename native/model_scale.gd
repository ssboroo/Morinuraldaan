extends RefCounted
## A single meter-based normalization for every imported static scene.
static func bounds(n:Node3D)->AABB:
	var result:=AABB()
	var found:=false
	for child in n.find_children("*","MeshInstance3D",true,false):
		if child.mesh:
			var box:AABB=n.global_transform.affine_inverse()*child.global_transform*child.mesh.get_aabb()
			result=result.merge(box) if found else box
			found=true
	return result
static func fit(n:Node3D,ground:Vector3,meters:Vector3,yaw:float=0.0,axis:int=1)->AABB:
	var b:=bounds(n)
	if b.size.x<0.0001 or b.size.y<0.0001 or b.size.z<0.0001:
		return b
	n.rotation=Vector3(0,yaw,0)
	var ratio:float=meters[axis]/b.size[axis]
	n.scale=Vector3.ONE*ratio
	var center:=b.get_center()
	n.position=ground-n.basis*Vector3(center.x,b.position.y,center.z)
	n.set_meta("size_m",b.size*ratio)
	n.set_meta("ground_m",ground)
	return b
