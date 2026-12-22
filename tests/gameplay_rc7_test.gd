extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Model=preload("res://scripts/board/anomaly_challenge.gd")
const Campaign=preload("res://scripts/run/campaign.gd")
const Board=preload("res://scripts/board/state.gd")
const Tools=preload("res://scripts/board/onboarding_tools.gd")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("RC7 FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	ui._request_profile(1,true,false)
	check(ui.economy.choice_mode and ui.campaign.reworked,"new player-facing start opts into RC7")
	ui.campaign.acknowledge(1)
	ui._show("game")
	ui._reveal(0)
	if ui.board!=null:
		ui.protocol.prepare(ui.board)
		ui.protocol.advance(ui.board,ui.board.cells.size())
		ui._after_action()
	ui._advance_sector()
	check(ui.screen=="shop" and ui.economy.reward_choices.size()==3,"draft before second sector")
	# Fixed offer fixture makes repair and module switching deterministic.
	ui.run_hp=1
	ui.economy.reward_choices.assign(["REPAIR","ASSISTANT","STABILIZER"])
	ui.session_path="user://reward-selection-test-%d.cfg" % OS.get_process_id()
	ui._show("shop")
	var hp: int=ui.run_hp
	var hints: int=ui.hints_left
	var repair:=ui.page.find_child("Reward_REPAIR",true,false) as Button
	repair.pressed.emit()
	check(ui.economy.pending_reward=="REPAIR" and ui.economy.chosen_reward.is_empty() and ui.run_hp==hp,"repair selection is not applied")
	for option in ui.economy.reward_choices:
		var b:=ui.page.find_child("Reward_"+option,true,false) as Button
		check(is_instance_valid(b) and b.disabled==(option=="STABILIZER"),"sector without anomalies cannot waste the stabilizer")
	var assistant:=ui.page.find_child("Reward_ASSISTANT",true,false) as Button
	assistant.pressed.emit()
	check(ui.economy.pending_reward=="ASSISTANT" and ui.economy.owned.is_empty() and ui.run_hp==hp and ui.hints_left==hints,"switch without applying either boost")
	ui._select_reward("ASSISTANT")
	check(ui.economy.pending_reward.is_empty(),"same choice can be deselected")
	ui._select_reward("REPAIR")
	ui._show("menu")
	ui._continue_run()
	check(ui.screen=="shop" and ui.economy.pending_reward=="REPAIR","menu resume keeps editable choice")
	var path: String=ui.session_path
	ui.queue_free()
	ui=UI.new()
	ui.session_path=path
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	ui._continue_run()
	check(ui.screen=="shop" and ui.economy.pending_reward=="REPAIR" and ui.run_hp==hp and ui.economy.chosen_reward.is_empty(),"disk reload keeps pending repair without healing")
	ui._select_reward("STABILIZER")
	ui._select_reward("REPAIR")
	var onward:=ui.page.find_child("RewardContinue",true,false) as Button
	onward.pressed.emit()
	check(ui.screen=="game" and ui.economy.chosen_reward=="REPAIR" and ui.economy.pending_reward.is_empty() and ui.run_hp==hp+1 and ui.economy.owned.is_empty(),"Next applies only final repair")
	ui._select_reward("ASSISTANT")
	ui._leave_reward_shop()
	check(ui.run_hp==hp+1 and ui.economy.chosen_reward=="REPAIR","no duplicate or replacement after confirmation")
	ui._show("menu")
	ui._continue_run()
	check(ui.screen=="game" and ui.economy.chosen_reward=="REPAIR" and ui.run_hp==hp+1,"confirmed reward not reopened")
	ui.queue_free()
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	for profile in range(4):
		for boss in ["WATCHER","LIAR","LOOP","ADMIN"]:
			var model:=Model.new()
			check(model.start_reworked(boss,3,profile,1701,"ASSISTANT"),"certified new boss "+boss+" "+str(profile))
			if not model.valid: continue
			var board: Board=model.board()
			check(board.width==(12 if boss=="ADMIN" else 8) and model.boards.size()==1 and not model.certificates[0].is_empty(),"single certified field "+boss)
			var mines: PackedByteArray=board._mask.duplicate()
			check(model.reward_hint() or board.won(),"assistant offers public hint")
			for step in range(300):
				if model.done(): break
				if not model.corruption.is_empty(): model.restore_signal()
				if not model.reopened.is_empty():
					model.act(int(model.reopened.keys()[0]))
					continue
				var proof: Dictionary=Tools.safe_hint(board.observation([0]))
				if proof.is_empty(): break
				model.act(int(proof["cell"]))
			check(model.won() and board._mask==mines,"public proof wins without moving mines "+boss)
	var cam:=Campaign.new()
	cam.active=true
	cam.streamlined=true
	cam.compact=true
	cam.reworked=true
	cam.boss_choices={3:"WATCHER",6:"LIAR",9:"LOOP"}
	check(cam.advance_phase(3,"WATCHER") and cam.advance_phase(6,"LIAR") and cam.advance_phase(9,"LOOP") and cam.advance_phase(10,"ADMIN"),"one encounter per boss")
	check(cam.loop_phase==2 and cam.admin_phase==3 and cam.can_end("SHUTDOWN"),"final gate on single ADMIN board")
	print("GAMEPLAY_RC7_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
