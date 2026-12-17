extends SceneTree
const Scene=preload("res://scenes/game/gameplay.tscn")
const ClassicUI=preload("res://scripts/ui/classic_ui.gd")
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Geo=preload("res://scripts/ui/crt_geometry.gd")
var checks: int=0
var failures: int=0
var frames: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("UI_RENDER FAIL: ",msg)
func _initialize() -> void:
	create_timer(480.0).timeout.connect(func(): printerr("UI_RENDER timeout"); quit(1))
	call_deferred("run")
func capture(game,vp: SubViewport,name: String) -> void:
	game._process(0.016)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image=vp.get_texture().get_image()
	check(image.get_size()==vp.size and not image.is_empty(),"native image "+name)
	var result: Error=image.save_png("res://build/logs/ui-refinement/"+name+".png")
	check(result==OK,"saved screenshot "+name)
	if result==OK: frames+=1
	var native: Image=game.raster.get_texture().get_image()
	check(native.get_size()==Vector2i(1426,962),"native CRT reference geometry "+name)
	var native_result: Error=native.save_png("res://build/logs/ui-refinement/native/"+name+".png")
	check(native_result==OK,"saved raw CRT "+name)
func esc(game) -> void:
	# Exercise the actual viewport input path without artificially restoring focus.
	game.display.release_focus()
	for down in [true,false]:
		var key:=InputEventKey.new()
		key.keycode=KEY_ESCAPE
		key.physical_keycode=KEY_ESCAPE
		key.pressed=down
		game.get_viewport().push_input(key,true)
func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/logs/ui-refinement/native"))
	var vp:=SubViewport.new()
	vp.size=Vector2i(1920,1080)
	vp.size_2d_override=Vector2i(1920,1080)
	vp.size_2d_override_stretch=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var game=Scene.instantiate()
	game.skip_first_launch_warning=true
	vp.add_child(game)
	game._finish_boot()
	game.set_process(false)
	var ui: UI=game.ui
	ui.session_path="user://ui_render_%d.cfg" % OS.get_process_id()
	ui.colorblind_mode=false
	ui.amount=0.45
	ui.glass=true
	ui.clear_display=false
	ui.glitches=false
	ui.global_amount=0.0
	ui.reduced=false
	ui.flicker=false
	game._set_effects(0.45,true,false,false,0.0,false)
	# Explicitly exercise the startup picker on the native CRT; normal QA boot
	# bypasses the production first-launch flow so existing fixtures stay intact.
	ui.startup_language_pending=true
	ui._show("startup_language")
	ui._select_startup_language(false)
	await capture(game,vp,"en_00_startup_language")
	ui._select_startup_language(true)
	await capture(game,vp,"uk_00_startup_language")
	ui.startup_language_pending=false
	ui._show("menu")
	var live_id: int=game.live.get_instance_id()
	var player_id: int=game.live.player.get_instance_id()
	for lang in ["en","uk"]:
		ui.is_uk=lang=="uk"
		TranslationServer.set_locale(lang)
		ui.sessions=1
		ui._show("menu")
		await capture(game,vp,lang+"_01_menu")
		ui._show("challenges")
		await capture(game,vp,lang+"_13_lab")
		for kind in ["LOOP","DOUBLE","WATCHER","LIAR","MIMIC","NULL","INSTABILITY","MAGNET"]:
			ui._start_challenge(kind)
			await capture(game,vp,lang+"_15_lab_"+kind.to_lower())
		ui._show("tutorial")
		for lesson in range(9):
			await capture(game,vp,lang+"_16_tutorial_"+str(lesson+1))
			if lesson<8: ui.tutorial._next()
		ui._start_profile(1,true,false,true)
		for sector in [3,6,9,10]:
			ui.sector_number=sector
			ui.pending_sector=true
			ui._show("campaign_boss")
			check(is_instance_valid(ui.active_trial) and ui.active_trial.model.valid,"actual campaign boss "+str(sector))
			await capture(game,vp,lang+"_17_boss_"+str(sector))
		ui._show("menu")
		ui._show("collection")
		await capture(game,vp,lang+"_14_collection")
		# Freeze room animation only for the paired color comparison.
		var room_automatic: bool=game.live.automatic
		game.live.automatic=false
		for tab in ["settings","audio","accessibility"]:
			ui._show(tab)
			await capture(game,vp,lang+"_02_"+tab)
		# Compare the actual rendered CRT, not just the saved setting.
		var standard: Image=vp.get_texture().get_image()
		var colorblind_button:=ui.page.find_child("ColorblindSetting",true,false) as Button
		check(is_instance_valid(colorblind_button),"colorblind toggle available "+lang)
		if is_instance_valid(colorblind_button):
			colorblind_button.pressed.emit()
		await capture(game,vp,lang+"_02_accessibility_colorblind")
		var accessible: Image=vp.get_texture().get_image()
		var change: float=0.0
		for row in range(12):
			for column in range(12):
				var sample:=Vector2i(Geo.SCREEN.position+Geo.SCREEN.size*Vector2(0.25+float(column)*0.045,0.25+float(row)*0.045))
				var original: Color=standard.get_pixelv(sample)
				var alternate: Color=accessible.get_pixelv(sample)
				change+=(alternate.b-alternate.r)-(original.b-original.r)
		check(change/144.0>0.005,"visible cool CRT palette "+lang)
		var room_green: float=0.0
		var room_change: float=0.0
		for row in range(24):
			for column in range(40):
				var point:=Vector2((float(column)+0.5)*48.0,(float(row)+0.5)*45.0)
				if Geo.SCREEN.grow(12.0).has_point(point): continue
				var sample:=Vector2i(point)
				var original: Color=standard.get_pixelv(sample)
				var alternate: Color=accessible.get_pixelv(sample)
				var green: float=maxf(original.g-maxf(original.r,original.b),0.0)
				if green<0.015: continue
				room_green+=green
				room_change+=(alternate.b-alternate.r)-(original.b-original.r)
		check(room_green>0.05 and room_change>room_green*0.25,"visible room palette beyond CRT with decorative grade disabled "+lang)
		colorblind_button=ui.page.find_child("ColorblindSetting",true,false) as Button
		if is_instance_valid(colorblind_button): colorblind_button.pressed.emit()
		check(not ui.colorblind_mode and game.live.material==null,"original display and room palette restored "+lang)
		game.live.automatic=room_automatic
		ui._show("modes")
		await capture(game,vp,lang+"_03_protocol")
		ui.campaign_selected=true
		ui._show("profiles")
		await capture(game,vp,lang+"_07_profiles")
		ui._profile_details(3)
		await capture(game,vp,lang+"_07_hardcore")
		ui._start_profile(1,false,false,true)
		ui._reveal(0)
		ui._request_profile(1,true,false)
		await capture(game,vp,lang+"_08_confirm")
		# Capture complete narrative, not the first animation frame.
		ui.reduced=true
		ui._start_profile(1,true,false,true)
		await capture(game,vp,lang+"_09_act_intro")
		ui.reduced=false
		ui.campaign.acknowledge(1)
		ui._show("game")
		ui._reveal(0)
		await capture(game,vp,lang+"_10_game_hud")
		var before: Dictionary=ui._snapshot_board()
		var clock: float=game.live.clock.time_ms
		esc(game)
		check(ui.screen=="pause","actual ESC key opens overlay")
		await capture(game,vp,lang+"_09_pause")
		var tile: Button=ui.buttons[1]
		var point: Vector2=tile.get_global_rect().get_center()
		for down in [true,false]:
			var click:=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=point
			click.global_position=point
			click.pressed=down
			game.raster.push_input(click,true)
		await process_frame
		check(ui._snapshot_board()==before,"native overlay blocks pointer")
		ui._show("settings")
		await capture(game,vp,lang+"_09_pause_settings")
		ui._settings_back()
		esc(game)
		check(ui.screen=="game" and ui._snapshot_board()==before,"ESC returns exact game state")
		check(game.live.get_instance_id()==live_id and game.live.player.get_instance_id()==player_id and game.live.clock.time_ms>clock,"live scene and clock survive pause")
		ui.board=null
		ui.sector_number=2
		ui.sector_ready=true
		ui.pending_sector=false
		ui.economy.begin_sector(2)
		ui._show("game")
		await capture(game,vp,lang+"_12_reward")
		# Real UI with controlled progression fixtures, not a static board mock.
		ui.reduced=true
		ui._start_profile(1,true,false,true)
		for sector in [4,7,10]:
			ui.sector_number=sector
			ui._show("campaign_intro")
			await capture(game,vp,lang+"_18_act_"+str(sector))
		for sector in [2,5,8]:
			ui.sector_number=sector
			ui.pending_sector=true
			ui._show("campaign_route")
			await capture(game,vp,lang+"_19_route_"+str(sector))
			ui._show("campaign_archive")
			await capture(game,vp,lang+"_20_record_"+str(sector))
		ui.campaign.cleared.assign([3,6,9,10])
		ui.sector_number=10
		ui.campaign.records.clear()
		ui._show("ending_choice")
		await capture(game,vp,lang+"_21_final_locked")
		ui.campaign.records.assign(["MEMORY_02","MEMORY_05","MEMORY_08"])
		ui._show("ending_choice")
		await capture(game,vp,lang+"_21_final_trial")
		ui.campaign.rewrite_done=true
		ui._show("ending_choice")
		await capture(game,vp,lang+"_21_final_ready")
		for id in ["SHUTDOWN","CONTAINMENT","REWRITE"]:
			ui.campaign.ending=""
			ui._choose_ending(id)
			check(ui.screen=="ending_scene" and ui.campaign.ending==id,"real ending selection")
			await capture(game,vp,lang+"_22_ending_"+id.to_lower())
		ui.collection.archives.assign(["MEMORY_02","MEMORY_05","MEMORY_08"])
		ui._show("gallery")
		await capture(game,vp,lang+"_23_gallery")
		ui._show("archives")
		await capture(game,vp,lang+"_24_archives")
		ui._start_profile(1,false,false,true)
		ui._reveal(0)
		for i in range(ui.board.cells.size()):
			if ui.board._mask[i]==0 and not ui.board.finished(): ui.board.reveal(i)
		if not is_instance_valid(ui.outcome_banner): ui._after_action()
		check(ui.board.won() and is_instance_valid(ui.outcome_banner),"actual winning result")
		await capture(game,vp,lang+"_25_round_won")
		ui._start_profile(3,false,false,true)
		ui._reveal(0)
		for i in range(ui.board.cells.size()):
			if ui.board._mask[i]==1 and not ui.board.finished(): ui.board.reveal(i)
		if not is_instance_valid(ui.outcome_banner): ui._after_action()
		check(ui.board.finished() and not ui.board.won() and is_instance_valid(ui.outcome_banner),"actual losing result")
		await capture(game,vp,lang+"_25_round_lost")
		ui.reduced=false
		ui._show("classic")
		for i in range(3):
			var view:=ui.page.get_child(ui.page.get_child_count()-1) as ClassicUI
			view._size(i)
			view.selected_timer=i!=1
			view.refresh()
			await capture(game,vp,lang+"_04_classic_setup_"+str(i))
			view._start()
			view=ui.page.get_child(ui.page.get_child_count()-1) as ClassicUI
			view._move(0,"reveal")
			await capture(game,vp,lang+"_06_classic_play_"+str(i))
			ui._show("classic")
		ui._show("menu")
	# Native framebuffer captures at two other 16:9 sizes; mathematical input mapping
	# for every supported preset remains covered by visual/accessibility regression suites.
	for res in [Vector2i(1280,720),Vector2i(2560,1440)]:
		vp.size=res
		ui._start_profile(1,false,false,true)
		ui._reveal(0)
		await capture(game,vp,"resolution_%dx%d_game" % [res.x,res.y])
	check(frames==128,"all requested screenshots captured")
	print("UI_RENDER_QA failures=",failures," checks=",checks," screenshots=",frames)
	game.queue_free()
	quit(0 if failures==0 else 1)
