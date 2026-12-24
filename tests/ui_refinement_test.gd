extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const ClassicUI=preload("res://scripts/ui/classic_ui.gd")
const Board=preload("res://scripts/board/state.gd")
const Economy=preload("res://scripts/run/economy.gd")
const Profiles=preload("res://scripts/board/profiles.gd")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("UI_REFINEMENT FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func press(ui: UI,name: String) -> void:
	var b:=ui.page.find_child(name,true,false) as Button
	check(is_instance_valid(b) and not b.disabled,"interactive "+name)
	if is_instance_valid(b) and not b.disabled: b.pressed.emit()
func collect(node: Node, result: Array[Control]) -> void:
	if node is Control and node.is_visible_in_tree() and (node is Button or node is LineEdit or node is HSlider): result.append(node)
	for child in node.get_children(): collect(child,result)
func layout(ui: UI,name: String) -> void:
	await process_frame
	var controls: Array[Control]=[]
	collect(ui.page,controls)
	var safe:=Rect2(45,28,1336,908)
	for i in range(controls.size()):
		var rect: Rect2=controls[i].get_global_rect()
		if ui.screen=="game" and is_instance_valid(ui.progress_fill):
			check(not rect.intersects(ui.recovered.get_global_rect()) and not rect.intersects(ui.progress_fill.get_parent().get_global_rect()),"controls clear progress "+name)
		check(safe.encloses(rect),"safe CRT bounds "+name+" "+str(controls[i].name))
		for j in range(i):
			check(not rect.intersects(controls[j].get_global_rect()),"no control overlap "+name+" "+str(controls[i].name)+" "+str(rect)+" / "+str(controls[j].name)+" "+str(controls[j].get_global_rect()))
func run() -> void:
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	ui.sessions=1
	ui.tutorial_done=4
	var stable_font: Font=ui.theme.default_font
	check(ui.page.has_node("MenuVersion"),"main menu version")
	ui._show("settings")
	check(not ui.page.has_node("MenuVersion"),"version hidden in settings")
	press(ui,"NeighborRuleSetting")
	check(ui.preferred_rule==1,"neighbor setting cycles")
	for i in range(5): press(ui,"NeighborRuleSetting")
	check(ui.preferred_rule==0,"neighbor setting wraps")
	ui._show("menu")
	for lang in ["en","uk"]:
		ui.is_uk=lang=="uk"
		TranslationServer.set_locale(lang)
		for key in ["REF_VIDEO","REF_PROFILE_GUIDED","REF_RECOMMENDED","REF_BOARD","REF_PROFILE_DESC_0","REF_PROFILE_DESC_1","REF_PROFILE_DESC_2","REF_PROFILE_DESC_3","REF_CLASSIC_START","REF_CLASSIC_RESTART","REF_CLASSIC_PREVIEW","REF_MINES","REF_FLAGS","REF_OPENED","REF_PAUSE","REF_PAUSE_CONTINUE","REF_EXIT_LEVEL","REF_YOUR_HEALTH","REF_NEXT"]:
			check(TranslationServer.translate(key)!=key,"localized "+lang+" "+key)
		for scale_value in [0.75,1.0,1.25,1.5]:
			ui.text_scale=scale_value
			ui.theme=ui._terminal_theme()
			check(ui.theme.default_font==stable_font,"same font resource across text scale and locale changes")
			ui._show("menu")
			check(is_instance_valid(ui.header_title) and ui.tutorial_done==4,"menu branding and tutorial preserved")
			await layout(ui,"menu "+lang)
			ui._show("settings")
			for tab in ["audio","settings"]:
				press(ui,"SettingsTab_"+tab)
				check(ui.screen==tab,"category "+tab)
				check(ui.header_title.text==ui.tr("VIS_SETTINGS"),"Figma settings title")
				check(ui.page.find_child("SettingsBack",true,false).get_rect()==Rect2(124,835,250,57),"Figma settings back rect")
				var active:=ui.page.find_child("SettingsTab_"+tab,true,false) as Button
				check(is_instance_valid(active) and active.disabled,"selected category")
				await layout(ui,tab+" "+lang)
			press(ui,"SettingsBack")
			check(ui.screen=="menu","settings return menu")
			ui._show("modes")
			check(not is_instance_valid(ui.header_title) and not is_instance_valid(ui.header_cursor),"protocol logo removed")
			await layout(ui,"modes "+lang)
			ui._show("profiles")
			check(ui.header_title.text==ui.tr("VIS_DIFFICULTY"),"Figma difficulty title")
			for i in range(4):
				ui._profile_details(i)
				check(ui.profile_hearts.current==Profiles.HP[i] and ui.profile_hearts.maximum==Profiles.HP[i] and ui.profile_detail.text.contains(str(Profiles.MINES[i])),"profile config "+str(i))
			await layout(ui,"profiles "+lang)
			ui._show("challenges")
			check(ui.page.find_child("LabCard_LOOP",true,false).get_rect()==Rect2(124,335,540,76),"Figma lab grid")
			await layout(ui,"lab "+lang)
			ui._show("collection")
			check(ui.page.find_child("CollectionRecords",true,false).get_rect()==Rect2(124,350,1170,110),"Figma collection geometry")
			await layout(ui,"collection "+lang)
		ui.text_scale=1.0
		ui.theme=ui._terminal_theme()
	var seeds: Dictionary={}
	for i in range(16):
		ui._start_profile(1,false,false,true)
		check(not seeds.has(ui.active_seed),"new run has fresh random seed")
		seeds[ui.active_seed]=true
		check(ui.seed_input.text==str(ui.active_seed) and not ui.seed_input.visible and not ui.page.find_child("GameSeedCaption",true,false).visible,"new run seed internal and hidden")
	ui._reveal(0)
	check(ui.active_seed==int(ui.seed_input.text),"first click keeps selected run seed")
	check(ui.board!=null,"real main field")
	var before: Dictionary=ui._snapshot_board()
	var board_ref: Board=ui.board
	ui._request_profile(3,true,false)
	await layout(ui,"confirm")
	var cancel:=ui.page.find_child("ConfirmCancel",true,false) as Button
	var replace:=ui.page.find_child("ConfirmAction",true,false) as Button
	check(cancel.position.x<replace.position.x and cancel.position.y==replace.position.y and cancel.size==replace.size and cancel.has_focus(),"horizontal safe confirmation")
	press(ui,"ConfirmCancel")
	check(ui._snapshot_board()==before,"cancel preserves board")
	ui._show("game")
	check(not is_instance_valid(ui.header_title) and ui.status.get_parent().name=="GameHud","system message retained inside Figma sidebar")
	check(ui.grid.get_rect()==Rect2(515,88,786,786),"Figma 786px field geometry")
	check(ui.hint_button.get_global_rect()==Rect2(96,527,370,62) and ui.rewind_button.get_global_rect()==Rect2(96,627,370,46),"Figma sidebar action geometry")
	check(ui.health_hearts.current==ui.board.hp and ui.health_hearts.maximum==ui._max_hp(),"real HP hearts")
	check(absf(ui.progress_target-362.0*float(ui.board.opened)/float(ui.board.cells.size()-ui.board.mine_total))<0.01,"real progress target")
	await layout(ui,"game")
	for scale_value in [0.75,1.0,1.25,1.5]:
		ui.text_scale=scale_value
		ui.theme=ui._terminal_theme()
		ui._show("game")
		await layout(ui,"advanced HUD scale "+str(scale_value))
		check(not ui.seed_input.visible and ui.seed_input.focus_mode==Control.FOCUS_NONE and not ui.page.find_child("GameSeedCaption",true,false).visible,"seed hidden at scale "+str(scale_value))
		check(ui._snapshot_board()==before,"HUD scale preserves active board")
	ui.text_scale=1.0
	ui.theme=ui._terminal_theme()
	ui._show("game")
	var original_page: Control=ui.page
	check(ui.back_shortcut() and ui.screen=="pause" and not original_page.can_process(),"ESC pauses same page")
	check(not ui._open_pause(),"no stacked pause")
	ui._reveal(1)
	check(ui._snapshot_board()==before,"no move during pause")
	await layout(ui,"pause")
	var caption:=ui.page.find_child("PauseCaption",true,false) as Label
	check(caption.get_rect().get_center()==Vector2(317,61) and caption.vertical_alignment==VERTICAL_ALIGNMENT_CENTER,"centered pause caption")
	press(ui,"PauseSettings")
	check(ui.screen=="settings" and ui.pause_origin=="game","settings opened from pause")
	press(ui,"LanguageSetting")
	press(ui,"SettingsBack")
	check(ui.screen=="pause","back to pause")
	press(ui,"PauseContinue")
	check(ui.screen=="game" and ui.board==board_ref and ui._snapshot_board()==before,"settings/continue preserves actual field")
	check(ui.back_shortcut() and ui.back_shortcut() and ui.screen=="game","ESC toggles pause")
	ui.back_shortcut()
	press(ui,"PauseExitLevel")
	check(ui.screen=="menu" and ui._snapshot_board()==before,"exit keeps existing run")
	ui._show("classic")
	for i in range(3):
		var view:=ui.page.get_child(ui.page.get_child_count()-1) as ClassicUI
		check(is_instance_valid(view) and not view.playing,"classic setup")
		view._size(i)
		check(not view.seed_edit.visible and view.seed_edit.focus_mode==Control.FOCUS_NONE and not view.body.find_child("ClassicSeedCaption",true,false).visible,"Classic seed hidden")
		check(view.selected_seed.is_valid_int() and view.selected_seed.to_int()!=ui.classic.seed_value,"new Classic setup uses fresh seed")
		check(view.timer_button.get_global_rect()==Rect2(794,241,180,60),"Figma Classic timer rect")
		check(view.tiles.size()==Profiles.SIZES[i]*Profiles.SIZES[i],"preview dimensions")
		for tile in view.tiles: check(tile.disabled,"preview tile inactive")
		var prior: Board=ui.classic.board
		view._move(0,"reveal")
		check(ui.classic.board==prior,"preview cannot start board")
		view.seed_edit.text="4321"
		view.seed_edit.text_changed.emit("4321")
		view.selected_timer=i!=1
		view.refresh()
		var back:=view.body.find_child("ClassicBack",true,false) as Button
		check(back.position.y==view.start_button.position.y and back.position.x<view.start_button.position.x,"classic bottom navigation")
		await layout(ui,"classic setup "+str(i))
		view._start()
		check(ui.screen=="classic_play" and ui.classic.profile==i and ui.classic.seed_value==4321,"explicit Classic start")
		view=ui.page.get_child(ui.page.get_child_count()-1) as ClassicUI
		check(view.playing and view.seed_edit==null and view.timer_button==null and view.timer_readout.visible==(i!=1),"separate game controls")
		check(view.body.find_child("ClassicRestart",true,false).get_global_rect()==Rect2(80,805,300,65),"Figma Classic restart rect")
		view._move(0,"reveal")
		check(ui.classic.board!=null,"active tile generates certified board")
		view._process(2.0)
		var time: float=ui.classic.elapsed
		var field: Board=ui.classic.board
		ui.back_shortcut()
		view._process(3.0)
		view._move(1,"flag")
		check(ui.classic.elapsed==time and ui.classic.board==field,"classic timer paused")
		ui.back_shortcut()
		check(ui.screen=="classic_play","classic resume")
		await layout(ui,"classic play "+str(i))
		view._retry()
		check(ui.classic.board==null and ui.classic.elapsed==0.0 and ui.classic.seed_value==4321,"restart resets only classic")
		ui._show("classic")
	check(ui._snapshot_board()==before,"classic never mutates main run")
	ui._start_profile(1,true,false,true)
	check(ui.screen=="campaign_intro" and ui.back_shortcut() and ui.screen=="pause","pause on act intro")
	ui.back_shortcut()
	check(ui.screen=="campaign_intro","act intro restored")
	ui.campaign.acknowledge(1)
	ui.sector_number=2
	ui.economy.begin_sector(2)
	ui._show("game")
	check(ui.screen=="shop" and ui.economy.reward_choices.size()==3,"three free choices")
	check(not is_instance_valid(ui.header_title) and is_instance_valid(ui.page.find_child("RewardHealthHearts",true,false)),"reward hearts replace logo")
	await layout(ui,"reward")
	ui.back_shortcut()
	press(ui,"PauseSettings")
	press(ui,"SettingsBack")
	press(ui,"PauseContinue")
	check(ui.screen=="shop","reward overlay preserved")
	press(ui,"RewardContinue")
	check(ui.screen=="game" and ui.economy.reward_skipped and ui.economy.owned.is_empty(),"optional reward skip")
	var restored:=Economy.new()
	restored.reset(ui.profile)
	restored.restore(ui.economy.snapshot(),2,false)
	check(restored.reward_skipped and not restored.claim_reward(restored.reward_choices[0]),"skip persists and cannot be reclaimed")
	ui._show("menu")
	ui._continue_run()
	check(ui.screen=="game" and ui.economy.reward_skipped,"resume does not reopen skipped reward")
	ui._start_profile(0,true,false,true)
	ui.campaign.acknowledge(1)
	ui._show("game")
	check(is_instance_valid(ui.guide_label) and ui.guide_label.visible,"guided HUD layout available")
	await layout(ui,"guided HUD before first move")
	var hud:=ui.status.get_parent() as Control
	var track:=ui.progress_fill.get_parent() as Control
	check(hud.position==Vector2(80,88) and hud.size.x==405 and hud.get_rect().end.y==ui.grid.get_rect().end.y and hud.get_rect().end.x+30<=ui.grid.position.x,"HUD inset and field gutter")
	check(ui.guide_label.get_rect().end.y+16<=ui.recovered.position.y,"guide clears progress caption")
	check(ui.recovered.get_rect().end.y<=track.position.y and track.position.y==386,"caption above lowered progress bar")
	ui._reveal(0)
	await layout(ui,"guided HUD after first move")
	check(ui.guide_label.get_rect().end.y+16<=ui.recovered.position.y,"updated guide clears progress caption")
	for locale in ["uk","en"]:
		TranslationServer.set_locale(locale)
		for key in ["GUIDE_FIRST","GUIDE_NUMBERS","GUIDE_HIT","GUIDE_HINT","GUIDE_PHANTOM","GUIDE_ECHO","GUIDE_WATCHER","GUIDE_WIN","GUIDE_LOSS"]:
			ui._set_field_guide_text(ui.tr(key))
			await process_frame
			check(ui.guide_label.get_rect().end.y+16<=ui.recovered.position.y,"guide clearance "+locale+" "+key)
			check(ui.guide_label.get_visible_line_count()==ui.guide_label.get_line_count(),"complete guide "+locale+" "+key)
	ui.text_scale=UI.DEFAULT_TEXT_SCALE
	ui._start_profile(1,false,false,true)
	var base_hints: int=ui._hint_limit()
	ui.economy.owned.assign(["ASSISTANT"])
	ui._refresh()
	check(not ui.credit_label.visible and ui._hint_limit()==base_hints+2,"assistant hidden but active")
	ui._reveal(0)
	var field_before: Dictionary=ui._snapshot_board()
	ui._open_pause()
	var default_caption:=ui.page.find_child("PauseCaption",true,false) as Label
	check(default_caption.get_theme_font_size("font_size")==roundi(40*ui.text_scale)+4,"four extra pixels at default scale")
	press(ui,"PauseSettings")
	press(ui,"NeighborRuleSetting")
	press(ui,"SettingsBack")
	press(ui,"PauseContinue")
	check(ui.screen=="game" and ui.board.rule==UI.Rules.Rule.CROSS,"rule applied on resume")
	check(ui.board.cells==field_before["cells"] and ui.board.hp==field_before["hp"],"rule preserves field and health")
	ui.queue_free()
	print("UI_REFINEMENT_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
