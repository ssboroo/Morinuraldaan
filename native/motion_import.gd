extends RefCounted
## Optional local in-place skeleton clips. Does not label authored animation as capture.
## Feed a GLB exported from Blender with the same bone names/rest axes as the target.
static var cache:Dictionary={}
static func find_node(root:Node,kind:String)->Node:
	if root.is_class(kind):return root
	for child in root.get_children():
		var found=find_node(child,kind)
		if found:return found
	return null

static func convert_clip(source:Animation,source_skeleton:Skeleton3D,target_skeleton:Skeleton3D,target_path:NodePath)->Animation:
	var copied=source.duplicate(true) as Animation
	var accepted=0
	for i in range(copied.get_track_count()-1,-1,-1):
		var path:NodePath=copied.track_get_path(i)
		if copied.track_get_type(i)!=Animation.TYPE_ROTATION_3D or path.get_subname_count()!=1:
			copied.remove_track(i)
			continue
		var name:String=path.get_subname(0)
		var src=source_skeleton.find_bone(name)
		var dst=target_skeleton.find_bone(name)
		if src<0 or dst<0:
			copied.remove_track(i)
			continue
		var a=source_skeleton.get_bone_rest(src).basis.get_rotation_quaternion()
		var b=target_skeleton.get_bone_rest(dst).basis.get_rotation_quaternion()
		if absf(a.dot(b))<.985:
			copied.remove_track(i)
			continue
		copied.track_set_path(i,NodePath(str(target_path)+":"+name))
		accepted+=1
	if accepted<maxi(6,int(target_skeleton.get_bone_count()*.65)):return null
	copied.loop_mode=Animation.LOOP_LINEAR
	return copied

static func install_local(path:String,target:AnimationPlayer,target_skeleton:Skeleton3D,names:PackedStringArray)->int:
	if not FileAccess.file_exists(path) or not target or not target_skeleton:return 0
	if not cache.has(path):
		var doc=GLTFDocument.new()
		var state=GLTFState.new()
		if doc.append_from_file(path,state)!=OK:return 0
		var root=doc.generate_scene(state)
		if not root:return 0
		var packed=PackedScene.new()
		if packed.pack(root)!=OK:
			root.free()
			return 0
		root.free()
		cache[path]=packed
	var source:Node=cache[path].instantiate()
	var source_player=find_node(source,"AnimationPlayer") as AnimationPlayer
	var source_skeleton=find_node(source,"Skeleton3D") as Skeleton3D
	if not source_player or not source_skeleton:
		source.free()
		return 0
	var target_root=target.get_node_or_null(target.root_node)
	if not target_root:
		source.free()
		return 0
	var path_to=target_root.get_path_to(target_skeleton)
	var library=AnimationLibrary.new()
	if target.has_animation_library(""):
		library=target.get_animation_library("").duplicate(true)
	var accepted=0
	for name in names:
		if not source_player.has_animation(name):continue
		var new_clip=convert_clip(source_player.get_animation(name),source_skeleton,target_skeleton,path_to)
		if not new_clip:continue
		if library.has_animation(name):library.remove_animation(name)
		library.add_animation(name,new_clip)
		accepted+=1
	if accepted>0:
		if target.has_animation_library(""):target.remove_animation_library("")
		target.add_animation_library("",library)
	source.free()
	return accepted
