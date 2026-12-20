extends Node
const Sim = preload("res://core/sim.gd")
const Saves = preload("res://core/saves.gd")
const City = preload("res://core/city.gd")
const World = preload("res://art/world.gd")
const Touch = preload("res://ui/touch.gd")
const Radar = preload("res://ui/radar.gd")
const Board = preload("res://ui/board.gd")
const GOLD = Color("e2bd7c")
const PAPER = Color("efe6d3")
const INK = Color("0d181eef")
var sim = Sim.new()
var world = World.new()
var layer = CanvasLayer.new()
var screen
var page
var back
var radar
var action
var time_label
var root_size
var config = ConfigFile.new()
var lang = 0
var timer = 0.
var autosave = 0.
var playing = false
var board
var saved_ok = true
var busy = false
var audio=preload("res://art/audio.gd").new()
func t(value):
	var parts = str(value).split("|")
	return parts[mini(lang,parts.size()-1)]
func _ready():
	config.load("user://options.ini")
	lang = config.get_value("game","language",0)
	add_child(audio)
	add_child(world)
	add_child(layer)
	world.setup(sim)
	apply_quality()
	get_viewport().size_changed.connect(resized)
	main_menu()
func resized():
	if not is_inside_tree() or not screen: return
	if playing: pause_menu()
	else: main_menu()
func apply_quality():
	audio.mix(config)
	world.quality=config.get_value("game","quality",1)
	Engine.max_fps=config.get_value("game","fps",30)
	get_viewport().scaling_3d_scale=[.59,.75,.9,1.][world.quality]
	world.mood=-1
	if world.sector: world.refresh()
func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and playing: save()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if back.is_valid(): back.call()
		elif playing: pause_menu()
		else: quit_game()
func _process(dt):
	if not world.sector: return
	world.step(minf(dt,.085))
	audio.step_world(world,dt)
	if world.paused:
		if playing and world.hero.action>0: world.hero.animate(dt,0,true)
		return
	timer+=dt
	autosave+=dt
	if timer>=3:
		timer-=3
		sim.advance(1)
		world.refresh()
	if autosave>=28: save()
	var found = world.nearby
	action.visible=not found.is_empty()
	if action.visible:
		action.text=spot_name(found)
		if sim.s.skills[1] and found[1] in [1,2] and sim.s.room==sim.file()[found[1]+1]:
			action.text="◆   "+action.text
	radar.queue_redraw()
	time_label.text = "%s     %s    $%d"%[City.sign_at(sim.s.room) if sim.s.room>=0 else City.DIST[sim.s.district],clock_text(sim.s.time),sim.s.cash]
func clock_text(minutes):
	return "%02d.%02d   %02d:%02d"%[(16+int(minutes/1440))%30+1,11+int((16+minutes/1440)/30),int(minutes/60)%24,int(minutes)%60]
func spot_name(found):
	match found[1]:
		0: return t("Выйти|Leave") if found[2]<0 else t("Войти|Enter")+"  •  "+City.sign_at(found[2])
		6: return sim.s.npcs[str(found[2])].name
	return t(City.KEYS[found[1]])
func save(slot=0):
	autosave=0.
	saved_ok=Saves.save(slot,sim.s)
func reset(cancel=Callable()):
	if screen:
		layer.remove_child(screen)
		screen.queue_free()
	world.paused=true
	world.motion=Vector2.ZERO
	world.running=false
	back=cancel
	screen=Control.new()
	layer.add_child(screen)
	root_size = get_viewport().get_visible_rect().size
	if OS.get_name()=="Android":
		var safe = DisplayServer.get_display_safe_area()
		var ratio = root_size/Vector2(DisplayServer.screen_get_size())
		if safe.size.x>0:
			screen.position=Vector2(safe.position)*ratio
			root_size=Vector2(safe.size)*ratio
	screen.size=root_size
	screen.modulate.a=.47
	create_tween().tween_property(screen,"modulate:a",1.,.13)
func skin(fill,border=Color.TRANSPARENT,edge=1):
	var style = StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=border
	style.set_border_width_all(edge)
	style.set_corner_radius_all(5)
	style.content_margin_left=15
	style.content_margin_right=15
	style.content_margin_top=8
	style.content_margin_bottom=8
	return style
func panel(parent,pos,extent,fill=INK,border=GOLD):
	var node=Panel.new()
	node.position=pos
	node.size=extent
	node.add_theme_stylebox_override("panel",skin(fill,border))
	parent.add_child(node)
	return node
func label(parent,value,font_size=25,col=PAPER,wrap=true):
	var node=Label.new()
	node.text=t(value)
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",col)
	if wrap: node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node
func row(parent):
	var node=HBoxContainer.new()
	node.add_theme_constant_override("separation",10)
	parent.add_child(node)
	return node
func btn(parent,value,cb,width=0,height=61):
	var b=Button.new()
	b.text=t(value)
	b.custom_minimum_size=Vector2(width,height)
	if not width: b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",23)
	b.add_theme_color_override("font_color",PAPER)
	b.add_theme_color_override("font_hover_color",GOLD)
	b.add_theme_stylebox_override("normal",skin(Color("132229ef"),Color("967749")))
	b.add_theme_stylebox_override("hover",skin(Color("2c3231"),GOLD))
	b.add_theme_stylebox_override("pressed",skin(Color("71512f"),GOLD))
	b.focus_mode=Control.FOCUS_NONE
	if cb.is_valid(): b.pressed.connect(cb)
	else: b.disabled=true
	parent.add_child(b)
	return b
func fixed(parent,value,cb,x,y,w,h=63):
	var button = btn(parent,value,cb,w,h)
	button.position=Vector2(x,y)
	return button
func overlay(title,cancel):
	reset(cancel)
	var width = minf(root_size.x-70,1120)
	var rect=panel(screen,Vector2((root_size.x-width)/2,23),Vector2(width,root_size.y-46))
	var headline=label(rect,title,33,GOLD,false)
	headline.position=Vector2(29,20)
	fixed(rect,t("Назад|Back")+"   ×",cancel,width-177,13,157,58)
	var scroll=ScrollContainer.new()
	rect.add_child(scroll)
	scroll.position=Vector2(25,88)
	scroll.size=Vector2(width-50,rect.size.y-106)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	page=VBoxContainer.new()
	page.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation",13)
	scroll.add_child(page)
func message(title,body,cancel):
	overlay(title,cancel)
	label(page,body,29)
	btn(page,"OK",cancel)
func main_menu():
	playing=false
	world.menu=true
	world.torch.visible=false
	world.rebuild()
	reset()
	var height=minf(690,root_size.y-26)
	var plate=panel(screen,Vector2(root_size.x*.058,(root_size.y-height)/2),Vector2(436,height),Color("081419ec"),Color("9b784b"))
	var title=label(plate,"CASE ZERO",68,GOLD,false)
	title.position=Vector2(33,18)
	label(plate,"N O B O D Y    I S    I N N O C E N T",17,PAPER,false).position=Vector2(49,108)
	var auto=Saves.load_slot(0)
	var options=["Продолжить|Continue","Новая игра|New game","Загрузить игру|Load game","Свободные расследования|Endless investigations","Настройки|Settings","Авторы|Credits","Выход|Quit"]
	var callbacks=[start.bind(auto,false) if auto else Callable(),confirm_new if auto else new_game,slots.bind(false),start.bind(auto,true) if auto and auto.chapter>0 else Callable(),settings,credits,quit_game]
	for i in 7: fixed(plate,options[i],callbacks[i],35,156+i*69,366,58)
	label(plate,"BLACKHAVEN     ◆     1998      /      α  1.0",16,GOLD,false).position=Vector2(53,646)
func confirm_new():
	overlay("Новая игра|New game",main_menu)
	label(page,"Автосохранение будет заменено. Ручные слоты останутся.|The autosave will be replaced. Manual slots will remain.")
	btn(page,"Начать|Begin",new_game)
func new_game(): start({},false)
func start(state,endless):
	sim=Sim.new()
	if state: sim.s=state.duplicate(true)
	sim.current()
	playing=true
	world.sim=sim
	world.menu=false
	if endless: sim.command("select","endless")
	world.rebuild()
	save()
	if not state or endless: journal()
	elif sim.s.ending and sim.s.active=="c9": finale()
	else: hud()
func quit_game():
	set_process(false)
	audio.silence()
	await get_tree().create_timer(.19).timeout
	get_tree().quit()
func credits():
	message("CASE ZERO","Nobody is innocent.\n\nДизайн, сценарий, код, процедурные модели и звук — проект CASE ZERO / Codex.\nДвижок Godot Engine • MIT.\n\nDesign, writing, code, procedural models & audio — CASE ZERO / Codex.\nGodot Engine • MIT.\n\ngodotengine.org/license",main_menu)
func hud():
	reset(pause_menu)
	world.paused=false
	world.refresh()
	var touch=Touch.new()
	touch.world=world
	screen.add_child(touch)
	touch.size=root_size
	var w=root_size.x
	var h=root_size.y
	var info=panel(screen,Vector2(21,19),Vector2(433,55))
	time_label=label(info,"",21,GOLD,false)
	time_label.position=Vector2(14,12)
	fixed(screen,"II",pause_menu,w-235,19,64)
	fixed(screen,"Карта|Map",city_map,w-383,19,136)
	fixed(screen,"Дело|Case",journal,w-527,19,134)
	fixed(screen,"Сумка|Bag",inventory,w-670,19,132)
	radar=Radar.new()
	radar.sim=sim
	radar.position=Vector2(w-161,11)
	radar.size=Vector2(148,148)
	radar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	screen.add_child(radar)
	action=fixed(screen,"",interact,w-366,h-113,329,83)
	action.visible=false
	fixed(screen,"◉",flashlight,w-110,h-206,76,71)
	fixed(screen,"±",change_zoom,w-110,h-298,76,71)
func change_zoom(): world.zoom = 2.45 if world.zoom>3 else 5.2
func flashlight(): world.torch.visible=not world.torch.visible
func pause_menu():
	overlay("Пауза|Pause",hud)
	var bar=row(page)
	btn(bar,"Сохранить|Save",slots.bind(true))
	btn(bar,"Загрузить|Load",slots.bind(false))
	btn(page,"Настройки|Settings",settings)
	btn(page,"Агентство и заказы|Agency & contracts",agency)
	btn(page,"Доска|Board",evidence_board)
	btn(page,"Главное меню|Main menu",leave_game)
	if not saved_ok: label(page,"Ошибка записи|Save error")
func leave_game():
	save()
	if saved_ok: main_menu()
	else: message("!","Не удалось сохранить|Could not save",pause_menu)
func slots(writing):
	overlay("Сохранения|Save slots",pause_menu if playing else main_menu)
	for i in range(1 if writing else 0,4):
		var data=Saves.load_slot(i)
		var name=t("Авто|Auto") if i==0 else str(i)
		name+="   /   "+("%s    %s    %s"%[data.saved,Sim.Story.FILES[data.chapter][0],clock_text(data.time)] if data else "—")
		btn(page,name,manual.bind(i) if writing else (start.bind(data,false) if data else Callable()))
func manual(i):
	save(i)
	message("CASE ZERO","Сохранено|Saved" if saved_ok else "Ошибка|Error",pause_menu)
func option(key,value):
	config.set_value("game",key,value)
	config.save("user://options.ini")
	lang=config.get_value("game","language",0)
	apply_quality()
	settings()
func settings():
	overlay("Настройки|Settings",pause_menu if playing else main_menu)
	var bar=row(page)
	btn(bar,"Русский",option.bind("language",0))
	btn(bar,"English",option.bind("language",1))
	label(page,"Графика • разрешение, дальность, тени и осадки|Graphics • resolution, distance, shadows & precipitation")
	bar=row(page)
	for i in 4: btn(bar,("◆  " if world.quality==i else "")+["Low","Medium","High","Ultra"][i],option.bind("quality",i))
	bar=row(page)
	for n in [30,60]: btn(bar,("◆  " if Engine.max_fps==n else "")+str(n)+" FPS",option.bind("fps",n))
	label(page,"Ходьба — слева, бег — тяните дальше. Справа вращайте камеру, двумя пальцами меняйте масштаб. ◉ — фонарь. Свободные дела открываются после пролога.|Walk on left, extend to run. Drag right for camera, pinch to zoom. ◉ toggles flashlight. Finish prologue to unlock endless cases.")
	for key in ["master","music","weather","effects"]:
		var strip=row(page)
		var heading=label(strip,{"master":"Общая|Master","music":"Музыка|Music","weather":"Окружение|Ambience","effects":"Эффекты|Effects"}[key],21,GOLD,false)
		heading.custom_minimum_size.x=197
		var slider=HSlider.new()
		slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size.y=50
		slider.max_value=1
		slider.step=.01
		slider.value=audio.gain[key]
		slider.value_changed.connect(volume.bind(key))
		strip.add_child(slider)
func volume(value,key):
	config.set_value("game",key,value)
	config.save("user://options.ini")
	audio.mix(config)
func city_map(index=-1):
	if index<0: index=int(sim.s.district)
	overlay("BLACKHAVEN   /   "+City.DIST[index],hud)
	var bar=row(page)
	for i in 6: btn(bar,City.DIST[i],city_map.bind(i))
	label(page,"Автобус  •  15 мин до входа. На улице можно идти пешком. ◆ Адрес из дела.|Bus  •  15 min to entrance. Walk between stops. ◆ Case address.",22)
	var f=sim.file()
	for i in 5:
		bar=row(page)
		for j in 2:
			var id=index*14+i*2+j
			btn(bar,("◆  " if id in [f[2],f[3]] else "")+City.sign_at(id),travel.bind(id))
func travel(id):
	sim.command("travel",id)
	world.rebuild()
	hud()
func interact():
	var spot=world.nearby
	if spot.is_empty(): return
	world.hero.action=.78
	match spot[1]:
		0:
			audio.sound("door")
			sim.command("door",spot[2])
			world.rebuild()
			hud()
		1,2:
			if sim.command("inspect",spot[1]):
				var id="A" if spot[1]==1 else "B"
				message(spot_name(spot),sim.current().clues[id].text,hud)
				btn(page,"Журнал дела|Case notes",journal)
				save()
			elif spot[1]==1 and sim.s.room in [33,49]: laboratory()
			elif spot[1]==1 and sim.s.room==0: agency()
			else:
				var p=City.resident((int(sim.s.room)*7+15)%120)
				message(spot_name(spot),t("Квитанция на имя |Receipt issued to ")+p.name+" • $"+str(int(p.balance/5))+t(". К делу не относится.|. Unrelated to the case."),hud)
		3:
			overlay("Телефон|Phone",hud)
			btn(page,"Заказы|Commissions",agency)
			btn(page,"Справочная|Directory",dossier)
			btn(page,"Ждать час|Wait an hour",wait_hour)
		4:
			sim.command("light")
			world.refresh()
		5:
			if sim.s.room==0: slots(true)
			elif sim.s.active.begins_with("c") and sim.s.chapter and sim.s.room==sim.file()[3]: vault()
			else:
				var name=City.sign_at(sim.s.room)
				message(name,t("Закрытая ячейка. Владельцы хранят здесь копии договоров.|Locked box. Owners keep contract copies here."),hud)
		6: dialogue(spot[2],"talk")
func vault():
	var c=sim.current()
	if c.clues.has("V"):
		message("V   /   "+City.sign_at(sim.s.room),c.clues.V.text,hud)
		return
	if not c.clues.has("B"):
		message("V","В шкафу должна быть бирка от сейфа.|Check the cabinet for a safe tag.",hud)
		return
	overlay(City.sign_at(sim.s.room),hud)
	label(page,Sim.Story.VAULTS[sim.s.chapter][0],28,GOLD)
	if not sim.s.skills[6] and not sim.s.flags.get("gloves",false) and sim.weather()!=3:
		label(page,"Риск для репутации −1. Помогут перчатки, скрытность или гроза.|Reputation risk −1. Gloves, stealth or a storm can cover you.",21)
	if sim.s.chapter==1:
		btn(page,"Ключ №7|Key 7",unlock.bind(7))
	else:
		var code=LineEdit.new()
		code.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER
		code.placeholder_text="0000"
		code.max_length=4
		code.custom_minimum_size.y=60
		code.add_theme_font_size_override("font_size",28)
		page.add_child(code)
		btn(page,"Проверить код|Try code",func(): unlock(code.text.to_int()))
		for entry in c.clues.values(): label(page,entry.text,22)
func unlock(code):
	if sim.command("vault",code): vault()
	else: message("×","Неверно. Потеряно 10 минут.|Wrong. Ten minutes lost.",vault)
func wait_hour():
	sim.command("wait",60)
	hud()
func journal():
	var f=sim.file()
	var c=sim.current()
	overlay("№ "+sim.s.active.to_upper()+"    /    "+t(f[0]),hud)
	var bar=row(page)
	btn(bar,"Доска|Board",evidence_board)
	btn(bar,"Карта|Map",city_map)
	btn(bar,"Досье|Profiles",dossier)
	btn(bar,"Агентство|Agency",agency)
	btn(bar,"Экспертиза|Lab",laboratory)
	label(page,f[1],25)
	for i in 2:
		var key=["A","B"][i]
		var tip=t(["Стол|Desk","Шкаф|Cabinet"][i])
		var target=f[i+2]
		btn(page,("✓  " if c.clues.has(key) else "◇  ")+tip+"    /    "+City.address(target),locate.bind(target))
	if f[4]>=0:
		var p=sim.s.npcs[str(f[4])]
		btn(page,("✓  " if c.clues.has("W") else "◇  ")+p.name+"    /    "+City.address(p.work),locate.bind(p.work))
		if not c.clues.has("W"): label(page,"Свидетель даст показания при предъявлении материала или под давлением.|Show a record or apply pressure to get a statement.",21,GOLD)
	if sim.s.active.begins_with("c") and sim.s.chapter and c.clues.has("B") and not c.clues.has("V"):
		btn(page,t("Сейф • дополнительно|Safe • optional")+"   /   "+City.sign_at(f[3]),locate.bind(f[3]))
	if sim.s.active=="c5": btn(page,"Потоки средств|Cash flow",cashflow)
	if sim.s.skills[0] and c.clues.has("A") and c.clues.has("B"): btn(page,"Сопоставить источники|Compare sources",compare)
	if sim.can_close(): btn(page,"Сформулировать версию|Submit theory",verdict)
	if sim.s.ending and sim.s.active=="c9": btn(page,sim.s.ending,finale)
	for key in c.clues:
		var item=c.clues[key]
		label(page,clock_text(item.time)+"   /   "+item.source+"    •    "+(t("Показания|Testimony") if not item.confidence else t("Материал|Record")),20,GOLD)
		label(page,item.text)
func cashflow():
	overlay("BLACKWOOD   /   BW-4",journal)
	var c=sim.current()
	var amounts=sim.totals()
	label(page,"Акт подтверждает передачу квартир. Выписка показывает, сколько банк списал с заказчика. Сравните эти суммы.|The receipt proves flats delivered. The bank shows what the buyer paid. Compare the two figures.")
	var titles=["Баланс до|Opening","Blackwood → North Trust","Баланс после|Closing","Жильё • 4 × $8 000|Flats • 4 × $8,000","Trust → Marsh 60%","Trust → Blackwood 40%"]
	for i in 6:
		var line=row(page)
		var known=c.clues.has(["B","B","B","A","V","V"][i])
		var heading=label(line,titles[i],23)
		heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label(line,"$%d"%amounts[i] if known else "—",24,GOLD,false)
	if c.clues.has("A") and c.clues.has("B"): btn(page,"Сопоставить|Compare",compare)
func compare():
	overlay("A   /   B",journal)
	var pair=row(page)
	for key in ["A","B"]:
		var item=sim.current().clues[key]
		var col=label(pair,item.source+"\n\n"+t(item.text),25)
		col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	btn(page,"Записать вывод|Note a deduction",make_card)
func locate(id):
	if sim.s.room==id: hud()
	else: travel(id)
func verdict():
	var f=sim.file()
	overlay(f[0],journal)
	label(page,f[10],30,GOLD)
	if sim.s.active=="c9":
		label(page,"Суду важны экспертизы. У признания есть цена. Без доверия свидетелей пресса может отказаться от материала.|Courts weigh lab reports. Confessing has a cost. The press needs witnesses who trust you.")
	for i in f[11].size(): btn(page,f[11][i],submit.bind(i))
	for item in sim.current().clues.values(): label(page,item.text,22)
func submit(i):
	var old=sim.s.cash
	if not sim.command("answer",i): return
	save()
	world.refresh()
	if sim.s.ending and sim.s.active=="c9": finale()
	else:
		message(t("Дело передано|Filed")+"   /   +$"+str(int(sim.s.cash-old)),t("Репутация|Reputation")+"   "+str(sim.s.rep)+"\n\n"+t(sim.file()[0])+"\n"+t(sim.file()[1]),journal)
func finale():
	message(sim.s.ending,Sim.Story.EPILOGUE[sim.s.ending],hud)
	btn(page,"Свободные расследования|Endless investigations",select_case.bind("endless"))
	btn(page,"Главное меню|Main menu",leave_game)
func laboratory():
	var c=sim.current()
	overlay("LAB   /   Bennett  +  Brooks",journal)
	if c.analysed: label(page,c.clues.L.text)
	elif not c.clues.has("A"): label(page,"Нужен материал со стола.|Collect the desk record first.")
	elif sim.s.room in [33,49] or 8 in sim.s.items:
		btn(page,t("Проверить|Analyse")+"    /   "+str(15 if sim.s.skills[4] else 45)+t(" мин| min"),analyse)
	else:
		label(page,"Экспертизы добровольны. Соберите заключения для суда. В лаборатории откройте этот раздел ещё раз.|Optional lab reports strengthen your court case. Reopen this panel inside the lab.")
		for id in [33,49]: btn(page,City.address(id),locate.bind(id))
func analyse():
	sim.command("analyse")
	laboratory()
func dossier():
	overlay("Досье|Profiles",journal)
	var bar
	for id in 9:
		if id%3==0: bar=row(page)
		btn(bar,City.NAMES[id],profile.bind(id))
	label(page,"Daniel Ward   /   35   •   Blackhaven Chronicle",25,GOLD)
	label(page,"Журналист. Последний материал о жилищных кредитах не вышел в печать.|Reporter. His last housing loan story never ran.")
func profile(id):
	var p=sim.s.npcs[str(id)]
	message(p.name,"%d   /   %s\n%s\n%s   %d"%[p.age,t(City.JOBS[p.job]),City.address(p.work),t("Доверие|Trust"),p.trust],dossier)
	label(page,City.BIOS[id])
	if id==sim.witness(): btn(page,City.address(p.work),locate.bind(p.work))
func dialogue(id,op):
	if not sim.command(op,id): return hud()
	var p=sim.s.npcs[str(id)]
	var f=sim.file()
	var special=id==sim.witness()
	var reply=t(f[7]) if special else t("Я здесь по делам. Моя работа — |Just passing through. My job is at ")+City.sign_at(p.work)+"."
	if op!="talk": reply=t(f[8]) if special else t("Первый раз слышу об этом.|First I have heard of that.")
	if op=="pressure": reply=t("Поосторожнее, Коул. |Easy, Cole. ")+reply
	overlay(p.name+"   /   "+t(City.JOBS[p.job]),hud)
	label(page,reply,28)
	if special and p.trust<0: label(page,"После нашего прошлого разговора я вам не доверяю.|After our last conversation I do not trust you.",22,GOLD)
	if sim.s.skills[2]: label(page,t("Доверие|Trust")+"   %d   /   "%p.trust+t(["Сдержан|Reserved","Открыт|Open","Тревожен|Anxious"][p.temper]),21,GOLD)
	var bar=row(page)
	btn(bar,"Алиби|Alibi",alibi.bind(id))
	btn(bar,"Давление|Pressure",dialogue.bind(id,"pressure"))
	if sim.s.skills[3]: btn(bar,"Убедить|Persuade",dialogue.bind(id,"persuade"))
	if 1 in sim.s.items: btn(bar,"Записать|Record",record_voice.bind(p.name,reply))
	for key in ["A","B"]:
		if key in sim.current().clues:
			var item=sim.current().clues[key]
			btn(page,t("Предъявить|Present")+"    /    "+item.source+"  "+key,present_record.bind(id,key))
			label(page,item.text,21)
	btn(page,"Журнал|Notes",journal)
func present_record(id,key):
	if not sim.accepts(id,key):
		message(City.NAMES[id],"Этого мало. Найдите второй документ и покажите мне его.|Not enough. Find the other document and show me.",dialogue.bind(id,"talk"))
	else: dialogue(id,"present")
func record_voice(who,reply):
	sim.command("note",[who,reply])
	evidence_board()
func alibi(id):
	var p=sim.s.npcs[str(id)]
	var msg=t("Обычно в это время меня можно найти здесь — |At this hour I am usually at ")+City.address(City.destination(p,sim.s.time,sim.weather() in [1,3,4]))
	if id==sim.witness():
		msg=t(["В вечер гибели я была в редакции.|At the paper on the night of his death.","На дежурстве. Проверь журнал.|On duty. Check the log.","Я ужинал в клубе.|I dined at the club.","Вскрытие началось после десяти.|Autopsy started after ten.","Я работал до закрытия.|I worked till closing.","Совет заседал до девяти.|Council met until nine.","Я давно на пенсии.|Retired for years.","В мастерской, проявлял снимки.|Developing prints in the shop.","Я приехал после удара.|I arrived after the blow."][id]) if not sim.s.active.begins_with("e") else t("Я был с одним из них. Покажите пропуска.|I was with one of them. Show me the passes.")
	message(p.name,msg,dialogue.bind(id,"talk"))
func evidence_board():
	reset(journal)
	var bar=row(screen)
	bar.position=Vector2(18,12)
	bar.size.x=root_size.x-36
	board=Board.new()
	board.sim=sim
	board.localize=t
	board.position=Vector2(14,86)
	board.size=root_size-Vector2(28,99)
	board.open_card.connect(show_card)
	screen.add_child(board)
	btn(bar,"‹  Дело|‹  Case",journal)
	btn(bar,"＋",board.zoom.bind(.16),72)
	btn(bar,"−",board.zoom.bind(-.16),72)
	var link=btn(bar,"Нить|Thread",Callable())
	link.disabled=false
	link.pressed.connect(func():
		board.linking=not board.linking
		board.selected=-1
		link.text=t("◆ Связать|◆ Connect" if board.linking else "Нить|Thread")
		board.queue_redraw())
	btn(bar,"+ Карточка|+ Card",make_card)
	btn(bar,"Архив|Archive",case_archive)
func case_archive():
	overlay("Архив|Archive",evidence_board)
	for id in sim.s.cases:
		btn(page,id.to_upper()+"    /    "+t(sim.file(id)[0]),read_case.bind(id))
func read_case(id):
	var original=sim.s.active
	sim.s.active=id
	evidence_board()
	var local_board=board
	sim.s.active=original
	local_board.open_card.disconnect(show_card)
	local_board.open_card.connect(func(card): message(card.title,card.body,read_case.bind(id)))
	local_board.mouse_filter=Control.MOUSE_FILTER_STOP
	var bar=screen.get_child(0)
	for child in bar.get_children().slice(3,5): child.hide()
func show_card(card):
	if card.body.begins_with("user://photo_") and FileAccess.file_exists(card.body):
		overlay(card.title,evidence_board)
		var photo=TextureRect.new()
		photo.texture=ImageTexture.create_from_image(Image.load_from_file(card.body))
		photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		page.add_child(photo)
	else: message(card.title,card.body,evidence_board)
func make_card():
	overlay("Новая карточка|New card",evidence_board)
	var input=LineEdit.new()
	input.add_theme_font_size_override("font_size",27)
	input.placeholder_text=t("Текст заметки|Note text")
	input.custom_minimum_size.y=64
	page.add_child(input)
	var bar
	var categories=["Подозреваемый|Suspect","Свидетель|Witness","Улика|Evidence","Место|Location","Хронология|Timeline","Версия|Theory","Противоречие|Contradiction"]
	for i in categories.size():
		if i%3==0: bar=row(page)
		btn(bar,categories[i],note.bind(categories[i],input))
func note(category,input):
	if not input.text.strip_edges(): return
	sim.command("note",[category,input.text.replace("|","/")])
	evidence_board()
func agency():
	overlay("Cole   /   $%d    ◆   %d"%[sim.s.cash,sim.s.rep],hud)
	var bar=row(page)
	btn(bar,"Счета|Accounts",accounts)
	btn(bar,"Магазин|Shop",shop)
	btn(bar,"Навыки|Skills",skills)
	if not sim.s.chapter:
		label(page,"Заказы откроются после пролога.|Jobs unlock after the prologue.")
		return
	if not sim.s.ending: btn(page,Sim.Story.FILES[sim.s.chapter][0],select_case.bind("c"+str(int(sim.s.chapter))))
	btn(page,"Свободные расследования|Endless investigations",select_case.bind("endless"))
	for i in Sim.Jobs.JOBS.size():
		var id="s"+str(i)
		if not sim.s.cases.has(id) or sim.s.cases[id].answer<0: btn(page,Sim.Jobs.JOBS[i][0],select_case.bind(id))
func select_case(id):
	if sim.command("select",id):
		world.refresh()
		journal()
func accounts():
	overlay("$%d   /   COLE"%sim.s.cash,agency)
	label(page,"Аренда до $25 в полночь. Гонорар до $115 за вывод.|Rent up to $25 at midnight. Fee up to $115 per finding.")
	for entry in sim.s.ledger: label(page,clock_text(entry[0])+"    $%d    "%entry[1]+t(entry[2]),22)
func shop():
	overlay("West End   /   $%d"%sim.s.cash,agency)
	for i in Sim.PRICES.size():
		if Sim.PRICES[i] and not i in sim.s.items: btn(page,t(Sim.ITEMS[i])+"    $"+str(Sim.PRICES[i]),buy.bind(i) if sim.s.cash>=Sim.PRICES[i] else Callable())
func buy(i):
	sim.command("buy",i)
	shop()
func skills():
	overlay(t("Навыки|Skills")+"   /   "+str(int(sim.s.points)),agency)
	label(page,"Навыки по порядку открывают сравнение источников, метки находок, чтение эмоций, убеждение, быструю экспертизу, мягкое давление и бесследное вскрытие.|In order: compare records, mark finds, read moods, persuade, faster lab, gentler pressure, discreet safe access.",21)
	for i in 7: btn(page,("◆ " if sim.s.skills[i] else "+ ")+t(Sim.SKILLS[i]),upgrade.bind(i) if sim.s.points and not sim.s.skills[i] else Callable())
func upgrade(i):
	sim.command("skill",i)
	skills()
func inventory():
	overlay("Adrian Cole    /    38",hud)
	var bar=row(page)
	btn(bar,"Магазин|Shop",shop)
	btn(bar,"Навыки|Skills",skills)
	btn(bar,"Агентство|Agency",agency)
	var actions=[photograph,recorder_info,evidence_board,light_item,magnify,gloves,journal,city_map,laboratory,key_info,wait_hour]
	for id in sim.s.items: btn(page,Sim.ITEMS[id],actions[id])
func recorder_info(): message(Sim.ITEMS[1],"Запись доступна во время беседы.|Record during conversations.",inventory)
func light_item():
	flashlight()
	hud()
func magnify():
	world.zoom=1.81
	hud()
func gloves():
	sim.s.flags.gloves=not sim.s.flags.get("gloves",false)
	message(Sim.ITEMS[5],"Надеты|On" if sim.s.flags.gloves else "Сняты|Off",inventory)
func key_info(): message(Sim.ITEMS[9],"На латунной головке якорь.|An anchor on brass.",inventory)
func photograph():
	audio.sound("shutter")
	hud()
	screen.visible=false
	world.paused=true
	await RenderingServer.frame_post_draw
	var image=get_viewport().get_texture().get_image()
	image.resize(512,int(512*image.get_height()/image.get_width()))
	var path="user://photo_"+str(Time.get_ticks_usec())+"_"+str(Time.get_unix_time_from_system())+".jpg"
	if image.save_jpg(path)==OK:
		sim.command("note",["PHOTO  "+clock_text(sim.s.time),path])
	screen.visible=true
	evidence_board()
