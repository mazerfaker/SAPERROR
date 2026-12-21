extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Challenge=preload("res://scripts/board/anomaly_challenge.gd")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FIGMA_STAGE3 FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func controls(node: Node, result: Array[Control]) -> void:
	if node is Button and node.is_visible_in_tree(): result.append(node)
	for child in node.get_children(): controls(child,result)
func layout(ui: UI,where: String) -> void:
	await process_frame
	var buttons: Array[Control]=[]
	controls(ui.page,buttons)
	var safe:=Rect2(45,28,1336,908)
	for i in range(buttons.size()):
		var rect: Rect2=buttons[i].get_global_rect()
		check(safe.encloses(rect),"safe "+where+" "+str(buttons[i].name))
		for j in range(i): check(not rect.intersects(buttons[j].get_global_rect()),"no overlap "+where)
func run() -> void:
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	for lang in ["en","uk"]:
		ui.is_uk=lang=="uk"
		TranslationServer.set_locale(lang)
		for scale_value in [1.0,1.5]:
			ui.text_scale=scale_value
			ui.theme=ui._terminal_theme()
			ui._show("tutorial")
			check(ui.header_title.text==ui.tr("VIS_TUTORIAL").to_upper(),"tutorial header")
			for lesson in range(9):
				check(ui.tutorial.step==lesson and ui.tutorial.tiles.size()==(0 if lesson==7 else 16),"unchanged lesson model")
				await layout(ui,lang+" lesson "+str(lesson))
				if lesson<8: ui.tutorial._next()
			for kind in Challenge.KINDS:
				ui._start_challenge(kind)
				var trial=ui.active_trial
				check(trial.model.valid and trial.tiles.size()==25,"real authored trial "+kind)
				check(ui.header_emblem_slot.position==Vector2(1236,44),"header slot "+kind)
				check(not trial.info.visible and trial.back_button.position.x==18 and trial.retry_button.position.y>=trial.readout.get_rect().end.y,"authored navigation "+kind)
				await layout(ui,lang+" lab "+kind)
				check(trial.readout.get_visible_line_count()==trial.readout.get_line_count(),"full trial text "+kind)
				trial.restart()
				check(trial.model.actions==0 and trial.tiles.size()==25,"repeat "+kind)
			ui._start_profile(1,true,false,true)
			for sector in [3,6,9,10]:
				ui.sector_number=sector
				ui.pending_sector=true
				ui._show("campaign_boss")
				var trial=ui.active_trial
				check(is_instance_valid(trial) and trial.model.valid,"real campaign trial sector="+str(sector)+" boss="+ui.campaign.boss_pending(sector)+" kind="+trial.kind+" notice="+trial.model.notice)
				if not is_instance_valid(trial) or not trial.model.valid: continue
				check(trial.figma_sidebar==trial.uses_reworked_boss_mode,"boss presentation matches encounter type")
				check(trial.tiles.size()==(144 if trial.uses_reworked_boss_mode and sector==10 else (64 if trial.uses_reworked_boss_mode else 25)),"real boss field size")
				if trial.figma_sidebar: check(trial.sidebar.size==Vector2(405,743),"sidebar dimensions")
				var expected_slot: Rect2=preload("res://scripts/ui/boss_emblem.gd").CAMPAIGN_SLOTS[trial.boss_identity]
				check(ui.header_emblem_slot.get_rect().is_equal_approx(expected_slot),"approved campaign emblem slot")
				check(trial.emblem.size.is_equal_approx(expected_slot.size),"emblem fits native host")
				if trial.figma_sidebar: check(trial.board_grid.size==Vector2.ONE*(726.0 if sector==10 else 708.0),"approved field slot")
				check(trial.proceed_button.disabled==not trial.model.won(),"real continue gate")
				var model=trial.model
				await layout(ui,lang+" boss "+str(sector))
				check(ui.back_shortcut() and ui.screen=="pause","boss ESC pause")
				check(ui.back_shortcut() and ui.active_trial.model==model,"boss resume same model")
			ui._show("menu")
	ui.queue_free()
	await process_frame
	print("FIGMA_STAGE3_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
