extends RefCounted
const DARK=Color("#0D1117")
const GOLD=Color("#F5A623")
const WHITE=Color("#F7F8FA")
const MUTED=Color("#AAB5C3")
static func style(bg:Color,edge:Color,skew:float=0.0)->StyleBoxFlat:
	var b=StyleBoxFlat.new()
	b.bg_color=bg
	b.border_color=edge
	b.set_border_width_all(1)
	b.set_corner_radius_all(7)
	b.corner_detail=1
	b.anti_aliasing=false
	b.skew=Vector2(skew,0)
	b.shadow_color=Color(0,0,0,.32)
	b.shadow_size=4
	b.shadow_offset=Vector2(0,3)
	b.content_margin_left=13
	b.content_margin_right=13
	b.content_margin_top=7
	b.content_margin_bottom=7
	return b
static func create()->Theme:
	var t=Theme.new()
	var font=SystemFont.new()
	font.font_names=PackedStringArray(["Segoe UI","Noto Sans","DejaVu Sans"])
	font.font_weight=600
	t.default_font=font
	t.default_font_size=18
	for kind in ["Button","OptionButton","CheckButton","LineEdit"]:
		t.set_stylebox("normal",kind,style(Color(.051,.067,.09,.86),Color(.96,.65,.14,.43),.035))
		t.set_stylebox("hover",kind,style(Color(.21,.145,.065,.95),GOLD,.035))
		t.set_stylebox("pressed",kind,style(Color(.42,.27,.08,.98),GOLD,.035))
		t.set_stylebox("focus",kind,style(Color(0,0,0,0),GOLD,.035))
		t.set_stylebox("disabled",kind,style(Color(.051,.067,.09,.50),Color(.4,.43,.48,.3),.035))
		t.set_color("font_color",kind,WHITE)
		t.set_color("font_hover_color",kind,GOLD)
		t.set_color("font_pressed_color",kind,WHITE)
		t.set_color("font_focus_color",kind,GOLD)
		t.set_color("font_disabled_color",kind,MUTED)
	for kind in ["Panel","PanelContainer","PopupPanel","PopupMenu"]:
		t.set_stylebox("panel",kind,style(Color(.051,.067,.09,.86),Color(.96,.65,.14,.40)))
	t.set_color("font_color","Label",WHITE)
	t.set_stylebox("background","ProgressBar",style(Color("#202831"),Color(.96,.65,.14,.28)))
	t.set_stylebox("fill","ProgressBar",style(GOLD,GOLD))
	t.set_color("font_color","ProgressBar",WHITE)
	t.set_constant("separation","VBoxContainer",8)
	return t
static func glass(tint_alpha:float=.76)->ColorRect:
	var rect=ColorRect.new()
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var m=ShaderMaterial.new()
	m.shader=preload("res://frosted_glass.gdshader")
	m.set_shader_parameter("tint",Color(.051,.067,.09,tint_alpha))
	rect.material=m
	return rect
static func ring(pixels:int,stroke:float)->Texture2D:
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><circle cx="%f" cy="%f" r="%f" fill="none" stroke="white" stroke-width="%f"/></svg>'%[pixels,pixels,pixels,pixels,pixels/2.0,pixels/2.0,pixels/2.0-stroke/2.0-2,stroke]
	var im=Image.new()
	im.load_svg_from_string(svg)
	return ImageTexture.create_from_image(im)
