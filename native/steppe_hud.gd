extends Control
var world:Node
var white=Color("#f6eedc")
var gold=Color("#dfbb75")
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
	draw_rect(Rect2(22,22,410,112),Color(0.025,0.06,0.045,.86))
	draw_rect(Rect2(22,22,410,2),gold)
	text_at("ХҮЛЭГ  /  ТАЛ НУТГИЙН АЯЛАЛ",Vector2(36,55),22,gold)
	text_at("НЭЭСЭН ГАЗАР  %d / %d"%[world.discovered.size(),world.PLACES.size()],Vector2(36,85),17)
	text_at(world.current_location,Vector2(36,114),17,white)
	draw_rect(Rect2(22,h-100,520,76),Color(0.025,0.06,0.045,.86))
	text_at("W / ↑ Хурд   S / ↓ Зогс   A D / ← → Чиглэл",Vector2(35,h-72),15)
	text_at("SPACE Үсрэх   V Камер   N Өдөр/орой   ESC Буцах",Vector2(35,h-44),15,gold)
	draw_rect(Rect2(w/2-118,h-105,236,78),Color(0.025,0.06,0.045,.88))
	text_at("%02d КМ/Ц"%roundi(world.velocity*3.6),Vector2(w/2-75,h-65),31)
	draw_rect(Rect2(w/2-100,h-44,200,6),Color("#243a31"))
	draw_rect(Rect2(w/2-100,h-44,2*world.stamina,6),gold)
	var m=Rect2(w-254,22,232,232)
	draw_rect(m,Color("#10291f"))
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
	draw_circle(q,6,white)
	draw_line(q,q+Vector2(-sin(world.heading),-cos(world.heading))*13,white,2.5,true)
	text_at("↑ N",Vector2(w-244,44),14,gold)
	var nearest=world.nearest_place()
	text_at(nearest.label+"  %d м"%roundi(nearest.distance),Vector2(w-254,280),16,gold)
func map_point(p:Vector2,rect:Rect2)->Vector2:
	return rect.position+(p+Vector2.ONE*world.LIMIT)/(world.LIMIT*2.0)*rect.size
