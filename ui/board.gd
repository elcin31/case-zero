extends Control
signal open_card(card)
var sim
var selected = -1
var grabbed = -1
var origin
var dragging = false
var linking = false
var state
var localize
func _ready():
	clip_contents=true
	state=sim.current()
func zoom(delta):
	var z = clampf(state.zoom+delta,.4,1.65)
	var p = Vector2(state.offset[0],state.offset[1])
	p = size/2-(size/2-p)*z/state.zoom
	state.offset=[p.x,p.y]
	state.zoom=z
	queue_redraw()
func corner(i):
	var card = state.cards[i]
	return Vector2(card.x,card.y)
func _gui_input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			origin=e.position
			dragging=true
			grabbed=-1
			for i in range(state.cards.size()-1,-1,-1):
				if Rect2(corner(i),Vector2(214,129)).has_point((origin-Vector2(state.offset[0],state.offset[1]))/state.zoom):
					grabbed=i
					break
		elif dragging:
			dragging=false
			if origin.distance_to(e.position)<9 and grabbed>=0:
				if not linking: open_card.emit(state.cards[grabbed])
				elif selected<0: selected=grabbed
				else:
					sim.command("link",[selected,grabbed])
					selected=-1
			grabbed=-1
			queue_redraw()
	elif e is InputEventMouseMotion and dragging:
		if grabbed>=0:
			state.cards[grabbed].x+=e.relative.x/state.zoom
			state.cards[grabbed].y+=e.relative.y/state.zoom
		else:
			state.offset[0]+=e.relative.x
			state.offset[1]+=e.relative.y
		queue_redraw()
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("392f25"))
	draw_set_transform(Vector2(state.offset[0],state.offset[1]),0,Vector2.ONE*state.zoom)
	for x in range(-3200,3200,80): draw_line(Vector2(x,-2500),Vector2(x,2500),Color("43372b"),2)
	for pair in state.links:
		draw_line(corner(pair[0])+Vector2(107,8),corner(pair[1])+Vector2(107,8),Color("cd4c40"),5,true)
	for i in state.cards.size():
		var card=state.cards[i]
		var p=corner(i)
		draw_rect(Rect2(p,Vector2(214,129)),Color("ffdc87" if i==selected else "dbcbac"))
		draw_circle(p+Vector2(107,8),5,Color("882728"))
		draw_string(ThemeDB.fallback_font,p+Vector2(10,35),localize.call(card.title),HORIZONTAL_ALIGNMENT_LEFT,195,18,Color("793729"))
		draw_multiline_string(ThemeDB.fallback_font,p+Vector2(10,62),localize.call(card.body),HORIZONTAL_ALIGNMENT_LEFT,193,16,3,Color("22201b"),TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE)
