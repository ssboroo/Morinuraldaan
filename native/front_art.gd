extends Control
const PAPER=Color("#fff5df")
const FIRE=Color("#ff7335")
const INK=Color("#072029")
const MIST=Color("#b4ced1")
const COVER="res://assets/v28/title_screen.jpg"
var compact=false
var background:TextureRect
var heavy:Font
var regular:Font
var logo:Font
static func typeface(weight:int=700,lean:float=0.0)->Font:
	var sys=SystemFont.new()
	sys.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	sys.font_weight=weight
	var f=FontVariation.new()
	f.base_font=sys
	f.variation_transform=Transform2D(Vector2(1,lean),Vector2(0,1),Vector2.ZERO)
	return f
func mount(parent:Control,small:bool)->void:
	compact=small
	heavy=typeface(800)
	regular=typeface(600)
	logo=typeface(950)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	parent.add_child(self)
	background=TextureRect.new()
	background.texture=load(COVER)
	background.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode=TextureRect.STRETCH_SCALE
	background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	background.show_behind_parent=true
	add_child(background)
	parent.resized.connect(fit.bind(parent))
	fit(parent)
func fit(parent:Control)->void:
	var k=minf(parent.size.x/1280.,parent.size.y/720.)
	if k<=0:return
	scale=Vector2.ONE*k
	position=(parent.size-size*k)*.5
	var bg_scale=maxf(parent.size.x/1280.,parent.size.y/720.)/k
	background.size=size*bg_scale
	background.position=(size-background.size)*.5
func text_at(s:String,x:float,y:float,px:int,c:Color,font:Font)->void:
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func _draw()->void:
	var deep=Color(.01,.063,.081,.68)
	var clear=Color(deep,0)
	draw_rect(Rect2(-1800,-1000,1890,2800),deep)
	draw_polygon([Vector2(90,-1000),Vector2(607,-1000),Vector2(607,1800),Vector2(90,1800)],[deep,clear,clear,deep])
	var shade=Color(.007,.034,.047,.85)
	draw_polygon([Vector2(-1800,510),Vector2(3100,510),Vector2(3100,726),Vector2(-1800,726)],[Color(shade,0),Color(shade,0),shade,shade])
	var top=55 if compact else 94
	for i in range(3):
		var p=Vector2(76+i*9,top)
		draw_colored_polygon([p,p+Vector2(6,0),p+Vector2(-1,15),p+Vector2(-7,15)],FIRE)
	text_at("М О Р И Н   У Р А Л Д А А Н",117,top+14,14,PAPER,heavy)
	draw_set_transform_matrix(Transform2D(Vector2(1,0),Vector2(-.16,1),Vector2(63,top+(99 if compact else 132))))
	text_at("ХҮЛЭГ",0,0,98 if compact else 116,PAPER,logo)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var edge=192 if compact else 267
	draw_line(Vector2(72,edge),Vector2(424,edge),Color(PAPER,.35),1)
	draw_line(Vector2(72,edge),Vector2(131,edge),FIRE,3)
	text_at("ТОГЛОХ ГОРИМ" if compact else "ҮНДСЭН ЦЭС",72,edge+31,14,MIST,heavy)
	draw_line(Vector2(72,647),Vector2(1208,647),Color(PAPER,.32),1)
	text_at("↑  ↓    Шилжих       ENTER    Сонгох",72,684,15,PAPER,regular)
	if compact:text_at("ESC    Буцах",408,684,15,PAPER,regular)
	text_at("МОНГОЛ   /   НААДАМ",950,684,14,PAPER,heavy)

class Action extends Button:
	var face:Font
	var number:int
	func init(word:String,index:int,short_row:bool=false)->void:
		face=preload("res://heritage_theme.gd").action_font()
		number=index
		text=word
		alignment=HORIZONTAL_ALIGNMENT_LEFT
		mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		size=Vector2(354,46 if short_row else 58)
		clip_text=true
		add_theme_font_override("font",face)
		add_theme_font_size_override("font_size",19 if short_row else 22)
		for key in ["normal","hover","pressed","focus","disabled"]:
			var style=StyleBoxFlat.new()
			style.bg_color=FIRE if key in ["hover","pressed","focus"] else Color(0,0,0,0)
			style.skew=Vector2(.14,0)
			style.content_margin_left=59
			style.content_margin_right=28
			add_theme_stylebox_override(key,style)
		for key in ["font_hover_color","font_pressed_color","font_focus_color"]:
			add_theme_color_override(key,INK)
		add_theme_color_override("font_color",PAPER)
		mouse_entered.connect(func():grab_focus())
	func _draw()->void:
		var active=has_focus() or is_hovered()
		var c=INK if active else MIST
		var y=size.y*.5
		draw_string(face,Vector2(16,y+5),"%02d"%number,HORIZONTAL_ALIGNMENT_LEFT,-1,14,c)
		if active:
			var p=Vector2(size.x-29,y)
			draw_line(p-Vector2(11,0),p+Vector2(8,0),INK,2,true)
			draw_polyline([p+Vector2(1,-7),p+Vector2(8,0),p+Vector2(1,7)],INK,2,true)
