extends Control
## Live 3D presentation and independent showroom.
const Showroom=preload("res://stable_showroom.gd")
var showroom:SubViewportContainer
var shade:ColorRect
var chosen_slot:int=-1
var full_showroom=false
var saved_variant:int=-1
var chosen_tier:int=0
var shop_message:Label
var shop_buy:Button
var camera_snapshot:Transform3D
var fov_snapshot:float
var horse_snapshots:Array=[]
var home_visible:bool
var panel_visible:bool
const GOLD=Color("#ff8547")
const INK=Color("#061c25")
const WHITE=Color("#F7F8FA")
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
	shade=ColorRect.new()
	shade.color=Color(0,0,0,0.34)
	curtain.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	block(curtain,Rect2(0,0,1280,62),Color("#061c25"))
	block(curtain,Rect2(0,550,1280,170),Color(.021,.085,.11,.94))
	curtain_title=caption(curtain,"ХҮЛЭГ",Rect2(64,558,1100,50),36,GOLD)
	curtain_text=caption(curtain,"",Rect2(64,608,1100,45),22,WHITE)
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
	if name=="hero":return load("res://assets/v28/title_screen.jpg")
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
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.text=value
	n.position=r.position
	n.size=r.size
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
	n.add_theme_stylebox_override("normal",boxstyle(Color(.021,.085,.11,.96),Color("#47727a")))
	n.add_theme_stylebox_override("hover",boxstyle(Color("#113d43"),GOLD))
	n.add_theme_stylebox_override("pressed",boxstyle(Color("#255963"),GOLD))
	n.pressed.connect(action)
	parent.add_child(n)
	return n
func card(parent:Control,name:String,title:String,sub:String,r:Rect2,action:Callable,locked:bool=false)->void:
	picture(parent,name,r)
	block(parent,Rect2(r.position+Vector2(0,r.size.y-42),Vector2(r.size.x,42)),Color(.021,.085,.11,.94))
	var b=button(parent,title,Rect2(r.position+Vector2(0,r.size.y-42),Vector2(r.size.x,42)),action)
	b.disabled=locked
	b.tooltip_text=sub
	if locked:block(parent,Rect2(r.position,Vector2(r.size.x,r.size.y-42)),Color(0,0,0,0.46))
func invalidate()->void:
	gallery_key=""
func _process(delta:float)->void:
	if intro_active:
		intro_time+=delta
		var i=mini(3,int(intro_time/4.5))
		if i!=intro_index:
			intro_index=i
			curtain_title.text=["ХҮЛЭГ   /   НУТГИЙН САЛХИ","I   /   ГАРААНЫ ДУУДЛАГА","II   /   ТУУРАЙН ТӨВӨРГӨӨН","III   /   АЛТАН ЖОЛОО"][i]
			curtain_text.text=["Эх нутгийн талд хүлэг бүрийн түүх эхэлнэ.","Наадмын гараа. Хурдан хүлгүүд бэлэн.","Талын салхитай уралд, хүлгээ мэдэр.","Сумын наадмаас төрийн их наадам хүртэл."][i]
		game.cinematic_step(intro_time,delta,i)
		curtain_progress.value=100*intro_time/18.0
		if intro_time>=18.0:skip_intro()
		return
	var section:String=game.menu_section if game.state in ["menu","result"] else "none"
	if is_instance_valid(game.finish_board) and game.finish_board.visible:section="none"
	var key="%s:%d:%d:%d:%d:%s"%[section,game.track,game.horse_variant,game.unlock,game.profile.tokens,str(game.profile.stable.horse(game.horse_variant).equipped)]
	if saved_variant!=game.horse_variant:
		saved_variant=game.horse_variant
		chosen_slot=-1
	if key==gallery_key:return
	gallery_key=key
	for c in gallery.get_children():
		gallery.remove_child(c)
		c.queue_free()
	showroom=null
	if section!="horse":full_showroom=false
	if section not in ["career","quick","horse","online","result"]:return
	if section=="horse":
		build_showroom()
		return
	# No generated photographs: the actual 3D track remains visible in the background.
	block(gallery,Rect2(568,42,688,140),Color(.021,.085,.11,.91))
	block(gallery,Rect2(568,42,688,2),GOLD)
	if section=="result":
		caption(gallery,"БАРИА   /   ХҮЛГИЙН АМЖИЛТ",Rect2(590,58,630,36),25,GOLD)
		caption(gallery,"ХҮЛЭГ: "+game.HORSE_NAMES[game.horse_variant]+"   ·   %.1f сек   ·   %.1f км/ц"%[game.clock,game.peak_speed*3.6],Rect2(590,110,646,60),20)
		block(gallery,Rect2(568,435,688,242),Color(.021,.085,.11,.94))
		caption(gallery,"АМЖИЛТЫН САН  /  %d/6"%game.profile.achievement_count(),Rect2(590,448,646,35),22,GOLD)
		var achievements:Array=game.profile.achievements()
		for i in range(achievements.size()):
			var a=achievements[i]
			caption(gallery,("✓ " if a.progress>=a.goal else "◇ ")+a.title+"  %d/%d"%[a.progress,a.goal],Rect2(590+(i%2)*325,494+(i/2)*52,315,42),15,GOLD if a.progress>=a.goal else WHITE)
		return
	caption(gallery,CHAPTERS[game.track]+"  ·  %.1f КМ"%(game.LENGTHS[game.track]/1000),Rect2(590,58,646,35),24,GOLD)
	var desc=STORY[game.track] if section=="career" else "Мод, сүрлэн саадыг үсэрч давна. Хөх ногоон тэмдэгтэй завсраар гарч, өнхөрч буй боодлыг тойроорой."
	caption(gallery,desc,Rect2(590,100,642,79),16)
	block(gallery,Rect2(568,506,688,171),Color(.021,.085,.11,.96))
	caption(gallery,"ЗАМ СОНГОХ",Rect2(590,519,646,30),20,GOLD)
	for i in range(5):
		var locked=section=="career" and i>game.unlock
		var b=button(gallery,"%02d  %s"%[i+1,game.NAMES[i].split(" ")[0]],Rect2(590+i*130,558,120,45),choose_track.bind(i))
		b.disabled=locked
		b.clip_text=true
		if i==game.track:
			b.add_theme_stylebox_override("normal",boxstyle(Color("#114b52"),Color("#6be6cf")))
		b.tooltip_text=game.NAMES[i]+(" · ТҮГЖЭЭТЭЙ" if locked else "")
		if game.profile.best_rank.has(str(i)):
			b.add_theme_color_override("font_color",Color("#8ff4db"))
			b.tooltip_text+="  ·  Шилдэг байр "+str(game.profile.best_rank[str(i)])
	caption(gallery,"ЭХНИЙ 3 БАЙРТ ОРЖ БҮЛЭГ НЭЭ  ·  ◆ "+str(game.profile.tokens)+"  ·  АМЖИЛТ "+str(game.profile.achievement_count())+"/6",Rect2(590,624,646,35),14,GOLD)
func build_showroom()->void:
	var x:float=34 if full_showroom else 590
	var w:float=1212 if full_showroom else 646
	var body_y:float=135
	var body_h:float=390 if full_showroom else 365
	var controls_y:float=535 if full_showroom else 510
	block(gallery,Rect2(x-22,30,w+44,660),Color("#061c25"))
	block(gallery,Rect2(x-22,30,w+44,2),GOLD)
	caption(gallery,"ХҮЛЭГ   /   МОРИН САН",Rect2(x,45,w-185,35),24,GOLD)
	button(gallery,"БУЦАХ" if full_showroom else "БҮТЭН ДЭЛГЭЦ",Rect2(x+w-160,43,160,35),toggle_full_showroom)
	var roster=OptionButton.new()
	roster.position=Vector2(x,88)
	roster.size=Vector2(w,38)
	gallery.add_child(roster)
	for i in range(game.HORSE_NAMES.size()):
		roster.add_item("%02d · %s · %s"%[i+1,game.HORSE_NAMES[i],game.profile.stable.temperament(i)],i)
		roster.set_item_disabled(i,not game.profile.stable.available(i))
	roster.select(game.horse_variant)
	roster.item_selected.connect(choose_horse)
	showroom=Showroom.new()
	showroom.position=Vector2(x,body_y)
	showroom.size=Vector2(w,body_h)
	gallery.add_child(showroom)
	showroom.setup(game)
	var h:Dictionary=game.profile.stable.horse(game.horse_variant)
	caption(gallery,game.HORSE_NAMES[game.horse_variant].to_upper()+"  ·  XP "+str(h.xp)+"  ·  ТҮРҮҮ "+str(h.wins),Rect2(x+10,body_y+10,w-180,28),15,GOLD)
	caption(gallery,"Хулганаар эргүүлэх · Дугуйгаар ойртуулах",Rect2(x+10,body_y+body_h-30,w-180,26),13,GOLD)
	var bx=x+w-147
	button(gallery,"УНААЧ",Rect2(bx,body_y+8,137,30),func():showroom.set_mounted(not showroom.mounted))
	button(gallery,"БҮТЭН ХҮЛЭГ",Rect2(bx,body_y+43,137,30),reset_view)
	button(gallery,"ТОЛГОЙ / DETAIL",Rect2(bx,body_y+78,137,30),func():showroom.face_view())
	button(gallery,"ХӨДӨЛГӨӨН",Rect2(bx,body_y+113,137,30),func():showroom.cycle_gait())
	button(gallery,"ГЭРЭЛ СОЛИХ",Rect2(bx,body_y+148,137,30),func():showroom.toggle_lighting())
	button(gallery,"360° ЭРГҮҮЛЭХ",Rect2(bx,body_y+183,137,30),func():showroom.auto_orbit=not showroom.auto_orbit)
	caption(gallery,"ТОНОГЛОЛ   /   ◆ "+str(game.profile.tokens),Rect2(x,controls_y,w,28),20,GOLD)
	for i in range(3):
		var label=game.Stable.SLOTS[i]+"  ·  "+str(h.equipped[i]+1)+"/3"
		button(gallery,label,Rect2(x+i*w/3,controls_y+37,w/3-8,34),shop.bind(i))
	for i in range(3):
		button(gallery,["ЭНГИЙН","САЙЖРУУЛСАН","АЛТАН"][i],Rect2(x+i*w*0.22,controls_y+81,w*0.22-8,34),preview_tier.bind(i))
	shop_buy=button(gallery,"СОНГОХ",Rect2(x+w*0.66,controls_y+81,w*0.34,34),buy_preview)
	shop_message=caption(gallery,"Тоноглол сонгож бодит 3D загвар дээр туршаарай.",Rect2(x,controls_y+119,w,33),14,GOLD)
	if chosen_slot>=0:preview_tier(chosen_tier)
func toggle_full_showroom()->void:
	full_showroom=not full_showroom
	game.panel.visible=not full_showroom
	invalidate()
func preview_tier(i:int)->void:
	if chosen_slot<0:chosen_slot=0
	chosen_tier=clampi(i,0,2)
	showroom.preview_gear=game.profile.stable.horse(game.horse_variant).equipped.duplicate()
	showroom.try_gear(chosen_slot,chosen_tier)
	var h:Dictionary=game.profile.stable.horse(game.horse_variant)
	var price:int=game.profile.stable.gear_cost(chosen_slot,chosen_tier)
	shop_message.text=game.Stable.GEARS[chosen_slot][chosen_tier]+("  ·  ЭЗЭМШДЭГ" if chosen_tier<=h.owned[chosen_slot] else "  ·  Үнэ ◆%d"%price)
	shop_buy.text="ТОНОГЛОСОН" if h.equipped[chosen_slot]==chosen_tier else ("ТОНОГЛОХ" if chosen_tier<=h.owned[chosen_slot] else "АВАХ  ◆%d"%price)
	shop_buy.disabled=h.equipped[chosen_slot]==chosen_tier or chosen_tier>h.owned[chosen_slot]+1 or (chosen_tier>h.owned[chosen_slot] and game.profile.tokens<price)
func buy_preview()->void:
	if chosen_slot<0 or shop_buy.disabled:return
	game.gear_choices[chosen_slot].select(chosen_tier)
	game.equip_gear(chosen_slot)
	invalidate()
func choose_track(i:int)->void:
	game.course_choice.select(i)
	game.select_track(i)
	invalidate()
func choose_horse(i:int)->void:
	chosen_slot=-1
	game.horse_choice.select(i)
	game.select_horse(i)
	invalidate()
func shop(i:int)->void:
	chosen_slot=i
	game.stable_tabs.current_tab=1
	preview_tier(int(game.profile.stable.horse(game.horse_variant).equipped[i]))
func play_intro()->void:
	if intro_active or not is_instance_valid(game.player):return
	home_visible=game.home.visible
	panel_visible=game.panel.visible
	game.home.hide()
	game.panel.hide()
	gallery.hide()
	camera_snapshot=game.camera.transform
	fov_snapshot=game.camera.fov
	horse_snapshots.clear()
	for h in [game.player]+game.rivals:
		horse_snapshots.append({"node":h,"transform":h.transform,"visible":h.visible})
	intro_active=true
	intro_time=0
	intro_index=-1
	curtain_art.hide()
	shade.hide()
	curtain_skip.show()
	curtain.show()
func skip_intro()->void:
	if not intro_active:return
	intro_active=false
	for item in horse_snapshots:
		if is_instance_valid(item.node):
			item.node.transform=item.transform
			item.node.visible=item.visible
			item.node.animate(0.01,0,false,0)
	game.camera.transform=camera_snapshot
	game.camera.fov=fov_snapshot
	if is_instance_valid(game.dust):game.dust.emitting=false
	game.home.visible=home_visible
	game.panel.visible=panel_visible
	gallery.show()
	curtain.hide()
	horse_snapshots.clear()
func loading(i:int)->void:
	intro_active=false
	curtain_art.show()
	shade.show()
	shade.color=Color(.01,.05,.07,.28)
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
func reset_view()->void:
	if is_instance_valid(showroom):
		showroom.focus_slot=-1
		showroom.zoom=1.0
		showroom.update_camera()
