extends Control
var rank:=1
var racers:=8
var elapsed:=0.0
var speed:=0.0
var energy:=100.0
var progress:=0.0
var remaining:=900.0
var tokens:=0
var jumping:=false
var race_name:=""
var horse_name:="ХҮРЭН"
var horse_tag:="НААДМЫН ХУРД"
var countdown:=0.0
var free_ride:=false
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
func panel(rect:Rect2,fill:Color=Color(0.025,0.035,0.032,0.78),line:Color=Color(0.82,0.69,0.43,0.62))->void:
	draw_rect(rect,fill,true)
	draw_rect(rect,line,false,1.0,true)
func _draw()->void:
	var w:=size.x
	var h:=size.y
	if w<300 or h<250:return
	var compact:=w<900
	var left:=24.0 if compact else 38.0
	# Broadcast header: race identity, position and live timing.
	panel(Rect2(left-12,18,178.0 if compact else 212.0,92))
	label("БАЙР",Vector2(left,43),11,muted)
	label("%02d"%rank,Vector2(left,94),58,gold,serif)
	label("/ %02d"%racers,Vector2(left+83,91),25,white,serif)
	var time_text:="%02d:%02d.%02d"%[int(elapsed)/60,int(elapsed)%60,int(fmod(elapsed,1.0)*100)]
	panel(Rect2(w-190,18,166,68))
	centered(time_text,w-107,64,32,white,serif)
	centered("УРАЛДААНЫ ЦАГ",w-107,79,9,muted)
	centered(race_name,w*0.5,39,19,white,serif)
	centered(horse_name+"  ·  "+horse_tag,w*0.5,59,10,gold)
	# Long-form course progress with competitor positions.
	var map_half:float=120.0 if compact else 190.0
	var x0:=w*0.5-map_half
	var x1:=w*0.5+map_half
	draw_line(Vector2(x0,88),Vector2(x1,88),Color(0,0,0,0.65),6,true)
	draw_line(Vector2(x0,88),Vector2(x1,88),Color(0.9,0.88,0.82,0.72),1.2,true)
	draw_line(Vector2(x0,88),Vector2(lerpf(x0,x1,clampf(progress,0,1)),88),gold,3,true)
	for t in marker_data:
		draw_circle(Vector2(lerpf(x0,x1,t),88),3.5,white)
	draw_circle(Vector2(lerpf(x0,x1,clampf(progress,0,1)),88),5.5,gold)
	centered("%.2f КМ  /  ҮЛДСЭН ЗАМ"%maxf(0,remaining/1000.0),w*0.5,108,10,muted)
	if online:
		label("● ONLINE",Vector2(w-105,108),10,Color("#94e4ad"))
	# Lower-left speedometer and stamina, contained in a safe-margin panel.
	var dial:=Vector2(left+72,h-112)
	panel(Rect2(left-12,h-218,176,196),Color(0.018,0.026,0.024,0.76),Color(0.82,0.69,0.43,0.42))
	var a0:=PI*0.98
	var a1:=PI*2.02
	draw_arc(dial,59,a0,a1,56,Color(0,0,0,0.75),9,true)
	draw_arc(dial,59,a0,a1,56,Color(0.9,0.88,0.82,0.45),2,true)
	if speed>0.1:
		draw_arc(dial,59,a0,lerpf(a0,a1,clampf(speed/15.0,0,1)),56,gold,5,true)
	for i in range(9):
		var a:=lerpf(a0,a1,float(i)/8)
		var dir:=Vector2(cos(a),sin(a))
		draw_line(dial+dir*51,dial+dir*57,white,1.5,true)
	centered("%02d"%roundi(speed*3.6),dial.x,dial.y+2,39,white,serif)
	centered("КМ/Ц",dial.x,dial.y+20,10,muted)
	label("ЭРЧ",Vector2(left,h-42),10,muted)
	draw_line(Vector2(left+43,h-46),Vector2(left+157,h-46),Color(0,0,0,0.75),8,true)
	draw_line(Vector2(left+43,h-46),Vector2(left+43+114*clampf(energy/100.0,0,1),h-46),gold,5,true)
	# Right-side course map and hazard markers.
	var map_x:=w-65.0
	var map_top:=h-206.0
	panel(Rect2(w-128,h-225,112,216),Color(0.018,0.026,0.024,0.72),Color(0.82,0.69,0.43,0.36))
	label("ЗАМЫН ЗУРАГ",Vector2(w-116,h-205),9,muted)
	var route:=PackedVector2Array()
	for i in range(81):
		var t:=float(i)/80
		var x:float=clampf(route_offsets[i],-24,24) if route_offsets.size()==81 else sin(t*TAU)*15
		route.append(Vector2(map_x+x,map_top+12+t*154))
	draw_polyline(route,Color(0,0,0,0.8),6,true)
	draw_polyline(route,white,2.0,true)
	for t in marker_data:
		var p:=route[clampi(roundi(t*80),0,80)]
		draw_circle(p,3,Color("#f4eee0"))
	var mark:=route[clampi(roundi(clampf(progress,0,1)*80),0,80)]
	draw_circle(mark,7,Color("#332516"))
	draw_circle(mark,4.5,gold)
	var end:=route[80]
	for y in range(3):
		for x in range(4):
			draw_rect(Rect2(end+Vector2(x*3,y*3-10),Vector2(3,3)),white if (x+y)%2==0 else Color("#161616"))
	# Countdown is a cinematic start-card, not a plain floating text label.
	if countdown>0.0:
		var n:=3 if countdown>2.2 else (2 if countdown>1.2 else (1 if countdown>0.2 else 0))
		var word:="ЯВ!" if n==0 else str(n)
		var pulse:=1.0+0.10*sin((3.2-countdown)*TAU*1.4)
		var center:=Vector2(w*0.5,h*0.43)
		draw_circle(center,70*pulse,Color(0.02,0.025,0.02,0.38))
		draw_arc(center,76,0,TAU,96,gold,2.5,true)
		centered(word,center.x,center.y+22,78 if n>0 else 58,gold,serif)
		centered("ГАРААНЫ ШУГАМ",center.x,center.y+58,13,white)
	# Keyboard guide is intentionally quiet and never competes with the race.
	centered("W / ↑  ХУРД     A D / ← →  ЧИГЛЭЛ     SPACE  ҮСРЭХ     SHIFT  ЭРЧ",w*0.5,h-16,10,muted)
