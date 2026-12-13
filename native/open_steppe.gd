extends Node3D
## Bounded 1.536 km square open steppe. Terrain is indexed; nearby vegetation streams in deterministic cells.
const Horse=preload("res://horse.gd")
const Scale=preload("res://model_scale.gd")
const HUD=preload("res://steppe_hud.gd")
const LIMIT=768.0
const DECOR_CELL=64.0
const TERRAIN_CELL=128
const PLACES=[
	{"label":"УЯАЧИЙН ХОТ","pos":Vector2(-150,30)},
	{"label":"ГОЛЫН ГАРЦ","pos":Vector2(0,0)},
	{"label":"ХӨХ ХАДАТ ДАВАА","pos":Vector2(410,-410)},
	{"label":"ХАНГАЙН ОЙ","pos":Vector2(-430,340)},
	{"label":"ЧУЛУУН ОВОО","pos":Vector2(375,365)},
	{"label":"ЗУНЫ БЭЛЧЭЭР","pos":Vector2(-340,-330)}
]
var game:Node
var mount:Node3D
var hud:Control
var velocity:float=0.0
var heading:float=0.0
var stamina:float=100
var air:float=0
var vertical:float=0
var jump_pending=false
var camera_mode=0
var evening=false
var noise=FastNoiseLite.new()
var chunks:Dictionary={}
var blockers:Dictionary={}
var fixed_blockers:Array=[]
var pending:Array[Vector2i]=[]
var center_cell=Vector2i(999,999)
var discovered:Array[int]=[]
var current_location="Тал нутгийн салхи"
var terrain_count=0
var decor_assets:Dictionary={}
var terrain_material:ShaderMaterial
var started=false
func setup(g:Node)->void:
	game=g
	noise.seed=19024
	noise.frequency=.010
	noise.fractal_octaves=4
	terrain_material=ShaderMaterial.new()
	terrain_material.shader=preload("res://open_steppe.gdshader")
	terrain_material.set_shader_parameter("meadow",preload("res://assets/meadow-grass.jpg"))
	terrain_material.set_shader_parameter("meadow_normal",preload("res://assets/meadow-normal.jpg"))
	for pair in [["stone","rock_ground_diff.jpg"],["stone_normal","rock_ground_normal.jpg"],["soil","dirt_diff.jpg"],["soil_normal","dirt_normal.jpg"]]:
		terrain_material.set_shader_parameter(pair[0],game.external_texture(pair[1]))
	for z in range(-int(LIMIT),int(LIMIT),TERRAIN_CELL):
		for x in range(-int(LIMIT),int(LIMIT),TERRAIN_CELL):make_terrain(x,z)
	make_river()
	build_horizon()
	for name in ["scanned_grass","scanned_grass_02","scanned_rock"]:
		cache_mesh(name)
	build_landmarks()
	mount=Horse.new()
	add_child(mount)
	mount.build(game.HORSE_COATS[game.horse_variant],game.RIDER_COLORS[game.rider_variant],8,game.horse_variant)
	mount.apply_equipment(game.profile.stable.horse(game.horse_variant).equipped)
	mount.position=Vector3(-125,ground(-125,60)+0.12,60)
	var cfg=ConfigFile.new()
	if cfg.load("user://exploration_v19.cfg")==OK:
		var prev=cfg.get_value("world","discovered",[])
		if prev is Array:
			for value in prev:
				if int(value)>=0 and int(value)<PLACES.size() and not discovered.has(int(value)):discovered.append(int(value))
	hud=HUD.new()
	hud.world=self
	game.screen.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stream_near(true)
	started=true
	camera_update(1,true)
	apply_sun()
func river_x(z:float)->float:
	return 48.0*sin(z*.008)+20.0*sin(z*.019)
func ground(x:float,z:float)->float:
	var d=absf(x-river_x(z))
	var rolling=10.0+noise.get_noise_2d(x,z)*20.0+7.0*sin(x*.004)*cos(z*.004)
	var hills=pow(smoothstep(90,680,d),1.3)*(28+25*maxf(0,noise.get_noise_2d(x+200,z-500)))
	var bed=-1.4+1.0*exp(-pow(z/27.0,2.0))
	return lerpf(bed,maxf(2.4,rolling+hills),smoothstep(6.8,36,d))
func surface_normal(x:float,z:float)->Vector3:
	return Vector3(ground(x-1,z)-ground(x+1,z),2.0,ground(x,z-1)-ground(x,z+1)).normalized()
func make_terrain(x:int,z:int)->void:
	var n=33
	var verts=PackedVector3Array()
	var normals=PackedVector3Array()
	var uvs=PackedVector2Array()
	var tangents=PackedFloat32Array()
	var indices=PackedInt32Array()
	for j in range(n):
		for i in range(n):
			var px=float(x+i*4)
			var pz=float(z+j*4)
			verts.append(Vector3(i*4,ground(px,pz),j*4))
			normals.append(surface_normal(px,pz))
			var tangent=Vector3(2.0,ground(px+1,pz)-ground(px-1,pz),0).normalized()
			tangents.append_array(PackedFloat32Array([tangent.x,tangent.y,tangent.z,1.0]))
			uvs.append(Vector2(px,pz)/3)
	for j in range(n-1):
		for i in range(n-1):
			var k=j*n+i
			indices.append_array(PackedInt32Array([k,k+1,k+n,k+1,k+n+1,k+n]))
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=verts
	arr[Mesh.ARRAY_NORMAL]=normals
	arr[Mesh.ARRAY_TEX_UV]=uvs
	arr[Mesh.ARRAY_TANGENT]=tangents
	arr[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var inst=MeshInstance3D.new()
	inst.mesh=mesh
	inst.material_override=terrain_material
	inst.position=Vector3(x,0,z)
	add_child(inst)
	terrain_count+=1
func make_river()->void:
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-int(LIMIT),int(LIMIT),4):
		var a=Vector3(river_x(z)-10,0.28,z)
		var b=Vector3(river_x(z)+10,0.28,z)
		var c=Vector3(river_x(z+4)-10,0.28,z+4)
		var d=Vector3(river_x(z+4)+10,0.28,z+4)
		for v in [a,b,c,b,d,c]:st.add_vertex(v)
	st.generate_normals()
	var m=ShaderMaterial.new()
	m.shader=preload("res://water.gdshader")
	var node=MeshInstance3D.new()
	node.mesh=st.commit()
	node.material_override=m
	add_child(node)
func build_horizon()->void:
	var prefab:PackedScene=game.custom_scene("mountain")
	if not prefab:return
	# Actual supplied mountain model repeated beyond the playable boundary.
	for side in [-1,1]:
		for pos in [-620,-260,100,460,760]:
			var m=prefab.instantiate()
			add_child(m)
			Scale.fit(m,Vector3(side*860,8,pos),Vector3(370,0,0),PI/2,0)
			game.set_model_range(m,1250.0)
		for pos in [-560,-140,280,700]:
			var m=prefab.instantiate()
			add_child(m)
			Scale.fit(m,Vector3(pos,8,side*870),Vector3(405,0,0),0.0,0)
			game.set_model_range(m,1250.0)
func cache_mesh(name:String)->void:
	var scene:PackedScene=game.custom_scene(name)
	if not scene:return
	var src=scene.instantiate()
	var meshes=src.find_children("*","MeshInstance3D",true,false)
	if not meshes.is_empty():
		var m:MeshInstance3D=meshes[0]
		decor_assets[name]={"mesh":m.mesh,"mat":m.get_active_material(0),"bounds":m.mesh.get_aabb()}
	src.free()
func build_landmarks()->void:
	var ger:PackedScene=game.custom_scene("ger")
	var rock:PackedScene=game.custom_scene("scanned_rock")
	if ger:
		for loc in [PLACES[0].pos,PLACES[5].pos]:
			for i in range(4):
				var x:float=loc.x+cos(i*TAU/4)*12
				var z:float=loc.y+sin(i*TAU/4)*12
				var n=ger.instantiate()
				add_child(n)
				Scale.fit(n,Vector3(x,ground(x,z),z),Vector3(6.1,0,0),i*.6,0)
				fixed_blockers.append({"p":Vector2(x,z),"r":2.8})
	if rock:
		for p in [PLACES[2].pos,PLACES[4].pos]:
			for i in range(5):
				var x:float=p.x+cos(i*TAU/5)*3
				var z:float=p.y+sin(i*TAU/5)*3
				var n=rock.instantiate()
				add_child(n)
				Scale.fit(n,Vector3(x,ground(x,z),z),Vector3(0,1.8+i*.20,0),i)
				fixed_blockers.append({"p":Vector2(x,z),"r":1.2})
	var wood=StandardMaterial3D.new()
	wood.albedo_color=Color("#765338")
	for side in [-1,1]:
		for z in [-12,12]:
			var pole=MeshInstance3D.new()
			var mesh=CylinderMesh.new()
			mesh.top_radius=.09
			mesh.bottom_radius=.11
			mesh.height=2.1
			pole.mesh=mesh
			pole.material_override=wood
			var px=river_x(z)+side*16
			pole.position=Vector3(px,ground(px,z)+1.05,z)
			add_child(pole)
			var flag=MeshInstance3D.new()
			var cloth=BoxMesh.new()
			cloth.size=Vector3(.1,.36,.63)
			flag.mesh=cloth
			var gold=StandardMaterial3D.new()
			gold.albedo_color=Color("#dfa94c")
			flag.material_override=gold
			pole.add_child(flag)
			flag.position=Vector3(0,.78,.35)
	for i in range(PLACES.size()):
		var p:Vector2=PLACES[i].pos
		var label=Label3D.new()
		label.text=PLACES[i].label
		label.font_size=36
		label.pixel_size=.015
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate=Color("#f7dfb1")
		label.outline_size=7
		label.position=Vector3(p.x,ground(p.x,p.y)+4.5,p.y)
		label.visibility_range_end=90
		add_child(label)
func stream_near(initial:bool=false)->void:
	var k=Vector2i(floori(mount.position.x/DECOR_CELL),floori(mount.position.z/DECOR_CELL))
	if k==center_cell:return
	center_cell=k
	pending.clear()
	for key in chunks.keys():
		if absi(key.x-k.x)>2 or absi(key.y-k.y)>2:
			chunks[key].queue_free()
			chunks.erase(key)
			blockers.erase(key)
	for radius in range(3):
		for z in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				if maxi(absi(x),absi(z))!=radius:continue
				var c=k+Vector2i(x,z)
				if c.x< -12 or c.x>=12 or c.y< -12 or c.y>=12 or chunks.has(c):continue
				if initial and radius<=1:make_decor(c)
				else:pending.append(c)
func make_decor(c:Vector2i)->void:
	if chunks.has(c):return
	var n=Node3D.new()
	n.position=Vector3(c.x*DECOR_CELL,0,c.y*DECOR_CELL)
	add_child(n)
	chunks[c]=n
	blockers[c]=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=19000+c.x*193+c.y*787
	for name in decor_assets.keys():
		var a:Dictionary=decor_assets[name]
		var rock=name=="scanned_rock"
		var transforms:Array[Transform3D]=[]
		var count=20 if rock else [85,150,230][game.quality_mode]
		for i in range(count):
			var p=Vector3(rng.randf_range(0,DECOR_CELL),0,rng.randf_range(0,DECOR_CELL))
			var wx=p.x+n.position.x
			var wz=p.z+n.position.z
			if absf(wx-river_x(wz))<15 or absf(wz-28*sin(wx*.007))<4:continue
			if not rock and noise.get_noise_2d(wx*2,wz*2)<-.20:continue
			p.y=ground(wx,wz)
			var bounds:AABB=a.bounds
			var k=(rng.randf_range(.48,1.7) if rock else rng.randf_range(.22,.48))/maxf(bounds.size.y,.001)
			var basis=Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*k)
			var origin=p-basis*Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
			transforms.append(Transform3D(basis,origin))
			if rock:blockers[c].append({"p":Vector2(wx,wz),"r":maxf(.35,bounds.size.x*k*.38)})
		if transforms.is_empty():continue
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=a.mesh
		mm.instance_count=transforms.size()
		for i in range(transforms.size()):mm.set_instance_transform(i,transforms[i])
		var inst=MultiMeshInstance3D.new()
		inst.multimesh=mm
		inst.material_override=a.mat
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if not rock else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		n.add_child(inst)
	# Forest clusters in two valleys, fitted real trees with scale preserved.
	var forest=Vector2(n.position.x,n.position.z).distance_to(Vector2(-430,340))<220
	for i in range(9 if forest else 2):
		var p=Vector3(rng.randf_range(3,61),0,rng.randf_range(3,61))
		var wx=p.x+n.position.x
		var wz=p.z+n.position.z
		if absf(wx-river_x(wz))<23 or absf(wz-28*sin(wx*.007))<9:continue
		p.y=ground(wx,wz)
		var tree=game.PINE_MODEL.instantiate()
		n.add_child(tree)
		Scale.fit(tree,p,Vector3(0,rng.randf_range(4.5,8.5),0),rng.randf_range(0,TAU))
		game.set_model_range(tree,190.0)
		blockers[c].append({"p":Vector2(wx,wz),"r":.58})
func nearest_place()->Dictionary:
	var near={"label":"","distance":INF}
	if not is_instance_valid(mount):return near
	for place in PLACES:
		var d=Vector2(mount.position.x,mount.position.z).distance_to(place.pos)
		if d<near.distance:near={"label":place.label,"distance":d}
	return near
func step(dt:float,throttle:float,turn:float,boost:bool=false)->void:
	if not started:return
	var old=mount.position
	var wet=ground(old.x,old.z)<.24
	var target=0.0 if throttle<0 else (4.0 if throttle==0 else (15.0 if boost and stamina>0 else 10.8))
	if wet:target=minf(target,5.6)
	var ahead=old+Vector3(-sin(heading),0,-cos(heading))*2.5
	var slope=clampf((ground(ahead.x,ahead.z)-ground(old.x,old.z))/2.5,-.35,.35)
	target=0.0 if throttle<0 else clampf(target-slope*2.5,0,15)
	velocity=move_toward(velocity,target,dt*(2.4 if target>velocity else 5.0))
	stamina=clampf(stamina+dt*(-8.0 if boost and throttle>0 else 3.0),0,100)
	heading-=turn*dt*lerpf(1.25,.55,clampf(velocity/15,0,1))
	var direction=Vector3(-sin(heading),0,-cos(heading))
	var next=old+direction*velocity*dt
	next.x=clampf(next.x,-LIMIT+4,LIMIT-4)
	next.z=clampf(next.z,-LIMIT+4,LIMIT-4)
	if ground(next.x,next.z)<-.77:
		next=old
		velocity*=.4
		current_location="ГҮН УС  /  ГОЛЫН ГАРЦЫГ ХАЙ"
	for c in blockers.keys():
		if Vector2(c.x*DECOR_CELL,c.y*DECOR_CELL).distance_to(Vector2(next.x,next.z))>100:continue
		for o in blockers[c]:
			if Vector2(next.x,next.z).distance_to(o.p)<o.r+.45 and air<.8:
				next=old
				velocity*=.3
				break
	for o in fixed_blockers:
		if Vector2(next.x,next.z).distance_to(o.p)<o.r+.45 and air<.8:
			next=old
			velocity*=.3
			break
	if jump_pending and air<=.001 and velocity>2:
		air=.01
		vertical=4.8
		game.sound.effect("jump",-10)
	jump_pending=false
	if air>0:
		vertical-=9.81*dt
		air=maxf(0,air+vertical*dt)
		if air==0:vertical=0
	next.y=ground(next.x,next.z)+.12+air
	mount.position=next
	mount.rotation.y=heading
	mount.set_ground_pose(slope,Vector3(cos(heading),0,-sin(heading)).dot(surface_normal(next.x,next.z)),dt)
	mount.animate(dt,velocity,air>.01,turn,vertical)
	mount.contact_shadow(air)
	stream_near()
	for i in range(PLACES.size()):
		if Vector2(next.x,next.z).distance_to(PLACES[i].pos)<26:
			current_location=PLACES[i].label
			if not discovered.has(i):
				discovered.append(i)
				game.sound.effect("pickup",-10)
				var cfg=ConfigFile.new()
				cfg.set_value("world","discovered",discovered)
				cfg.save("user://exploration_v19.cfg")
	game.sound.update(dt,velocity,air,3 if wet else 0,velocity>.3)
func camera_update(dt:float,instant:bool=false)->void:
	if not is_instance_valid(mount):return
	var distance=[5.5,9.0,13.5][camera_mode]
	var up=[2.6,4.1,8.4][camera_mode]
	var back=Vector3(sin(heading),0,cos(heading))
	var p=mount.position+back*distance+Vector3.UP*up
	p.y=maxf(p.y,ground(p.x,p.z)+1.25)
	game.camera.position=p if instant else game.camera.position.lerp(p,clampf(dt*5.5,0,1))
	game.camera.look_at(mount.position-back*5+Vector3.UP*1.2)
	game.camera.fov=lerpf(game.camera.fov,66+velocity*.23,clampf(dt*4,0,1))
func apply_sun()->void:
	game.sun_light.rotation_degrees=Vector3(-16 if evening else -43,-45,0)
	game.sun_light.light_color=Color("#ffc184") if evening else Color("#fff1d8")
	game.sun_light.light_energy=.83 if evening else .93
	game.sky_env.ambient_light_color=Color("#dcc5aa") if evening else Color("#d1e6f1")
	game.sky_env.ambient_light_energy=.40
	game.sky_env.fog_density=.0018
	game.sky_material.set_shader_parameter("weather_tint",game.sun_light.light_color)
	game.sky_material.set_shader_parameter("overcast",0.0)
	game.sky_material.set_shader_parameter("golden",.85 if evening else 0.0)
	game.sound.weather(0)
func _exit_tree()->void:
	if is_instance_valid(hud):hud.queue_free()
