extends Control
var rank:=1
var racers:=8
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
var gold:=Color("#e9bd71")
var white:=Color("#fbf7ec")
var muted:=Color("#a9bac8")
var navy:=Color(0.025,0.047,0.075,0.94)
var font:Font=ThemeDB.fallback_font
var bold:Font=ThemeDB.fallback_font
var logo:Texture2D
func _ready()->void:
	logo=ImageTexture.create_from_image(Image.load_from_file("res://logo.png"))
	var f:=SystemFont.new()
	f.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	font=f
	var b:=SystemFont.new()
	b.font_names=f.font_names
	b.font_weight=850
	bold=b
func card(r:Rect2)->void:
	var s:=StyleBoxFlat.new()
	s.bg_color=navy
	s.border_color=Color("#526271")
	s.set_border_width_all(1)
	s.set_corner_radius_all(9)
	s.shadow_color=Color(0,0,0,0.30)
	s.shadow_size=7
	draw_style_box(s,r)
	draw_rect(Rect2(r.position+Vector2(12,0),Vector2(32,2)),gold)
func word(s:String,p:Vector2,px:int,c:Color=Color("#fbf7ec"),heavy:bool=false)->void:
	draw_string(bold if heavy else font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func _draw()->void:
	var w:=size.x
	var h:=size.y
	if w<300 or h<250:
		return
	card(Rect2(24,22,200,110))
	word("БАЙРЛАЛ",Vector2(42,47),13,muted,true)
	word("%02d"%rank,Vector2(40,98),50,gold,true)
	word("/ %02d"%racers,Vector2(115,95),23,white,true)
	word("НЭГ УРАЛДААН",Vector2(42,119),11,muted)
	card(Rect2(w/2-180,22,360,74))
	word(race_name,Vector2(w/2-163,45),16,white,true)
	word("%d%%  •  БАРИА"%roundi(progress*100),Vector2(w/2-163,70),12,muted)
	draw_rect(Rect2(w/2-163,80,326,4),Color("#354552"))
	draw_rect(Rect2(w/2-163,80,326*progress,4),gold)
	card(Rect2(w-285,22,202,78))
	word("УРАЛДААНЫ ЦАГ",Vector2(w-270,43),12,muted,true)
	var total:=int(elapsed)
	word("%02d:%02d.%02d"%[total/60,total%60,int(fmod(elapsed,1.0)*100)],Vector2(w-270,82),30,white,true)
	draw_texture_rect(logo,Rect2(24,147,178,53),false)
	if online:
		word("● ONLINE",Vector2(w-282,123),14,Color("#94e4ad"),true)
	card(Rect2(24,h-166,280,142))
	word("ХУРД",Vector2(43,h-142),12,muted,true)
	word("%02d"%roundi(speed*3.6),Vector2(40,h-85),58,white,true)
	word("КМ/Ц",Vector2(132,h-92),15,muted,true)
	var center:=Vector2(235,h-92)
	draw_arc(center,38,PI*0.72,PI*2.28,48,Color("#344654"),6,true)
	draw_arc(center,38,PI*0.72,PI*0.72+PI*1.56*clampf(speed/15.0,0,1),48,gold,6,true)
	word("ЭРЧ  %d%%"%roundi(energy),Vector2(43,h-60),13,muted,true)
	for i in range(20):
		draw_rect(Rect2(43+i*12.2,h-49,9,8),gold if float(i)/20.0<energy/100.0 else Color("#364653"))
	card(Rect2(w-206,h-244,182,220))
	word("ЗАМЫН ЗУРАГ",Vector2(w-190,h-220),13,muted,true)
	var route:=PackedVector2Array()
	for i in range(81):
		var t:=float(i)/80
		var x:float=clampf(route_offsets[i],-60,60) if route_offsets.size()==81 else sin(t*TAU)*40
		route.append(Vector2(w-115+x,h-52-t*151))
	draw_polyline(route,Color("#152b3c"),11,true)
	draw_polyline(route,Color("#9aaebc"),5,true)
	var done:=PackedVector2Array()
	for i in range(maxi(2,int(progress*80)+1)):
		done.append(route[mini(i,80)])
	draw_polyline(done,gold,4,true)
	for t in marker_data:
		draw_circle(route[clampi(roundi(t*80),0,80)],3,Color("#b0cad7"))
	var mark:=route[clampi(roundi(progress*80),0,80)]
	draw_circle(mark,8,Color("#102130"))
	draw_circle(mark,5,gold)
	card(Rect2(w/2-165,h-62,330,38))
	word("SHIFT  ЭРЧ",Vector2(w/2-152,h-37),12,muted,true)
	word("SPACE  ҮСРЭХ",Vector2(w/2-54,h-37),12,gold if jumping else white,true)
	word("◆ %02d"%tokens,Vector2(w/2+86,h-37),15,gold,true)
