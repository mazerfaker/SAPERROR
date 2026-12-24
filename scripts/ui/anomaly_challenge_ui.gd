extends Control
const SceneLayout=preload("res://scripts/ui/scene_layout.gd")
const CellPalette=preload("res://scripts/ui/cell_palette.gd")
const NewUIAssets=preload("res://scripts/ui/new_ui_assets.gd")
const Access=preload("res://scripts/ui/accessibility.gd")
var high_contrast: bool=false
var colorblind_mode: bool=false
var large_symbols: bool=false
var text_scale: float=1.0
const Challenge = preload("res://scripts/board/anomaly_challenge.gd")
const Board = preload("res://scripts/board/state.gd")
const BossEmblem = preload("res://scripts/ui/boss_emblem.gd")
var boss_identity: String = ""
var player_name: String = ""
var reduced_motion: bool = false
var victory_pulse: bool = true
var emblem: BossEmblem
# Embedded terminal views provide a dedicated slot outside the challenge body.
var emblem_host: Control
signal back
signal board_refreshed
signal resolved(won: bool)
signal clicked
signal ui_clicked
signal encounter_won
signal trial_completed(id: String)
signal immersion_event(id: String)
const Immersion=preload("res://scripts/ui/immersion.gd")
var watcher_progress: ProgressBar
var completion_reported: bool=false
var keep_model_on_ready: bool=false
var campaign_encounter: bool = false
var guided_encounter: bool=false
var reworked_encounter: bool=false
var uses_reworked_boss_mode: bool=false
var encounter_profile: int=1
var encounter_seed: int=1701
var authored_seed: int=0
static var last_authored_layouts: Dictionary={}
static var last_authored_seeds: Dictionary={}
var reward_id: String=""
var signal_button: Button
var reward_hint_button: Button
var coach: Label
var encounter_hp: int=3
var encounter_title: String = ""
var proceed_button: Button
var kind: String = "LOOP"
const StyleBank=preload("res://scripts/ui/style_bank.gd")
var style_bank:=StyleBank.new()
var model := Challenge.new()
var body: Control
var info: Label
var readout: Label
var layer_button: Button
var journal_button: Button
var scan_button: Button
var tiles: Array[Button] = []
var figma_sidebar: bool=false
var figma_compact_lab: bool=false
var board_grid: GridContainer
var sidebar: Panel
var intro_label: Label
var retry_button: Button
var back_button: Button
func _ready() -> void:
	restart(not keep_model_on_ready)
func label(value: String, pos: Vector2, extent: Vector2, font: int = 26, slot: String="") -> Label:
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
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),value,font,text_scale,extent,true))
	body.add_child(l)
	return l
func button(value: String, pos: Vector2, extent: Vector2, cb: Callable, slot: String="") -> Button:
	var original:=Rect2(pos,extent)
	var authored: Rect2=SceneLayout.rect(slot,original)
	pos=authored.position
	extent=authored.size
	var b := Button.new()
	SceneLayout.decorate(b,slot,original)
	b.text=value
	b.position=pos
	b.size=extent
	b.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),value,SceneLayout.font_size(slot,original,24),text_scale,extent-Vector2(12,8),false))
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text=value
	b.pressed.connect(func():
		if not can_process(): return
		ui_clicked.emit()
		cb.call())
	body.add_child(b)
	return b
func restart(reset_model: bool=true) -> void:
	if is_instance_valid(emblem) and is_instance_valid(emblem_host) and emblem.get_parent()==emblem_host:
		emblem_host.remove_child(emblem)
		emblem.queue_free()
	if is_instance_valid(body):
		remove_child(body)
		body.queue_free()
	body=Control.new()
	body.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.size=size
	add_child(body)
	tiles.clear()
	watcher_progress=null
	model.hardcore=encounter_profile==3
	if not reset_model: uses_reworked_boss_mode=model.reworked
	if reset_model:
		completion_reported=false
		uses_reworked_boss_mode=reworked_encounter and kind in ["WATCHER","LIAR","LOOP","ADMIN"]
		if uses_reworked_boss_mode:
			model.start_reworked(kind,encounter_hp,encounter_profile,encounter_seed,reward_id)
		else:
			if not campaign_encounter:
				var seed_rng:=RandomNumberGenerator.new()
				seed_rng.randomize()
				var previous_seed: int=int(last_authored_seeds.get(kind,-1))
				var previous_layout: Array=last_authored_layouts.get(kind,[])
				for attempt in range(128):
					authored_seed=seed_rng.randi()
					if authored_seed==previous_seed: continue
					if not model.start(kind,3,authored_seed,previous_layout): continue
					var mines: Array=[]
					for index in range(model.boards[0]._mask.size()):
						if model.boards[0]._mask[index]==1: mines.append(index)
					if mines==previous_layout and kind!="ADMIN_LINK": continue
					last_authored_layouts[kind]=mines
					last_authored_seeds[kind]=authored_seed
					break
				if int(last_authored_seeds.get(kind,-1))!=authored_seed: model.valid=false
			else:
				model.start(kind,encounter_hp,encounter_seed)
	var identity: String=boss_identity if not boss_identity.is_empty() else BossEmblem.resolve(kind)
	emblem=null
	figma_sidebar=campaign_encounter and (uses_reworked_boss_mode or not boss_identity.is_empty()) and is_instance_valid(emblem_host)
	figma_compact_lab=not campaign_encounter and is_instance_valid(emblem_host) and kind in ["MIMIC","NULL","INSTABILITY"]
	sidebar=null
	board_grid=null
	if figma_sidebar:
		sidebar=Panel.new()
		sidebar.name="BossSidebar"
		var sidebar_rect: Rect2=SceneLayout.rect("trial_campaign/BossSidebar",Rect2(8 if identity=="ADMIN" else 0,5,405,743))
		sidebar.position=sidebar_rect.position
		sidebar.size=sidebar_rect.size
		sidebar.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var panel_style:=StyleBoxFlat.new()
		panel_style.bg_color=Color("081a10")
		panel_style.border_color=Access.readable(Color("729b79"),high_contrast)
		panel_style.set_border_width_all(1)
		sidebar.add_theme_stylebox_override("panel",panel_style)
		body.add_child(sidebar)
	var text_width: float=1060.0 if not identity.is_empty() and not is_instance_valid(emblem_host) else 1266.0
	var title_label:=label((encounter_title if not encounter_title.is_empty() else kind)+" // "+tr("RC7_BOSS_TITLE" if uses_reworked_boss_mode else "CH_AUTHORED"), Vector2(0,0), Vector2(text_width,56), 36, "trial_standard/title_label")
	intro_label=label(tr("RC7_BOSS_"+kind if uses_reworked_boss_mode else "CH_"+kind+"_INTRO"), Vector2(0,62), Vector2(text_width,92), 24 if not identity.is_empty() else 26, "trial_standard/intro_label")
	if figma_sidebar and kind=="DOUBLE": intro_label.text=tr("DOSSIER_DOUBLE")
	if figma_sidebar: title_label.hide()
	elif figma_compact_lab: title_label.text=tr("CH_AUTHORED")
	if BossEmblem.ART.has(identity) and (campaign_encounter or kind not in ["MIMIC","INSTABILITY","DOUBLE","LIAR","NULL"]):
		title_label.add_theme_color_override("font_color",BossEmblem.TINTS[identity])
		emblem=BossEmblem.new()
		emblem.boss_id=identity
		emblem.reduced_motion=reduced_motion
		if is_instance_valid(emblem_host):
			emblem.position=Vector2.ZERO
			emblem.size=emblem_host.size
			emblem_host.add_child(emblem)
		else:
			var art_rect: Rect2=SceneLayout.rect("trial_standard/BossEmblem",Rect2(1070,0,196,154))
			emblem.position=art_rect.position
			emblem.size=art_rect.size
			body.add_child(emblem)
	if model.valid:
		var grid := GridContainer.new()
		board_grid=grid
		grid.name="TrialBoard"
		grid.columns=model.board().width
		grid.position=Vector2(18,164)
		var slot: float=450.0
		if figma_sidebar:
			slot=744.0
			grid.position=Vector2(464,5)
			grid.size=Vector2.ONE*slot
		elif figma_compact_lab:
			grid.position.y=116 if kind=="MIMIC" else (108 if kind=="NULL" else 118)
		var gap: int=4 if uses_reworked_boss_mode else 5
		var default_cell: int=floori((slot-(grid.columns-1)*gap)/grid.columns) if uses_reworked_boss_mode else 84
		var default_extent: float=slot if figma_sidebar else float(default_cell*grid.columns+gap*(grid.columns-1))
		var field: Rect2=SceneLayout.rect("trial_campaign/TrialBoard" if figma_sidebar else ("trial_compact/TrialBoard" if figma_compact_lab else "trial_standard/TrialBoard"),Rect2(grid.position,Vector2.ONE*default_extent))
		grid.position=field.position
		if figma_sidebar: grid.size=field.size
		grid.add_theme_constant_override("h_separation",gap)
		grid.add_theme_constant_override("v_separation",gap)
		var cell: int=maxi(12,floori((minf(field.size.x,field.size.y)-(grid.columns-1)*gap)/grid.columns))
		body.add_child(grid)
		var focus: StyleBoxFlat=Access.focus_style(high_contrast)
		for i in range(model.board().cells.size()):
			var tile := Button.new()
			tile.custom_minimum_size=Vector2(cell,cell)
			if figma_sidebar:
				tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				tile.size_flags_vertical=Control.SIZE_EXPAND_FILL
			tile.add_theme_font_size_override("font_size",maxi(14,int(cell*(0.76 if large_symbols else 0.62))))
			tile.add_theme_stylebox_override("focus",focus)
			tile.pressed.connect(_move.bind(i,false,false))
			tile.gui_input.connect(_tile_input.bind(i))
			grid.add_child(tile)
			tiles.append(tile)
			var tag:=Label.new()
			tag.name="MechanicBadge"
			tag.position=Vector2(4,1)
			tag.add_theme_font_size_override("font_size",11 if uses_reworked_boss_mode else 16)
			tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
			tile.add_child(tag)
		info=label("", Vector2(515,166), Vector2(720,70 if guided_encounter else 116), 26 if guided_encounter else 29, "trial_standard/info")
		coach=null
		if guided_encounter:
			coach=label("", Vector2(515,239), Vector2(720,66), 23, "trial_standard/coach")
			coach.add_theme_color_override("font_color",Access.readable(Color("edc27b"),high_contrast))
		readout=label("", Vector2(515,310 if guided_encounter else 292), Vector2(720,204 if guided_encounter else 222), 22 if guided_encounter else 26, "trial_standard/readout")
		layer_button=null
		journal_button=null
		scan_button=null
		signal_button=null
		reward_hint_button=null
		if uses_reworked_boss_mode:
			signal_button=button(tr("RC7_RESTORE_SIGNAL"), Vector2(515,530), Vector2(350,56), func(): model.restore_signal(); refresh(), "trial_standard/signal_button")
			if reward_id=="ASSISTANT": reward_hint_button=button(tr("VIS_HINT"), Vector2(875,530), Vector2(360,56), func(): model.reward_hint(); refresh(), "trial_standard/reward_hint_button")
		if kind in ["DOUBLE","ADMIN_LINK","MAGNET"]: layer_button=button("PARALLEL: A", Vector2(515,530), Vector2(720,56), _switch_layer, "trial_standard/layer_button")
		if not uses_reworked_boss_mode and kind=="WATCHER": journal_button=button(tr("VIS_JOURNAL"), Vector2(515,530), Vector2(720,56), _journal, "trial_standard/journal_button")
		if kind=="NULL": scan_button=button(tr("VIS_HINT"), Vector2(515,530), Vector2(720,56), _scan, "trial_standard/scan_button")
	else:
		label(tr("CH_INVALID"), Vector2(25,180), Vector2(1100,120), 30, "trial_standard/ch_invalid")
	retry_button=button(tr("TUT_REPEAT"), Vector2(18,630), Vector2(300,60), restart, "trial_standard/retry_button")
	retry_button.name="TrialRetry"
	back_button=button(tr("VIS_BACK"), Vector2(936,630), Vector2(300,60), func(): back.emit(), "trial_standard/back_button")
	back_button.name="TrialBack"
	proceed_button=null
	if campaign_encounter and model.valid:
		proceed_button=button(tr("CAM_ENTER"), Vector2(350,630), Vector2(550,60), _proceed, "trial_standard/proceed_button")
	if model.valid:
		if figma_sidebar: _layout_figma_boss()
		elif not campaign_encounter: _layout_authored_trial()
		for extra in [scan_button,journal_button,signal_button,reward_hint_button]:
			if is_instance_valid(extra): extra.hide()
		refresh()
	Access.quiet_buttons(body)
	if not Access.focus_tiles(tiles): Access.focus_first(body)
# Native positions in the CRT raster, relative to the existing (80,180) trial host.
func _fit_wrapped(l: Label, extent: Vector2, point: int) -> void:
	l.clip_text=true
	l.size=extent
	l.add_theme_constant_override("line_spacing",0)
	for px in range(roundi(point*text_scale),10,-1):
		l.add_theme_font_size_override("font_size",px)
		if l.get_visible_line_count()>=l.get_line_count(): break

func _fit_label(l: Label, rect: Rect2, font: int, slot: String="") -> void:
	font=SceneLayout.font_size(slot,rect,font)
	SceneLayout.decorate(l,slot,rect)
	rect=SceneLayout.rect(slot,rect)
	l.position=rect.position
	l.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),l.text,font,text_scale,rect.size,true))
	l.set_meta("wrap_extent",rect.size)
	_fit_wrapped(l,rect.size,font)
	l.tooltip_text=l.text
func _fit_button(b: Button, rect: Rect2, slot: String="") -> void:
	if not is_instance_valid(b): return
	var point: int=SceneLayout.font_size(slot,rect,24)
	SceneLayout.decorate(b,slot,rect)
	rect=SceneLayout.rect(slot,rect)
	b.position=rect.position
	b.add_theme_font_size_override("font_size",Access.fit_font(get_theme_default_font(),b.text,point,text_scale,rect.size-Vector2(12,8),false))
	b.size=rect.size
	b.tooltip_text=b.text
func _layout_figma_boss() -> void:
	var x: float=sidebar.position.x
	# All values remain live. The 13th row in the two ADMIN mockups is not a game rule.
	_fit_label(intro_label, Rect2(x+20,23,365,150), 23, "trial_campaign/intro_label")
	intro_label.add_theme_color_override("font_color",Access.readable(Color("edc27b"),high_contrast))
	_fit_label(info, Rect2(x+23,190,359,101), 26, "trial_campaign/info")
	var caption:=label(tr("SIMPLE_PROGRESS"),Vector2(x+23,181),Vector2(359,36),22)
	caption.add_theme_color_override("font_color",Access.readable(Color("729b79"),high_contrast))
	info.hide()
	watcher_progress=ProgressBar.new()
	watcher_progress.name="WatcherProgress"
	watcher_progress.position=Vector2(x+23,222)
	watcher_progress.size=Vector2(359,26)
	watcher_progress.show_percentage=false
	watcher_progress.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for part in ["background","fill"]:
		var skin:=StyleBoxFlat.new()
		skin.bg_color=Color("09170f") if part=="background" else Color("b6edb1")
		skin.border_color=Color("729b79")
		skin.set_border_width_all(1)
		watcher_progress.add_theme_stylebox_override(part,skin)
	body.add_child(watcher_progress)
	var details_y: float=330.0 if kind in ["WATCHER","LIAR"] else 304.0
	_fit_label(readout, Rect2(x+20,details_y,365,175 if details_y==304.0 else 150), 22, "trial_campaign/readout")
	if is_instance_valid(coach):
		intro_label.hide()
		_fit_label(coach, Rect2(x+20,23,365,150), 23, "trial_campaign/coach")
	var action_rect:=Rect2(x+16,502,373,62)
	for action in [layer_button,journal_button,scan_button]:
		_fit_button(action,action_rect)
	if is_instance_valid(reward_hint_button):
		action_rect.size.x=185
		_fit_button(reward_hint_button, Rect2(x+207,502,182,62), "trial_campaign/reward_hint_button")
	_fit_button(signal_button, action_rect, "trial_campaign/signal_button")
	_fit_button(proceed_button, Rect2(x+16,585,373,62), "trial_campaign/proceed_button")
	_fit_button(retry_button, Rect2(x+16,668,373,62), "trial_campaign/retry_button")
	# Approved screen has three rows; existing ESC pause retains the exit/back route.
	back_button.hide()
	proceed_button.hide()
	retry_button.hide()
	readout.hide()
func _layout_authored_trial() -> void:
	info.hide()
	var left: float=557.0 if figma_compact_lab and kind=="NULL" else 515.0
	var width: float=563.0 if left==557.0 else 720.0
	if kind=="INSTABILITY":
		board_grid.position.y=166
		_fit_label(intro_label,Rect2(0,62,1240,90),24)
		_fit_label(readout,Rect2(left,188,width,208),24)
	elif figma_compact_lab:
		_fit_label(intro_label,Rect2(left,98,width,126),24,"trial_compact/intro_label")
		_fit_label(readout,Rect2(left,234,width,158),24,"trial_compact/readout")
	else:
		_fit_label(readout,Rect2(left,170,width,222),26,"trial_standard/readout")
	_fit_button(back_button,Rect2(18,630,250,60),"trial_compact/back_button" if figma_compact_lab else "trial_standard/back_button")
	_fit_button(retry_button,Rect2(left,412,300,60),"trial_compact/retry_button" if figma_compact_lab else "trial_standard/retry_button")
	if is_instance_valid(layer_button):
		_fit_button(layer_button,Rect2(left+315,412,width-315,60),"trial_standard/layer_button")
	if is_instance_valid(scan_button):
		_fit_button(scan_button,Rect2(left+315,412,width-315,60),"trial_standard/scan_button")
	if kind in ["WATCHER","DOUBLE","MIMIC","INSTABILITY","LIAR"]:
		_fit_button(retry_button,Rect2(left,530,326,60))
		if kind in ["WATCHER","DOUBLE"]:
			_fit_button(journal_button if kind=="WATCHER" else layer_button,Rect2(left+344,530,width-344,60))
		if kind=="DOUBLE": _fit_label(readout,Rect2(left,308,width,164),26)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("26563f")
	back_button.add_theme_stylebox_override("normal",style)
func _tile_input(event: InputEvent, i: int) -> void:
	if Access.grid_key(event,tiles,i,model.board().width): return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			tiles[i].accept_event()
			_move(i,true,false)
		elif event.button_index==MOUSE_BUTTON_MIDDLE:
			tiles[i].accept_event()
			_move(i,false,true)
	elif event is InputEventKey and event.pressed and not event.echo:
		if Access.physical(event)==KEY_F:
			tiles[i].accept_event()
			_move(i,true,false)
		elif event.keycode==KEY_SPACE and model.board().cells[i]==Board.Cell.OPEN:
			tiles[i].accept_event()
			_move(i,false,true)
func _move(i: int, flag: bool, chord: bool) -> void:
	if not can_process(): return
	var old_notice: String=model.notice
	var old_hits: int=model.board().hits if model.valid else 0
	var undo:=model.capture_move() if campaign_encounter else {}
	if model.act(i,flag,chord):
		model.undo_state=undo
		clicked.emit()
		if model.notice!=old_notice and model.notice in ["CH_INST_SWITCH","CH_LOOP_RESET","CH_WATCHER_CLOSED","RC7_WATCHER_EVENT","RC7_LIAR_EVENT","RC7_LOOP_EVENT","RC7_PHASE_CHANGED"]:
			immersion_event.emit(Immersion.identity(kind))
		elif model.board().hits>old_hits:
			immersion_event.emit(Immersion.identity(kind))
	refresh()
func can_protocol_complete() -> bool:
	return model.valid and not model.lost() and (not model.won() or campaign_encounter)
func complete_with_protocol() -> bool:
	if not can_protocol_complete(): return false
	if not model.protocol_complete(): return false
	refresh()
	if campaign_encounter and not resolved.has_connections(): _proceed()
	return true
func _proceed() -> void:
	if campaign_encounter and model.won(): encounter_won.emit()
func _scan() -> void:
	var old_notice: String=model.notice
	model.optional_scan()
	if model.notice!=old_notice and model.notice=="CH_NULL_BLOCKED": immersion_event.emit("NULL")
	refresh()
func _journal() -> void:
	model.toggle_journal()
	refresh()
func _switch_layer() -> void:
	var layer: int=model.active_layer
	var portal: bool=model.board().portal_enabled if model.valid else false
	var rule: int=model.board().rule if model.valid else 0
	var committed: bool=model.magnet_committed
	model.switch_layer()
	if model.valid and (layer!=model.active_layer or portal!=model.board().portal_enabled or rule!=model.board().rule or committed!=model.magnet_committed): immersion_event.emit(Immersion.identity(kind))
	refresh()
func refresh() -> void:
	board_refreshed.emit()
	var b: Board = model.board()
	info.text=("%s %d\n%s %d/%d\n%s %d" if figma_sidebar else "%s %d  |  %s %d/%d  |  %s %d") % [tr("CORE_HP"),b.hp,tr("CORE_OPEN"),b.opened,b.cells.size()-b.mine_total,tr("CH_ACTIONS"),model.actions]
	info.add_theme_font_size_override("font_size",Access.fit_font(info.get_theme_font("font"),info.text,SceneLayout.point(info,26 if figma_sidebar else 29),text_scale,info.size,true))
	if is_instance_valid(watcher_progress):
		var safe:=0
		var opened:=0
		for field in model.boards:
			safe+=field.cells.size()-field.mine_total
			opened+=field.opened
		watcher_progress.max_value=safe
		watcher_progress.value=opened
	readout.text=model.details()
	if guided_encounter and is_instance_valid(coach):
		var key: String="RC7_SIGNAL_HELP" if uses_reworked_boss_mode else "BOSS_COACH_"+kind
		if tr(key)==key: key="CH_"+kind+"_INTRO"
		if model.won(): key="BOSS_COACH_WIN"
		elif model.lost(): key="BOSS_COACH_LOSS"
		elif not uses_reworked_boss_mode and kind=="WATCHER" and model.journal_open: key="BOSS_COACH_WATCHER_OPEN"
		elif kind=="DOUBLE" and b.won(): key="BOSS_COACH_DOUBLE_SWITCH"
		coach.text=tr(key)
		coach.tooltip_text=coach.text
		coach.add_theme_font_size_override("font_size",Access.fit_font(coach.get_theme_font("font"),coach.text,SceneLayout.point(coach,23),text_scale,coach.size,true))
	if is_instance_valid(layer_button):
		layer_button.text=tr("PORTAL_DISABLE" if b.portal_enabled else "PORTAL_ENABLE") if kind=="ADMIN_LINK" else tr("CH_SWITCH_FIELD") % (2-model.active_layer)
		layer_button.disabled=model.done()
		if kind=="MAGNET":
			layer_button.text=tr("CH_MAGNET_COMMITTED" if model.magnet_committed else "CH_MAGNET_APPLY")
			layer_button.disabled=model.magnet_committed or model.done()
	if is_instance_valid(signal_button): signal_button.disabled=model.corruption.is_empty() or model.done()
	if is_instance_valid(reward_hint_button):
		reward_hint_button.text=tr("VIS_HINT")+" [%d]" % model.hints_remaining
		reward_hint_button.disabled=model.hints_remaining<=0 or model.done()
	if is_instance_valid(scan_button): scan_button.disabled=model.scan_used or model.done()
	if is_instance_valid(journal_button):
		journal_button.text=tr("CH_CLOSE_JOURNAL" if model.journal_open else "CH_OPEN_JOURNAL")
		_fit_button(journal_button,journal_button.get_rect())
	if not model.notice.is_empty() and model.notice!="CH_INST_SWITCH": readout.text += "\n"+tr(model.notice)
	if model.lost() and kind!="MIMIC": readout.text += "\n"+tr("CH_DEFEAT")
	readout.add_theme_font_size_override("font_size",Access.fit_font(readout.get_theme_font("font"),readout.text,SceneLayout.point(readout,22 if guided_encounter or figma_sidebar else 26),text_scale,readout.size,true))
	if readout.has_meta("wrap_extent"):
		_fit_wrapped(readout,readout.get_meta("wrap_extent"),SceneLayout.point(readout,22 if figma_sidebar else 26))
	if figma_sidebar:
		_fit_wrapped(info,info.get_meta("wrap_extent"),26)
		if is_instance_valid(coach): _fit_wrapped(coach,coach.get_meta("wrap_extent"),23)
	readout.tooltip_text=readout.text
	if is_instance_valid(layer_button): layer_button.tooltip_text=layer_button.text
	if is_instance_valid(layer_button): layer_button.add_theme_font_size_override("font_size",Access.fit_font(layer_button.get_theme_font("font"),layer_button.text,SceneLayout.point(layer_button,24),text_scale,layer_button.size-Vector2(12,8),false))
	if is_instance_valid(proceed_button): proceed_button.disabled=not model.won()
	if is_instance_valid(reward_hint_button): _fit_button(reward_hint_button,reward_hint_button.get_rect())
	var flag_tex:=NewUIAssets.texture("flag")
	var mine_tex: Texture2D=NewUIAssets.mine_texture() if not high_contrast and not colorblind_mode else null
	for i in range(tiles.size()):
		var tile: Button=tiles[i]
		var state: int=b.cells[i]
		var masked:=kind=="MIMIC" and i in model.mimic_hits and not model.done()
		if masked: state=Board.Cell.OPEN
		tile.text=str(b.count_mines(i,b.rule)) if masked else model.display_clue(i) if state==Board.Cell.OPEN else ("⚑" if state==Board.Cell.FLAG else ("×" if state==Board.Cell.NEUTRALIZED else "·"))
		if figma_sidebar and state==Board.Cell.OPEN and tile.text=="0": tile.text=""
		if state==Board.Cell.FLAG: tile.text="⚑"
		if state==Board.Cell.OPEN and model.hidden(i): tile.text="?"

		var extent: Vector2=tile.custom_minimum_size
		var clue_point: int=maxi(14,int(minf(extent.x,extent.y)*(0.76 if large_symbols else 0.62)))
		var point: int=Access.fit_font(tile.get_theme_font("font"),tile.text,clue_point,1.0,extent-Vector2(8,8),false) if tile.text.length()>1 else clue_point
		if tile.get_theme_font_size("font_size")!=point: tile.add_theme_font_size_override("font_size",point)
		NewUIAssets.cell_icon(tile,flag_tex,mine_tex,flag_tex!=null and tile.text=="⚑",state==Board.Cell.NEUTRALIZED and tile.text=="×")
		tile.disabled=model.done() or b.finished() or (kind=="MAGNET" and not model.magnet_committed)
		var fill: Color=Color("081a11") if state in [Board.Cell.OPEN,Board.Cell.FLAG] else Color("183b27")
		if state==Board.Cell.NEUTRALIZED: fill=Color("491e19")
		var marker: String=model.badge(i)
		var marked: bool=not marker.is_empty()
		var tag:=tile.get_node_or_null("MechanicBadge") as Label
		var visual: Dictionary=CellPalette.overrides("trial",state)
		fill=visual.get("fill",fill)
		var edge: Color=Color("edc27b") if marked else visual.get("edge",Color("53775d"))
		if kind=="ADMIN_LINK" and marked: edge=Color("7ac5d0") if b.portal_enabled else Color("53775d")
		if uses_reworked_boss_mode or visual.has("ink"):
			var ink: Color=Access.readable(Color("edc27b") if state==Board.Cell.OPEN and model.corruption.has(i) else visual.get("ink",Color("729b79") if figma_sidebar and state==Board.Cell.CLOSED else Color("b6edb1")),high_contrast)
			for key in ["font_color","font_disabled_color","font_hover_color","font_pressed_color","font_focus_color"]: tile.add_theme_color_override(key,ink)
		if colorblind_mode:
			var palette: Dictionary=Access.cvd_cell(state)
			fill=palette["fill"]
			edge=Color.WHITE if marked else palette["edge"]
			visual=visual.duplicate()
			visual["width"]=palette["width"]
			for key in ["font_color","font_disabled_color","font_hover_color","font_pressed_color","font_focus_color"]:
				tile.add_theme_color_override(key,Access.readable(Color("fff0b0") if state==Board.Cell.OPEN and model.corruption.has(i) else palette["ink"],high_contrast))
		if is_instance_valid(tag):
			tag.text=marker
			tag.visible=marked
			tag.add_theme_color_override("font_color",Access.readable(edge,high_contrast))
		var style: StyleBoxFlat=style_bank.get_style(fill.darkened(0.32) if high_contrast else fill,Access.readable(edge,high_contrast),3 if marked else int(visual.get("width",2)),false)
		if tile.get_theme_stylebox("normal")!=style: tile.add_theme_stylebox_override("normal",style)
		var hover_style: StyleBoxFlat=style_bank.get_style(style.bg_color.lightened(0.13),Access.readable(edge,high_contrast).lightened(0.15),style.border_width_left,false)
		if tile.get_theme_stylebox("hover")!=hover_style: tile.add_theme_stylebox_override("hover",hover_style)
		if tile.get_theme_stylebox("disabled")!=style: tile.add_theme_stylebox_override("disabled",style)
		var desc: String=model.cell_description(i)
		tile.tooltip_text=desc if not desc.is_empty() else tr("CORE_CELL")+" "+str(i+1)
	if model.won() and not completion_reported:
		completion_reported=true
		if not campaign_encounter: preload("res://scripts/ui/round_message.gd").show_on(body,tr("CH_VICTORY"),victory_pulse and not reduced_motion)
		if not campaign_encounter: trial_completed.emit(kind)
		else: resolved.emit(true)
	elif model.lost() and not completion_reported:
		completion_reported=true
		resolved.emit(false)
