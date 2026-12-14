extends SceneTree
const Layout=preload("res://scripts/ui/scene_layout.gd")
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
	for group in ["shared_chrome","shared_header","profiles","bios","round_result","help","settings_navigation","settings_video","settings_resolution","settings_audio","settings_audio_sliders","game","protocol_k30","shop_modules","shop_rewards","shop_guided","anomaly_lab","boss_intro","mode_select","act_boot","act_other","campaign_boundary","campaign_recovery","campaign_route","campaign_archive","admin_intro","ending_choice","ending_scene","collection","ending_gallery","free_complete","archives","archive_preview","performance","settings_accessibility","pause","content_warning","confirm_run","settings_text_scale","game_tools","tutorial_host","challenge_host","campaign_boss_host","rewrite_trial_host","classic_host","classic_setup","classic_play","tutorial","trial_standard","trial_campaign","trial_compact"]:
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
		entry["actual"]=base
	else: check(false,"board slot present")
	check(Layout.rect("missing/slot",base)==base,"safe fallback")
	print("SCENE_LAYOUT_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
