extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Board=preload("res://scripts/board/state.gd")
var failures:=0
var checks:=0
func check(ok: bool,msg: String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",msg)
func _initialize():
	call_deferred("run")
func use(ui: UI,id: String):
	ui._toggle_log()
	check(is_instance_valid(ui.log_overlay) and not ui.page.can_process(),"paused journal "+id)
	ui._use_log(id)
	check(not is_instance_valid(ui.log_overlay) and ui.page.can_process(),"close after "+id)
func run():
	for lang in ["uk","en"]:
		var ui:=UI.new()
		ui.size=Vector2(1426,962)
		ui.session_path="user://p126_%s_%d.cfg" % [lang,OS.get_process_id()]
		root.add_child(ui)
		ui.set_process(false)
		ui.is_uk=lang=="uk"
		ui.player_name="Vergil"
		TranslationServer.set_locale(lang)
		ui._show("settings")
		ui.page.get_node("AchievementsButton").pressed.emit()
		check(ui.screen=="achievements","settings")
		for i in range(40):
			for key in ["GOAL_","BADGE_"]:
				check(ui.tr(key+str(i))!=key+str(i),"translated "+key+str(i))
			ui.badges.award(i)
		for i in range(6):
			ui.badges.select(ui,i,0)
			await process_frame
			if i<3: ui.badges.select(ui,i,5)
		ui._process(0.1)
		check(ui.badges.toast!=null,"toast")
		ui._start_profile(1,true,false,true)
		ui.campaign.acknowledge(1)
		ui._show("game")
		ui._reveal(0)
		check(ui.page.get_node("GameHud").get_rect().end.y==ui.grid.get_rect().end.y,"aligned")
		for b in [ui.hint_button,ui.rewind_button,ui.next_button,ui.status,ui.flag_count,ui.journal_button]:
			check(not b.visible,"hidden "+str(b.name))
		ui.bag={"GUARD":1,"REBOOT":1,"IMPULSE":2,"STABILIZER":3}
		use(ui,"GUARD")
		var hp:=ui.board.hp
		ui._reveal(ui.board._mask.find(1))
		check(not ui.bonus_heart and ui.board.hp==hp,"extra heart")
		use(ui,"REBOOT")
		check(ui.board.hp==hp and ui.board.hits==0,"reboot")
		var open:=ui.board.opened
		use(ui,"IMPULSE")
		check(ui.board.opened>=open+3 and ui.bag.IMPULSE==1,"pulse")
		var copy:=UI.new()
		copy.session_path=ui.session_path
		copy.size=ui.size
		root.add_child(copy)
		check(copy.badges.earned.size()==40 and copy.bag.IMPULSE==1 and copy.board!=null,"saved data")
		copy.queue_free()
		ui._toggle_log()
		for i in range(10):
			ui._render_log(0,i)
			check(ui.tr("DOSSIER_"+ui.Badges.BOSSES[i])!="DOSSIER_"+ui.Badges.BOSSES[i],"dossier")
		ui.back_shortcut()
		check(ui.screen=="game" and ui.page.can_process(),"esc")
		for sector in [2,5,8]:
			ui.sector_number=sector
			ui.pending_sector=true
			ui._show("campaign_archive")
			ui._process(1.0)
			check(ui.speech_index>0 and ui.speech_index<30,"printing")
			ui._open_pause()
			var pos:=ui.speech_index
			ui._process(4.0)
			check(ui.speech_index==pos,"paused printing")
			ui._resume_pause()
			ui._process(100)
			check(ui.screen!="campaign_archive","read")
		for kind in ui.Badges.BOSSES:
			ui.sector_number=10 if kind in ["ADMIN","REWRITE"] else 3
			ui.pending_sector=true
			ui.campaign.cleared.clear()
			ui.campaign.boss_choices[3]=kind
			if kind=="REWRITE": ui.campaign.cleared.assign([3,6,9,10])
			ui._launch_boss_intro(kind,"rewrite_trial" if kind=="REWRITE" else "campaign_boss")
			check(ui.intro_sentence.contains("Vergil") and not ui.intro_sentence.contains("{name}"),"name "+kind)
			ui._process(4.99)
			check(ui.screen=="boss_intro","intro "+kind)
			ui._process(0.02)
			var t:=ui.active_trial
			check(is_instance_valid(t) and t.kind==kind,"boss "+kind)
			if not is_instance_valid(t): continue
			check(t.board_grid.size.x>=744 and not t.readout.visible and not t.retry_button.visible and not t.proceed_button.visible,"layout "+kind)
			ui.bag.STABILIZER=1
			use(ui,"STABILIZER")
			check(ui.bag.STABILIZER==0,"spent "+kind)
			if kind=="DOUBLE":
				t.layer_button.pressed.emit()
				check(t.model.active_layer==1,"second field")
				var b:=t.model.board()
				var old:=b.cells.duplicate()
				t._move(b.cells.find(Board.Cell.CLOSED),true,false)
				use(ui,"UNDO")
				check(b.cells==old,"boss undo")
			await process_frame
		ui.campaign.cleared.assign([3,6,9,10])
		ui._show("ending_choice")
		check(ui.page.find_children("*","Button",true,false).size()==3,"three choices")
		ui._show("classic_play")
		ui._toggle_log()
		check(is_instance_valid(ui.log_overlay),"classic journal")
		ui._close_log()
		ui._start_profile(0,false,false,true)
		ui._reveal(0)
		for i in range(ui.board.cells.size()):
			if ui.board._mask[i]==0: ui._reveal(i)
		check(ui.outcome_banner.name=="Victory","automatic victory")
		await create_timer(2.7).timeout
		check(ui.sector_number==2 and ui.screen=="shop","next sector")
		ui.queue_free()
		await process_frame
	print("PATCH_126 checks=",checks," failures=",failures)
	quit(1 if failures else 0)
