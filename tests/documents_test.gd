extends SceneTree
const Store=preload("res://scripts/save/session_store.gd")
const UI=preload("res://scripts/ui/terminal_ui.gd")
var failures:=0
func check(ok:bool, label:String):
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	call_deferred("run")
func run():
	var root_dir:=OS.get_cache_dir().path_join("saperror-test-"+str(Time.get_ticks_usec()))
	var docs:=root_dir.path_join("Мої документи")
	var old:=root_dir.path_join("AppData").path_join(Store.FILE_NAME)
	DirAccess.make_dir_recursive_absolute(old.get_base_dir())
	var target:=docs.path_join("SAPERROR").path_join(Store.FILE_NAME)
	check(Store.migrate_to_documents(docs,old)==target,"fresh")
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	ui.session_path=old
	root.add_child(ui)
	ui.player_name="Фокус7"
	ui.cfg.set_value("player","all_modes",true)
	ui.is_uk=true
	ui.ending_gallery.assign(["CONTAINMENT"])
	ui._record_leaderboard("ENDLESS",7)
	ui._start_profile(1,false,false,true)
	ui.seed_input.text="1701"
	ui._reveal(0)
	ui._save_session()
	var cells:=ui.board.cells.duplicate()
	var digest:=FileAccess.get_sha256(old)
	check(not digest.is_empty(),"fixture")
	ui.queue_free()
	await process_frame
	check(Store.migrate_to_documents(docs,old)==target,"path")
	check(FileAccess.get_sha256(target)==digest and FileAccess.get_sha256(old)==digest,"exact copy")
	check(FileAccess.file_exists(target+".bak") and FileAccess.get_sha256(old+".bak")==FileAccess.get_sha256(target+".bak"),"backup")
	ui=UI.new()
	ui.session_path=target
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	check(ui.player_name=="Фокус7" and ui.is_uk and ui.cfg.get_value("player","all_modes",false),"profile")
	check(ui.board!=null and ui.board.cells==cells and ui.endless_records[0].levels==7 and ui.ending_gallery.has("CONTAINMENT"),"progress")
	ui.player_name="New"
	ui._save_session()
	ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(old+".migrated")
	check(Store.load_config(Store.migrate_to_documents(docs,old)).get_value("player","name")=="New","existing wins")
	check(Store.migrate_to_documents("",old)=="","no stale fallback")
	DirAccess.rename_absolute(target.get_base_dir(),docs.path_join("Previous"))
	check(Store.migrate_to_documents(docs,old)==target and not FileAccess.file_exists(target),"reset")
	DirAccess.remove_absolute(old+".migrated")
	var bad:=FileAccess.open(old,FileAccess.WRITE)
	bad.store_string("bad")
	bad.close()
	check(Store.migrate_to_documents(docs,old)==target and FileAccess.get_sha256(target)==FileAccess.get_sha256(old+".bak"),"recovery")
	print("DOCUMENTS failures=",failures)
	quit(1 if failures else 0)
