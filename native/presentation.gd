extends Control
## Illustrated presentation layer, bound to the real career and equipment data.
const GOLD=Color("#e4bd77")
const INK=Color("#081916")
const WHITE=Color("#f6f0e4")
const CHAPTERS=["I  ·  УНАГАН НУТАГ","II  ·  АЙМГИЙН СОРИЛ","III  ·  АЛТАЙН ДАВАА","IV  ·  ХАНГАЙН СОРИЛ","V  ·  ТӨРИЙН НААДАМ"]
const STORY=["Нутгийн уяачийн хүлэг анхны наадмын гараанд зогслоо. Эхний гурван байрт орж дараагийн замыг нээ.","Хээр талын тоостой замд хурд, тэсвэр хоёрын аль аль нь хэрэгтэй.","Алтайн цаст даваа, хүнд саадыг давж нутгийнхаа нэрийг дуурсга.","Хангайн бороо, голын ус, бартаат замд хүлгийнхээ хүчийг сорь.","Төрийн их наадам. Таван замын сорилыг давсан хүлэг алтан жолооны төлөө уралдана."]
var game:Node
var gallery:Control
var curtain:Control
var curtain_art:TextureRect
var curtain_title:Label
var curtain_text:Label
var curtain_progress:ProgressBar
var curtain_skip:Button
var textures:Dictionary={}
var intro_active=false
var intro_time=0.0
var intro_index=-1
var intro_tween:Tween
var live_preview=false
var gallery_key=""
func setup(g:Node)->void:
	game=g
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gallery=Control.new()
	add_child(gallery)
	gallery.mouse_filter=Control.MOUSE_FILTER_IGNORE
	gallery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain=Control.new()
	add_child(curtain)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter=Control.MOUSE_FILTER_STOP
	curtain.clip_contents=true
	curtain_art=picture(curtain,"hero",Rect2(0,0,1280,720))
	curtain_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain_art.offset_left=0
	curtain_art.offset_right=0
	curtain_art.offset_top=0
	curtain_art.offset_bottom=0
	var shade=ColorRect.new()
	shade.color=Color(0,0,0,0.34)
	curtain.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	block(curtain,Rect2(0,0,1280,62),Color("#08100e"))
	block(curtain,Rect2(0,510,1280,210),Color(0.025,0.055,0.045,0.94))
	curtain_title=caption(curtain,"ХҮЛЭГ",Rect2(64,526,1100,56),36,GOLD)
	curtain_text=caption(curtain,"",Rect2(64,588,1100,62),22,WHITE)
	curtain_progress=ProgressBar.new()
	curtain_progress.position=Vector2(64,678)
	curtain_progress.size=Vector2(930,5)
	curtain_progress.show_percentage=false
	curtain_progress.add_theme_stylebox_override("background",boxstyle(Color("#31443c")))
	curtain_progress.add_theme_stylebox_override("fill",boxstyle(GOLD))
	curtain.add_child(curtain_progress)
	curtain_skip=button(curtain,"АЛГАСАХ  /  ESC",Rect2(1040,654,185,40),skip_intro)
	curtain.hide()
func art(name:String)->Texture2D:
	if textures.has(name):return textures[name]
	var im=Image.new()
	var path="res://art/"+name+".jpg"
	if FileAccess.file_exists(path) and im.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))==OK:
		textures[name]=ImageTexture.create_from_image(im)
		return textures[name]
	return null
func boxstyle(c:Color,border:Color=Color.TRANSPARENT)->StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.border_color=border
	s.set_border_width_all(1 if border.a>0 else 0)
	s.set_corner_radius_all(5)
	return s
func block(parent:Control,r:Rect2,c:Color)->ColorRect:
	var n=ColorRect.new()
	n.color=c
	n.position=r.position
	n.size=r.size
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(n)
	return n
func picture(parent:Control,name:String,r:Rect2)->TextureRect:
	var n=TextureRect.new()
	n.texture=art(name)
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	n.position=r.position
	n.size=r.size
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(n)
	return n
func caption(parent:Control,value:String,r:Rect2,px:int=20,color:Color=WHITE)->Label:
	var n=Label.new()
	n.text=value
	n.position=r.position
	n.size=r.size
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.add_theme_font_size_override("font_size",px)
	n.add_theme_color_override("font_color",color)
	n.add_theme_color_override("font_shadow_color",Color(0,0,0,0.9))
	n.add_theme_constant_override("shadow_offset_y",2)
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(n)
	return n
func button(parent:Control,value:String,r:Rect2,action:Callable)->Button:
	var n=Button.new()
	n.text=value
	n.position=r.position
	n.size=r.size
	n.add_theme_font_size_override("font_size",14)
	n.add_theme_stylebox_override("normal",boxstyle(Color(0.035,0.09,0.07,0.96),Color("#8d7043")))
	n.add_theme_stylebox_override("hover",boxstyle(Color("#634d30"),GOLD))
	n.add_theme_stylebox_override("pressed",boxstyle(Color("#876337"),GOLD))
	n.pressed.connect(action)
	parent.add_child(n)
	return n
func card(parent:Control,name:String,title:String,sub:String,r:Rect2,action:Callable,locked:bool=false)->void:
	picture(parent,name,r)
	block(parent,Rect2(r.position+Vector2(0,r.size.y-42),Vector2(r.size.x,42)),Color(0.025,0.055,0.045,0.94))
	var b=button(parent,title,Rect2(r.position+Vector2(0,r.size.y-42),Vector2(r.size.x,42)),action)
	b.disabled=locked
	b.tooltip_text=sub
	if locked:block(parent,Rect2(r.position,Vector2(r.size.x,r.size.y-42)),Color(0,0,0,0.46))
func invalidate()->void:
	gallery_key=""
func _process(delta:float)->void:
	if intro_active:
		intro_time+=delta
		var i=mini(3,int(intro_time/3.8))
		if i!=intro_index:
			intro_index=i
			var shot=["hero","track0","track3","track4"][i]
			curtain_art.texture=art(shot)
			curtain_art.modulate.a=0.2
			curtain_art.pivot_offset=Vector2(640,360)
			curtain_art.scale=Vector2.ONE
			if intro_tween and intro_tween.is_valid():intro_tween.kill()
			intro_tween=create_tween().set_parallel(true)
			intro_tween.tween_property(curtain_art,"modulate:a",1.0,0.6)
			intro_tween.tween_property(curtain_art,"scale",Vector2(1.10,1.10),3.8).set_trans(Tween.TRANS_SINE)
			curtain_title.text=["ХҮЛЭГ   /   НУТГИЙН САЛХИ","I   /   УНАГАН НУТАГ","II   /   БАРТААТ ЗАМ","III   /   АЛТАН ЖОЛОО"][i]
			curtain_text.text=["Талын салхи, туурайн төвөргөөн. Хүлэг бүр өөрийн түүхтэй.","Сумын жижиг наадмаас чиний аялал эхэлнэ.","Хүлгээ сургаж, тоноглож, хүнд зам бүрийг дав.","Улсын наадмын алтан жолоо чамайг хүлээж байна."][i]
		curtain_progress.value=100*intro_time/15.2
		if intro_time>=15.2:skip_intro()
		return
	var section:String=game.menu_section if game.state in ["menu","result"] else "none"
	var key="%s:%d:%d:%d:%d"%[section,game.track,game.horse_variant,game.unlock,game.profile.tokens]
	if key==gallery_key:return
	gallery_key=key
	for c in gallery.get_children():
		gallery.remove_child(c)
		c.queue_free()
	if section!="horse":live_preview=false
	if section not in ["career","quick","horse","online","result"]:return
	if section=="horse" and live_preview:
		button(gallery,"←  ЗУРАГТ ЦОМГООР БУЦАХ",Rect2(974,30,270,42),toggle_preview)
		return
	# Right-side illustrated hub, left retains working controls and live model behind.
	block(gallery,Rect2(568,30,688,660),Color(0.018,0.055,0.043,0.95))
	block(gallery,Rect2(568,30,688,2),GOLD)
	if section=="result":
		caption(gallery,"БАРИА   /   ХҮЛГИЙН АМЖИЛТ",Rect2(590,48,630,36),25,GOLD)
		picture(gallery,"track"+str(game.track),Rect2(590,94,646,280))
		picture(gallery,"horse"+str(game.horse_variant),Rect2(590,394,260,270))
		caption(gallery,game.NAMES[game.track],Rect2(874,409,350,50),25,GOLD)
		caption(gallery,"ХҮЛЭГ: "+game.HORSE_NAMES[game.horse_variant]+"\nХугацаа: %.1f сек\nДээд хурд: %.1f км/ц\nХарайсан: %d\nНийт шагай: %d"%[game.clock,game.peak_speed*3.6,game.jumps_cleared,game.profile.tokens],Rect2(874,468,350,175),21)
	elif section=="horse":
		caption(gallery,"МОРИН САН",Rect2(590,48,360,36),24,GOLD)
		button(gallery,"3D  /  ХҮЛЭГ ХАРАХ",Rect2(1000,44,235,40),toggle_preview)
		for i in range(5):
			card(gallery,"horse"+str(i),game.HORSE_NAMES[i],game.HORSE_STATS[i],Rect2(590+i*130,100,120,140),choose_horse.bind(i))
		picture(gallery,"horse"+str(game.horse_variant),Rect2(590,256,320,210))
		caption(gallery,game.HORSE_NAMES[game.horse_variant],Rect2(930,274,300,44),35,GOLD)
		caption(gallery,game.HORSE_STATS[game.horse_variant]+"\nXP "+str(game.profile.stable.horse(game.horse_variant).xp)+"  ·  ◆ "+str(game.profile.tokens),Rect2(930,330,290,90),19)
		caption(gallery,"ТОНОГЛОЛЫН ДЭЛГҮҮР",Rect2(590,480,650,32),22,GOLD)
		for i in range(3):
			card(gallery,"gear"+str(i),game.Stable.SLOTS[i]+"  ◆"+str(game.profile.stable.gear_cost(i,mini(2,game.profile.stable.horse(game.horse_variant).owned[i]+1))),"Тоноглолын сонголт",Rect2(590+i*215,520,205,145),shop.bind(i))
	else:
		caption(gallery,"ТҮҮХЭН АЯЛАЛ" if section=="career" else "УРАЛДААНЫ ЗАМУУД",Rect2(590,48,640,36),25,GOLD)
		picture(gallery,"track"+str(game.track),Rect2(590,94,646,258))
		block(gallery,Rect2(590,302,646,50),Color(0.015,0.035,0.027,0.88))
		caption(gallery,CHAPTERS[game.track]+"   ·   %.1f КМ"%(game.LENGTHS[game.track]/1000),Rect2(604,312,620,33),21,GOLD)
		caption(gallery,STORY[game.track],Rect2(590,369,646,85),19)
		for i in range(5):
			var locked=section=="career" and i>game.unlock
			card(gallery,"track"+str(i),("ТҮГЖЭЭ" if locked else "%02d  /  "%(i+1)+game.NAMES[i].split(" ")[0]),game.NAMES[i],Rect2(590+i*130,465,120,145),choose_track.bind(i),locked)
		caption(gallery,"ЭХНИЙ 3 БАЙРТ ОРЖ ДАРААГИЙН БҮЛГИЙГ НЭЭ  ·  ◆ "+str(game.profile.tokens),Rect2(590,630,640,32),14,GOLD)
func toggle_preview()->void:
	live_preview=not live_preview
	invalidate()
func choose_track(i:int)->void:
	game.course_choice.select(i)
	game.select_track(i)
	invalidate()
func choose_horse(i:int)->void:
	game.horse_choice.select(i)
	game.select_horse(i)
	invalidate()
func shop(i:int)->void:
	game.stable_tabs.current_tab=1
	game.gear_choices[i].grab_focus()
func play_intro()->void:
	intro_active=true
	intro_time=0
	intro_index=-1
	curtain_skip.show()
	curtain.show()
func skip_intro()->void:
	if intro_tween and intro_tween.is_valid():intro_tween.kill()
	intro_active=false
	curtain.hide()
func loading(i:int)->void:
	intro_active=false
	curtain_art.texture=art("track"+str(i))
	curtain_art.scale=Vector2.ONE
	curtain_art.modulate.a=1
	curtain_title.text=CHAPTERS[i]
	curtain_text.text="Зам, хүлэг болон уралдааны саадыг бэлтгэж байна…"
	curtain_progress.value=20
	curtain_skip.hide()
	curtain.show()
func loaded()->void:
	curtain_progress.value=100
	curtain_text.text="Гараанд бэлэн!"
	await get_tree().create_timer(0.25).timeout
	curtain.hide()
