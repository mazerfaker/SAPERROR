extends SceneTree
const Scene=preload("res://scenes/game/gameplay.tscn")
const Access=preload("res://scripts/ui/accessibility.gd")
const Board=preload("res://scripts/board/state.gd")
const Geometry=preload("res://scripts/ui/crt_geometry.gd")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func key(physical: int,logical: int) -> InputEventKey:
	var event:=InputEventKey.new()
	event.physical_keycode=physical
	event.keycode=logical
	event.pressed=true
	return event
func window_esc(physical: int=KEY_ESCAPE,logical: int=KEY_ESCAPE,pressed: bool=true,echo: bool=false) -> void:
	var event:=key(physical,logical)
	event.pressed=pressed
	event.echo=echo
	root.push_input(event,true)
func run() -> void:
	check(Access.physical(key(KEY_F,0x410))==KEY_F,"layout-independent F")
	check(Access.physical(key(0,KEY_F))==KEY_F,"logical fallback")
	var outline:=Access.focus_style(true)
	check(outline.bg_color.a==0.0 and outline.border_color.a==0.0 and outline.border_width_left==0,"no visible focus frame even in high contrast")
	var game=Scene.instantiate()
	root.add_child(game)
	var ui=game.ui
	check(is_equal_approx(ui.amount,1.0) and is_equal_approx(ui.global_amount,0.25),"new install CRT 100 percent and scene filter enabled")
	check(is_equal_approx(ui.text_scale,0.75),"new install text size 75 percent")
	check(ui.glass and ui.glitches and ui.flicker and ui.lamp_animation and ui.window_fullscreen,"requested default visual and fullscreen settings")
	check(not ui.reduced and not ui.clear_display and not ui.high_contrast and not ui.large_symbols and not ui.colorblind_mode and not ui.is_uk,"requested default accessibility and English")
	for category in ["settings","audio"]:
		ui._show(category)
		var left:=ui.page.find_child("SettingsTab_settings",true,false) as Button
		var right:=ui.page.find_child("SettingsTab_audio",true,false) as Button
		check(is_instance_valid(left) and is_instance_valid(right) and not is_instance_valid(ui.page.find_child("SettingsTab_accessibility",true,false)),"only two settings tabs "+category)
		if is_instance_valid(left) and is_instance_valid(right):
			check(is_equal_approx((left.position.x+right.position.x+right.size.x)*0.5,ui.size.x*0.5),"settings tabs centered "+category)
			check(is_equal_approx(right.position.x-left.position.x,295.0),"tab spacing preserved "+category)
	ui._show("accessibility")
	check(ui.screen=="settings","retired accessibility route redirects to video")
	ui._show("text_scale")
	check(ui.screen=="settings","retired text size route redirects to video")
	check(ui.page.find_children("*","HSlider",true,false).is_empty(),"CRT slider removed")
	for id in ["VIS_GLASS","VIS_GLITCHES","VIS_MOTION","VIS_FLICKER","VIS_GRADE","ACC_CONTRAST","ACC_SYMBOLS","ACC_CLEAR","RC_LAMP","POLISH_TEXT_SCALE"]:
		for child in ui.page.find_children("*","Button",true,false):
			check(not (child as Button).text.begins_with(ui.tr(id)),"retired control absent "+id)
	var button:=ui.page.find_child("ColorblindSetting",true,false) as Button
	check(is_instance_valid(button),"colorblind toggle moved to video")
	if is_instance_valid(button):
		var focus_style:=button.get_theme_stylebox("focus") as StyleBoxFlat
		check(focus_style!=null and focus_style.border_width_left==0 and focus_style.bg_color.a==0.0,"no focus frame")
		check(button.get_theme_stylebox("hover")!=button.get_theme_stylebox("normal"),"mouse hover highlights")
	ui._show("audio")
	for child in ui.page.find_children("*","Button",true,false):
		check((child as Button).text!=ui.tr("VIS_AUDIO_TEST"),"audio test control removed")
	# Internal rendering regression coverage remains, despite retired user controls.
	ui.high_contrast=true
	ui.large_symbols=true
	ui.clear_display=true
	ui._apply()
	check(game.effects==0.0 and not game.grade_layer.visible,"clear mode bypasses CRT grade")
	check(game.display.position==Geometry.SCREEN.position and game.raster.size==Geometry.RASTER,"unchanged approved CRT geometry")
	ui._start_profile(1)
	var large_size: int=ui.buttons[0].get_theme_font_size("font_size")
	var tile_size: Vector2=ui.buttons[0].custom_minimum_size
	var field_rect: Rect2=ui.grid.get_rect()
	check(large_size==maxi(14,int(minf(tile_size.x,tile_size.y)*0.76)),"large symbols match Classic accessible field scale")
	ui.large_symbols=false
	ui._show("game")
	var normal_size: int=ui.buttons[0].get_theme_font_size("font_size")
	check(normal_size==maxi(14,int(minf(tile_size.x,tile_size.y)*0.62)),"normal symbols match Classic field typography")
	check(large_size>normal_size,"larger field symbols remain accessible")
	check(ui.grid.get_rect()==field_rect and ui.buttons[0].custom_minimum_size==tile_size,"symbol toggle preserves board geometry")
	ui.large_symbols=true
	ui._show("game")
	check(ui.buttons[0].get_theme_font_size("font_size")==large_size,"large symbols restored")
	ui.buttons[0].grab_focus()
	ui._cell_input(key(KEY_RIGHT,KEY_RIGHT),0)
	check(ui.buttons[1].has_focus(),"arrow navigation before first reveal")
	var tile_focus:=ui.buttons[1].get_theme_stylebox("focus") as StyleBoxFlat
	check(tile_focus!=null and tile_focus.border_width_left==0 and tile_focus.bg_color.a==0.0,"keyboard navigation has no selection frame")
	check(ui.buttons[1].get_theme_stylebox("hover")!=ui.buttons[1].get_theme_stylebox("normal"),"mouse hover highlights tiles")
	ui._cell_input(key(KEY_DOWN,KEY_DOWN),1)
	check(ui.buttons[9].has_focus(),"next row focus")
	ui._cell_input(key(KEY_LEFT,KEY_LEFT),9)
	ui._cell_input(key(KEY_LEFT,KEY_LEFT),8)
	check(ui.buttons[8].has_focus(),"no wrapping at row edge")
	ui._reveal(0)
	if ui.board!=null and not ui.board.finished():
		var index: int=ui.board.cells.find(Board.Cell.CLOSED)
		check(index>=0,"closed tile for keyboard test")
		if index>=0:
			ui.buttons[index].grab_focus()
			ui._cell_input(key(KEY_F,0x410),index)
			check(ui.board.cells[index]==Board.Cell.FLAG,"physical F sets flag")
			ui._cell_input(key(KEY_F,0x410),index)
			check(ui.board.cells[index]==Board.Cell.CLOSED,"physical F removes flag")
	else: check(false,"active generated field")
	var before: int=ui.sector_number
	var snapshot: Dictionary=ui._snapshot_board()
	var focus_sink:=Button.new()
	root.add_child(focus_sink)
	focus_sink.grab_focus()
	check(not game.display.has_focus(),"CRT deliberately lacks keyboard focus")
	window_esc(KEY_ESCAPE,0)
	check(ui.screen=="pause","physical ESC opens pause without CRT focus")
	window_esc(KEY_ESCAPE,0,true,true)
	window_esc(KEY_ESCAPE,0,false)
	check(ui.screen=="pause","ESC echo and release do not close pause")
	window_esc(0,KEY_ESCAPE)
	window_esc(0,KEY_ESCAPE,false)
	check(ui.screen=="game" and ui._snapshot_board()==snapshot,"logical ESC resumes unchanged field")
	for i in range(5):
		window_esc()
		window_esc(KEY_ESCAPE,KEY_ESCAPE,false)
		check(ui.screen=="pause","single press opens pause "+str(i))
		window_esc()
		window_esc(KEY_ESCAPE,KEY_ESCAPE,false)
		check(ui.screen=="game","single press resumes "+str(i))
	window_esc()
	window_esc(KEY_ESCAPE,KEY_ESCAPE,false)
	check(ui.screen=="pause","ESC opens pause")
	focus_sink.queue_free()
	ui._exit_paused_level()
	check(ui.screen=="menu" and ui.sector_number==before,"safe exit preserves run")
	ui._show("settings")
	ui.clear_display=false
	ui._apply()
	check(not ui.clear_display and is_equal_approx(game.effects,ui.amount),"CRT preference restored")
	check(ui.back_shortcut() and ui.screen=="menu","accessibility back")
	ui._show("settings")
	var cb:=ui.page.find_child("ColorblindSetting",true,false) as Button
	check(is_instance_valid(cb) and not ui.colorblind_mode,"optional mode defaults off")
	if is_instance_valid(cb): cb.pressed.emit()
	check(ui.colorblind_mode,"mode enabled from real setting")
	check(game.live.colorblind_mode and game.live.material==game.live.colorblind_material and game.live.material!=null,"same setting immediately recolors all room draw layers")
	check(is_equal_approx(float(game.crt_material.get_shader_parameter("colorblind_mode")),1.0),"colorblind palette immediately reaches CRT in settings")
	for child in ui.page.find_children("*","Label",true,false):
		check((child as Label).text!=ui.tr("ACC_KEYS"),"keyboard instructions removed from settings")
	ui.clear_display=true
	ui._apply()
	check(game.effects==0.0 and is_equal_approx(float(game.crt_material.get_shader_parameter("colorblind_mode")),1.0),"accessible colors survive clear CRT")
	check(not game.grade_layer.visible and game.live.material!=null,"room palette independent of scene filter and clear display")
	ui.clear_display=false
	ui._apply()
	ui.high_contrast=false
	ui._start_profile(1)
	ui._reveal(0)
	var closed: int=ui.board.cells.find(Board.Cell.CLOSED)
	check(closed>=0,"closed cell available")
	if closed>=0:
		check(ui.buttons[closed].text=="·" and ui.buttons[closed].icon==null,"hidden cell remains hidden")
		ui.board.flag(closed)
		ui._refresh()
		check(ui.buttons[closed].text.is_empty() and ui.buttons[closed].icon!=null and ui.buttons[closed].icon==ui.NewUIAssets.texture("flag"),"explicit flag glyph")
		check((ui.buttons[closed].get_theme_stylebox("normal") as StyleBoxFlat).bg_color==Access.CVD_FILL[Board.Cell.FLAG],"blue flag fill")
		ui.board.flag(closed)
	var hit: int=ui.board._mask.find(1)
	check(hit>=0,"mine available")
	if hit>=0:
		ui.board.reveal(hit)
		ui._refresh()
		check(ui.buttons[hit].text=="×" and ui.buttons[hit].icon==null,"explicit mine glyph")
		check((ui.buttons[hit].get_theme_stylebox("normal") as StyleBoxFlat).bg_color==Access.CVD_FILL[Board.Cell.NEUTRALIZED],"amber mine fill")
	var cvd_snapshot: Dictionary=ui._snapshot_board()
	check(ui._open_pause(),"pause with accessible field")
	ui._show("settings")
	cb=ui.page.find_child("ColorblindSetting",true,false) as Button
	if is_instance_valid(cb): cb.pressed.emit()
	ui._resume_pause()
	check(not ui.colorblind_mode and ui._snapshot_board()==cvd_snapshot,"turning mode off during pause preserves board")
	check(is_equal_approx(float(game.crt_material.get_shader_parameter("colorblind_mode")),0.0),"original green CRT palette restored immediately")
	check(not game.live.colorblind_mode and game.live.material==null,"original environment materials restored")
	check(ui.buttons[hit].icon!=null if hit>=0 else false,"original mine art restored")
	ui._show("menu")
	for lang in ["en","uk"]:
		TranslationServer.set_locale(lang)
		for id in ["ACC_TITLE","ACC_CONTRAST","ACC_SYMBOLS","ACC_CLEAR","ACC_KEYS","ACC_WARNING","ACC_COLORBLIND","ACC_COLORBLIND_HELP"]:
			check(TranslationServer.translate(id)!=id,"localized accessibility "+lang+" "+id)
	for window in [Vector2(1280,720),Vector2(1920,1080),Vector2(2560,1440),Vector2(3840,2160),Vector2(2560,1080),Vector2(1024,768)]:
		var rect: Rect2=Geometry.fit(window)
		check(rect.position.x>=-0.001 and rect.position.y>=-0.001 and rect.end.x<=window.x+0.001 and rect.end.y<=window.y+0.001,"canvas fits display")
		var physical: Vector2=rect.position+(Geometry.SCREEN.position+Geometry.SCREEN.size*0.5)*rect.size/Geometry.CANVAS
		var local: Vector2=(physical-rect.position)*Geometry.CANVAS/rect.size-Geometry.SCREEN.position
		check(Geometry.to_raster(local).distance_to(Vector2(Geometry.RASTER)*0.5)<0.01,"unchanged click mapping")
	game.queue_free()
	print("ACCESSIBILITY_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
