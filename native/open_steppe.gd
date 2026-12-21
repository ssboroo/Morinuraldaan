extends Node3D
## Bounded 1.536 km square open steppe. Terrain is indexed; nearby vegetation streams in deterministic cells.
const Details=preload("res://steppe_details.gd")
const Horse=preload("res://horse.gd")
const Scale=preload("res://model_scale.gd")
const HUD=preload("res://steppe_hud.gd")
const RideSurface=preload("res://ride_surface.gd")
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
const QUEST_ORDER=[0,5,3,1,2,4]
const QUEST_TITLES=["УЯАЧИЙН ЗАХИА","ЗУНЫ БЭЛЧЭЭР","ОЙН ЗАМ","ГОЛЫН ГАРЦ","ХӨХ ХАДАТ ДАВАА","АЛТАН ОВОО"]
const QUEST_TEXT=["Уяачийн хотод очиж захиагаа ав.","Бэлчээрийн хүлгүүдийг эргэ.","Хангайн ойд хүрч замаа тэмдэглэ.","Гүехэн голын гарцад оч.","Хөх хадат давааг дав.","Чулуун овоонд аяллаа дуусга."]
var quest_notice=""
var notice_timer:float=0.0
var weather_mode:int=0
var rain:Node3D
var herd:Array[Dictionary]=[]
var waypoint:Node3D
var place_labels:Array[Label3D]=[]
var photo_mode=false
var photo_yaw=0.0
var photo_pitch=.22
var photo_distance=7.0
var photo_drag=false
var weather_clock:float=0.0
var wetness:float=0.0
var last_native_wetness:float=-1.0
var next_cloud_update:float=0.0
var dem=PackedFloat32Array()
var dem_min:float=0.0
var native_terrain:Node3D
var previous_occlusion:bool=false
const NativeTerrain=preload("res://terrain_native.gd")
var surface_fx:Node3D
var camera_heading:float=0.0
var camera_focus:Vector3
var turn_rate:float=0.0
var terrain_label="ХЭЭРИЙН ХӨРС"
var gait_mode:int=2
const GAIT_NAMES=["АЛХАА","ШОГШОО","ЦОГИО","ДАВХИЛ"]
const REGION_NAMES=["ХУСТАЙН НУРУУ","ОРХОНЫ ХӨНДИЙ","ХӨВСГӨЛ","ӨМНӨГОВЬ","ХЭНТИЙ","АЛТАЙ","ХҮЙ ДОЛООН ХУДАГ"]
const REGION_KEYS=["khustai","orkhon","khuvsgul","gobi","khentii","altai","khui"]
const SEASONS=["ХАВАР","ЗУН","НАМАР","ӨВӨЛ"]
var region:int=0
var season:int=1
var night=false
var live_world:Node3D
var needs_clock:float=0
var terrain_tint:Color=Color.WHITE
var mounted=true

func setup(g:Node)->void:
	game=g
	region=clampi(game.region_choice,0,6)
	noise.seed=19024+region*79
	noise.frequency=.010
	noise.fractal_octaves=4
	var dem_path="res://assets/v25/khustai_dem.f32" if region==0 else "res://assets/v28/"+REGION_KEYS[region]+"_dem.f32"
	var raw=FileAccess.get_file_as_bytes(dem_path) if FileAccess.file_exists(dem_path) else PackedByteArray()
	if raw.size()==385*385*4:
		dem=raw.to_float32_array()
		dem_min=dem[0]
		for h in dem:dem_min=minf(dem_min,h)
	previous_occlusion=get_viewport().use_occlusion_culling
	get_viewport().use_occlusion_culling=game.quality_mode>0
	terrain_material=ShaderMaterial.new()
	terrain_material.shader=preload("res://open_steppe.gdshader")
	terrain_material.set_shader_parameter("meadow",preload("res://assets/meadow-grass.jpg"))
	terrain_material.set_shader_parameter("meadow_normal",preload("res://assets/meadow-normal.jpg"))
	for pair in [["stone","rock_ground_diff.jpg"],["stone_normal","rock_ground_normal.jpg"],["soil","dirt_diff.jpg"],["soil_normal","dirt_normal.jpg"]]:
		var tex=game.external_texture(pair[1])
		if not tex:
			tex={"stone":preload("res://assets/gravel-road.jpg"),"stone_normal":preload("res://assets/gravel-road-normal.jpg"),"soil":preload("res://assets/dirt.jpg"),"soil_normal":preload("res://assets/dirt-normal.jpg")}[pair[0]]
		terrain_material.set_shader_parameter(pair[0],tex)
	if RenderingServer.get_current_rendering_method()=="forward_plus" or "--v25-native-test" in OS.get_cmdline_user_args():
		native_terrain=NativeTerrain.build(self)
	if not is_instance_valid(native_terrain):
		for z in range(-int(LIMIT),int(LIMIT),TERRAIN_CELL):
			for x in range(-int(LIMIT),int(LIMIT),TERRAIN_CELL):make_terrain(x,z)
	else:terrain_count=native_terrain.data.get_region_count() if native_terrain.data.has_method("get_region_count") else 4
	if region!=3:make_river()
	build_horizon()
	for name in ["scanned_grass","scanned_grass_02","scanned_rock"]:
		cache_mesh(name)
	build_landmarks()
	build_region_landmark()
	mount=Horse.new()
	add_child(mount)
	mount.build(game.HORSE_COATS[game.horse_variant],game.RIDER_COLORS[game.rider_variant],8,game.horse_variant)
	mount.apply_equipment(game.profile.stable.horse(game.horse_variant).equipped)
	mount.position=Vector3(-125,ground(-125,60)+0.12,60)
	mount.animate(.01,0,false,0)
	surface_fx=RideSurface.new()
	add_child(surface_fx)
	surface_fx.setup(self,mount)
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
	build_herd()
	live_world=preload("res://living_world.gd").new()
	add_child(live_world)
	live_world.setup(self)
	build_waypoint()
	build_rain()
	started=true
	apply_season()
	camera_update(1,true)
	apply_sun()
func river_x(z:float)->float:
	return 48.0*sin(z*.008)+20.0*sin(z*.019)
func height_field(x:float,z:float)->float:
	var d=absf(x-river_x(z))
	var rolling=10.0+noise.get_noise_2d(x,z)*20.0+7.0*sin(x*.004)*cos(z*.004)
	if not dem.is_empty():
		var ux=clampf((x+768)/4,0,384)
		var uz=clampf((z+768)/4,0,384)
		var ix=mini(floori(ux),383)
		var iz=mini(floori(uz),383)
		var h0=lerpf(dem[iz*385+ix],dem[iz*385+ix+1],ux-ix)
		var h1=lerpf(dem[(iz+1)*385+ix],dem[(iz+1)*385+ix+1],ux-ix)
		rolling=4.0+(lerpf(h0,h1,uz-iz)-dem_min)*[.78,.70,.68,.44,.65,.80,.55][region]
	var hills=pow(smoothstep(90,680,d),1.3)*(28+25*maxf(0,noise.get_noise_2d(x+200,z-500)))
	var bed=-1.4+1.0*exp(-pow(z/27.0,2.0))
	if region==3:return rolling+3.4*sin(x*.032+sin(z*.012))*cos(z*.012)
	if region==2:
		var lake=Vector2(x-225,z+280).length()
		rolling=lerpf(-1.8,rolling,smoothstep(115,190,lake))
	return lerpf(bed,maxf(-1.8 if region==2 else 2.4,rolling+(hills if dem.is_empty() else 0.0)),smoothstep(6.8,65 if not dem.is_empty() else 36,d))
# Exact interpolation of the rendered terrain triangles (4 m grid).
# The horse and props sample this rather than the continuous noise function.
func ground(x:float,z:float)->float:
	if is_instance_valid(native_terrain):
		var sample:float=native_terrain.data.get_height(Vector3(x,0,z))
		if is_finite(sample):return sample
	var a=floorf(x/4.0)*4.0
	var b=floorf(z/4.0)*4.0
	var u=(x-a)/4.0
	var v=(z-b)/4.0
	var h00=height_field(a,b)
	var h10=height_field(a+4,b)
	var h01=height_field(a,b+4)
	if u+v<=1.0:return h00+(h10-h00)*u+(h01-h00)*v
	var h11=height_field(a+4,b+4)
	return h11+(h01-h11)*(1-u)+(h10-h11)*(1-v)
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
			verts.append(Vector3(i*4,height_field(px,pz),j*4))
			normals.append(Vector3(height_field(px-1,pz)-height_field(px+1,pz),2.0,height_field(px,pz-1)-height_field(px,pz+1)).normalized())
			var tangent=Vector3(2.0,height_field(px+1,pz)-height_field(px-1,pz),0).normalized()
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
	m.shader=preload("res://steppe_water.gdshader")
	var node=MeshInstance3D.new()
	node.mesh=st.commit()
	node.material_override=m
	add_child(node)
	if region==2:
		var lake=MeshInstance3D.new()
		var plane=PlaneMesh.new()
		plane.size=Vector2(380,380)
		lake.mesh=plane
		lake.material_override=m
		lake.position=Vector3(225,.28,-280)
		add_child(lake)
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
	if not scene:
		if name=="scanned_rock":scene=preload("res://assets/rock/rock_07_1k.gltf")
		elif name=="scanned_grass":
			var blades=Details.grass()
			var meadow=ShaderMaterial.new()
			meadow.shader=preload("res://meadow.gdshader")
			meadow.set_shader_parameter("green",Color("#97a150") if region!=3 else Color("#c4915c"))
			decor_assets[name]={"mesh":blades,"mat":meadow,"bounds":blades.get_aabb(),"native":true}
			return
		else:return
	var src=scene.instantiate()
	var meshes=src.find_children("*","MeshInstance3D",true,false)
	if not meshes.is_empty():
		var m:MeshInstance3D=meshes[0]
		decor_assets[name]={"mesh":m.mesh,"mat":m.get_active_material(0),"bounds":m.mesh.get_aabb()}
	src.free()
func build_landmarks()->void:
	var ger:PackedScene=game.custom_scene("ger")
	if not ger:ger=preload("res://assets/ger.glb")
	var rock:PackedScene=game.custom_scene("scanned_rock")
	if not rock:rock=preload("res://assets/rock/rock_07_1k.gltf")
	if ger:
		for loc in [PLACES[0].pos,PLACES[5].pos]:
			for i in range(4):
				var x:float=loc.x+cos(i*TAU/4)*12
				var z:float=loc.y+sin(i*TAU/4)*12
				var n=preload("res://encampment.gd").ger() if ger==preload("res://assets/ger.glb") else ger.instantiate()
				add_child(n)
				Scale.fit(n,Vector3(x,ground(x,z)-.21,z),Vector3(6.1,0,0),i*.6,0)
				# Pack earth beneath the ger on the downhill side.
				var bank=preload("res://encampment.gd").ring(self,4.1,3.07,ground(x,z)-.69,1.33,game.mat(Color("#605136")))
				bank.position.x=x
				bank.position.z=z
				fixed_blockers.append({"p":Vector2(x,z),"r":2.8})
				var oc=OccluderInstance3D.new()
				var box=BoxOccluder3D.new()
				box.size=Vector3(2.5,1.35,2.5)
				oc.occluder=box
				oc.position=Vector3(x,ground(x,z)+.75,z)
				add_child(oc)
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
		place_labels.append(label)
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
		var count=6 if rock else int([900,2800,4800][game.quality_mode]*(.12 if region==3 else (.5 if region==5 else 1.0)))
		for i in range(count):
			var p=Vector3(rng.randf_range(0,DECOR_CELL),0,rng.randf_range(0,DECOR_CELL))
			var wx=p.x+n.position.x
			var wz=p.z+n.position.z
			if absf(wx-river_x(wz))<15 or absf(wz-28*sin(wx*.007))<4:continue
			# Keep the initial ride-out corridor unobstructed for the first 100 m.
			if rock and absf(wx+125)<5 and wz>=-45 and wz<=65:continue
			if not rock and (noise.get_noise_2d(wx*2,wz*2)<-.20 or surface_normal(wx,wz).y<.86):continue
			p.y=ground(wx,wz)-(.14 if rock else 0.)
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
		inst.material_override=Details.stone() if rock else game.wind_grass(a.mat,a.bounds)
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if not rock else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		inst.visibility_range_end=170 if rock else 125
		inst.visibility_range_end_margin=15
		n.add_child(inst)
	# Forest clusters in two valleys, fitted real trees with scale preserved.
	var forest=Vector2(n.position.x,n.position.z).distance_to(Vector2(-430,340))<220
	for i in range(0 if region==3 else (12 if region in [2,4] else (9 if forest else 2))):
		var p=Vector3(rng.randf_range(3,61),0,rng.randf_range(3,61))
		var wx=p.x+n.position.x
		var wz=p.z+n.position.z
		if absf(wx-river_x(wz))<23 or absf(wz-28*sin(wx*.007))<9:continue
		if absf(wx+125)<5 and wz>=-45 and wz<=65:continue
		p.y=ground(wx,wz)
		Details.tree(n,p,rng.randf_range(5.2,11.2),rng.randf_range(0,TAU))
		blockers[c].append({"p":Vector2(wx,wz),"r":.58})
func nearest_place()->Dictionary:
	var near={"label":"","distance":INF}
	if not is_instance_valid(mount):return near
	for place in PLACES:
		var d=Vector2(mount.position.x,mount.position.z).distance_to(place.pos)
		if d<near.distance:near={"label":place.label,"distance":d}
	return near
func step(dt:float,throttle:float,turn:float,boost:bool=false)->void:
	if not started or photo_mode:return
	notice_timer=maxf(0,notice_timer-dt)
	weather_clock+=dt
	if is_instance_valid(live_world):live_world.tick(dt)
	needs_clock+=dt
	if needs_clock>5:
		needs_clock=0
		var h=game.profile.stable.horse(game.horse_variant)
		h.hunger=maxf(0,h.hunger-.25*(1+velocity/8))
		h.thirst=maxf(0,h.thirst-.35*(1+velocity/8))
		game.profile.save_file()
	wetness=move_toward(wetness,1.0 if weather_mode==2 and region!=3 else 0.0,dt*(.035 if weather_mode==2 else .012))
	terrain_material.set_shader_parameter("rain_wetness",wetness)
	if absf(wetness-last_native_wetness)>.04 or (wetness==0.0 and last_native_wetness!=0.0):
		NativeTerrain.wet(native_terrain,wetness,terrain_tint)
		last_native_wetness=wetness
	var solar=sin(weather_clock*.0015)
	game.sun_light.rotation_degrees=Vector3((-16 if evening else (-5 if night else -43))+solar*9,-45+weather_clock*.045,0)
	if weather_clock>=next_cloud_update:
		game.sky_material.set_shader_parameter("cloud_offset",Vector2(weather_clock*.45,weather_clock*.19))
		next_cloud_update=weather_clock+.5
	update_herd(dt)
	if not mounted:
		velocity=0
		air=0
		mount.animate(dt,0,false,0)
		return
	var old=mount.position
	var wet=ground(old.x,old.z)<.24
	var target=0.0 if throttle<0 else (4.0 if throttle==0 else (15.0 if boost and stamina>0 else [1.8,4.8,8.2,12.0][gait_mode]))
	var rain_wet=weather_mode==2 or wetness>.25
	terrain_label="ГОЛЫН ГАРЦ" if wet else ("НОЙТОН ХӨРС" if rain_wet else "ХЭЭРИЙН ХӨРС")
	if wet:target=minf(target,5.6)
	elif rain_wet:target=minf(target,12.6)
	var care=game.profile.stable.horse(game.horse_variant)
	if minf(care.hunger,care.thirst)<25:target=minf(target,7.5)
	if stamina<15.0 and throttle>0:target=minf(target,8.5+stamina*.14)
	var ahead=old+Vector3(-sin(heading),0,-cos(heading))*2.5
	var slope=clampf((ground(ahead.x,ahead.z)-ground(old.x,old.z))/2.5,-.35,.35)
	target=0.0 if throttle<0 else clampf(target-slope*2.5,0,15)
	velocity=move_toward(velocity,target,dt*(1.6 if wet else (1.9 if rain_wet else 2.4)) if target>velocity else dt*(3.4 if rain_wet else 5.0))
	stamina=clampf(stamina+dt*(-8.0-maxf(slope,0)*5.0 if boost and throttle>0 else (1.1 if velocity>7 else 4.0)),0,100)
	var grip=.68 if wet else (.78 if rain_wet else 1.0)
	var desired_turn=turn*lerpf(1.25,.55,clampf(velocity/15,0,1))*grip
	turn_rate=move_toward(turn_rate,desired_turn,dt*3.2)
	heading-=turn_rate*dt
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
	mount.set_ground_pose(slope,-Vector3(cos(heading),0,-sin(heading)).dot(surface_normal(next.x,next.z)),dt)
	mount.animate(dt,velocity,air>.01,turn,vertical)
	if is_instance_valid(surface_fx):mount.position.y+=surface_fx.fit_ground(dt,air)
	if is_instance_valid(surface_fx):surface_fx.apply_ik(air)
	mount.contact_shadow(air)
	if is_instance_valid(surface_fx):
		var hit:bool=surface_fx.update(dt,velocity,air)
		if hit:game.sound.contact(mount.global_position,velocity,3 if wet or rain_wet else 0)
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
	game.sound.update(dt,velocity,air,3 if wet else 0,velocity>.3,true,stamina,mount.global_position)
func camera_update(dt:float,instant:bool=false)->void:
	if not is_instance_valid(mount):return
	if is_instance_valid(rain):
		rain.position=game.camera.position+Vector3(0,5,-4)
		rain.emitting=weather_mode==2 and region!=3
	if photo_mode:
		game.sound.update(dt,0,0,0,false,true,100,mount.global_position)
		var target=mount.position+Vector3.UP*1.12
		var offset=Vector3(sin(photo_yaw)*cos(photo_pitch),sin(photo_pitch),cos(photo_yaw)*cos(photo_pitch))*photo_distance
		var p=target+offset
		p.y=maxf(p.y,ground(p.x,p.z)+.5)
		game.camera.position=p
		game.camera.look_at(target)
		game.camera.fov=48
		return
	var distance=[5.5,9.0,13.5][camera_mode]
	var up=[2.6,4.1,8.4][camera_mode]
	if instant:camera_heading=heading
	else:camera_heading=lerp_angle(camera_heading,heading,1.0-exp(-dt*4.5))
	var back=Vector3(sin(camera_heading),0,cos(camera_heading))
	var p=mount.position+back*distance+Vector3.UP*up
	p.y=maxf(p.y,ground(p.x,p.z)+1.25)
	game.camera.position=p if instant else game.camera.position.lerp(p,clampf(dt*5.5,0,1))
	var focus=mount.position-back*5+Vector3.UP*1.2
	camera_focus=focus if instant else camera_focus.lerp(focus,1.0-exp(-dt*6.0))
	game.camera.look_at(camera_focus)
	game.camera.fov=lerpf(game.camera.fov,66+velocity*.23,clampf(dt*4,0,1))
func apply_sun()->void:
	game.sun_light.rotation_degrees=Vector3(-16 if evening else -34,114,0)
	game.sun_light.light_color=Color("#ffc184") if evening else Color("#fff1d8")
	game.sun_light.light_energy=.77 if evening else .76
	game.sky_env.ambient_light_color=Color("#dcc5aa") if evening else Color("#d1e6f1")
	game.sky_env.ambient_light_energy=.38
	game.sky_env.fog_density=.006 if weather_mode==2 else (.003 if weather_mode==1 else .0018)
	if terrain_material:terrain_material.set_shader_parameter("rain_wetness",wetness)
	game.sky_material.set_shader_parameter("weather_tint",game.sun_light.light_color)
	game.sky_material.set_shader_parameter("overcast",.85 if weather_mode==2 else (.45 if weather_mode==1 else 0.0))
	game.sky_material.set_shader_parameter("golden",.85 if evening else 0.0)
	game.sky_material.set_shader_parameter("night_amount",1.0 if night else 0.0)
	if region==3 and weather_mode==2:
		game.sky_env.fog_light_color=Color("#b39b72")
		game.sky_env.fog_density=.013
	else:game.sky_env.fog_light_color=Color("#a3b9cf")
	if weather_mode==2:
		game.sun_light.light_color=Color("#b4c8d6")
		game.sun_light.light_energy=.42
		game.sky_env.ambient_light_color=Color("#becbd4")
		game.sky_material.set_shader_parameter("weather_tint",game.sun_light.light_color)
	if night:
		game.sun_light.light_color=Color("#a7b7ed")
		game.sun_light.light_energy=.18
		game.sky_env.ambient_light_color=Color("#6476ae")
		game.sky_env.ambient_light_energy=.28
	if is_instance_valid(rain):rain.emitting=weather_mode==2 and region!=3
	game.sound.weather(3 if weather_mode==2 else 0)
func _exit_tree()->void:
	if is_instance_valid(game):
		game.get_viewport().use_occlusion_culling=previous_occlusion
		game.sky_material.set_shader_parameter("cloud_offset",Vector2.ZERO)
		game.sky_material.set_shader_parameter("night_amount",0.0)
		game.sky_env.fog_light_color=Color("#9db9d1")
	if is_instance_valid(hud):hud.queue_free()


func quest_target()->Dictionary:
	var stage:int=game.profile.expedition_stage
	if stage>=QUEST_ORDER.size():return {"label":"АЯЛАЛ ДУУССАН","pos":Vector2(mount.position.x,mount.position.z),"done":true}
	var p:Dictionary=PLACES[QUEST_ORDER[stage]]
	return {"label":p.label,"pos":p.pos,"done":false,"title":QUEST_TITLES[stage],"text":QUEST_TEXT[stage]}
func quest_distance()->float:
	var target=quest_target()
	return Vector2(mount.position.x,mount.position.z).distance_to(target.pos)
func interact(save_path:String="user://profile_v12.cfg")->bool:
	if photo_mode:return false
	var stage:int=game.profile.expedition_stage
	if stage>=QUEST_ORDER.size():
		quest_notice="АЛТАН АЯЛАЛ БҮРЭН ДУУССАН"
		notice_timer=4
		return false
	if quest_distance()>28.0 or velocity>1.8:
		quest_notice="ЗОРИЛТОТ ГАЗАРТ ОЧООД ЗОГСОНО УУ"
		notice_timer=3
		return false
	var reward:int=game.profile.claim_expedition(stage,game.horse_variant,save_path)
	if reward<0:return false
	quest_notice="%s  ✓   +%d ШАГАЙ   +%d XP"%[QUEST_TITLES[stage],reward,10+stage*5]
	notice_timer=5
	game.sound.effect("go",-9,1.1)
	build_waypoint()
	return true
func build_waypoint()->void:
	if is_instance_valid(waypoint):waypoint.queue_free()
	var target=quest_target()
	for label in place_labels:label.visible=target.done or label.text!=target.label
	if target.done:return
	waypoint=Node3D.new()
	add_child(waypoint)
	waypoint.position=Vector3(target.pos.x,ground(target.pos.x,target.pos.y),target.pos.y)
	var beam=MeshInstance3D.new()
	var cylinder=CylinderMesh.new()
	cylinder.top_radius=.055
	cylinder.bottom_radius=.055
	cylinder.height=9.0
	beam.mesh=cylinder
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("#efc26f")
	mat.emission_enabled=true
	mat.emission=Color("#d99c3c")
	mat.emission_energy_multiplier=1.1
	beam.material_override=mat
	beam.position.y=4.5
	waypoint.add_child(beam)
	var label=Label3D.new()
	label.text="◆  "+target.label
	label.font_size=44
	label.pixel_size=.019
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate=Color("#ffdb91")
	label.position.y=9.4
	label.outline_size=9
	label.visibility_range_end=230
	waypoint.add_child(label)
func build_herd()->void:
	# Actual rigged horse models, unmounted; local herds only animate near the player.
	var rng=RandomNumberGenerator.new()
	rng.seed=20190
	for i in range(4):
		var loc=PLACES[5].pos if i<3 else PLACES[0].pos
		var center=loc+Vector2(30+i*6,26+i*3)
		var h=Horse.new()
		add_child(h)
		h.build(game.HORSE_COATS[(i+1)%5],game.RIDER_COLORS[i%4],i+1,(i+1)%5)
		h.rider.hide()
		h.mount.hide()
		if is_instance_valid(h.saddle_visual):h.saddle_visual.hide()
		for piece in h.reins+h.stirrups+h.stirrup_leathers+h.headgear+h.fittings:piece.hide()
		h.position=Vector3(center.x,ground(center.x,center.y)+.12,center.y)
		h.visible=false
		herd.append({"node":h,"center":center,"phase":rng.randf_range(0,TAU),"angle":0.0})
func update_herd(dt:float)->void:
	for row in herd:
		var h:Node3D=row.node
		var near=Vector2(mount.position.x,mount.position.z).distance_to(row.center)<120.0
		h.visible=near
		if not near:continue
		row.phase+=dt*.19
		var destination:Vector2=row.center+Vector2(cos(row.phase),sin(row.phase))*8
		var dir=destination-Vector2(h.position.x,h.position.z)
		var v=minf(1.6,dir.length()/maxf(dt,.001))
		if dir.length()>.01:
			var heading_target=atan2(-dir.x,-dir.y)
			row.angle=lerp_angle(row.angle,heading_target,clampf(dt*3,0,1))
			var p=Vector2(h.position.x,h.position.z).move_toward(destination,v*dt)
			h.position=Vector3(p.x,ground(p.x,p.y)+.12,p.y)
			h.rotation.y=row.angle
		h.animate(dt,v,false,0)
		h.contact_shadow(0)
func build_rain()->void:
	var gpu=RenderingServer.get_current_rendering_method()=="forward_plus" and DisplayServer.get_name()!="headless"
	rain=GPUParticles3D.new() if gpu else CPUParticles3D.new()
	rain.amount=900 if gpu else 360
	rain.lifetime=1.1
	rain.local_coords=true
	if gpu:
		var p=ParticleProcessMaterial.new()
		p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		p.emission_box_extents=Vector3(13,5,13)
		p.direction=Vector3(.16,-1,.06)
		p.spread=4
		p.gravity=Vector3(0,-9,0)
		p.initial_velocity_min=8
		p.initial_velocity_max=13
		rain.process_material=p
		rain.visibility_aabb=AABB(Vector3(-18,-20,-18),Vector3(36,35,36))
	else:
		rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
		rain.emission_box_extents=Vector3(13,5,13)
		rain.direction=Vector3(.16,-1,.06)
		rain.spread=4
		rain.gravity=Vector3(0,-9,0)
		rain.initial_velocity_min=8
		rain.initial_velocity_max=13
	var mesh=QuadMesh.new()
	mesh.size=Vector2(.013,.30)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color=Color(.77,.88,1,.38)
	mesh.material=mat
	if gpu:rain.draw_pass_1=mesh
	else:rain.mesh=mesh
	rain.emitting=false
	add_child(rain)
func cycle_weather()->void:
	weather_mode=(weather_mode+1)%3
	apply_sun()
	quest_notice=["ЦЭЛМЭГ","ҮҮЛЭРХЭГ","ШОРООН ШУУРГА" if region==3 else "БОРОО"][weather_mode]
	notice_timer=2
func toggle_photo()->void:
	photo_mode=not photo_mode
	photo_drag=false
	jump_pending=false
	hud.visible=not photo_mode
	if photo_mode:
		photo_yaw=heading+.8
		photo_pitch=.22
		photo_distance=7
		velocity=0
		game.sound.update(.1,0,0,0,false)
	else:camera_update(.016,true)
func photo_input(event:InputEvent)->void:
	if not photo_mode:return
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:photo_drag=event.pressed
		if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP:photo_distance=maxf(2.4,photo_distance*.9)
		if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN:photo_distance=minf(22,photo_distance*1.1)
	elif event is InputEventMouseMotion and photo_drag:
		photo_yaw-=event.relative.x*.008
		photo_pitch=clampf(photo_pitch+event.relative.y*.004,-.1,1.12)
func capture_photo()->void:
	if not photo_mode or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	if not is_instance_valid(game):return
	var folder="user://photos"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var stamp=Time.get_datetime_string_from_system().replace(":","-")
	var image=game.get_viewport().get_texture().get_image()
	var result=image.save_png(folder+"/Khuleg-"+stamp+".png")
	quest_notice="ЗУРАГ ХАДГАЛАГДЛАА" if result==OK else "ЗУРАГ ХАДГАЛЖ ЧАДСАНГҮЙ"
	notice_timer=5


func export_heightmap()->void:
	# Terrain3D-compatible floating height raster sampled at exact native grid.
	var image=Image.create(385,385,false,Image.FORMAT_RF)
	for z in range(385):
		for x in range(385):
			image.set_pixel(x,z,Color(height_field(-LIMIT+x*4,-LIMIT+z*4),0,0,1))
	var folder="user://terrain_export"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var error=image.save_exr(folder+"/khuleg_height.exr",true)
	var file=FileAccess.open(folder+"/terrain.json",FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"width":385,"height":385,"spacing_m":4,"origin_x":-LIMIT,"origin_z":-LIMIT,"units":"metres","format":"float EXR"},"  "))
		file.close()
	quest_notice="ГАЗРЫН ӨНДӨРШИЛ ХАДГАЛАГДЛАА" if error==OK else "ӨНДӨРШИЛ ХАДГАЛЖ ЧАДСАНГҮЙ"
	notice_timer=5


func apply_season()->void:
	var palette=[Color("#d6d0a2"),Color.WHITE,Color("#d9ab6f"),Color("#b7c8de")]
	var region_colors=[Color.WHITE,Color("#a7ba8f"),Color("#a6b9af"),Color("#d9b77a"),Color("#9bbc88"),Color("#bac9d8"),Color("#d5caa3")]
	terrain_tint=palette[season]*region_colors[region]
	terrain_material.set_shader_parameter("region_tint",terrain_tint)
	terrain_material.set_shader_parameter("snow",.72 if season==3 or region==5 else 0.0)
	terrain_material.set_shader_parameter("desert",1.0 if region==3 else 0.0)
	NativeTerrain.wet(native_terrain,wetness,terrain_tint)
func cycle_season()->void:
	season=(season+1)%4
	apply_season()
func cycle_day()->void:
	if night:
		night=false
		evening=false
	elif evening:
		night=true
		evening=false
	else:evening=true
	apply_sun()
func toggle_mount()->void:
	if velocity>1.0 or air>.01:return
	mounted=not mounted
	mount.is_dismounted=not mounted
	mount.dynamics.initialized=false
	for rein in mount.reins:rein.visible=mounted
	quest_notice="МОРДСОН" if mounted else "МОРИНООС БУУЛАА"
	notice_timer=2.0
func care_horse(action:int)->void:
	if mounted or velocity>.5:return
	if game.profile.stable.care(game.horse_variant,action):
		mount.care_pose=.8 if action>0 else .2
		stamina=minf(100,stamina+5)
		game.profile.save_file()
		quest_notice=["МОРИО ИЛЛЭЭ","МОРИО ХООЛЛОЛОО","МОРИО УСАЛЛАА"][action]
		notice_timer=2.0


func build_region_landmark()->void:
	if region==6:
		for i in range(3):
			var scene=game.custom_scene("grandstand")
			if scene:
				var stand=scene.instantiate()
				add_child(stand)
				var x=-190+i*24
				Scale.fit(stand,Vector3(x,ground(x,90),90),Vector3(18,0,0),0)
		var scene=game.custom_scene("naadam_banner")
		if scene:
			var banner=scene.instantiate()
			add_child(banner)
			Scale.fit(banner,Vector3(-160,ground(-160,110),110),Vector3(10,0,0),0)
	if region==1:
		var x=river_x(-220)+14.0
		var z=-220.0
		var cliff=game.custom_scene("scanned_rock")
		if cliff:
			for i in range(4):
				var rock=cliff.instantiate()
				add_child(rock)
				var px=x+i*2.4
				Scale.fit(rock,Vector3(px,ground(px,z),z),Vector3(4,7,4),i*.6)
		var water=MeshInstance3D.new()
		var quad=QuadMesh.new()
		quad.size=Vector2(4,7)
		water.mesh=quad
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://cascade.gdshader")
		water.material_override=mat
		add_child(water)
		water.position=Vector3(x+2,ground(x,z)+3.5,z-2.2)
