extends Control
const SceneLayout=preload("res://scripts/ui/scene_layout.gd")
const CellPalette=preload("res://scripts/ui/cell_palette.gd")
const NewUIAssets=preload("res://scripts/ui/new_ui_assets.gd")
const Access=preload("res://scripts/ui/accessibility.gd")
var high_contrast: bool=false
var colorblind_mode: bool=false
var large_symbols: bool=false
const Classic = preload("res://scripts/board/classic_game.gd")
const Board = preload("res://scripts/board/state.gd")
signal back
signal start_requested
var playing: bool=false
var selected_profile: int=0
var selected_timer: bool=true
var selected_seed: String="1701"
var text_scale: float=1.0
var timer_readout: Label
var start_button: Button
signal clicked
signal ui_clicked
const StyleBank=preload("res://scripts/ui/style_bank.gd")
var style_bank:=StyleBank.new()
var shown_second: int=-1
var readout_updates: int=0
var model: Classic
var tiles: Array[Button]=[]
var body: Control
var readout: Label
var timer_button: Button
var seed_edit: LineEdit
func _ready() -> void:
	selected_profile=model.profile
	selected_timer=model.timer_enabled
	selected_seed=str(model.seed_value)
	if not playing:
		var rng:=RandomNumberGenerator.new()
		rng.randomize()
		var fresh: int=(int(rng.randi() & 0x7fffffff) << 32) | int(rng.randi())
		while fresh==model.seed_value:
			fresh=(int(rng.randi() & 0x7fffffff) << 32) | int(rng.randi())
		selected_seed=str(fresh)
	rebuild()
func label(value: String, pos: Vector2, extent: Vector2, font: int=26, slot: String="") -> Label:
	var original:=Rect2(pos,extent)
	var authored: Rect2=SceneLayout.rect(slot,original)
	pos=authored.position
	extent=authored.size
	font=SceneLayout.font_size(slot,original,font)
	var l := Label.new()
	SceneLayout.decorate(l,slot,original)
	l.text=value
	l.position=pos
	l.size=extent
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),value,font,text_scale,extent,true))
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(l)
	return l
func button(value: String,pos: Vector2,extent: Vector2,cb: Callable, slot: String="") -> Button:
	var original:=Rect2(pos,extent)
	var authored: Rect2=SceneLayout.rect(slot,original)
	pos=authored.position
	extent=authored.size
	var b := Button.new()
	SceneLayout.decorate(b,slot,original)
	b.text=value
	b.position=pos
	b.size=extent
	b.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),value,SceneLayout.font_size(slot,original,26),text_scale,extent-Vector2(12,8),false))
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text=value
	b.pressed.connect(func(): ui_clicked.emit(); cb.call())
	body.add_child(b)
	return b
func rebuild() -> void:
	if is_instance_valid(body):
		remove_child(body)
		body.queue_free()
	body=Control.new()
	body.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.size=size
	add_child(body)
	tiles.clear()
	seed_edit=null
	timer_button=null
	timer_readout=null
	start_button=null
	if playing:
		_build_play()
	else:
		_build_setup()
	refresh()
	Access.quiet_buttons(body)
	if playing: Access.focus_tiles(tiles)
	else: Access.focus_first(body)
func _build_setup() -> void:
	for i in range(3):
		var n: int=Classic.Profiles.SIZES[i]
		var b:=button("%d × %d" % [n,n], Vector2(i*170,61), Vector2(158,54), _size.bind(i), "classic_setup/b")
		b.name="ClassicSize_"+str(i)
		b.disabled=selected_profile==i
	var field: Rect2=SceneLayout.rect("classic_setup/ClassicField",Rect2(17,141,468,468))
	_build_grid(Classic.Profiles.SIZES[selected_profile],minf(field.size.x,field.size.y),field.position)
	readout=label("", Vector2(550,196), Vector2(680,272), 28, "classic_setup/readout")
	var seed_caption:=label(tr("CORE_SEED")+":", Vector2(550,68), Vector2(125,42), 36, "classic_setup/seed_caption")
	seed_caption.name="ClassicSeedCaption"
	seed_caption.hide()
	seed_edit=LineEdit.new()
	seed_edit.name="ClassicSeed"
	var seed_rect: Rect2=SceneLayout.rect("classic_setup/ClassicSeed",Rect2(675,61,170,60))
	seed_edit.position=seed_rect.position
	seed_edit.size=seed_rect.size
	seed_edit.text=selected_seed
	seed_edit.text_changed.connect(func(value: String):
		selected_seed=value
		if is_instance_valid(start_button): start_button.disabled=not value.is_valid_int())
	body.add_child(seed_edit)
	seed_edit.focus_mode=Control.FOCUS_NONE
	seed_edit.mouse_filter=Control.MOUSE_FILTER_IGNORE
	seed_edit.hide()
	label(tr("CLASSIC_TIMER")+":", Vector2(550,70), Vector2(164,42), 36, "classic_setup/classic_timer")
	timer_button=button("", Vector2(714,61), Vector2(180,60), _toggle_timer, "classic_setup/timer_button")
	timer_button.name="ClassicTimerToggle"
	start_button=button(tr("REF_CLASSIC_START"), Vector2(936,630), Vector2(330,60), _start, "classic_setup/start_button")
	start_button.name="ClassicStart"
	start_button.disabled=not selected_seed.is_valid_int()
	var nav:=button(tr("VIS_BACK"), Vector2(18,630), Vector2(250,60), func(): back.emit(), "classic_setup/vis_back")
	nav.name="ClassicBack"
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("26563f")
	nav.add_theme_stylebox_override("normal",style)
func _build_play() -> void:
	readout=label("", Vector2(0,70), Vector2(300,335), 29, "classic_play/readout")
	readout.name="ClassicMatchStats"
	var retry:=button(tr("REF_CLASSIC_RESTART"), Vector2(0,625), Vector2(300,65), _retry, "classic_play/retry")
	retry.name="ClassicRestart"
	timer_readout=label("", Vector2(905,-113), Vector2(325,82), 56, "classic_play/timer_readout")
	timer_readout.name="ClassicMatchTimer"
	var digital:=NewUIAssets.face("DigitalNumbers-Regular")
	if digital!=null: timer_readout.add_theme_font_override("font",digital)
	timer_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	timer_readout.visible=model.timer_enabled
	var field: Rect2=SceneLayout.rect("classic_play/ClassicField",Rect2(360,70,620,620))
	_build_grid(model.width(),minf(field.size.x,field.size.y),field.position)
func _build_grid(width: int,limit: float,pos: Vector2) -> void:
	var grid:=GridContainer.new()
	grid.name="ClassicField"
	grid.columns=width
	grid.add_theme_constant_override("h_separation",4)
	grid.add_theme_constant_override("v_separation",4)
	body.add_child(grid)
	var extent: float=floorf((limit-(width-1)*4)/width)
	var full: float=extent*width+4*(width-1)
	grid.position=pos+Vector2((limit-full)*0.5,(limit-full)*0.5)
	var focus: StyleBoxFlat=Access.focus_style(high_contrast)
	for i in range(width*width):
		var tile:=Button.new()
		tile.custom_minimum_size=Vector2(extent,extent)
		tile.add_theme_font_size_override("font_size",maxi(14,int(extent*(0.76 if large_symbols else 0.62))))
		tile.add_theme_stylebox_override("focus",focus)
		tile.disabled=not playing
		if playing:
			tile.pressed.connect(_move.bind(i,"reveal"))
			tile.gui_input.connect(_input_tile.bind(i))
		else:
			tile.focus_mode=Control.FOCUS_NONE
			tile.mouse_filter=Control.MOUSE_FILTER_IGNORE
		grid.add_child(tile)
		tiles.append(tile)
func _size(i: int) -> void:
	if playing: return
	selected_profile=clampi(i,0,2)
	rebuild()
func _start() -> void:
	if playing or not selected_seed.is_valid_int(): return
	model.start(selected_profile,selected_seed.to_int())
	model.timer_enabled=selected_timer
	start_button.disabled=true
	start_requested.emit()
func _retry() -> void:
	if not playing: return
	model.start(model.profile,model.seed_value)
	rebuild()
func _toggle_timer() -> void:
	if playing: return
	selected_timer=not selected_timer
	refresh()
func _input_tile(event: InputEvent,index: int) -> void:
	if not playing or not can_process(): return
	if Access.grid_key(event,tiles,index,model.width()): return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			tiles[index].accept_event()
			_move(index,"flag")
		elif event.button_index==MOUSE_BUTTON_MIDDLE:
			tiles[index].accept_event()
			_move(index,"chord")
	elif event is InputEventKey and event.pressed and not event.echo:
		if Access.physical(event)==KEY_F:
			tiles[index].accept_event()
			_move(index,"flag")
		elif event.keycode==KEY_SPACE and model.board!=null and model.board.cells[index]==Board.Cell.OPEN:
			tiles[index].accept_event()
			_move(index,"chord")
func _move(index: int,mode: String) -> void:
	if not playing or not can_process(): return
	if model.act(index,mode): clicked.emit()
	refresh()
func _process(delta: float) -> void:
	if not playing or not can_process() or not is_instance_valid(readout): return
	model.tick(delta)
	if model.timer_enabled and int(model.elapsed)!=shown_second: _update_readout()
func _update_readout() -> void:
	shown_second=int(model.elapsed)
	readout_updates+=1
	if not playing:
		var n: int=Classic.Profiles.SIZES[selected_profile]
		readout.text=tr("CLASSIC_READY")+"\n\n"+tr("REF_BOARD")+" %d × %d\n" % [n,n]+tr("REF_MINES")+" %d\n\n" % Classic.Profiles.MINES[selected_profile]+tr("REF_CLASSIC_PREVIEW")
		readout.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),readout.text,28,text_scale,readout.size,true))
		return
	var b: Board=model.board
	var flags: int=0
	if b!=null:
		for cell in b.cells:
			if cell==Board.Cell.FLAG: flags+=1
	var state: String="CLASSIC_READY"
	if model.generation_failed: state="CH_INVALID"
	elif b!=null: state="CH_VICTORY" if b.won() else ("CH_DEFEAT" if b.finished() else "CORE_ACTIVE")
	readout.text=tr("REF_MINES")+" %d\n" % model.mines()+tr("REF_FLAGS")+" %d\n" % flags+tr("REF_OPENED")+" %d" % (b.opened if b!=null else 0)
	if state=="CH_DEFEAT" and not body.has_meta("loss_shown"):
		body.set_meta("loss_shown",true)
		preload("res://scripts/ui/round_message.gd").show_on(body,tr("SIGNAL_LOST"),false)
	if state in ["CH_INVALID","CH_VICTORY"]: readout.text+="\n\n"+tr(state)
	readout.tooltip_text=tr("SIGNAL_LOST" if state=="CH_DEFEAT" else state)
	readout.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),readout.text,29,text_scale,readout.size,true))
	if is_instance_valid(timer_readout):
		timer_readout.text="%02d:%02d" % [floori(model.elapsed/60.0),int(model.elapsed)%60]
func refresh() -> void:
	var b: Board=model.board if playing else null
	if is_instance_valid(timer_button): timer_button.text=tr("CLASSIC_ON" if selected_timer else "CLASSIC_OFF")
	_update_readout()
	var flag_tex:=NewUIAssets.texture("flag") if not high_contrast and not colorblind_mode else null
	var mine_tex: Texture2D=NewUIAssets.mine_texture() if not high_contrast and not colorblind_mode else null
	for i in range(tiles.size()):
		var tile: Button=tiles[i]
		var state: int=Board.Cell.CLOSED if b==null else b.cells[i]
		tile.text="·"
		if state==Board.Cell.OPEN: tile.text="" if b.clue(i,0)==0 else str(b.clue(i,0))
		elif state==Board.Cell.FLAG: tile.text="⚑"
		elif state==Board.Cell.NEUTRALIZED: tile.text="×"
		elif b!=null and b.finished() and not b.won() and b._mask[i]==1: tile.text="×"
		var shown_mine: bool=tile.text=="×"
		NewUIAssets.cell_icon(tile,flag_tex,mine_tex,flag_tex!=null and tile.text=="⚑",shown_mine)
		tile.disabled=not playing or (b!=null and b.finished())
		var fill: Color=Color("081a11") if state in [Board.Cell.OPEN,Board.Cell.FLAG] else Color("183b27")
		var ink: Color=Color("729b79") if state==Board.Cell.CLOSED else Color("b6edb1")
		if shown_mine:
			ink=Color("f18b7d")
			fill=Color("491e19")
		var visual: Dictionary=CellPalette.overrides("classic",Board.Cell.NEUTRALIZED if shown_mine else state)
		ink=visual.get("ink",ink)
		fill=visual.get("fill",fill)
		var edge: Color=visual.get("edge",Color("53775d"))
		if colorblind_mode:
			var palette: Dictionary=Access.cvd_cell(Board.Cell.NEUTRALIZED if shown_mine else state)
			fill=palette["fill"]
			ink=palette["ink"]
			edge=palette["edge"]
			visual=visual.duplicate()
			visual["width"]=palette["width"]
		for key in ["font_color","font_disabled_color","font_hover_color","font_pressed_color","font_focus_color"]: tile.add_theme_color_override(key,Access.readable(ink,high_contrast))
		var style: StyleBoxFlat=style_bank.get_style(fill.darkened(0.32) if high_contrast else fill,Access.readable(edge,high_contrast),int(visual.get("width",2)),false)
		if tile.get_theme_stylebox("normal")!=style: tile.add_theme_stylebox_override("normal",style)
		var hover_style: StyleBoxFlat=style_bank.get_style(style.bg_color.lightened(0.13),Access.readable(edge,high_contrast).lightened(0.15),style.border_width_left,false)
		if tile.get_theme_stylebox("hover")!=hover_style: tile.add_theme_stylebox_override("hover",hover_style)
		if tile.get_theme_stylebox("disabled")!=style: tile.add_theme_stylebox_override("disabled",style)
