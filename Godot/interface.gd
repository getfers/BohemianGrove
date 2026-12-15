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
var menu_items=[]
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
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

func make_ui():
	if not test_mode:
		settings.load("user://settings.cfg")
		lang=settings.get_value("play","language","ru" if OS.get_locale_language()=="ru" else "en")
		level=settings.get_value("play","tape",.72)
		volume=settings.get_value("play","volume",.77)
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
	sub_back=rect(film,126,562,1028,86,BLACK)
	subtitle=txt(sub_back,24,5,980,76,23,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	dial=rect(hud,174,419,932,251,BLACK)
	rect(dial,0,0,4,43,GOLD)
	speaker=txt(dial,26,10,510,29,17,GOLD)
	say=txt(dial,26,39,880,87,23)
	advance=txt(dial,545,9,359,30,16,DIM,HORIZONTAL_ALIGNMENT_RIGHT)
	for j in 2:choices.append(txt(dial,25,132+54*j,882,52,19))
	black_card=rect(hud,0,0,1280,720,Color.BLACK)
	card_label=txt(black_card,86,267,1108,186,32,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	menu_canvas=rect(hud,0,0,1280,720,Color(0,0,0,.22))
	menu_background=rect(menu_canvas,57,39,637,642,BLACK)
	rect(menu_background,0,0,6,91,GOLD)
	menu_info=txt(menu_background,38,24,571,33,17,GOLD)
	title_label=txt(menu_background,34,59,588,91,60)
	for j in 7:
		var line=rect(menu_background,34,158+j*49,563,44,Color.TRANSPARENT)
		menu_rows.append(txt(line,12,0,536,44,21))
	menu_tip=txt(menu_background,38,508,563,116,16,DIM)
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

func menu_update():
	title_label.text=t("pause" if user_pause else "title")
	menu_info.text=t("place")
	menu_items=["resume" if user_pause else "start","language","noise","volume","fullscreen","menu" if user_pause else "credits","quit"]
	menu_tip.text=t("controls")+"\n"+local("Space • Continue     1 / 2 • Answer     F11 • Fullscreen","Пробел • Далее     1 / 2 • Ответ     F11 • Полный экран")+"\n"+t("fiction")
	var names={"language":local("Language","Язык")+"      ‹  "+("Русский" if lang=="ru" else "English")+"  ›",
		"noise":t("vhs")+"      ‹  "+str(roundi(level*100))+"%  ›","volume":local("Volume","Громкость")+"      ‹  "+str(roundi(volume*100))+"%  ›",
		"fullscreen":local("Toggle fullscreen","На весь экран / В окно"),"credits":local("Credits & licenses","Авторы и лицензии")}
	for j in 7:
		var l=menu_rows[j]
		var on=menu_index==j
		l.text=("›   " if on else "    ")+names.get(menu_items[j],t(menu_items[j]))
		l.get_parent().color=Color(.88,.61,.36,.15) if on else Color.TRANSPARENT
		l.add_theme_color_override("font_color",GOLD if on else IVORY)

func draw_line(n,reveal,selection):
	var choosing=reveal>=n.text.length() and n.choices.size()>0
	dial.position.y=419 if choosing else 519
	dial.size.y=251 if choosing else 151
	speaker.text=t(n.who).to_upper()
	say.text=n.text
	say.visible_characters=reveal
	advance.text=t("select" if choosing else "advance")
	for i in 2:
		var l=choices[i]
		l.visible=choosing and i<n.choices.size()
		if l.visible:
			l.text=("■   " if i==selection else "     ")+str(i+1)+"   "+n.choices[i].text
			l.add_theme_color_override("font_color",GOLD if i==selection else DIM)

func toggle_fullscreen():
	if test_mode:return
	var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
