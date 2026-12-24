extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Model=preload("res://scripts/board/anomaly_challenge.gd")
const Board=preload("res://scripts/board/state.gd")
const Trial=preload("res://scripts/ui/anomaly_challenge_ui.gd")
const ClassicView=preload("res://scripts/ui/classic_ui.gd")
var failures:=0
var checks:=0
func check(ok: bool,what: String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",what)
func _initialize():
	call_deferred("run")
func run():
	for locale in ["uk","en"]:
		var ui:=UI.new()
		ui.size=Vector2(1426,962)
		ui.session_path="user://v122_%s_%d.cfg" % [locale,OS.get_process_id()]
		root.add_child(ui)
		ui.is_uk=locale=="uk"
		TranslationServer.set_locale(locale)
		ui.player_name="Січ1"
		ui._show("menu")
		check(not ui.page.get_node("BootCaption").text.contains("01"),"menu")
		for kind in ["WATCHER","MIMIC","LIAR","INSTABILITY","DOUBLE","NULL"]:
			ui._start_challenge(kind)
			var trial: Trial=ui.active_trial
			var m:=trial.model
			var b:=m.board()
			check(m.valid,"valid "+kind)
			if kind in ["WATCHER","DOUBLE"]:
				var other:=trial.journal_button if kind=="WATCHER" else trial.layer_button
				check(other.position.y==trial.retry_button.position.y and not other.get_rect().intersects(trial.retry_button.get_rect()),"one row "+kind)
				other.pressed.emit()
				check(m.journal_open if kind=="WATCHER" else m.active_layer==1,"switch "+kind)
			if kind=="INSTABILITY":
				check(trial.layer_button==null and trial.intro_label.position.x==0,"CROSS only")
			if kind in ["NULL","LIAR"]:
				var cell:=b.cells.find(Board.Cell.CLOSED)
				trial._move(cell,true,false)
				check(trial.tiles[cell].icon!=null and trial.tiles[cell].text.is_empty(),"flag "+kind)
			if kind=="MIMIC":
				var mine:=b._mask.find(1)
				var hp:=b.hp
				trial._move(mine,false,false)
				check(not m.done() and b.hp==hp and trial.tiles[mine].text.is_valid_int() and trial.tiles[mine].icon==null,"concealed hit")
				for i in range(b.cells.size()):
					if b.cells[i]==Board.Cell.CLOSED and b._mask[i]==0: trial._move(i,false,false)
				check(m.lost() and not m.won() and trial.tiles[mine].icon!=null,"delayed loss")
			else:
				check(trial.complete_with_protocol() and trial.body.has_node("RoundMessage"),"victory "+kind)
			await process_frame
		ui.classic.start(0,1701)
		ui._show("classic_play")
		var view:=ui.page.get_child(-1) as ClassicView
		view._move(0,"reveal")
		view._move(ui.classic.board._mask.find(1),"reveal")
		check(view.body.has_node("RoundMessage") and view.body.get_node("RoundMessage").get_child(0).text==("Сигнал втрачено :(" if locale=="uk" else "Signal lost :("),"classic loss")
		ui._start_profile(1,false,false,true)
		ui._show("profiles")
		check(ui.profile_detail.text.begins_with("Легко" if locale=="uk" else "Easy"),"easy")
		ui._request_profile(1,false,false)
		var cancel:=ui.page.find_child("ConfirmCancel",true,false) as Button
		var confirm:=ui.page.find_child("ConfirmAction",true,false) as Button
		check(cancel.position.x<confirm.position.x and ui.header_title.text==ui.tr("ENDLESS_TITLE"),"confirm")
		confirm.pressed.emit()
		check(not ui.journal_button.visible and not ui.flag_count.visible and ui.recovered.position.y<220,"HUD")
		ui.seed_input.text="1701"
		ui._reveal(0)
		ui.protocol.prepare(ui.board)
		ui.protocol.advance(ui.board,ui.board.cells.size())
		ui._after_action()
		ui._game_next()
		ui._leave_reward_shop()
		ui._open_pause()
		var stop:=ui.page.find_child("EndRun",true,false) as Button
		check(stop!=null and ui.screen=="pause","end button")
		stop.pressed.emit()
		check(ui.screen=="run_summary" and not ui._has_run() and ui.final_levels==1,"run ended")
		ui.page.find_child("ShowRankings",true,false).pressed.emit()
		check(ui.screen=="leaderboards" and ui.endless_records[0].name=="Січ1","ranking")
		ui.back_shortcut()
		check(ui.screen=="run_summary","back from ranking")
		var path:=ui.session_path
		ui.queue_free()
		await process_frame
		ui=UI.new()
		ui.size=Vector2(1426,962)
		ui.session_path=path
		root.add_child(ui)
		check(not ui._has_run() and ui.endless_records.size()==1 and ui.endless_records[0].levels==1,"rank persisted")
		for sector in [3,4,5,6]:
			ui._start_profile(1,false,false,true)
			ui.sector_number=sector
			ui.economy.begin_sector(sector)
			ui.economy.reward_choices.assign(["ASSISTANT","SECOND_LIFE","STABILIZER"])
			ui._show("game")
			ui._select_reward("STABILIZER")
			ui._leave_reward_shop()
			ui.seed_input.text="1701"
			ui._reveal(0)
			check(ui.anomaly_plan==ui._sector_anomalies() and ui.bag.get("STABILIZER")==1 and not ui.credit_label.visible,"stabilizer "+str(sector))
			ui._begin_protocol()
			ui._process(4.0)
			check(ui.protocol_finished and not ui.next_button.visible,"K-30")
			ui._process(2.0)
			check(ui.sector_number==sector+1,"K-30 automatic")
		ui.queue_free()
		await process_frame
	var hard:=Model.new()
	hard.hardcore=true
	hard.start("LIAR")
	hard.next_lie=1
	for i in range(hard.board().cells.size()):
		if hard.board().cells[i]==Board.Cell.CLOSED and hard.board()._mask[i]==0:
			hard.act(i)
			break
	var states: Array=[]
	for i in hard.corruption: states.append(hard.board().cells[i])
	check(states.has(Board.Cell.CLOSED) and states.has(Board.Cell.OPEN),"hardcore pair")
	var watcher:=Trial.new()
	watcher.size=Vector2(1266,710)
	watcher.emblem_host=Control.new()
	root.add_child(watcher.emblem_host)
	watcher.kind="WATCHER"
	watcher.campaign_encounter=true
	watcher.reworked_encounter=true
	watcher.encounter_seed=1701
	root.add_child(watcher)
	check(watcher.watcher_progress!=null and not watcher.info.visible and watcher.watcher_progress.value==watcher.model.board().opened,"WATCHER progress")
	watcher.emblem_host.queue_free()
	watcher.queue_free()
	await process_frame
	print("PATCH_122 checks=",checks," failures=",failures)
	quit(1 if failures else 0)
