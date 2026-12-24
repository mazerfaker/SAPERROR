extends Control
const SceneLayout=preload("res://scripts/ui/scene_layout.gd")
const CellPalette=preload("res://scripts/ui/cell_palette.gd")
const NewUIAssets=preload("res://scripts/ui/new_ui_assets.gd")
const Access=preload("res://scripts/ui/accessibility.gd")
var high_contrast: bool=false
var colorblind_mode: bool=false
var large_symbols: bool=false
var text_scale: float=1.0
var previous_button: Button
var skip_button: Button
var invalid_action: bool=false
const Board = preload("res://scripts/board/state.gd")
const Rules = preload("res://scripts/board/rules.gd")
const Tools = preload("res://scripts/board/onboarding_tools.gd")
const Economy = preload("res://scripts/run/economy.gd")
const Phantom = preload("res://scripts/board/phantom.gd")
var phantom := Phantom.new()
var practice := Economy.new()
var practice_label: Label
var practice_buttons: Dictionary={}
var prior: Dictionary = {}
var tool_button: Button
signal completed(step: int)
signal back
signal ui_clicked
signal cell_clicked
var start_at: int = 0
var step: int = 0
var phase: int = 0
var solved: bool = false
var board: Board
var body: Control
var tiles: Array[Button] = []
var hint: Label
var next_button: Button
func _ready() -> void:
	step = clampi(start_at,0,8)
	_build()
func _label(value: String, p: Vector2, extent: Vector2, font_size: int, slot: String="") -> Label:
	var original:=Rect2(p,extent)
	var authored: Rect2=SceneLayout.rect(slot,original)
	p=authored.position
	extent=authored.size
	font_size=SceneLayout.font_size(slot,original,font_size)
	var l := Label.new()
	SceneLayout.decorate(l,slot,original)
	l.text = value
	l.position = p
	l.size = extent
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),value,font_size,text_scale,extent,true))
	body.add_child(l)
	return l
func _button(value: String, p: Vector2, extent: Vector2, action: Callable, slot: String="") -> Button:
	var original:=Rect2(p,extent)
	var authored: Rect2=SceneLayout.rect(slot,original)
	p=authored.position
	extent=authored.size
	var b := Button.new()
	SceneLayout.decorate(b,slot,original)
	b.text = value
	b.position = p
	b.size = extent
	b.pressed.connect(func(): ui_clicked.emit(); action.call())
	b.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),value,SceneLayout.font_size(slot,original,26),text_scale,extent-Vector2(20,12),false))
	body.add_child(b)
	return b
func _build() -> void:
	if is_instance_valid(body):
		remove_child(body)
		body.queue_free()
	body = Control.new()
	body.size = size
	add_child(body)
	phase = 0
	solved = false
	invalid_action=false
	practice_label=null
	practice_buttons.clear()
	phantom = Phantom.new()
	var mask := PackedByteArray()
	mask.resize(16)
	mask[0] = 1
	mask[3] = 1
	mask[15] = 1
	board = Board.new(4,4,mask,3)
	if step>=1 and step<=4: board.reveal(1)
	prior.clear()
	if step==5:
		board.reveal(1)
		prior = Tools.capture(board)
	if step==6:
		mask.fill(0)
		mask[0]=1
		mask[1]=1
		mask[4]=1
		board = Board.new(4,4,mask,3)
		board.reveal(5)
	if step==8:
		board.reveal(1)
		phantom.trigger(board,1)
	if step == 3:
		# Clue #2 has five neighbors; all except #1 are visibly safe.
		for neighbor in [2,4,5,6]: board.reveal(neighbor)
	if step == 4:
		board.reveal(4)
		board.flag(0)
	var title:=_label(tr("TUT_TITLE_"+str(step))+"  //  %d / 9" % (step+1), Vector2(44,42), Vector2(1170,90), 28, "tutorial/title")
	title.add_theme_color_override("font_color",Access.readable(Color("729b79"),high_contrast))
	hint = _label("", Vector2(530,180), Vector2(680,236), 28, "tutorial/hint")
	tool_button = null
	if step in [6,8]:
		tool_button = _button(tr("RULE_NORMAL") if step==6 else tr("VIS_JOURNAL"), Vector2(530,426), Vector2(680,64), _lesson_tool, "tutorial/tool_button")
	if step==7:
		practice.reset(1)
		practice.choice_mode=true
		practice.begin_sector(2)
		# Keep the lesson independent of random reward rarity.
		practice.reward_choices.assign(["ASSISTANT","SECOND_LIFE","STABILIZER"])
		for i in range(practice.reward_choices.size()):
			var id: String=practice.reward_choices[i]
			var b:=_button(tr("MOD_"+id), Vector2(44,175+i*100), Vector2(396,80), _choose_practice.bind(id), "tutorial/b")
			practice_buttons[id]=b
			if id=="ASSISTANT": tool_button=b
		practice_label = _label("", Vector2(44,484), Vector2(396,110), 28, "tutorial/practice_label")
	var grid := GridContainer.new()
	grid.columns = 4
	var field: Rect2=SceneLayout.rect("tutorial/LessonBoard",Rect2(44,175,396,396))
	grid.position=field.position
	var cell_extent: float=maxf(12.0,floorf((minf(field.size.x,field.size.y)-12.0)/4.0))
	grid.name="LessonBoard"
	grid.add_theme_constant_override("h_separation",4)
	grid.add_theme_constant_override("v_separation",4)
	body.add_child(grid)
	tiles.clear()
	var focus: StyleBoxFlat=Access.focus_style(high_contrast)
	for i in range(0 if step==7 else 16):
		var b := Button.new()
		b.custom_minimum_size = Vector2.ONE*cell_extent
		b.add_theme_font_size_override("font_size",maxi(14,int(cell_extent*(0.76 if large_symbols else 0.62))))
		b.add_theme_stylebox_override("focus",focus)
		b.pressed.connect(_action.bind(i,"reveal"))
		b.gui_input.connect(_cell_input.bind(i))
		grid.add_child(b)
		tiles.append(b)
	previous_button = _button(tr("TUT_PREVIOUS"), Vector2(530,510), Vector2(220,60), _previous, "tutorial/previous_button")
	previous_button.name="LessonPrevious"
	previous_button.disabled=step==0
	var repeat:=_button(tr("TUT_REPEAT"), Vector2(760,510), Vector2(220,60), _build, "tutorial/repeat")
	repeat.name="LessonRepeat"
	skip_button = _button(tr("TUT_SKIP"), Vector2(990,510), Vector2(220,60), _next, "tutorial/skip_button")
	skip_button.name="LessonSkip"
	next_button = _button(tr("TUT_FINISH" if step==8 else "TUT_NEXT"), Vector2(970,630), Vector2(250,64), _next, "tutorial/next_button")
	next_button.name="LessonNext"
	var menu:=_button(tr("VIS_BACK"), Vector2(44,630), Vector2(250,60), func(): back.emit(), "tutorial/menu")
	for nav in [menu,next_button]:
		var style:=StyleBoxFlat.new()
		style.bg_color=Color("26563f")
		nav.add_theme_stylebox_override("normal",style)
	menu.name="LessonMenu"
	_refresh()
	Access.quiet_buttons(body)
	if step in [7,8] and is_instance_valid(tool_button): tool_button.grab_focus()
	elif not Access.focus_tiles(tiles): Access.focus_first(body)
func _cell_input(event: InputEvent, i: int) -> void:
	if Access.grid_key(event,tiles,i,4): return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			tiles[i].accept_event()
			_action(i,"flag")
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			tiles[i].accept_event()
			_action(i,"chord")
	elif event is InputEventKey and event.pressed and not event.echo:
		if Access.physical(event)==KEY_F:
			tiles[i].accept_event()
			_action(i,"flag")
		elif event.keycode == KEY_SPACE and board.cells[i] == Board.Cell.OPEN:
			tiles[i].accept_event()
			_action(i,"chord")
func _action(i: int, kind: String) -> void:
	if solved: return
	if i<0 or i>=tiles.size(): return
	var old_phase: int=phase
	var old_opened: int=board.opened
	var old_hp: int=board.hp
	var old_cells: PackedInt32Array=board.cells.duplicate()
	match step:
		0:
			if i == 1 and kind == "reveal":
				board.reveal(i)
				solved = board.cells[i] == Board.Cell.OPEN
		1:
			if i == 1 and kind == "reveal": solved = board.clue(i,Rules.Rule.CLASSIC) == 1
		2:
			if i == 0 and kind == "flag":
				board.flag(i)
				if phase == 0 and board.cells[i] == Board.Cell.FLAG: phase = 1
				elif phase == 1 and board.cells[i] == Board.Cell.CLOSED: solved = true
		3:
			if i == 0 and kind == "flag":
				board.flag(i)
				solved = board.cells[i] == Board.Cell.FLAG
		4:
			if phase == 0 and i == 4 and kind == "chord":
				var before: int = board.opened
				board.chord(i)
				if board.opened > before: phase = 1
			elif phase == 1 and i == 8 and kind == "reveal":
				var before: int = board.opened
				board.reveal(i)
				solved = board.opened > before or board.cells[i] == Board.Cell.OPEN
		5:
			if phase==0 and i==0 and kind=="reveal":
				board.reveal(i)
				if board.hp==2: phase=1
			elif phase==1 and i==0 and kind=="reveal":
				solved=Tools.restore_action(board,prior) and board.hp==3 and board.cells[0]==Board.Cell.CLOSED
	invalid_action=not solved and phase==old_phase and board.opened==old_opened and board.hp==old_hp and board.cells==old_cells
	if not invalid_action: cell_clicked.emit()
	if solved: completed.emit(step)
	_refresh()
func _previous() -> void:
	if step<=0: return
	step-=1
	_build()
func _next() -> void:
	if step==7 and not practice.pending_reward.is_empty():
		if not practice.claim_reward(practice.pending_reward): return
		solved=true
		completed.emit(step)
	if step >= 8:
		back.emit()
		return
	step += 1
	_build()
func _refresh() -> void:
	var key: String = "TUT_HINT_"+str(step)+"_"+str(phase)
	hint.text = tr("TUT_RULE_DONE" if step==6 else "TUT_COMPLETE") if solved else tr(key)
	if step==8 and phase==1 and not solved: hint.text=tr(key) % phantom.value
	if invalid_action and not solved: hint.text+="\n\n"+tr("TUT_TRY_MARKED")
	hint.add_theme_font_size_override("font_size",Access.fit_font(hint.get_theme_font("font"),hint.text,SceneLayout.point(hint,28),text_scale,hint.size,true))
	next_button.disabled = practice.pending_reward.is_empty() if step==7 else not solved
	skip_button.disabled=not practice.pending_reward.is_empty() if step==7 else solved
	if is_instance_valid(tool_button):
		tool_button.disabled = solved
		if step==6:
			tool_button.text=Tools.NAMES[Rules.Rule.CROSS] if solved else tr("TUT_SWITCH_RULE") % Tools.NAMES[Rules.Rule.CROSS]
			tool_button.add_theme_font_size_override("font_size",Access.fit_font(tool_button.get_theme_font("font"),tool_button.text,SceneLayout.point(tool_button,26),text_scale,tool_button.size,false))
		if step==8: tool_button.text = tr("VIS_JOURNAL") if phase==0 else tr("VIS_CLEANSE")
		if step==7:
			practice_label.text=tr("RC7_REWARD_CHOOSE") if practice.pending_reward.is_empty() else tr("RC7_REWARD_SELECTED")
			practice_label.add_theme_font_size_override("font_size",Access.fit_font(practice_label.get_theme_font("font"),practice_label.text,SceneLayout.point(practice_label,28),text_scale,practice_label.size,true))
			for id in practice_buttons:
				var option: Button=practice_buttons[id]
				option.disabled=false
				option.text=("✓ " if practice.pending_reward==id else "")+tr("MOD_"+id)
				option.add_theme_font_size_override("font_size",Access.fit_font(option.get_theme_font("font"),option.text,SceneLayout.point(option,26),text_scale,option.size-Vector2(20,12),false))
	var flag_tex: Texture2D=NewUIAssets.texture("flag") if not high_contrast and not colorblind_mode else null
	var mine_tex: Texture2D=NewUIAssets.mine_texture() if not high_contrast and not colorblind_mode else null
	for i in range(tiles.size()):
		var state: int = board.cells[i]
		var b: Button = tiles[i]
		b.text = ("" if board.clue(i,board.rule)==0 else str(board.clue(i,board.rule))) if state == Board.Cell.OPEN else ("⚑" if state == Board.Cell.FLAG else ("×" if state==Board.Cell.NEUTRALIZED else "·"))
		if step==8 and phantom.hidden(i,board.rule): b.text = "?"
		var show_flag: bool=flag_tex!=null and state==Board.Cell.FLAG and b.text=="⚑"
		var show_mine: bool=mine_tex!=null and state==Board.Cell.NEUTRALIZED and b.text=="×"
		if show_flag: b.text=""
		NewUIAssets.cell_icon(b,flag_tex,mine_tex,show_flag,show_mine)
		var marked: bool = (step==8 and i==1) or (step==0 and i==1) or (step==1 and (i==1 or Rules.neighbors(4,4,1).has(i))) or (step==2 and i==0) or (step==3 and (i==1 or Rules.neighbors(4,4,1).has(i))) or (step==4 and i==(4 if phase==0 else 8))
		marked = marked or (step==5 and i==0) or (step==6 and (i==5 or Rules.neighbors(4,4,5,board.rule).has(i)))
		var style := StyleBoxFlat.new()
		var visual: Dictionary=CellPalette.overrides("tutorial",state)
		style.bg_color = visual.get("fill",Color("244a30") if state == Board.Cell.OPEN else Color("0c2117"))
		style.border_color = Access.readable(Color("f0c37b") if marked else visual.get("edge",Color("53775d")),high_contrast)
		if high_contrast: style.bg_color=style.bg_color.darkened(0.32)
		style.set_border_width_all(4 if marked else int(visual.get("width",2)))
		b.add_theme_stylebox_override("normal",style)
		b.add_theme_color_override("font_color",Access.readable(visual.get("ink",Color("729b79") if state==Board.Cell.CLOSED else Color("b6edb1")),high_contrast))
		if colorblind_mode:
			var palette: Dictionary=Access.cvd_cell(state,high_contrast)
			style.bg_color=palette["fill"]
			style.border_color=Color.WHITE if marked else palette["edge"]
			style.set_border_width_all(4 if marked else int(palette["width"]))
			for theme_key in ["font_color","font_disabled_color","font_hover_color","font_pressed_color","font_focus_color"]:
				b.add_theme_color_override(theme_key,palette["ink"])
		var hover_style:=style.duplicate() as StyleBoxFlat
		hover_style.bg_color=style.bg_color.lightened(0.13)
		hover_style.border_color=style.border_color.lightened(0.15)
		b.add_theme_stylebox_override("hover",hover_style)
		Access.quiet_button(b)
		b.tooltip_text = "%s %d" % [tr("CORE_CELL"),i+1]

func _choose_practice(id: String) -> void:
	if step!=7 or solved: return
	if not practice.select_reward("" if practice.pending_reward==id else id): return
	_refresh()
func _lesson_tool() -> void:
	if solved: return
	invalid_action=false
	if step==6:
		board.rule = Rules.Rule.CROSS
		phase = 1
		solved = board.clue(5,Rules.Rule.CROSS)==2
	elif step==7:
		_choose_practice("ASSISTANT")
		return
	elif step==8:
		if phase==0 and phantom.active() and phantom.value==board.clue(1,board.rule): phase=1
		elif phase==1: solved = phantom.clear_zone() and not phantom.active()
	if solved: completed.emit(step)
	_refresh()
