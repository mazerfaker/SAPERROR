extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Menu=preload("res://scenes/ui/main_menu.tscn")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("EDITABLE_MENU FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	var reference:=Menu.instantiate() as Control
	for locale in ["en","uk"]:
		TranslationServer.set_locale(locale)
		ui._show("menu")
		check(ui.page.scene_file_path=="res://scenes/ui/main_menu.tscn","actual authored scene")
		for name in ["ContinueButton","NewGameButton","TutorialButton","SettingsButton","PowerOff","LabButton","CollectionButton","BootCaption","Tagline","TerminalHeaderTitle","Divider"]:
			var authored:=reference.get_node(name) as Control
			var live:=ui.page.get_node(name) as Control
			check(live.get_rect().is_equal_approx(authored.get_rect()),"editable rect retained "+name)
		for pair in [["NewGameButton","modes"],["TutorialButton","tutorial"],["SettingsButton","settings"],["LabButton","challenges"],["CollectionButton","collection"]]:
			var button:=ui.page.get_node(pair[0]) as Button
			check(button.text==TranslationServer.translate(str(button.get_meta("translation_key"))),"localized "+pair[0])
			var before: int=ui.audio.ui_click_requests
			button.pressed.emit()
			check(ui.screen==pair[1] and ui.audio.ui_click_requests==before+1,"real action and SFX "+pair[0])
			ui._show("menu")
		ui.sessions=7
		ui.wins=4
		ui.losses=2
		ui._show("menu")
		var stats:=ui.page.get_node("Statistics") as Label
		check(stats.visible and stats.text.contains("7") and stats.text.contains("4"),"live statistics")
		ui._start_profile(1)
		ui._reveal(0)
		ui._show("menu")
		var resume:=ui.page.get_node("ContinueButton") as Button
		check(not resume.disabled,"existing run enables continue")
		var snapshot: Dictionary=ui._snapshot_board()
		resume.pressed.emit()
		check(ui.screen=="game" and ui._snapshot_board()==snapshot,"continue retains run")
		await process_frame
	reference.free()
	ui.queue_free()
	await process_frame
	print("EDITABLE_MENU_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
