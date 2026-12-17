extends SceneTree
const Layout=preload("res://scripts/ui/scene_layout.gd")
const UI=preload("res://scripts/ui/terminal_ui.gd")
const Palette=preload("res://scripts/ui/cell_palette.gd")
var failures: int=0
var checks: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("SCENE_LAYOUT FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for group in ["shared_chrome","shared_header","profiles","bios","round_result","help","settings_navigation","settings_video","settings_resolution","settings_audio","settings_audio_sliders","game","protocol_k30","shop_modules","shop_rewards","shop_guided","anomaly_lab","boss_intro","mode_select","act_boot","act_other","campaign_boundary","campaign_recovery","campaign_route","campaign_archive","admin_intro","ending_choice","ending_scene","collection","ending_gallery","free_complete","archives","archive_preview","performance","settings_accessibility","pause","content_warning","confirm_run","settings_text_scale","game_tools","startup_language","tutorial_host","challenge_host","campaign_boss_host","rewrite_trial_host","classic_host","classic_setup","classic_play","tutorial","trial_standard","trial_campaign","trial_compact"]:
		var entries: Dictionary=Layout._entries(group)
		check(not entries.is_empty(),"scene available "+group)
		for slot in entries:
			for item: Dictionary in entries[slot]:
				var base: Rect2=item["base"]
				check(Layout.rect(group+"/"+slot,base).is_equal_approx(base),"untouched layout retains geometry "+group+"/"+slot)
	var id: String="game/GameBoard"
	var base:=Rect2(515,88,786,786)
	var entry: Dictionary=Layout._entry(id,base)
	if not entry.is_empty():
		entry["actual"]=Rect2(525,90,760,760)
		check(Layout.rect(id,base)==Rect2(525,90,760,760),"designer scene changes drive real board rectangle")
		var ui:=UI.new()
		ui.size=Vector2(1426,962)
		root.add_child(ui)
		ui._start_profile(1)
		await process_frame
		check(ui.grid.get_rect().is_equal_approx(Rect2(525,90,760,760)),"actual minefield uses edited scene geometry")
		check(ui.buttons.size()>0 and ui.buttons[0].custom_minimum_size.x<94.0,"actual tile dimensions adapt")
		if not ui.buttons.is_empty():
			var tile: Button=ui.buttons[0]
			check(tile.get_theme_font_size("font_size")==maxi(14,int(minf(tile.custom_minimum_size.x,tile.custom_minimum_size.y)*0.62)),"campaign tile font matches Classic proportion")
		entry["actual"]=base
		var lang_base:=Rect2(124,356,1170,62)
		var lang: Dictionary=Layout._entry("settings_video/language_button",lang_base)
		if not lang.is_empty():
			lang["actual"]=Rect2(130,360,1160,62)
			var options: Dictionary=lang["options"]
			options["color/font_color"]=Color("aabbcc")
			ui._show("settings")
			var button:=ui.page.find_child("LanguageSetting",true,false) as Button
			check(is_instance_valid(button) and button.get_rect().is_equal_approx(Rect2(130,360,1160,62)),"actual settings button follows authored rect")
			check(is_instance_valid(button) and button.get_theme_color("font_color").is_equal_approx(Color("aabbcc")),"actual settings button inherits designer ink")
			lang["actual"]=lang_base
			options.erase("color/font_color")
		else: check(false,"settings slot present")
		ui.queue_free()
		await process_frame
	else: check(false,"board slot present")
	for mode in ["game","classic","trial","tutorial"]:
		for cell in range(4): check(Palette.overrides(mode,cell).is_empty(),"untouched cell palette preserves original state "+mode+" "+str(cell))
	check(Layout.rect("missing/slot",base)==base,"safe fallback")
	print("SCENE_LAYOUT_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
