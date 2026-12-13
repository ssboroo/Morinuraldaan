extends Control
var rank:=1
var rank_flash:=0.0
var weather_name:=""
var racers:=8
var elapsed:=0.0
var speed:=0.0
var energy:=100.0
var progress:=0.0
var remaining:=900.0
var tokens:=0
var jumping:=false
var race_name:=""
var online:=false
var marker_data:Array[float]=[]
var route_offsets:Array[float]=[]
var gold:=Color("#e5c784")
var white:=Color("#f5f1e8")
var muted:=Color("#dedbd0")
var serif:Font=ThemeDB.fallback_font
var sans:Font=ThemeDB.fallback_font
func _ready()->void:
	var f:=SystemFont.new()
	f.font_names=PackedStringArray(["Georgia","DejaVu Serif"])
	serif=f
	var b:=SystemFont.new()
	b.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	b.font_weight=600
	sans=b
func label(s:String,p:Vector2,px:int,c:Color=Color("#f5f1e8"),face:Font=null)->void:
	var f:=face if face else sans
	draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color(0,0,0,0.65))
	draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func centered(s:String,x:float,y:float,px:int,c:Color=Color("#f5f1e8"),face:Font=null)->void:
	var f:=face if face else sans
	label(s,Vector2(x-f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2,y),px,c,f)
func _draw()->void:
	var w:=size.x
	var h:=size.y
	if w<300 or h<250:return
	# Minimal broadcast composition: floating typography, no opaque panels.
	label("%02d"%rank,Vector2(38,78),62+int(rank_flash*4),gold,serif)
	label("/ %02d"%racers,Vector2(124,71),29,white,serif)
	label("БАЙР",Vector2(126,94),12,muted)
	draw_line(Vector2(40,104),Vector2(118,104),gold,2,true)
	centered(race_name,w/2,37,21,white,serif)
	var x0:=w/2-190.0
	var x1:=w/2+190.0
	draw_line(Vector2(x0,63),Vector2(x1,63),Color(0,0,0,0.6),5,true)
	draw_line(Vector2(x0,63),Vector2(x1,63),white,2,true)
	draw_line(Vector2(x0,63),Vector2(lerpf(x0,x1,progress),63),gold,3,true)
	for t in marker_data:
		draw_circle(Vector2(lerpf(x0,x1,t),63),3,white)
	draw_circle(Vector2(lerpf(x0,x1,progress),63),5,gold)
	centered("%.2f КМ · %s"%[maxf(0,remaining/1000.0),weather_name],w/2,84,12,muted)
	var total:=int(elapsed)
	var time_text:="%02d:%02d.%02d"%[total/60,total%60,int(fmod(elapsed,1.0)*100)]
	label(time_text,Vector2(w-42-serif.get_string_size(time_text,HORIZONTAL_ALIGNMENT_LEFT,-1,39).x,69),39,white,serif)
	if online: label("● ONLINE",Vector2(w-120,96),12,Color("#94e4ad"))
	var center:=Vector2(107,h-91)
	var a0:=PI*0.98
	var a1:=PI*2.02
	draw_arc(center,62,a0,a1,48,Color(0,0,0,0.6),7,true)
	draw_arc(center,62,a0,a1,48,Color(0.9,0.9,0.85,0.5),2,true)
	if speed>0.1:draw_arc(center,62,a0,lerpf(a0,a1,clampf(speed/15.0,0,1)),48,gold,5,true)
	for i in range(9):
		var a:=lerpf(a0,a1,float(i)/8)
		var dir:=Vector2(cos(a),sin(a))
		draw_line(center+dir*51,center+dir*57,white,1.5,true)
	centered("%02d"%roundi(speed*3.6),center.x,h-92,45,white,serif)
	centered("КМ/Ц",center.x,h-71,12,white)
	label("ЭРЧ",Vector2(37,h-45),11,muted)
	draw_line(Vector2(80,h-49),Vector2(224,h-49),Color(0,0,0,0.65),8,true)
	draw_line(Vector2(80,h-49),Vector2(80+144*energy/100.0,h-49),gold,5,true)
	# Real point-to-point course, not a decorative closed circuit.
	var route:=PackedVector2Array()
	for i in range(81):
		var t:=float(i)/80
		var x:float=clampf(route_offsets[i],-65,65) if route_offsets.size()==81 else sin(t*TAU)*40
		route.append(Vector2(w-110+x,h-40-t*142))
	draw_polyline(route,Color(0,0,0,0.7),6,true)
	draw_polyline(route,white,2.6,true)
	for t in marker_data:draw_circle(route[clampi(roundi(t*80),0,80)],3.5,white)
	var mark:=route[clampi(roundi(progress*80),0,80)]
	draw_circle(mark,6.5,Color("#342716"))
	draw_circle(mark,4.5,gold)
	var end:=route[80]
	for y in range(3):
		for x in range(4):
			draw_rect(Rect2(end+Vector2(x*4,y*4-14),Vector2(4,4)),white if (x+y)%2==0 else Color("#161616"))
	centered("SPACE   ҮСРЭХ     ·     SHIFT   ЭРЧ     ·     V   КАМЕР",w/2,h-33,14,gold if jumping else white)
	label("◆ %02d"%tokens,Vector2(w-101,h-205),14,gold)
