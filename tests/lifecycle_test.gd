extends SceneTree
const Life = preload("res://scripts/ui/crt_lifecycle.gd")
var failures: int = 0
var checks: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",message)
func _initialize() -> void:
	create_timer(30.0).timeout.connect(func(): quit(1))
	call_deferred("run")
func run() -> void:
	check(is_equal_approx(Life.BOOT_TIME,6.4*2.0/3.0) and is_equal_approx(Life.SHUTDOWN_TIME,0.8),"power sequence one third shorter")
	var life := Life.new()
	check(not life.accepts_input() and life.power() == 0.0,"cold boot lock")
	life.begin_shutdown()
	check(life.phase == Life.Phase.BOOT,"shutdown ignored during boot")
	life.advance(0.3)
	check(life.power()>0.0 and life.beam()>0.0 and life.beam()<1.0,"beam warmup")
	check(life.bios_progress()==0.0 and not life.bios_started(),"BIOS held at zero during vertical expansion")
	life.advance(Life.BOOT_OPEN_TIME-0.3+0.01)
	check(life.beam()==1.0 and life.bios_started() and life.bios_progress()>0.0,"BIOS starts after aperture opens")
	life.advance(Life.BIOS_TIME)
	check(life.bios_progress()==1.0 and not life.accepts_input(),"BIOS 100 percent held before menu")
	life.advance(Life.BIOS_HOLD)
	check(life.accepts_input() and life.power()==1.0 and life.beam()==1.0,"boot complete")
	life.begin_shutdown()
	check(not life.accepts_input(),"shutdown input lock")
	life.skip_boot()
	check(life.phase == Life.Phase.SHUTDOWN,"skip cannot restart shutdown")
	life.advance(0.3)
	check(life.beam()<1.0 and life.power()==1.0,"beam collapse without fading whole screen")
	life.advance(Life.SHUTDOWN_TIME)
	check(life.phase == Life.Phase.OFF and life.power()==0.0 and not life.accepts_input(),"power off")
	check(Life.animation_allowed(false,false,false),"normal power animation independent of CRT strength")
	check(Life.animation_allowed(false,true,false) and Life.animation_allowed(false,false,true) and not Life.animation_allowed(true,false,false),"geometric power transition with reduced line glow; headless bypass")
	var skip := Life.new()
	skip.skip_boot()
	check(skip.accepts_input() and skip.power()==1.0,"skip boot")
	skip.begin_boot()
	check(skip.phase==Life.Phase.BOOT and skip.elapsed==0.0 and skip.power()==0.0,"fresh boot after first warning")
	skip.skip_boot()
	skip.begin_shutdown()
	skip.begin_boot()
	check(skip.phase==Life.Phase.SHUTDOWN,"cannot restart during shutdown")
	for lang in ["uk","en"]:
		TranslationServer.set_locale(lang)
		check(TranslationServer.translate("VIS_SKIP_BOOT")!="VIS_SKIP_BOOT","localized boot hint")
		check(TranslationServer.translate("VIS_WIN_BANNER")!="VIS_WIN_BANNER","localized outcome")
	var scene: PackedScene = load("res://scenes/game/gameplay.tscn") as PackedScene
	check(scene != null,"game scene loads")
	if scene != null:
		var game = scene.instantiate()
		root.add_child(game)
		check(game.lifecycle.accepts_input() and not game.power_layer.visible,"headless scene ready")
		check(not game.crt_material.shader.code.contains("vertical_aperture"),"power animation cannot rescale main CRT texture")
		game._set_effects(0.45,true,false,false,0.0,true)
		game._on_immersion("WATCHER")
		check(game.immersion_pulse>0.0 and game.immersion_id=="WATCHER","anomaly pulse triggered")
		check(float(game.crt_material.get_shader_parameter("immersion_mode"))==1.0,"watcher distinct pattern")
		game._process(1.0)
		check(game.immersion_pulse==0.0,"anomaly pulse decays")
		game._on_immersion("LOOP")
		check(float(game.crt_material.get_shader_parameter("immersion_mode"))==2.0,"loop distinct pattern")
		game._set_effects(0.45,true,true,false,0.0,true)
		game._on_immersion("ADMIN")
		check(game.immersion_pulse==0.0,"reduced motion bypasses anomaly pulses")
		game._set_effects(0.0,true,false,false,0.0,true)
		game._on_immersion("LIAR")
		check(game.immersion_pulse==0.0,"zero effects bypass")
		game._set_effects(0.45,true,false,false,0.0,false)
		game._on_immersion("DOUBLE")
		check(game.immersion_pulse==0.0,"glitches disabled bypass")
		game.ui.begin_boot()
		check(game.ui.boot_log.text.is_empty() and not game.ui.boot_log.visible and game.ui.boot_overlay.get_child_count()==1,"no DOS content or progress widgets during aperture animation")
		game.ui.update_boot(0.0,true)
		check(game.ui.boot_log.visible and game.ui.boot_log.text=="|","first BIOS frame is input caret only")
		game.ui.update_boot(0.10,true)
		check(game.ui.boot_log.text.length()>1 and game.ui.boot_log.text.ends_with("|") and game.ui.DOS_BOOT_TRANSCRIPT.begins_with(game.ui.boot_log.text.trim_suffix("|")),"DOS transcript types from start")
		game.ui.update_boot(0.65,true)
		check(is_instance_valid(game.ui.boot_overlay) and not game.ui.page.visible and game.ui.boot_log.visible,"boot overlay exclusively visible")
		game.ui.update_boot(1.0,true)
		check(game.ui.boot_log.text==game.ui.DOS_BOOT_TRANSCRIPT,"approved DOS transcript typed completely")
		check(game.ui.DOS_BOOT_TRANSCRIPT.contains("SHARE v7.10 (Revision 10.18.6002)") and not game.ui.DOS_BOOT_TRANSCRIPT.contains("Revision 4.11.1492"),"approved revision")
		check(game.ui.boot_log.text.contains("Loading profile: Vergil") and game.ui.boot_log.text.contains("KONAMI resident extension detected."),"both approved Easter eggs")
		check(game.ui.boot_log.text.ends_with("C:\\>_"),"authentic DOS prompt")
		check(game.ui.boot_log.get_minimum_size().x<=1207.0 and game.ui.boot_log.get_minimum_size().y<=823.0,"complete transcript fits screen")
		for locale in ["en","uk"]:
			TranslationServer.set_locale(locale)
			game.ui.update_boot(1.0,true)
			check(game.ui.boot_log.text==game.ui.DOS_BOOT_TRANSCRIPT,"DOS stays English "+locale)
		game.ui.end_boot()
		check(game.ui.boot_overlay == null and game.ui.page.visible,"menu revealed only after BIOS")
		# The current result screen requires an actual completed board.
		game.ui._start_profile(1,false,false,true)
		game.ui._reveal(0)
		check(game.ui.board!=null,"real board before outcome")
		if game.ui.board!=null:
			for i in range(game.ui.board.cells.size()):
				if game.ui.board._mask[i]==0 and not game.ui.board.finished(): game.ui.board.reveal(i)
			if not is_instance_valid(game.ui.outcome_banner): game.ui._after_action()
			check(game.ui.board.won(),"completed winning board")
			check(is_instance_valid(game.ui.outcome_banner),"outcome banner")
		game.ui._reset()
		game.queue_free()
		await process_frame
		var startup=scene.instantiate()
		startup.force_cold_start=true
		startup.force_startup_language=true
		root.add_child(startup)
		check(startup.cold_waiting and not startup.display.visible,"startup picker waits for physical power")
		check(startup._physical_power_on(),"physical power works with language picker")
		check(not startup.lifecycle.accepts_input() and is_instance_valid(startup.ui.boot_overlay) and not startup.ui.page.visible,"BIOS precedes language picker")
		for tick in range(120):
			if startup.lifecycle.accepts_input(): break
			startup._process(0.05)
		check(startup.lifecycle.accepts_input() and startup.ui.screen=="startup_language" and not is_instance_valid(startup.ui.boot_overlay) and startup.ui.page.visible,"language visible after natural BIOS completion")
		check(not startup.ui.back_shortcut(),"ESC cannot bypass language picker")
		startup.ui._show("menu")
		check(startup.ui.screen=="startup_language","menu gated until continue")
		var english:=startup.ui.page.find_child("StartupLanguageEN",true,false) as Button
		check(is_instance_valid(english),"English choice exists")
		var initial_uk:=startup.ui.page.find_child("StartupLanguageUK",true,false) as Button
		if is_instance_valid(english) and is_instance_valid(initial_uk):
			check(english.get_theme_stylebox("normal")==initial_uk.get_theme_stylebox("normal"),"both languages neutral on entry")
			check(english.get_theme_stylebox("hover")!=english.get_theme_stylebox("normal"),"language mouse hover restored")
			check(english.get_theme_color("font_color")==initial_uk.get_theme_color("font_color"),"no preselected language text tint")
		else: check(false,"both language buttons present")
		if is_instance_valid(english): english.pressed.emit()
		check(not startup.ui.is_uk and startup.ui.header_title.text=="Language","English immediately updates heading")
		var ukrainian:=startup.ui.page.find_child("StartupLanguageUK",true,false) as Button
		check(is_instance_valid(ukrainian),"Ukrainian choice exists")
		if is_instance_valid(ukrainian): ukrainian.pressed.emit()
		check(startup.ui.is_uk and startup.ui.header_title.text=="Мова","Ukrainian immediately updates heading")
		var advance:=startup.ui.page.find_child("StartupLanguageNext",true,false) as Button
		check(is_instance_valid(advance) and advance.text=="Далі →","continue immediately translated")
		if is_instance_valid(advance): advance.pressed.emit()
		check(startup.ui.screen=="name_prompt","first launch asks for a player name")
		if startup.ui.screen=="name_prompt":
			startup.ui.name_entry.text="Січ1"
			startup.ui._accept_player_name()
			check(startup.ui.player_name=="Січ1","player name accepted")
		check(startup.ui.screen=="menu" and not startup.ui.startup_language_pending and startup.ui.is_uk and startup.lifecycle.accepts_input() and not is_instance_valid(startup.ui.boot_overlay),"continue opens localized menu without replaying BIOS")
		startup.queue_free()
		await process_frame
		var warning_ui:=preload("res://scripts/ui/terminal_ui.gd").new()
		warning_ui.require_startup_language=true
		warning_ui.require_content_warning=true
		warning_ui.size=Vector2(1426,962)
		root.add_child(warning_ui)
		warning_ui.warning_acknowledged=false
		warning_ui.warning_pending=true
		check(warning_ui.screen=="warning","first launch safety notice precedes animated BIOS")
		warning_ui._accept_warning(true)
		check(warning_ui.screen=="startup_language" and not warning_ui.warning_pending and warning_ui.clear_display,"safety notice preserves startup language and safe display")
		warning_ui._select_startup_language(false)
		warning_ui._accept_startup_language()
		check(warning_ui.screen=="name_prompt","first launch asks for a player name")
		if warning_ui.screen=="name_prompt":
			warning_ui.name_entry.text="Січ1"
			warning_ui._accept_player_name()
			check(warning_ui.player_name=="Січ1","player name accepted")
		check(warning_ui.screen=="menu" and not warning_ui.is_uk,"first launch continues in selected language")
		warning_ui.queue_free()
	print("LIFECYCLE_QA checks=",checks," failures=",failures)
	quit(0 if failures == 0 else 1)
