extends Node3D
const Horse = preload("res://horse.gd")
const LENGTHS := [1800.0,2150.0,2450.0]
const NAMES := ["ТАЛ ХЭЭР","АЛТАН ГОВЬ","ХӨВСГӨЛ"]
var track := 0
var state := "menu"
var course: Node3D
var player: Node3D
var rivals: Array[Node3D] = []
var obstacles: Array[Dictionary] = []
var camera: Camera3D
var hud: Label
var notice: Label
var panel: PanelContainer
var menu_title: Label
var menu_sub: Label
var track_row: HBoxContainer
var play_button: Button
var speed := 0.0
var energy := 100.0
var distance := 0.0
var lateral := 0.0
var air := 0.0
var vert := 0.0
var clock := 0.0
var countdown := 3.0
var score := 0
var toast_time := 0.0
var rng := RandomNumberGenerator.new()
var grass: StandardMaterial3D
var rock: StandardMaterial3D
var path_mat: StandardMaterial3D
var sky_env: Environment
var dust: GPUParticles3D
var screen: CanvasLayer

func mat(c: Color, rough := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func mesh_node(parent: Node3D, mesh: Mesh, p: Vector3, material: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material
	parent.add_child(n)
	n.position = p
	return n

func box(parent:Node3D,p:Vector3,size:Vector3,m:Material) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return mesh_node(parent,b,p,m)

func ball(parent:Node3D,p:Vector3,size:Vector3,m:Material) -> MeshInstance3D:
	var b := SphereMesh.new()
	b.radius=0.5
	b.height=1.0
	b.radial_segments=12
	b.rings=6
	var n := mesh_node(parent,b,p,m)
	n.scale=size
	return n

func curve(d:float) -> float:
	return 5.2*sin(d*0.0045)+2.1*sin(d*0.012)
func height(d:float) -> float:
	return 0.24*sin(d*0.015)

func _ready() -> void:
	camera = Camera3D.new()
	add_child(camera)
	camera.fov=73
	camera.far=750
	camera.current=true
	var sun:=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-49,-32,0)
	sun.light_color=Color("#fff0cf")
	sun.light_energy=1.25
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=90
	var world:=WorldEnvironment.new()
	add_child(world)
	sky_env=Environment.new()
	sky_env.background_mode=Environment.BG_SKY
	var sky:=Sky.new()
	var sky_mat:=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("#4288bf")
	sky_mat.sky_horizon_color=Color("#b2cee0")
	sky_mat.ground_bottom_color=Color("#556a43")
	sky_mat.ground_horizon_color=Color("#d8d5ba")
	sky.sky_material=sky_mat
	sky_env.sky=sky
	sky_env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky_env.ambient_light_color=Color("#d1e6f1")
	sky_env.ambient_light_energy=0.65
	sky_env.fog_enabled=true
	sky_env.fog_light_color=Color("#c5d6d7")
	sky_env.fog_density=0.002
	world.environment=sky_env
	build_ui()
	build_course()
	place_camera(0.0, true)
	if "--smoke-test" in OS.get_cmdline_user_args():
		start()
		countdown=0.0
		for i in range(180):
			race_step(0.02)
		print("KHULEG SMOKE OK: ",distance)
		get_tree().quit(0 if distance>20 else 1)

func build_course() -> void:
	if is_instance_valid(course):
		remove_child(course)
		course.queue_free()
	course=Node3D.new()
	add_child(course)
	rivals.clear()
	obstacles.clear()
	rng.seed=4829+track*719
	var ground_colors: Array[Color]=[Color("#74894d"),Color("#b39a66"),Color("#4f785b")]
	var road_colors: Array[Color]=[Color("#c1a477"),Color("#d4b389"),Color("#ac9b76")]
	grass=mat(ground_colors[track])
	path_mat=mat(road_colors[track])
	rock=mat(Color("#77796c"))
	var pine:=mat(Color("#314f35"))
	var bark:=mat(Color("#72583e"))
	var felt:=mat(Color("#e6ddc4"))
	var roof:=mat(Color("#b94f39"))
	var boundary:=mat(road_colors[track].lightened(0.32))
	# Long continuous terrain mesh, sculpted hills and a separate smooth curved road.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rt:=SurfaceTool.new()
	rt.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-8,int(LENGTHS[track]/5)+45):
		var a:=float(i)*5.0
		var b:=a+5.0
		var h_a:=height(a)
		var h_b:=height(b)
		for j in range(-16,16):
			var x:=float(j)*10
			var x2:=x+10
			var v0:=Vector3(x,h_a+land_height(x-curve(a),a),-a)
			var v1:=Vector3(x2,h_a+land_height(x2-curve(a),a),-a)
			var v2:=Vector3(x,h_b+land_height(x-curve(b),b),-b)
			var v3:=Vector3(x2,h_b+land_height(x2-curve(b),b),-b)
			st.set_color(ground_colors[track].lightened(0.08*sin(a*0.06+j)))
			for v in [v0,v2,v1,v1,v2,v3]:
				st.add_vertex(v)
		var c1:=curve(a)
		var c2:=curve(b)
		for v in [Vector3(c1-7.4,h_a+0.11,-a),Vector3(c2-7.4,h_b+0.11,-b),Vector3(c1+7.4,h_a+0.11,-a),Vector3(c1+7.4,h_a+0.11,-a),Vector3(c2-7.4,h_b+0.11,-b),Vector3(c2+7.4,h_b+0.11,-b)]:
			rt.add_vertex(v)
	st.generate_normals()
	rt.generate_normals()
	var terrain_mat:=ShaderMaterial.new()
	terrain_mat.shader=preload("res://land.gdshader")
	terrain_mat.set_shader_parameter("base_color",ground_colors[track])
	var road_surface:=ShaderMaterial.new()
	road_surface.shader=preload("res://land.gdshader")
	road_surface.set_shader_parameter("base_color",road_colors[track])
	road_surface.set_shader_parameter("grain",0.28)
	mesh_node(course,st.commit(),Vector3.ZERO,terrain_mat)
	mesh_node(course,rt.commit(),Vector3.ZERO,road_surface)
	# Roadside pennants and scenic objects.
	for d in range(-5,int(LENGTHS[track])+140,18):
		var z:=float(d)
		for side in [-1,1]:
			var x:float=curve(z)+side*8.3
			box(course,Vector3(x,height(z)+0.52,-z),Vector3(0.11,1.05,0.11),bark)
			box(course,Vector3(x,height(z)+1.1,-z),Vector3(0.32,0.32,0.10),boundary)
			if int(d/18)%5==0:
				var xx:float=curve(z)+side*rng.randf_range(15,27)
				var p:=Vector3(xx,height(z)+land_height(xx-curve(z),z),-z)
				if track==2:
					build_tree(p,pine,bark)
				elif int(d/18)%10==0:
					build_ger(p,felt,roof,bark)
				else:
					ball(course,p+Vector3(0,0.5,0),Vector3(2.1,1.4,1.6),rock)
	# Distant natural ridges add silhouette and parallax.
	for i in range(70):
		var d:=rng.randf_range(0,LENGTHS[track]+250)
		var x:=rng.randf_range(75,145)*(-1 if i%2==0 else 1)
		var h:=rng.randf_range(9,25)
		ball(course,Vector3(x,-h*0.12,-d),Vector3(rng.randf_range(45,90),h,rng.randf_range(55,120)),grass)
	# Thousands of tiny grass blades as a single GPU draw call.
	var blade:=PrismMesh.new()
	blade.size=Vector3(0.17,0.65,0.11)
	var multi:=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.mesh=blade
	multi.instance_count=3200
	for i in range(multi.instance_count):
		var d:=rng.randf_range(-10,LENGTHS[track]+80)
		var x:=rng.randf_range(8,37)*(-1 if i%2==0 else 1)
		var y:=height(d)+land_height(x,d)+0.25
		var scale_factor:=rng.randf_range(0.5,1.2)
		multi.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*scale_factor),Vector3(curve(d)+x,y,-d)))
	var mm:=MultiMeshInstance3D.new()
	mm.multimesh=multi
	mm.material_override=mat(ground_colors[track].lightened(0.23))
	mm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	course.add_child(mm)
	# Interactive obstacles, golden tokens and green boost gates.
	for d in range(80,int(LENGTHS[track])-60,47):
		var x:=rng.randf_range(-5.2,5.2)
		var kind:="rock" if d%3!=0 else "boost"
		var n:Node3D
		var p:=Vector3(curve(d)+x,height(d)+0.2,-d)
		if kind=="rock":
			n=ball(course,p+Vector3(0,0.32,0),Vector3(1.7,1.05,1.36),rock)
			n.rotation.y=rng.randf_range(0,TAU)
		else:
			n=box(course,p,Vector3(1.5,0.12,1.5),mat(Color("#43dba3")))
		obstacles.append({"d":float(d),"x":x,"kind":kind,"node":n,"used":false})
		for i in range(3):
			var td:=float(d+8+i*5)
			var tx:=clampf(x+(-3.8 if x>0 else 3.8),-5.5,5.5)
			var token:=TorusMesh.new()
			token.inner_radius=0.16
			token.outer_radius=0.32
			var coin:=mesh_node(course,token,Vector3(curve(td)+tx,height(td)+0.9,-td),mat(Color("#ffc84f"),0.27))
			coin.rotation.x=PI/2
			obstacles.append({"d":td,"x":tx,"kind":"coin","node":coin,"used":false})
	build_gate(LENGTHS[track],felt,roof,bark)
	player=Horse.new()
	course.add_child(player)
	player.build(Color("#9c6037"),Color("#146867"),7)
	for i in range(5):
		var h:=Horse.new()
		course.add_child(h)
		var colors: Array[Color]=[Color("#4b3a32"),Color("#c1a17c"),Color("#a54d2f"),Color("#d1c6ab"),Color("#43474a")]
		h.build(colors[i],Color.from_hsv(0.03+0.17*i,0.66,0.7),i+1)
		h.set_meta("d",float(i+1)*1.7)
		h.set_meta("x",float(i-2)*2.55)
		h.set_meta("v",19.0+i*0.5)
		rivals.append(h)
	var particle:=GPUParticles3D.new()
	particle.amount=50
	particle.lifetime=0.65
	particle.position=Vector3(0,0.16,0.8)
	var pm:=ParticleProcessMaterial.new()
	pm.direction=Vector3(0,0.4,1)
	pm.spread=38
	pm.initial_velocity_min=1
	pm.initial_velocity_max=3
	pm.gravity=Vector3(0,-1.2,0)
	pm.scale_min=0.5
	pm.scale_max=1.4
	particle.process_material=pm
	var dp:=SphereMesh.new()
	dp.radius=0.14
	dp.height=0.28
	var dm:=mat(Color(0.68,0.54,0.36,0.35))
	dm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	dp.material=dm
	particle.draw_pass_1=dp
	particle.emitting=false
	player.add_child(particle)
	dust=particle
	distance=0
	lateral=0
	air=0
	vert=0
	speed=0
	energy=100
	clock=0
	score=0
	position_horses(0.0,0.0)

func land_height(x:float,d:float)->float:
	return maxf(0,absf(x)-8)*0.027*(1.2+sin(d*0.025+x*0.1))

func build_tree(p:Vector3,pine:Material,bark:Material)->void:
	box(course,p+Vector3(0,1.2,0),Vector3(0.27,2.4,0.27),bark)
	for i in range(3):
		var c:=CylinderMesh.new()
		c.top_radius=0
		c.bottom_radius=1.5-i*0.28
		c.height=2.3
		c.radial_segments=10
		mesh_node(course,c,p+Vector3(0,1.8+i*0.8,0),pine)

func build_ger(p:Vector3,felt:Material,roof:Material,bark:Material)->void:
	var c:=CylinderMesh.new()
	c.top_radius=2.5
	c.bottom_radius=2.5
	c.height=1.65
	mesh_node(course,c,p+Vector3(0,0.82,0),felt)
	var r:=CylinderMesh.new()
	r.top_radius=0.38
	r.bottom_radius=2.65
	r.height=1.23
	mesh_node(course,r,p+Vector3(0,2.24,0),felt)
	box(course,p+Vector3(0,0.68,2.48),Vector3(0.8,1.35,0.14),bark)
	box(course,p+Vector3(0,1.72,0),Vector3(0.1,0.1,5.1),roof)

func build_gate(d:float,felt:Material,roof:Material,bark:Material)->void:
	var x:=curve(d)
	for side in [-1,1]:
		box(course,Vector3(x+side*7.2,2.5,-d),Vector3(0.24,5.0,0.24),bark)
	box(course,Vector3(x,4.65,-d),Vector3(14.5,1.1,0.25),roof)
	var lab:=Label3D.new()
	lab.text="БАРИА  •  FINISH"
	lab.font_size=88
	lab.pixel_size=0.018
	lab.position=Vector3(x,4.65,-d+0.17)
	lab.modulate=Color.WHITE
	course.add_child(lab)

func build_ui()->void:
	screen=CanvasLayer.new()
	add_child(screen)
	var root:=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	screen.add_child(root)
	hud=Label.new()
	hud.position=Vector2(28,20)
	hud.add_theme_font_size_override("font_size",23)
	hud.add_theme_color_override("font_shadow_color",Color("#142723"))
	hud.add_theme_constant_override("shadow_offset_x",2)
	hud.add_theme_constant_override("shadow_offset_y",2)
	root.add_child(hud)
	notice=Label.new()
	notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notice.position+=Vector2(-230,140)
	notice.size=Vector2(460,90)
	notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size",42)
	notice.add_theme_color_override("font_shadow_color",Color("#16342b"))
	notice.add_theme_constant_override("shadow_offset_y",3)
	root.add_child(notice)
	var center:=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel=PanelContainer.new()
	panel.custom_minimum_size=Vector2(620,380)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0.045,0.14,0.12,0.91)
	style.border_color=Color("#d5a75f")
	style.set_border_width_all(2)
	style.set_corner_radius_all(24)
	style.content_margin_left=40
	style.content_margin_right=40
	style.content_margin_top=28
	style.content_margin_bottom=28
	panel.add_theme_stylebox_override("panel",style)
	center.add_child(panel)
	var col:=VBoxContainer.new()
	col.add_theme_constant_override("separation",15)
	panel.add_child(col)
	var eyebrow:=Label.new()
	eyebrow.text="MONGOLIAN  ARCADE  RACING   /   3D EDITION"
	eyebrow.modulate=Color("#e9bb79")
	eyebrow.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(eyebrow)
	menu_title=Label.new()
	menu_title.text="ХҮЛЭГ"
	menu_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	menu_title.add_theme_font_size_override("font_size",82)
	col.add_child(menu_title)
	menu_sub=Label.new()
	menu_sub.text="Талын салхийг гүйц."
	menu_sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	menu_sub.add_theme_font_size_override("font_size",24)
	col.add_child(menu_sub)
	track_row=HBoxContainer.new()
	track_row.alignment=BoxContainer.ALIGNMENT_CENTER
	col.add_child(track_row)
	for i in range(3):
		var b:=Button.new()
		b.text=NAMES[i]
		b.custom_minimum_size=Vector2(160,48)
		b.pressed.connect(select_track.bind(i))
		track_row.add_child(b)
	play_button=Button.new()
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	play_button.custom_minimum_size=Vector2(0,60)
	play_button.add_theme_font_size_override("font_size",22)
	play_button.pressed.connect(start)
	col.add_child(play_button)
	var help:=Label.new()
	help.text="← → Чиглэл    ↑ Хурд    SPACE Үсрэлт    SHIFT Эрч    ESC Түр зогсоох"
	help.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size",15)
	col.add_child(help)

func select_track(i:int)->void:
	track=i
	build_course()
	place_camera(0,true)
	menu_sub.text=NAMES[i]+"  •  Талын салхийг гүйц."

func start()->void:
	build_course()
	state="race"
	countdown=3
	panel.hide()
	notice.text="3"
	play_button.text="УРАЛДААН ЭХЛҮҮЛЭХ  →"
	menu_title.text="ХҮЛЭГ"

func place_camera(delta:float,instant:bool=false)->void:
	var p:=player.position+Vector3(0,4.1,8.6)
	if instant:
		camera.position=p
	else:
		camera.position=camera.position.lerp(p,clampf(delta*6,0,1))
	camera.look_at(player.position+Vector3(0,1.6,-6.5),Vector3.UP)
	camera.fov=lerpf(camera.fov,73+speed*0.20,clampf(delta*4,0,1))

func position_horses(delta:float,turn:float)->void:
	player.position=Vector3(curve(distance)+lateral,height(distance)+0.12+air,-distance)
	player.rotation.y=-atan2(curve(distance+2)-curve(distance),2.0)-turn*0.13
	player.animate(delta,speed,air>0,turn)
	for h in rivals:
		var d:float=h.get_meta("d")
		var x:float=h.get_meta("x")
		h.position=Vector3(curve(d)+x,height(d)+0.12,-d)
		h.rotation.y=-atan2(curve(d+2)-curve(d),2.0)
		h.animate(delta,h.get_meta("v") if state=="race" else 0.0,false,0.0)

func _input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			if state=="race":
				state="paused"
				notice.text="ТҮР ЗОГССОН"
			elif state=="paused":
				state="race"
				notice.text=""
			elif state=="result":
				state="menu"
				menu_title.text="ХҮЛЭГ"
				menu_sub.text="Талын салхийг гүйц."
		elif event.keycode==KEY_ENTER and state=="menu":
			start()

func _process(delta:float)->void:
	if state=="race":
		race_step(minf(delta,0.05))
	place_camera(delta)
	for o in obstacles:
		if o.kind=="coin" and not o.used and absf(o.d-distance)<100:
			o.node.rotate_y(delta*2)

func race_step(delta:float)->void:
	if countdown>0:
		countdown-=delta
		notice.text=str(ceili(countdown)) if countdown>0 else "ЯВ!"
		return
	clock+=delta
	var turn:=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	var boost:=Input.is_physical_key_pressed(KEY_SHIFT) and energy>1
	var target:=32.0 if boost else (26.0 if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W) else 21.0)
	if Input.is_physical_key_pressed(KEY_DOWN):
		target=10
	speed=lerpf(speed,target,delta*1.6)
	energy=clampf(energy+delta*(-22.0 if boost else 7.0),0,100)
	lateral=clampf(lateral+turn*delta*(5.2+speed*0.12),-7,7)
	if absf(lateral)>6.6:
		speed*=1-delta
	if Input.is_physical_key_pressed(KEY_SPACE) and air<=0:
		vert=6.7
		air=0.01
	if air>0:
		vert-=15*delta
		air=maxf(0,air+vert*delta)
	var old:=distance
	distance+=speed*delta
	for o in obstacles:
		if o.used or o.d<old-0.8 or o.d>distance+0.8 or absf(o.x-lateral)>0.95:
			continue
		if o.kind=="coin":
			score+=1
			energy=minf(100,energy+5)
			notice.text="+1 ШАГАЙ"
		elif o.kind=="boost":
			energy=100
			speed=35
			notice.text="ЭРЧ ХҮЧ!"
		elif air<0.65:
			speed*=0.40
			notice.text="СААД!"
		else:
			continue
		o.used=true
		o.node.hide()
		toast_time=1.0
	var rank:=1
	for h in rivals:
		var d:float=h.get_meta("d")
		var x:float=h.get_meta("x")
		d+=delta*(float(h.get_meta("v"))+sin(clock*0.7+x)*1.6)
		h.set_meta("d",d)
		h.set_meta("x",clampf(x+sin(clock*0.65+x)*delta*0.50,-5.8,5.8))
		if d>distance:
			rank+=1
	position_horses(delta,turn)
	dust.emitting=speed>10 and air<0.05
	toast_time-=delta
	if toast_time<=0 and clock>0.8:
		notice.text=""
	hud.text="ХҮЛЭГ  /  %s\n%02d КМ/Ц    БАЙР %d/6    ЗАМ %d%%    ЭРЧ %d%%    ШАГАЙ %d"%[NAMES[track],roundi(speed*3.6),rank,mini(100,roundi(distance/LENGTHS[track]*100)),roundi(energy),score]
	if distance>=LENGTHS[track]:
		state="result"
		dust.emitting=false
		panel.show()
		menu_title.text="ТҮРҮҮ МОРЬ!" if rank==1 else "%d-Р БАЙР"%rank
		menu_title.add_theme_font_size_override("font_size",54)
		menu_sub.text="%s  •  %.1f СЕК  •  %d ШАГАЙ"%[NAMES[track],clock,score]
		play_button.text="ДАХИН УРАЛДАХ  →"
