extends Control
## Branded title: original approved illustration with real keyboard/mouse actions.
var game:Node
var design:Control
var studio:TextureRect
var title:TextureRect
var flag:TextureRect
var buttons:Array[Button]=[]
var achievements:PanelContainer
var splash_active=true
var splash_time=0.0
var shown=false
const ART_SIZE=Vector2(1280,720)
static func image_file(path:String)->Texture2D:
	var im=Image.new()
	if im.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(im)
static func national_flag()->Texture2D:
	var im=Image.new()
	if im.load_svg_from_buffer(FileAccess.get_file_as_bytes("res://assets/v28/mongolia_flag.svg"),.5)!=OK:return null
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)
func setup(g:Node,skip_splash:bool=false)->void:
	game=g
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var black=ColorRect.new()
	black.color=Color.BLACK
	black.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	design=Control.new()
	design.size=ART_SIZE
	design.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(design)
	title=texture(image_file("res://assets/v28/title_screen.jpg"),Rect2(Vector2.ZERO,ART_SIZE))
	design.add_child(title)
	flag=texture(national_flag(),Rect2(992,305,155,77.5))
	flag.flip_h=true
	flag.pivot_offset=Vector2(155,0)
	flag.rotation=-.22
	var cloth=ShaderMaterial.new()
	cloth.shader=preload("res://title_flag.gdshader")
	flag.material=cloth
	design.add_child(flag)
	for i in range(4):
		var b=Button.new()
		b.position=Vector2(483, [408,470,520,570][i])
		b.size=Vector2(306,45)
		b.name=["Play","Settings","Achievements","Quit"][i]
		b.tooltip_text=["ТОГЛОХ","ТОХИРГОО","АМЖИЛТ","ГАРАХ"][i]
		b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
		b.add_theme_stylebox_override("hover",highlight())
		b.add_theme_stylebox_override("pressed",highlight())
		b.add_theme_stylebox_override("focus",highlight())
		b.pressed.connect(activate.bind(i))
		design.add_child(b)
		buttons.append(b)
	for i in range(4):
		buttons[i].focus_neighbor_top=buttons[(i+3)%4].get_path()
		buttons[i].focus_neighbor_bottom=buttons[(i+1)%4].get_path()
	studio=texture(image_file("res://assets/v28/studio_splash.jpg"),Rect2(Vector2.ZERO,ART_SIZE))
	design.add_child(studio)
	studio.modulate.a=0
	game.home.hide()
	game.panel.hide()
	resized.connect(fit)
	fit()
	if skip_splash:show_title()
	else:
		for b in buttons:b.hide()
		title.hide()
		flag.hide()
		# Fade up the provided studio mark before the first interactive screen.
		create_tween().tween_property(studio,"modulate:a",1.0,.65)
func texture(tex:Texture2D,r:Rect2)->TextureRect:
	var n=TextureRect.new()
	n.texture=tex
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode=TextureRect.STRETCH_SCALE
	n.position=r.position
	n.size=r.size
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return n
func fit()->void:
	var amount=minf(size.x/ART_SIZE.x,size.y/ART_SIZE.y)
	design.scale=Vector2.ONE*amount
	design.position=(size-ART_SIZE*amount)*.5
func highlight()->StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=Color(1,.65,.12,.10)
	s.border_color=Color("#f5c66b")
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.shadow_color=Color(1,.60,.05,.55)
	s.shadow_size=6
	return s
func _process(dt:float)->void:
	if not visible or not splash_active:return
	splash_time+=dt
	if splash_time>2.20 and not shown:
		shown=true
		var tween=create_tween()
		tween.tween_property(studio,"modulate:a",0.0,.45)
		tween.tween_callback(show_title)
func show_title()->void:
	splash_active=false
	studio.hide()
	title.show()
	flag.show()
	for b in buttons:b.show()
	buttons[0].grab_focus()
func _input(event:InputEvent)->void:
	if not visible:return
	if splash_active and ((event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed)):
		if splash_time>.35:
			show_title()
			get_viewport().set_input_as_handled()
func activate(i:int)->void:
	if splash_active:return
	match i:
		0:
			hide()
			game.show_home()
		1:
			hide()
			game.open_gold_section(4)
		2:show_achievements()
		3:game.get_tree().quit()
func show_achievements()->void:
	if is_instance_valid(achievements):achievements.queue_free()
	for b in buttons:b.hide()
	achievements=PanelContainer.new()
	achievements.position=Vector2(375,370)
	achievements.size=Vector2(530,310)
	var panel_style=StyleBoxFlat.new()
	panel_style.bg_color=Color(.024,.044,.066,.97)
	panel_style.border_color=Color("#f5c66b")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(9)
	panel_style.content_margin_left=24
	panel_style.content_margin_right=24
	panel_style.content_margin_top=18
	panel_style.content_margin_bottom=18
	achievements.add_theme_stylebox_override("panel",panel_style)
	design.add_child(achievements)
	var list=VBoxContainer.new()
	achievements.add_child(list)
	var header=Label.new()
	header.text="АМЖИЛТЫН САН  ·  %d/6"%game.profile.achievement_count()
	header.add_theme_font_size_override("font_size",24)
	header.modulate=Color("#f5c66b")
	list.add_child(header)
	for a in game.profile.achievements():
		var line=Label.new()
		line.text="%s   %d / %d"%[a.title,a.progress,a.goal]
		line.add_theme_font_size_override("font_size",18)
		list.add_child(line)
	var back=Button.new()
	back.text="БУЦАХ"
	back.pressed.connect(func():
		achievements.queue_free()
		for b in buttons:b.show()
		buttons[2].grab_focus())
	list.add_child(back)
	back.grab_focus()
func reopen()->void:
	if is_instance_valid(achievements):achievements.queue_free()
	show()
	game.home.hide()
	game.panel.hide()
	show_title()
