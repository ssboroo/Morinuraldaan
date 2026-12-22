extends Control
var world:Node
var white=Color("#f6eedc")
var gold=Color("#ff8449")
const PANEL=Color("#061923dc")
const MINT=Color("#70f5db")
var digits:Font
var font:Font=ThemeDB.fallback_font
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var f=SystemFont.new()
	f.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	f.font_weight=600
	font=f
	digits=preload("res://front_art.gd").typeface(900)
func text_at(value:String,p:Vector2,px:int,c:Color=Color("#f6eedc"))->void:
	draw_string_outline(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,2,Color(0,0,0,.42))
	draw_string(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func _process(_dt:float)->void:
	if is_instance_valid(world):queue_redraw()
func _draw()->void:
	if not is_instance_valid(world) or not is_instance_valid(world.mount):return
	var w=size.x
	var h=size.y
	draw_rect(Rect2(24,24,381,78),PANEL)
	draw_rect(Rect2(24,24,4,78),gold)
	text_at(world.REGION_NAMES[world.region]+"   /   "+world.SEASONS[world.season],Vector2(43,55),20,white)
	text_at(world.current_location+"  ·  "+world.terrain_label,Vector2(43,83),14,MINT)
	var target:Dictionary=world.quest_target()
	var progress:int=world.game.profile.expedition_stage
	draw_rect(Rect2(24,111,381,99),PANEL)
	text_at("ДААЛГАВАР   %d / 6"%progress,Vector2(43,137),13,gold)
	if not target.done:
		text_at(target.title+"  ·  %d м"%roundi(world.quest_distance()),Vector2(43,166),17,white)
		text_at(target.text,Vector2(43,192),13)
	else:text_at("АЯЛАЛ ДУУССАН",Vector2(43,172),20,MINT)
	var help=Input.is_physical_key_pressed(KEY_TAB)
	var bar=h-(125 if help else 67)
	draw_rect(Rect2(24,bar,533 if help else 320,h-bar-24),PANEL)
	text_at("TAB   Удирдлага      V   Камер      P   Зураг",Vector2(40,bar+27),14,white)
	if help:
		text_at("W / S  Хурд    A / D  Чиглэл    G  Явдал    E  Даалгавар",Vector2(40,bar+55),14,MINT)
		text_at("N  Цаг    B  Цаг агаар    F6 / F7  Бүс, улирал    M  Буух    1–3  Арчилгаа",Vector2(40,bar+81),13)
	var center=Vector2(w-108,h-108)
	draw_circle(center,84,PANEL,true,-1,true)
	draw_arc(center,75,.75*PI,2.25*PI,80,Color("#35505a"),6,true)
	draw_arc(center,75,.75*PI,PI*(.75+1.5*clampf(world.stamina*.01,0,1)),80,MINT if world.stamina>25 else gold,6,true)
	var value="%02d"%roundi(world.velocity*3.6)
	draw_string(digits,center+Vector2(-58,7),value,HORIZONTAL_ALIGNMENT_CENTER,112,46,white)
	draw_string(font,center+Vector2(-70,-32),world.GAIT_NAMES[world.gait_mode],HORIZONTAL_ALIGNMENT_CENTER,140,13,gold)
	draw_string(font,center+Vector2(-60,29),"КМ/Ц",HORIZONTAL_ALIGNMENT_CENTER,120,13,white)
	draw_string(font,center+Vector2(-65,54),"ТАМИР  %d%%"%roundi(world.stamina),HORIZONTAL_ALIGNMENT_CENTER,130,13,MINT)
	var m=Rect2(w-218,24,194,194)
	draw_rect(m,PANEL)
	draw_rect(m,Color("#598181"),false,1)
	var p=PackedVector2Array()
	for i in range(81):
		var z=lerpf(-world.LIMIT,world.LIMIT,float(i)/80)
		p.append(map_point(Vector2(world.river_x(z),z),m))
	draw_polyline(p,Color("#73a8be"),4,true)
	for i in range(world.PLACES.size()):
		var a=world.PLACES[i]
		draw_circle(map_point(a.pos,m),5,gold if world.discovered.has(i) else Color("#87958b"))
	var pos=Vector2(world.mount.position.x,world.mount.position.z)
	var q=map_point(pos,m)
	if not target.done:
		var mark=map_point(target.pos,m)
		draw_dashed_line(q,mark,gold,1.4,5,true)
		draw_circle(mark,9,gold,false,2,true)
		draw_circle(mark,3,gold)
	draw_circle(q,6,white)
	draw_line(q,q+Vector2(-sin(world.heading),-cos(world.heading))*13,white,2.5,true)
	text_at("↑ N",Vector2(w-208,47),14,gold)
	var nearest=world.nearest_place()
	draw_rect(Rect2(w-218,219,194,55),PANEL)
	text_at("НЭЭСЭН ГАЗАР    %d / %d"%[world.discovered.size(),world.PLACES.size()],Vector2(w-207,240),12,MINT)
	text_at(nearest.label+"   %d м"%roundi(nearest.distance),Vector2(w-207,262),12,white)
	if not target.done and world.quest_distance()<28 and world.velocity<1.8:
		draw_rect(Rect2(w/2-178,h*.68,356,46),Color(.051,.067,.09,.92))
		text_at("E  ·  ДААЛГАВАР БИЕЛҮҮЛЭХ",Vector2(w/2-155,h*.68+30),19,gold)
	if world.notice_timer>0 and not world.quest_notice.is_empty():
		var ww=font.get_string_size(world.quest_notice,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36
		draw_rect(Rect2(w/2-ww/2,245,ww,44),Color(.051,.067,.09,.94))
		text_at(world.quest_notice,Vector2(w/2-ww/2+18,273),17,gold)
func map_point(p:Vector2,rect:Rect2)->Vector2:
	return rect.position+(p+Vector2.ONE*world.LIMIT)/(world.LIMIT*2.0)*rect.size
