extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Campaign=preload("res://scripts/run/campaign.gd")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FIGMA_STAGE4 FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	ui.reduced=true
	for lang in ["en","uk"]:
		ui.is_uk=lang=="uk"
		TranslationServer.set_locale(lang)
		ui._start_profile(1,true,false,true)
		for sector in [1,4,7,10]:
			ui.sector_number=sector
			var state: Dictionary=ui.campaign.snapshot()
			ui._show("campaign_intro")
			check(ui.header_title.text.begins_with("ACT ") and ui.campaign.snapshot()==state,"act heading and unchanged state")
		for sector in [2,5,8]:
			ui.sector_number=sector
			ui.pending_sector=true
			var state: Dictionary=ui.campaign.snapshot()
			ui._show("campaign_route")
			check(ui.header_title.text==ui.tr("CAM_ROUTE"),"route heading")
			ui._show("campaign_archive")
			check(ui.header_title.text==ui.tr("COL_TITLE_MEMORY_%02d" % sector),"record heading")
			check(ui.campaign.snapshot()==state,"viewing record does not grant key")
		ui.campaign.cleared.assign([3,6,9,10])
		ui.sector_number=10
		for condition in range(3):
			ui.campaign.records.clear()
			if condition>0: ui.campaign.records.assign(["MEMORY_02","MEMORY_05","MEMORY_08"])
			ui.campaign.rewrite_done=condition==2
			ui._show("ending_choice")
			check(ui.header_title.text==ui.tr("CAM_FINAL_CHOICE"),"final heading")
			for id in Campaign.ENDINGS:
				var b:=ui.page.find_child("EndingChoice_"+id,true,false) as Button
				check(is_instance_valid(b) and b.disabled==not ui.campaign.can_end(id),"auth gate "+id)
			var trial:=ui.page.find_child("EndingRewriteTrial",true,false) as Button
			check(is_instance_valid(trial) and trial.disabled==(condition!=1),"rewrite trial gate")
		for id in Campaign.ENDINGS:
			ui.campaign.ending=""
			ui._choose_ending(id)
			check(ui.screen=="ending_scene" and ui.campaign.ending==id and ui.ending_gallery.has(id),"real ending route")
		ui._show("gallery")
		check(ui.header_title.text.ends_with("3/3"),"gallery real count")
		ui.collection.archives.assign(["MEMORY_02","MEMORY_05","MEMORY_08"])
		ui._show("archives")
		check(ui.header_title.text.ends_with("3/3"),"archives real count")
		for won in [true,false]:
			ui._start_profile(1 if won else 3,false,false,true)
			ui._reveal(0)
			for i in range(ui.board.cells.size()):
				if ui.board.finished(): break
				if (ui.board._mask[i]==0)==won: ui.board.reveal(i)
			if not is_instance_valid(ui.outcome_banner): ui._after_action()
			check(ui.board.finished() and ui.board.won()==won,"real board result")
			check(is_instance_valid(ui.outcome_banner),"result view")
			if not is_instance_valid(ui.outcome_banner): continue
			await process_frame
			var review:=ui.outcome_banner.find_child("RoundReviewBoard",true,false) as GridContainer
			check(is_instance_valid(review) and review.get_child_count()==ui.board.cells.size(),"actual board cells")
			check(review.get_rect()==Rect2(124,240,520,520),"result field slot")
			for i in range(ui.board.cells.size()):
				var tile: Node=review.get_child(i)
				var mine_icon: Node=tile.get_node_or_null("MineIcon")
				check(is_instance_valid(mine_icon)==(ui.board.cells[i]==2+1 and not ui.high_contrast),"review shows only revealed mines")
			var hearts=ui.outcome_banner.find_child("RoundHealth",true,false)
			check(hearts.current==ui.board.hp and hearts.maximum==ui._max_hp(),"actual health")
			check(ui.next_button.get_rect()==(Rect2(980,814,314,70) if won else Rect2(740,650,550,70)),"primary action geometry")
			var before: Dictionary=ui._snapshot_board()
			if won:
				var preview:=ui.outcome_banner.find_child("RoundPreview",true,false) as Button
				check(preview==null and ui.outcome_banner.find_child("EndRun",true,false)!=null,"End Run replaces preview")
				check(ui._snapshot_board()==before and ui.sector_number==1,"result leaves board intact")
				ui.next_button.pressed.emit()
				check(ui.sector_number==2,"primary advances through existing route")
			else:
				ui.next_button.pressed.emit()
				check(ui.board==null and ui.run_hp==ui._max_hp(),"retry starts actual fresh run")
	ui.queue_free()
	await process_frame
	print("FIGMA_STAGE4_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
