extends Node

const GOLD=Color("#ffcc8a")
const IVORY=Color("#fff5df")
const DIM=Color("#b2ad9e")
const BLACK=Color(.019,.017,.024,.91)
var hud
var fx
var screen
var lines={}
var ui={}
var lang="ru"
var level=.72
var volume=.77
var ambience=.72
var sfx=.83
var sensitivity=1.
var fov=69.
var quality=2
var fullscreen=false
var settings_open=false
var menu_items=[]
var switcher
var tracks=[]
var values=[]
var dragged=-1
const RANGES={"volume":[0.,1.,.05],"ambience":[0.,1.,.05],"sfx":[0.,1.,.05],"sensitivity":[.2,2.4,.1],"fov":[55.,95.,1.],"level":[0.,1.,.05]}
var menu_index=0
var menu_background
var menu_canvas
var menu_rows=[]
var title_label
var menu_info
var menu_tip
var subtitle
var sub_back
var dial
var speaker
var say
var advance
var choices=[]
var reticle
var prompt
var objective
var danger
var meter
var cloak
var film
var black_card
var card_label
var credits
var settings=ConfigFile.new()
var test_mode=false
var menu_open=false
var user_pause=false

func local(en,ru):return ru if lang=="ru" else en
func t(k):return ui.get(k,k)
func read_language():
	var book=JSON.parse_string(FileAccess.get_file_as_string("res://generated/"+lang+".json"))
	for e in book.labels:ui[e.id]=e.text
	for e in book.nodes:lines[e.id]=e

func rect(parent,x,y,w,h,tint):
	var r=ColorRect.new()
	parent.add_child(r)
	r.position=Vector2(x,y)
	r.size=Vector2(w,h)
	r.color=tint
	r.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return r

func txt(parent,x,y,w,h,size,tint=IVORY,align=HORIZONTAL_ALIGNMENT_LEFT):
	var l=Label.new()
	parent.add_child(l)
	l.position=Vector2(x,y)
	l.size=Vector2(w,h)
	l.horizontal_alignment=align
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",tint)
	l.add_theme_color_override("font_shadow_color",Color(0,0,0,.98))
	l.add_theme_constant_override("shadow_offset_x",2)
	l.add_theme_constant_override("shadow_offset_y",2)
	l.add_theme_constant_override("line_spacing",0)
	l.add_theme_color_override("font_outline_color",Color(0,0,0,.68))
	l.add_theme_constant_override("outline_size",4)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

func make_ui():
	if not test_mode:
		settings.load("user://settings.cfg")
		lang=settings.get_value("play","language","ru" if OS.get_locale_language()=="ru" else "en")
		level=settings.get_value("play","tape",.72)
		volume=settings.get_value("play","volume",.77)
		for key in ["ambience","sfx","sensitivity","fov","quality","fullscreen"]:
			set(key,settings.get_value("play",key,get(key)))
		if fullscreen:apply_window()
	read_language()
	hud=CanvasLayer.new()
	add_child(hud)
	screen=rect(hud,0,0,1280,720,Color.WHITE)
	fx=ShaderMaterial.new()
	fx.shader=preload("res://tape.gdshader")
	screen.material=fx
	fx.set_shader_parameter("strength",level)
	film=rect(hud,0,0,1280,720,Color.TRANSPARENT)
	objective=txt(film,45,38,917,71,20)
	prompt=txt(film,55,529,1170,57,22,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	reticle=rect(film,638,358,5,5,IVORY)
	cloak=txt(film,976,54,258,41,18,GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	danger=rect(film,505,115,270,7,BLACK)
	meter=rect(danger,1,1,268,5,Color("#df7149"))
	sub_back=rect(film,126,562,1028,86,Color.TRANSPARENT)
	subtitle=txt(sub_back,24,5,980,76,23,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	dial=rect(hud,174,419,932,251,Color.TRANSPARENT)
	speaker=txt(dial,26,10,510,29,17,GOLD)
	say=txt(dial,26,39,880,87,22)
	advance=txt(dial,545,9,359,30,16,DIM,HORIZONTAL_ALIGNMENT_RIGHT)
	for j in 2:choices.append(txt(dial,25,132+54*j,882,52,19))
	black_card=rect(hud,0,0,1280,720,Color.BLACK)
	card_label=txt(black_card,86,267,1108,186,32,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	menu_canvas=rect(hud,0,0,1280,720,Color.TRANSPARENT)
	menu_background=rect(menu_canvas,0,0,1280,720,Color.TRANSPARENT)
	menu_info=txt(menu_background,82,265,685,31,17,GOLD)
	title_label=txt(menu_background,74,294,817,108,84,Color("ff675c"))
	var fat=FontVariation.new()
	fat.base_font=ThemeDB.fallback_font
	fat.variation_embolden=.85
	title_label.add_theme_font_override("font",fat)
	say.add_theme_font_override("font",fat)
	switcher=txt(menu_canvas,1056,32,158,50,21,Color.WHITE,HORIZONTAL_ALIGNMENT_RIGHT)
	for j in 9:
		var line=rect(menu_background,0,0,810,49,Color.TRANSPARENT)
		menu_rows.append(txt(line,12,0,355,49,22,Color.WHITE))
		var bar=rect(line,375,23,282,3,Color(.7,.74,.77,.48))
		var fill=rect(bar,0,0,1,3,GOLD)
		rect(fill,0,-6,5,15,IVORY)
		tracks.append(fill)
		values.append(txt(line,372,0,408,49,20,IVORY,HORIZONTAL_ALIGNMENT_RIGHT))
	menu_tip=txt(menu_background,83,540,774,126,17,DIM)
	credits=TextEdit.new()
	menu_canvas.add_child(credits)
	credits.position=Vector2(103,59)
	credits.size=Vector2(1074,601)
	credits.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	credits.editable=false
	credits.hide()
	dial.hide()
	black_card.hide()
	film.hide()

func save_options():
	if test_mode:return
	settings.set_value("play","language",lang)
	settings.set_value("play","tape",level)
	settings.set_value("play","volume",volume)
	for key in ["ambience","sfx","sensitivity","fov","quality","fullscreen"]:
		settings.set_value("play",key,get(key))
	settings.save("user://settings.cfg")

func legal():
	var s=local("Esc — return to menu","Esc — вернуться в меню")+"\n\n"+FileAccess.get_file_as_string("res://NOTICE.txt")+"\n"+Engine.get_license_text()+"\n"
	for entry in Engine.get_copyright_info():
		s+="\n"+entry.name+"\n"
		for part in entry.parts:
			s+="\n".join(part.copyright)+"\n"+part.license+"\n"
	var terms=Engine.get_license_info()
	for key in terms:s+="\n"+key+"\n"+terms[key]+"\n"
	credits.text=s
	credits.scroll_vertical=0
	credits.show()

func menu_hit(pos):
	for i in menu_items.size():
		if menu_rows[i].get_parent().get_global_rect().has_point(pos):return i
	return -1

func menu_update():
	var options=settings_open
	menu_items=RANGES.keys()+["fullscreen","quality","back"] if options else ["resume" if user_pause else "start","settings","menu" if user_pause else "credits","quit"]
	menu_background.color=Color(.006,.011,.021,.87 if options else (.62 if user_pause else .09))
	switcher.visible=not options and not user_pause
	switcher.text="▸ EN   /   RU" if lang=="en" else "EN   /   ▸ RU"
	menu_info.visible=not options
	menu_info.text=t("place")
	title_label.text=local("SETTINGS","НАСТРОЙКИ") if options else t("pause" if user_pause else "title")
	title_label.position=Vector2(244,35) if options else Vector2(74,294)
	title_label.add_theme_font_size_override("font_size",39 if options else (74 if lang=="ru" else 85))
	menu_tip.text=local("← →   Adjust      Esc   Back","← →   Изменить      Esc   Назад") if options else (t("controls") if user_pause else t("fiction"))
	menu_tip.position=Vector2(252,570) if options else Vector2(82,543)
	var names={"start":local("Play","Играть"),"quit":local("Exit","Выход"),"settings":local("Settings","Настройки"),
		"volume":local("Master volume","Общая громкость"),"ambience":local("Ambience","Окружение"),"sfx":local("Sound effects","Эффекты"),
		"sensitivity":local("Mouse sensitivity","Чувствительность мыши"),"fov":local("Field of view","Угол обзора"),
		"level":local("VHS intensity","Сила фильтра VHS"),"fullscreen":local("Display mode","Режим экрана"),
		"quality":local("Graphics quality","Качество графики"),"credits":local("Credits","Авторы"),"back":local("Back","Назад")}
	for j in 9:
		var l=menu_rows[j]
		var line=l.get_parent()
		line.visible=j<menu_items.size()
		if not line.visible:continue
		line.position=Vector2(237,149+j*51) if options else Vector2(913,227+j*67)
		line.size.x=810 if options else 350
		var key=menu_items[j]
		var on=menu_index==j
		l.text=("›   " if on else "    ")+names.get(key,t(key))
		l.add_theme_font_size_override("font_size",21 if options else 29)
		line.color=Color(.88,.68,.44,.11) if on and options else Color.TRANSPARENT
		l.add_theme_color_override("font_color",GOLD if on else Color.WHITE)
		var bar=tracks[j]
		bar.get_parent().visible=RANGES.has(key)
		var val=values[j]
		val.text=""
		if RANGES.has(key):
			var r=RANGES[key]
			bar.size.x=282*inverse_lerp(r[0],r[1],get(key))
			bar.get_child(0).position.x=bar.size.x
			val.text=str(roundi(get(key)*100))+"%"
			if key=="fov":val.text=str(int(fov))+"°"
		if key=="quality":val.text="‹   "+local(["Low","Medium","High"],["Низкое","Среднее","Высокое"])[quality]+"   ›"
		if key=="fullscreen":val.text="‹   "+(local("Fullscreen","Полный экран") if fullscreen else local("Windowed","Оконный"))+"   ›"

func draw_line(n,reveal,selection):
	var choosing=reveal>=n.text.length() and n.choices.size()>0
	dial.position.y=419 if choosing else 519
	dial.size.y=251 if choosing else 151
	speaker.text=t(n.who).to_upper()
	say.text=n.text
	say.visible_characters=reveal
	advance.text=t("select") if choosing else ""
	for i in 2:
		var l=choices[i]
		l.visible=choosing and i<n.choices.size()
		if l.visible:
			l.text=("■   " if i==selection else "     ")+str(i+1)+"   "+n.choices[i].text
			l.add_theme_color_override("font_color",GOLD if i==selection else DIM)

func apply_window():
	if not test_mode:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func toggle_fullscreen():
	fullscreen=not fullscreen
	apply_window()
	save_options()
	menu_update()
