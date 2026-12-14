extends Control
var world:Node
var white=Color("#f6eedc")
var gold=Color("#F5A623")
var font:Font=ThemeDB.fallback_font
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var f=SystemFont.new()
	f.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	f.font_weight=600
	font=f
func text_at(value:String,p:Vector2,px:int,c:Color=Color("#f6eedc"))->void:
	draw_string_outline(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color(0,0,0,.9))
	draw_string(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func _process(_dt:float)->void:
	if is_instance_valid(world):queue_redraw()
func _draw()->void:
	if not is_instance_valid(world) or not is_instance_valid(world.mount):return
	var w=size.x
	var h=size.y
	draw_rect(Rect2(22,22,490,176),Color(.051,.067,.09,.86))
	draw_rect(Rect2(22,22,490,2),gold)
	text_at(world.REGION_NAMES[world.region]+"  /  "+world.SEASONS[world.season],Vector2(36,55),22,gold)
	text_at("НЭЭСЭН ГАЗАР  %d / %d"%[world.discovered.size(),world.PLACES.size()],Vector2(36,85),17)
	text_at(world.current_location+"  ·  "+world.terrain_label,Vector2(36,114),15,white)
	var target:Dictionary=world.quest_target()
	var progress:int=world.game.profile.expedition_stage
	text_at("АЯЛЛЫН ДААЛГАВАР   %d / 6"%progress,Vector2(36,142),16,gold)
	if not target.done:
		text_at(target.title+"  ·  %d м"%roundi(world.quest_distance()),Vector2(36,167),16,white)
		text_at(target.text,Vector2(36,190),13)
	else:text_at("БҮХ ДААЛГАВАР ДУУССАН",Vector2(36,167),17,gold)
	draw_rect(Rect2(22,h-112,610,88),Color(.051,.067,.09,.86))
	text_at("W / ↑ Хурд   S / ↓ Зогс   A D / ← → Чиглэл   G Явдал",Vector2(35,h-84),15)
	text_at("E Даалгавар  ·  V Камер  ·  N Өдөр/орой  ·  B Цаг агаар",Vector2(35,h-58),14,gold)
	text_at("P Фото  ·  F6 Бүс · F7 Улирал · M Буух/мордох · 1/2/3 Арчилгаа",Vector2(35,h-35),13,white)
	draw_rect(Rect2(w-258,h-105,236,78),Color(.051,.067,.09,.88))
	text_at("%02d КМ/Ц"%roundi(world.velocity*3.6),Vector2(w-215,h-65),31)
	text_at(world.GAIT_NAMES[world.gait_mode],Vector2(w-240,h-78),14,gold)
	draw_rect(Rect2(w-240,h-44,200,6),Color("#243a31"))
	draw_rect(Rect2(w-240,h-44,2*world.stamina,6),gold)
	var m=Rect2(w-254,22,232,232)
	draw_rect(m,Color("#0D1117"))
	draw_rect(m,gold,false,2)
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
	text_at("↑ N",Vector2(w-244,44),14,gold)
	var nearest=world.nearest_place()
	text_at("TERRAIN3D · DEM" if is_instance_valid(world.native_terrain) else "DEM · COMPATIBILITY",Vector2(w-254,304),13,gold)
	text_at(nearest.label+"  %d м"%roundi(nearest.distance),Vector2(w-254,280),16,gold)
	if not target.done and world.quest_distance()<28 and world.velocity<1.8:
		draw_rect(Rect2(w/2-178,h*.68,356,46),Color(.051,.067,.09,.92))
		text_at("E  ·  ДААЛГАВАР БИЕЛҮҮЛЭХ",Vector2(w/2-155,h*.68+30),19,gold)
	if world.notice_timer>0 and not world.quest_notice.is_empty():
		var ww=font.get_string_size(world.quest_notice,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36
		draw_rect(Rect2(w/2-ww/2,245,ww,44),Color(.051,.067,.09,.94))
		text_at(world.quest_notice,Vector2(w/2-ww/2+18,273),17,gold)
func map_point(p:Vector2,rect:Rect2)->Vector2:
	return rect.position+(p+Vector2.ONE*world.LIMIT)/(world.LIMIT*2.0)*rect.size
