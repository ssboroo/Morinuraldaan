extends Control
var rank:=1
var racers:=6
var elapsed:=0.0
var speed:=0.0
var energy:=100.0
var progress:=0.0
var tokens:=0
var jumping:=false
var race_name:=""
var online:=false
var marker_data:Array[float]=[]
var route_offsets:Array[float]=[]
var gold:=Color("#ffc64b")
var blue:=Color("#2a9dff")
var white:=Color("#fff8e9")
var navy:=Color(0.025,0.075,0.18,0.91)
var font:Font=ThemeDB.fallback_font

func _ready()->void:
	var f:=SystemFont.new()
	f.font_names=PackedStringArray(["Arial","DejaVu Sans"])
	f.font_weight=700
	font=f

func card(r:Rect2,color:Color=navy,border:Color=Color("#3165a3"))->void:
	var s:=StyleBoxFlat.new()
	s.bg_color=color
	s.border_color=border
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.shadow_color=Color(0,0,0,0.28)
	s.shadow_size=6
	draw_style_box(s,r)

func word(s:String,p:Vector2,px:int,c:Color=white)->void:
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func _draw()->void:
	var w:=size.x
	var h:=size.y
	if w<300 or h<250:
		return
	# Reference-inspired navy / gold race timing and positions.
	card(Rect2(24,22,187,99))
	draw_rect(Rect2(36,34,5,70),gold)
	word("%d / %d"%[rank,racers],Vector2(52,72),46)
	word("БАЙР  •  1 / 1",Vector2(53,101),16,Color("#b0d7ff"))
	card(Rect2(w-280,22,194,72))
	var total:=int(elapsed)
	var cent:=int(fmod(elapsed,1.0)*100)
	word("%02d:%02d.%02d"%[total/60,total%60,cent],Vector2(w-265,70),31)
	word(race_name,Vector2(25,146),18,gold)
	if online:
		word("●  ONLINE",Vector2(w-275,117),17,Color("#7ee4b1"))
	# Three power / interaction indicators, only active game mechanics.
	for i in range(3):
		var p:=Vector2(54,202+i*80)
		draw_circle(p,31,navy)
		draw_arc(p,30,0,TAU,48,gold if i==0 else blue,3,true)
		var sym:String=["⚡","↑","◆"][i]
		word(sym,p+Vector2(-13,12),29,gold if i==0 else white)
		word(["SHIFT","SPACE","%d"%tokens][i],p+Vector2(42,5),15)
		if i==1 and jumping:
			draw_arc(p,34,0,TAU,48,Color("#8dffbc"),3,true)
	# Speedometer and stamina at lower left, readable over the road.
	card(Rect2(24,h-118,260,86))
	word("%03d"%roundi(speed*3.6),Vector2(38,h-71),43)
	word("КМ/Ц",Vector2(139,h-78),15,Color("#c4d9ef"))
	draw_rect(Rect2(38,h-56,226,7),Color("#304965"))
	draw_rect(Rect2(38,h-56,226*energy/100.0,7),gold)
	# Route map is based on actual linear stage progress, not a fake lap.
	card(Rect2(w-226,h-240,202,212))
	var route:=PackedVector2Array()
	for i in range(81):
		var t:=float(i)/80
		var offset:float=route_offsets[i] if route_offsets.size()==81 else sin(t*TAU*1.65)*54
		var p:=Vector2(w-125+offset,h-59-t*150)
		route.append(p)
	draw_polyline(route,Color("#091426"),12,true)
	draw_polyline(route,Color("#dbeeff"),6,true)
	var done:=PackedVector2Array()
	for i in range(0,maxi(2,int(progress*80)+1)):
		done.append(route[mini(i,80)])
	draw_polyline(done,gold,4,true)
	for t in marker_data:
		var idx:=clampi(roundi(t*80),0,80)
		draw_circle(route[idx],4,Color("#ec5b4c"))
	var mark:=route[clampi(roundi(progress*80),0,80)]
	draw_circle(mark,7,Color("#07142b"))
	draw_circle(mark,5,blue)
	word("%03d%%"%roundi(progress*100),Vector2(w-209,h-41),16,gold)
