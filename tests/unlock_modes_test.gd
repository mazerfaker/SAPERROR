extends SceneTree
var game
var ui
var failed:=0
var path:="user://unlock_test_%s.cfg" % OS.get_process_id()
func _initialize():
	call_deferred("run")
func check(ok:bool,label:String):
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func type_code(code:String):
	for ch in code:
		var e:=InputEventKey.new()
		e.physical_keycode=ch.unicode_at(0)
		e.keycode=e.physical_keycode
		e.unicode=ch.to_lower().unicode_at(0)
		e.pressed=true
		root.push_input(e,true)
		e.pressed=false
		root.push_input(e,true)
func load_game():
	game=load("res://scenes/game/gameplay.tscn").instantiate()
	root.add_child(game)
	ui=game.ui
	ui.session_path=path
	ui._load_session()
	ui._show("menu")
func mode_count(enabled:bool):
	var count:=0
	for item in ui.page.get_children():
		if item is Button and item.text in [ui.tr("MODE_FREE_TEN"),ui.tr("MODE_ENDLESS"),ui.tr("CAM_CAMPAIGN"),ui.tr("MODE_CLASSIC")]:
			if item.disabled!=enabled: count+=1
	return count
func run():
	load_game()
	await process_frame
	check(ProjectSettings.get_setting("application/config/version")=="1.2.6","version")
	ui._show("modes")
	check(mode_count(false)==2,"fresh locks")
	type_code("SAPERRORALL")
	check(not ui.cfg.get_value("player","all_modes",false),"ignored outside menu")
	ui._show("menu")
	type_code("SAPERRORALX")
	check(ui.screen=="menu","wrong code")
	type_code("SAPERROR")
	ui._show("modes")
	ui._show("menu")
	type_code("ALL")
	check(ui.screen=="menu","partial input cancelled")
	ui.player_name="Січ1"
	ui._start_profile(1,true,false,true)
	ui.campaign.acknowledge(1)
	ui._show("game")
	ui.seed_input.text="1701"
	ui._reveal(0)
	var before=ui._snapshot_board()
	var story=ui.campaign.snapshot()
	ui._show("menu")
	type_code("SAPERRORALL")
	check(ui.screen=="modes" and mode_count(true)==4,"all modes")
	check(ui._snapshot_board()==before and story==ui.campaign.snapshot() and ui.ending_gallery.is_empty(),"preserved story")
	check(not ui.save_failed,"save")
	game.queue_free()
	await process_frame
	load_game()
	ui._show("modes")
	check(mode_count(true)==4 and ui.ending_gallery.is_empty() and ui.player_name=="Січ1","restart")
	for locale in ["uk","en"]:
		TranslationServer.set_locale(locale)
		ui._show("menu")
		type_code("SAPERRORALL")
		check(ui.screen=="modes" and mode_count(true)==4 and ui.tr("ALL_MODES_READY")!="ALL_MODES_READY",locale)
	game.queue_free()
	await process_frame
	print("UNLOCK_123 failures=",failed)
	quit(1 if failed else 0)
