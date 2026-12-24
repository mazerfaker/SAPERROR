extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
var failures:=0
var checks:=0
func check(ok: bool,msg: String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",msg)
func _initialize():
	call_deferred("run")
func run():
	for lang in ["uk","en"]:
		var ui:=UI.new()
		ui.size=Vector2(1426,962)
		ui.session_path="user://patch125_%s_%d.cfg" % [lang,OS.get_process_id()]
		root.add_child(ui)
		ui.set_process(false)
		ui.is_uk=lang=="uk"
		TranslationServer.set_locale(lang)
		ui._start_profile(1,true,false,true)
		for sector in [2,5,8]:
			ui.sector_number=sector
			ui.pending_sector=true
			ui.reduced=sector==8
			ui._show("campaign_route")
			check(ui.page.find_children("*","Button",true,false).size()==2,"route")
			ui._show("campaign_archive")
			check(ui.page.find_children("*","Button",true,false).is_empty(),"no archive buttons")
			var body:=ui.archive_body
			var total:=body.get_total_character_count()
			check(total>50 and not body.text.contains("COL_BODY_"),"record text")
			ui._process(1.0)
			check(body.visible_characters==(total if ui.reduced else ui.speech_index),"typewriter")
			check(ui._open_pause(),"archive pause")
			ui._process(100.0)
			ui._resume_pause()
			check(ui.archive_elapsed==1.0,"pause stops timer")
			while ui.speech_index<total and ui.screen=="campaign_archive": ui._process(0.1)
			check(ui.screen=="campaign_archive" and body.visible_characters==total,"reading pause")
			ui._process(5.1)
			var record:="MEMORY_%02d" % sector
			check(ui.screen!="campaign_archive" and ui.collection.archives.has(record) and ui.campaign.records.count(record)==1,"save "+record)
		ui.sector_number=3
		ui.pending_sector=true
		for kind in ["DOUBLE","MIMIC","NULL","INSTABILITY","MAGNET","WATCHER","LIAR","LOOP","ADMIN"]:
			ui.sector_number=10 if kind=="ADMIN" else 3
			ui.campaign.boss_choices[3]=kind
			ui.reduced=lang=="en"
			if kind=="DOUBLE":
				ui._launch_boss_intro(kind,"campaign_boss")
				ui._process(4.99)
				check(ui.screen=="boss_intro","DOUBLE before 5s")
				ui._process(0.01)
			else: ui._show("campaign_boss")
			await process_frame
			var trial:=ui.active_trial
			check(ui.screen=="campaign_boss" and trial.kind==kind and trial.model.valid,"entry "+kind)
			check(trial.sidebar.get_rect().end.x<trial.board_grid.position.x and not trial.back_button.visible,"layout "+kind)
			check(trial.watcher_progress.visible and not trial.info.visible,"progress "+kind)
			check(not trial.coach.text.begins_with("BOSS_COACH_") and trial.readout.get_line_count()==trial.readout.get_visible_line_count(),"text "+kind)
			for button in [trial.layer_button,trial.scan_button,trial.signal_button,trial.retry_button,trial.proceed_button]:
				if is_instance_valid(button): check(trial.sidebar.get_rect().encloses(button.get_rect()),"controls "+kind)
			if kind=="DOUBLE":
				var value:=trial.watcher_progress.value
				trial.layer_button.pressed.emit()
				check(trial.model.active_layer==1 and trial.watcher_progress.value==value and trial.watcher_progress.max_value==42,"combined fields")
		ui.queue_free()
		await process_frame
	print("PATCH_125 checks=",checks," failures=",failures)
	quit(1 if failures else 0)
