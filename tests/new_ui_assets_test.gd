extends SceneTree
const Assets=preload("res://scripts/ui/new_ui_assets.gd")
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Campaign=preload("res://scripts/run/campaign.gd")
const Board=preload("res://scripts/board/state.gd")
const IDS := ["ADMIN","DOUBLE","INSTABILITY","LIAR","LOOP","MAGNET","MIMIC","NULL","REWRITE","WATCHER","ENDING_CONTAINMENT","ENDING_REWRITE","ENDING_SHUTDOWN"]
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("NEW_UI_FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	check(ui.theme.default_font.resource_path.ends_with("/PublicPixel.ttf"),"pixel body font")
	check(ui.header_title.get_theme_font("font").resource_path.ends_with("/DotGothic16-Regular.ttf"),"title font")
	ui.ending_gallery.assign(["CONTAINMENT"])
	ui._show("gallery")
	var old_index: int=ui.gallery_index
	var next:=ui.page.find_child("GalleryNext",true,false) as Button
	check(is_instance_valid(next),"native gallery arrow")
	if is_instance_valid(next): next.pressed.emit()
	check(ui.gallery_index==posmod(old_index+1,Campaign.ENDINGS.size()),"carousel advances")
	var locked:=ui.page.find_child("EndingCard_REWRITE",true,false) as Button
	check(is_instance_valid(locked) and locked.disabled,"locked ending not playable")
	var shutdown:=Assets.frames("ENDING_SHUTDOWN")
	check(shutdown.size()==6,"SHUTDOWN works independently of the optional UI archives")
	if shutdown.size()==6:
		for i in range(6):
			check(Assets.frame_at(shutdown,(i+0.5)*Assets.FRAME_SECONDS)==shutdown[i],"SHUTDOWN frame "+str(i))
		check(Assets.frame_at(shutdown,0.85)==shutdown[0],"SHUTDOWN wraps")
	if Assets.has_animation("WATCHER"):
		for id in IDS:
			var frames: Array[Texture2D]=Assets.frames(id)
			check(frames.size()==6,"six original frames "+id)
			if frames.size()==6:
				check(Assets.frame_at(frames,0.15)==frames[1] and Assets.frame_at(frames,0.85)==frames[0],"timing and loop "+id)
				for frame in frames: check(frame.get_size()==frames[0].get_size(),"stable frame geometry "+id)
		ui._launch_boss_intro("WATCHER","challenge")
		check(ui.screen=="boss_intro","separate boss intro")
		var button:=ui.page.find_child("BossIntroContinue",true,false) as Button
		check(is_instance_valid(button),"interactive intro")
		if is_instance_valid(button): button.pressed.emit()
		check(ui.screen=="challenge" and is_instance_valid(ui.active_trial),"intro enters existing playable trial")
		check(Assets.face("PublicPixel")!=null and Assets.face("DigitalNumbers-Regular")!=null,"supplied font resources")
	else:
		print("NEW_UI_QA source archive pending; existing fonts and native controls verified")
	if Assets.texture("heart_full")!=null:
		for id in ["heart_full","heart_empty","flag","gallery_arrow","small_arrow","progress_reference"]: check(Assets.texture(id)!=null,"supplied SVG "+id)
	var mine: Texture2D=Assets.mine_texture()
	check(mine!=null and mine.get_size()==Vector2(52,52),"original mine cropped to occupied square")
	ui.high_contrast=false
	ui._start_profile(1,false,false,true)
	ui._reveal(0)
	var mine_index: int=ui.board._mask.find(1)
	check(mine_index>=0,"actual mine available")
	if mine_index>=0:
		check(ui.buttons[mine_index].icon==null,"hidden mine stays hidden")
		ui.board.reveal(mine_index)
		ui._refresh()
		check(ui.board.cells[mine_index]==Board.Cell.NEUTRALIZED and ui.buttons[mine_index].icon==mine and ui.buttons[mine_index].text.is_empty(),"hit displays supplied mine icon")
		ui.high_contrast=true
		ui._refresh()
		check(ui.buttons[mine_index].icon==null and ui.buttons[mine_index].text=="×","high contrast retains readable mine glyph")
		ui.high_contrast=false
		ui._refresh()
		check(ui.buttons[mine_index].icon==mine,"normal mine icon restored")
	var blip:=UI.TerminalAudio.boss_blip()
	check(blip.format==AudioStreamWAV.FORMAT_8_BITS and blip.get_length()>0.03,"short 8-bit voice")
	for lang in ["uk","en"]:
		TranslationServer.set_locale(lang)
		for id in UI.BossEmblem.ART:
			ui.reduced=false
			ui._launch_boss_intro(id,"campaign_boss")
			check(ui.screen=="boss_intro" and ui.intro_button.tooltip_text.is_empty(),"no dialogue spoilers "+id)
			for variant in range(3):
				var key: String="BOSS_LINE_%s_%d" % [id,variant]
				check(ui.tr(key)!=key and not ui.tr(key).is_empty(),"translated "+key)
			var phrase:=ui.intro_sentence
			check(not phrase.begins_with("BOSS_LINE_") and ui.intro_button.text.length()==1,"localized intro "+id)
			ui._process(3.0)
			check(ui.intro_button.text==phrase,"finished line "+id)
			ui._show("boss_intro")
			check(ui.intro_sentence!=phrase,"avoid consecutive duplicates "+id)
	ui.queue_free()
	await process_frame
	print("NEW_UI_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
