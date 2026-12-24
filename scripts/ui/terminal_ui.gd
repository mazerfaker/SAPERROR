extends Control
const SceneLayout=preload("res://scripts/ui/scene_layout.gd")
const CellPalette=preload("res://scripts/ui/cell_palette.gd")
const Board = preload("res://scripts/board/state.gd")
const MainMenuScene = preload("res://scenes/ui/main_menu.tscn")
const TerminalTheme = preload("res://scenes/ui/main_menu_theme.tres")
const Generator = preload("res://scripts/board/generator.gd")
const Geometry = preload("res://scripts/ui/crt_geometry.gd")
const TerminalAudio = preload("res://scripts/audio/terminal_audio.gd")
const Atmosphere = preload("res://scripts/audio/atmosphere.gd")
const Profiles = preload("res://scripts/board/profiles.gd")
const Store = preload("res://scripts/save/session_store.gd")
const Tutorial = preload("res://scripts/ui/tutorial.gd")
const Protocol = preload("res://scripts/ui/protocol_k30.gd")
const Tools = preload("res://scripts/board/onboarding_tools.gd")
const Economy = preload("res://scripts/run/economy.gd")
const Phantom = preload("res://scripts/board/phantom.gd")
var phantom := Phantom.new()
const Parasite = preload("res://scripts/board/parasite.gd")
const Synergy=preload("res://scripts/board/anomaly_synergy.gd")
var anomaly_plan: int=Synergy.LEGACY
var journal_index: int=0
const ChallengeUI = preload("res://scripts/ui/anomaly_challenge_ui.gd")
const BossEmblem = preload("res://scripts/ui/boss_emblem.gd")
const NewUIAssets = preload("res://scripts/ui/new_ui_assets.gd")
const ActPlate = preload("res://scripts/ui/act_plate.gd")
const EndingPlate = preload("res://scripts/ui/ending_plate.gd")
const Challenge = preload("res://scripts/board/anomaly_challenge.gd")
const Campaign = preload("res://scripts/run/campaign.gd")
const Collection = preload("res://scripts/run/collection.gd")
var collection := Collection.new()
var archive_preview: String = ""
var campaign := Campaign.new()
var campaign_selected: bool = false
var finite_selected: bool = false
var finite_run: bool = false
const Classic = preload("res://scripts/board/classic_game.gd")
const ClassicUI = preload("res://scripts/ui/classic_ui.gd")
const Hearts = preload("res://scripts/ui/pixel_hearts.gd")
var settings_return: String="menu"
var pause_origin: String=""
var frozen_page: Control
var frozen_header: Array=[]
var frozen_focus: Control
var frozen_settings: Array=[]
# Preserve campaign encounter state across in-process exit/resume; no new save format for trials.
var suspended_trial: Challenge
var suspended_trial_key: String=""
const PAUSABLE := ["game","classic_play","campaign_intro","shop","campaign_boss","free_boss","challenge","campaign_archive","rewrite_trial"]
const SETTINGS_PAGES := ["achievements","settings","audio","resolution","leaderboards"]
var profile_detail: Label
var profile_hearts: Hearts
var health_hearts: Hearts
var progress_target: float=0.0
var classic := Classic.new()
var act_checkpoint: Dictionary = {}
var campaign_failed: bool = false
var ending_gallery: Array[String] = []
var gallery_preview: String = ""
var gallery_index: int=1
var intro_rng:=RandomNumberGenerator.new()
var last_intro_lines: Dictionary={}
var intro_sentence: String=""
var speech: Label
var speech_index:=0
var speech_clock:=0.0
var speech_wait:=0.0
var archive_body: Label
var archive_elapsed:=0.0
const ARCHIVE_CHAR_SECONDS:=0.055
const ARCHIVE_READ_PAUSE:=5.0
var intro_elapsed: float=0.0
var intro_button: Button
var intro_boss_id: String=""
var intro_target: String=""
var challenge_kind: String = "LOOP"
var parasite := Parasite.new()
var portal_button: Button
var journal_button: Button
var cleanse_button: Button
const Rules = preload("res://scripts/board/rules.gd")
signal effects_changed(amount: float, glass: bool, reduced: bool, flicker: bool, global_amount: float, glitches: bool)
signal protocol_triggered
signal fault_triggered
signal fullscreen_requested
signal resolution_requested
const WINDOW_RESOLUTIONS: Array[Vector2i]=[Vector2i(960,540),Vector2i(1024,576),Vector2i(1024,768),Vector2i(1280,720),Vector2i(1280,800),Vector2i(1366,768),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(1920,1200),Vector2i(2560,1080),Vector2i(2560,1440),Vector2i(3840,2160)]
const DEFAULT_WINDOW_RESOLUTION:=Vector2i(1280,720)
var window_resolution: Vector2i=DEFAULT_WINDOW_RESOLUTION
var window_fullscreen: bool=true
signal shutdown_requested
signal warning_accepted
signal startup_language_accepted
signal outcome_triggered(won: bool)
signal immersion_triggered(id: String)
const Immersion=preload("res://scripts/ui/immersion.gd")
var immersion_cooldown: float=0.0
const Access=preload("res://scripts/ui/accessibility.gd")
var high_contrast: bool=false
var colorblind_mode: bool=false
var large_symbols: bool=false
var clear_display: bool=false
const DEFAULT_TEXT_SCALE: float=0.75
var text_scale: float=DEFAULT_TEXT_SCALE
var requested_profile: int=1
var requested_campaign: bool=false
var requested_finite: bool=false
var lamp_animation: bool=true
var require_content_warning: bool=false
var require_startup_language: bool=false
var startup_language_pending: bool=false
var player_name: String=""
var name_prompt_pending: bool=false
var name_entry: LineEdit
const ALL_MODES_CODE := "SAPERRORALL"
var unlock_prefix: String=""
var current_run_mode: String="ENDLESS"
var free_boss_kind: String=""
var free_boss_defeated: bool=false
var endless_records: Array[Dictionary]=[]
var free_records: Array[Dictionary]=[]
var warning_acknowledged: bool=false
var warning_pending: bool=false
var warning_sound: bool=true
const GREEN := Color("b6edb1")
const DIM := Color("729b79")
const AMBER := Color("f0c37b")
const RED := Color("f18b7d")
var boot_overlay: Control
var boot_log: Label
# Approved DOS startup transcript; intentionally unchanged between languages.
const DOS_BOOT_TRANSCRIPT: String="IDE/ATAPI CD-ROM Device Driver  Version 2.14   10:48:22 02/17/98\nCD-ROM drive #0 found on 1F0h port slave device, v1.04\n\nKiller v1.0 Copyright 1995 Vincent Penquerc’h. All Rights Reserved.\nKiller installed in memory.\nDOSKEY installed.\nDOSLFN 0.32o: high loaded consuming 11840 bytes.\nMSCDEX Version 2.25\nCopyright (C) Microsoft Corp. 1986-1995. All rights reserved.\n        Drive D: = Driver IDE-CD unit 0\nSHARE v7.10 (Revision 10.18.6002)\nCopyright (C) 1989-2003 Datalight, Inc.\n\ninstalled.\n\nCuteMouse v1.9.1 [DOS]\nInstalled at PS/2 port\n\nLocking volumes...\nLoading profile: Vergil\nKONAMI resident extension detected.\n\nNow you are in MS-DOS 7.10 prompt. Type 'HELP' for help.\n\nC:\\>_"
var outcome_banner: Control
var audio: TerminalAudio
var board: Board
var economy := Economy.new()
var run_hp: int = 3
var sector_start_hp: int = 3
var protected_hits: int = 0
var protected_this_move: int = 0
var shield_button: Button
var analyzer_button: Button
var third_button: Button
var inspect_mode: String = ""
var inspect_result: String = ""
var inspect_marks: Array[int] = []
var credit_label: Label
var shop_notice: String = ""
var last_reward: int = 0
var hints_left: int = 1
var rewinds_left: int = 1
var rewind_data: Dictionary = {}
var hint_cell: int = -1
var hint_sources: Array[int] = []
var preferred_rule: int=Rules.Rule.CLASSIC
var hint_button: Button
var rewind_button: Button
var marks: Array[Panel] = []
var hover_cell: int = -1
var sector_number: int = 1
var pending_sector: bool = false
var sector_ready: bool = false
var next_button: Button
var protocol := Protocol.new()
var protocol_active: bool = false
var protocol_log: Label
var protocol_panel: Panel
var protocol_elapsed: float = 0.0
var protocol_finished: bool = false
var protocol_finish_elapsed: float = 0.0
var protocol_scan: float = -1.0
var profile: int = 1
var active_seed: int = 1701
var first_cell: int = -1
var sessions: int = 0
var wins: int = 0
var losses: int = 0
var save_failed: bool = false
var save_recovered: bool = false
var cfg := ConfigFile.new()
# Explicit isolated path for integration QA; production defaults to the existing save.
var session_path: String=Store.PATH
var tutorial: Tutorial
var tutorial_done: int = 0
var certificate: Dictionary = {}
var buttons: Array[Button] = []
var title_label: Label
var status: Label
var integrity: Label
var recovered: Label
var flag_count: Label
var seed_input: LineEdit
var seed_value: String = "1701"
var progress_fill: ColorRect
var last_states := PackedInt32Array()
const StyleBank = preload("res://scripts/ui/style_bank.gd")
const PerformancePanel = preload("res://scripts/ui/performance_panel.gd")
var style_bank := StyleBank.new()
var last_visual_styles: Array=[]
var refresh_style_writes: int=0
var page: Control
var header_title: Label
var header_cursor: Label
var guide_label: Label
var narrative_label: Label
var narrative_tween: Tween
var header_emblem_slot: Control
var active_trial: ChallengeUI
var header_caret_elapsed: float=0.0
const HEADER_CARET_INTERVAL: float=0.5
var grid: GridContainer
var message_key: String = "CORE_READY"
var last_hits: int = 0
var is_uk: bool = false
var screen: String = "menu"
const DEFAULT_CRT_STRENGTH: float=1.0
var amount: float = DEFAULT_CRT_STRENGTH
var glass: bool = true
var reduced: bool = false
var flicker: bool = true
var glitches: bool = true
const DEFAULT_SCENE_GRADE: float=0.25
var global_amount: float = DEFAULT_SCENE_GRADE
const Badges=preload("res://scripts/ui/achievements.gd")
var badges:=Badges.new()
var bag: Dictionary={}
var bonus_heart:=false
var log_overlay: ColorRect
var log_detail: Label
var classic_seen: Dictionary={}
var classic_match: Board
var trial_seen: Dictionary={}
func _ready() -> void:
	intro_rng.randomize()
	if DisplayServer.get_name()!="headless" and session_path==Store.PATH:
		session_path=Store.player_path()
		if session_path==Store.PATH: push_warning("Documents unavailable. Using the original save location.")
	_load_session()
	badges.sync(self)
	warning_pending=require_content_warning and not warning_acknowledged
	startup_language_pending=require_startup_language and not bool(cfg.get_value("settings","language_setup_complete",false))
	name_prompt_pending=require_startup_language and player_name.is_empty()
	warning_sound=bool(cfg.get_value("settings","sound",true))
	TranslationServer.set_locale("uk" if is_uk else "en")
	theme = _terminal_theme()
	audio = TerminalAudio.new()
	audio.set_levels(float(cfg.get_value("settings","sfx",0.55)),float(cfg.get_value("settings","hum",0.28)),warning_sound and not warning_pending)
	audio.set_music_level(float(cfg.get_value("settings","music",Atmosphere.DEFAULT_LEVEL)))
	audio.set_master(float(cfg.get_value("settings","master",1.0)))
	add_child(audio)
	var bg := ColorRect.new()
	bg.color = Color("081710")
	bg.size = size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_show("warning" if warning_pending else ("startup_language" if startup_language_pending else ("name_prompt" if name_prompt_pending else "menu")))
func _style(fill: Color, border: Color, width: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(width)
	s.content_margin_left = 2
	s.content_margin_right = 2
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s
var terminal_font: SystemFont
var figma_boot_title_font: Font
var figma_boot_body_font: Font
func _terminal_theme() -> Theme:
	var t:=TerminalTheme.duplicate() as Theme
	if terminal_font==null:
		terminal_font=SystemFont.new()
		terminal_font.font_names=PackedStringArray(["Cascadia Mono","Consolas","DejaVu Sans Mono","Courier New"])
	if t.default_font==null or t.default_font.resource_path in ["res://assets/fonts/figma/PublicPixel.ttf","res://assets/ui/new_ui/generated/fonts/PublicPixel.ttf"]:
		t.default_font=_boot_font(false)
	t.default_font_size=roundi(TerminalTheme.default_font_size*text_scale)
	t.set_color("font_color","Label",Access.readable(TerminalTheme.get_color("font_color","Label"),high_contrast))
	if high_contrast:
		for state in ["normal","hover","pressed","disabled","focus"]:
			var style: StyleBox=t.get_stylebox(state,"Button")
			if state=="focus":
				t.set_stylebox(state,"Button",Access.focus_style(true))
			elif style is StyleBoxFlat:
				var copy:=style.duplicate() as StyleBoxFlat
				copy.border_color=Access.readable(copy.border_color,true)
				t.set_stylebox(state,"Button",copy)
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
			t.set_color(state,"Button",Access.readable(t.get_color(state,"Button"),true))
	t.set_stylebox("normal","LineEdit",_style(Color("07170e"),DIM))
	t.set_stylebox("focus","LineEdit",Access.focus_style(false))
	t.set_color("font_color","LineEdit",GREEN)
	t.set_color("caret_color","LineEdit",GREEN)
	return t
func _place(n: Control, rect: Rect2, parent: Control, slot: String="") -> void:
	if not slot.is_empty():
		SceneLayout.decorate(n,slot,rect)
		rect=SceneLayout.rect(slot,rect)
	n.position = rect.position
	n.size = rect.size
	parent.add_child(n)
# Native controls for the approved Figma secondary actions and slider geometry.
func _figma_nav(value: String, rect: Rect2, action: Callable, slot: String="") -> Button:
	var b:=_button(value,rect,page,action,27,slot)
	b.add_theme_stylebox_override("normal",_style(Color("26563f"),Color("26563f"),0))
	b.add_theme_stylebox_override("hover",_style(Color("244a30"),GREEN,2))
	b.add_theme_stylebox_override("pressed",_style(Color("396a43"),GREEN,2))
	SceneLayout.decorate(b,slot,rect)
	return b
func _figma_slider(slider: HSlider, show_handle: bool) -> void:
	var track:=_style(Color("284436"),Color("284436"),0)
	var fill:=_style(GREEN,GREEN,0)
	track.content_margin_top=4.5 if show_handle else 4.0
	track.content_margin_bottom=track.content_margin_top
	fill.content_margin_top=track.content_margin_top
	fill.content_margin_bottom=track.content_margin_bottom
	slider.add_theme_stylebox_override("slider",track)
	slider.add_theme_stylebox_override("grabber_area",fill)
	slider.add_theme_stylebox_override("grabber_area_highlight",fill)
	var gradient:=Gradient.new()
	gradient.colors=PackedColorArray([GREEN,GREEN])
	var handle:=GradientTexture2D.new()
	handle.gradient=gradient
	handle.width=24 if show_handle else 1
	handle.height=30 if show_handle else 8
	for state in ["grabber","grabber_highlight","grabber_disabled"]:
		slider.add_theme_icon_override(state,handle)
func _label(value: String, rect: Rect2, parent: Control, font_size: int = 28, color: Color = GREEN, slot: String="") -> Label:
	var l := Label.new()
	var original: Rect2=rect
	font_size=SceneLayout.font_size(slot,original,font_size)
	if color==GREEN: color=TerminalTheme.get_color("font_color","Label")
	color=SceneLayout.ink(slot,original,color)
	rect=SceneLayout.rect(slot,original)
	SceneLayout.decorate(l,slot,original)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.text = value
	l.add_theme_font_size_override("font_size",Access.fit_font(l.get_theme_font("font") if l.has_theme_font_override("font") else theme.default_font,value,font_size,text_scale,rect.size,true))
	l.add_theme_color_override("font_color",Access.readable(color,high_contrast))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_place(l,rect,parent)
	return l
func _button(value: String, rect: Rect2, parent: Control, action: Callable, font_size: int = 27, slot: String="") -> Button:
	var b := Button.new()
	var original: Rect2=rect
	font_size=SceneLayout.font_size(slot,original,font_size)
	rect=SceneLayout.rect(slot,original)
	SceneLayout.decorate(b,slot,original)
	b.text = value
	b.add_theme_font_size_override("font_size",Access.fit_font(b.get_theme_font("font") if b.has_theme_font_override("font") else theme.default_font,value,font_size,text_scale,rect.size-Vector2(16,8),false))
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text=value
	b.pressed.connect(func():
		if protocol_active or not b.can_process(): return
		audio.play_event(TerminalAudio.button_event(screen))
		action.call())
	_place(b,rect,parent)
	return b
func _panel(rect: Rect2, slot: String="") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel",_style(Color("081a10"),DIM))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(p,rect,page,slot)
	return p
func _show(next: String) -> void:
	if is_instance_valid(log_overlay): _close_log()
	if next in ["accessibility","text_scale"]: next="settings"
	if not pause_origin.is_empty():
		if next in SETTINGS_PAGES: _pause_settings_page(next)
		elif next=="pause": _pause_overlay()
		return
	if protocol_active or (startup_language_pending and next not in ["startup_language","warning"]) or (warning_pending and next not in ["warning","startup_language","name_prompt"]): return
	if next=="menu" and screen in ["campaign_boss","free_boss","campaign_archive","rewrite_trial"] and is_instance_valid(active_trial) and active_trial.model.valid:
		suspended_trial=active_trial.model
		suspended_trial_key=_trial_key(screen,active_trial.kind)
	if next=="game" and economy.choice_mode and _shop_available(): next="shop"
	if next=="game" and campaign.active and campaign.compact and sector_ready and board==null and not pending_sector and not campaign.boss_pending(sector_number).is_empty():
		# Entry only; do not invent a win or reward before the encounter is solved.
		sector_ready=false
		pending_sector=true
		next="admin_intro" if sector_number==10 and not campaign.admin_intro_seen else "campaign_boss"
		var id: String=campaign.boss_pending(sector_number)
		if next=="campaign_boss" and BossEmblem.ART.has(id):
			intro_boss_id=id
			intro_target="campaign_boss"
			next="boss_intro"
		_save_session()
	protocol.reset_input()
	if is_instance_valid(seed_input):
		seed_value = seed_input.text
		seed_input = null
	from_summary=next=="leaderboards" and screen=="run_summary"
	unlock_prefix=""
	screen = next
	archive_body=null
	speech=null
	guide_label=null
	narrative_label=null
	if narrative_tween!=null and narrative_tween.is_valid(): narrative_tween.kill()
	narrative_tween=null
	active_trial=null
	outcome_banner=null
	if is_instance_valid(page):
		remove_child(page)
		page.queue_free()
	page = MainMenuScene.instantiate() as Control if screen=="menu" else Control.new()
	page.size = size
	add_child(page)
	buttons.clear()
	marks.clear()
	inspect_mode = ""
	inspect_result = ""
	inspect_marks.clear()
	hover_cell = -1
	_build_screen()
func _build_screen() -> void:
	var no_logo: bool=screen in ["game","modes","challenges","boss_intro"] or (screen=="shop" and economy.choice_mode)
	header_title=null
	header_cursor=null
	header_emblem_slot=null
	if not no_logo and screen!="menu": _build_terminal_header()
	var line := ColorRect.new()
	line.color = DIM
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if screen not in ["modes","game","menu"]: _place(line, Rect2(80,142 if screen in ["collection","tutorial"] else 153,1266,2), page, ("settings_video" if screen=="settings" else ("settings_audio" if screen=="audio" else "settings_accessibility"))+"/header_divider" if screen in ["settings","audio","accessibility"] else "shared_chrome/line")
	else: line.free()
	if screen == "startup_language": _startup_language()
	elif screen == "name_prompt": _player_name_prompt()
	elif screen == "leaderboards": _leaderboards()
	elif screen=="run_summary": _run_summary()
	elif screen == "free_boss": _free_boss()
	elif screen == "warning": _content_warning()
	elif screen == "game": _game()
	elif screen == "settings": _settings()
	elif screen == "resolution": _resolution_settings()
	elif screen == "help": _help()
	elif screen == "performance": _performance()
	elif screen == "audio": _audio_settings()
	elif screen == "profiles": _profiles()
	elif screen == "confirm_run": _confirm_run()
	elif screen == "modes": _modes()
	elif screen in ["classic","classic_play"]: _classic()
	elif screen == "free_complete": _free_complete()
	elif screen == "campaign_intro": _campaign_intro()
	elif screen == "campaign_boss": _campaign_boss()
	elif screen == "boss_intro": _boss_intro()
	elif screen=="achievements": badges.build(self)
	elif screen == "campaign_boundary": _campaign_boundary()
	elif screen == "campaign_route": _campaign_route()
	elif screen == "campaign_skip_confirm": _campaign_skip_confirm()
	elif screen == "campaign_archive": _campaign_archive()
	elif screen == "campaign_recovery": _campaign_recovery()
	elif screen == "admin_intro": _admin_intro()
	elif screen == "ending_choice": _ending_choice()
	elif screen == "rewrite_trial": _rewrite_trial()
	elif screen == "ending_scene": _ending_scene(campaign.ending)
	elif screen == "collection": _collection_menu()
	elif screen == "gallery": _gallery()
	elif screen == "archives": _archives()
	elif screen == "archive_preview": _archive_preview()
	elif screen == "gallery_preview": _ending_scene(gallery_preview)
	elif screen == "tutorial": _tutorial()
	elif screen == "shop": _shop()
	elif screen == "challenges": _challenges()
	elif screen == "challenge": _challenge()
	elif screen=="menu": _menu()
	else:
		_show("menu")
		return
	Access.quiet_buttons(page)
	if pause_origin.is_empty(): _update_music()
	if screen!="game" or not Access.focus_tiles(buttons): Access.focus_first(page)
	if screen=="name_prompt":
		name_entry.grab_focus()
		name_entry.edit()
	if screen in ["confirm_run","campaign_skip_confirm"]:
		var cancel:=page.find_child("ConfirmCancel" if screen=="confirm_run" else "MemorySkipCancel",true,false) as Button
		if is_instance_valid(cancel): cancel.grab_focus()
func _build_terminal_header() -> void:
	var title_text: String="SAPERROR"
	var width: float=550.0
	if screen in ["startup_language","name_prompt"]:
		title_text=tr("START_LANGUAGE_TITLE") if screen=="startup_language" else "OPERATOR // IDENTIFICATION"
		width=1059.0
	elif screen=="confirm_run" and not requested_campaign and not requested_finite:
		title_text=tr("ENDLESS_TITLE")
		width=1140.0
	elif screen=="run_summary":
		title_text=tr("SUMMARY_TITLE")
		width=1140.0
	elif screen in ["settings","audio","accessibility","resolution","confirm_run"]:
		title_text=tr("VIS_SETTINGS")
		width=1059.0
	elif screen=="achievements":
		title_text=tr("ACH_TITLE")
		width=1120
	elif screen=="leaderboards":
		title_text=tr("LEADERBOARD_TITLE")
		width=1059.0
	elif screen=="profiles":
		title_text=tr("VIS_DIFFICULTY")
	elif screen in ["classic","classic_play"]:
		title_text=tr("MODE_CLASSIC")+" // "+tr("CLASSIC_TITLE")
		width=862.0
	elif screen=="campaign_intro":
		var act: int=campaign.act_index(sector_number)
		title_text="ACT %d // %s" % [act+1,Campaign.ACT_IDS[act]]
		width=float([784,893,722,706][act])
	elif screen in ["campaign_route","campaign_skip_confirm"]:
		title_text=tr("CAM_ROUTE")
		width=690.0
	elif screen=="campaign_archive" and campaign.compact:
		title_text=tr("COL_TITLE_MEMORY_%02d" % sector_number)
		width=856.0
	elif screen=="archive_preview":
		title_text=tr("COL_TITLE_"+archive_preview)
		width=856.0
	elif screen=="ending_choice":
		title_text=tr("CAM_FINAL_CHOICE")
		width=1250.0
	elif screen in ["ending_scene","gallery_preview"]:
		var id: String=campaign.ending if screen=="ending_scene" else gallery_preview
		title_text="MINE // "+tr("FIN_"+id)
		width=895.0 if id=="CONTAINMENT" else 840.0
	elif screen=="gallery":
		title_text=tr("CAM_GALLERY")+" %d/3" % ending_gallery.size()
		width=889.0
	elif screen=="archives":
		title_text=tr("COLLECTION_ARCHIVES")+" %d/3" % collection.archives.size()
		width=818.0
	elif screen=="name_prompt":
		title_text=tr("PLAYER_NAME_TITLE")
		width=1059.0
	elif screen=="rewrite_trial":
		title_text=tr("FIN_REWRITE")+" // "+tr("RC7_BOSS_TITLE")
		width=1140
	elif screen=="free_boss":
		title_text=free_boss_kind+" // "+tr("FREE_TITLE")
		width=1059.0
	elif screen=="tutorial":
		title_text=tr("VIS_TUTORIAL").to_upper()
		width=820.0
	elif screen=="campaign_boss":
		title_text=campaign.boss_pending(sector_number)+" // "+tr("RC7_BOSS_TITLE")
		width=1059.0
	elif screen=="challenge" and challenge_kind in ["MIMIC","NULL","INSTABILITY"]:
		title_text=challenge_kind
		width=1059.0
	elif screen=="collection":
		title_text=tr("COLLECTION_MENU").to_upper()
		width=820.0
	elif screen=="menu": width=1059.0
	var origin:=Vector2(80,44) if screen in ["collection","tutorial"] else Vector2(88,52)
	var header_slot: String=("settings_video" if screen=="settings" else ("settings_audio" if screen=="audio" else "settings_accessibility"))+"/header_title" if screen in ["settings","audio","accessibility"] else "shared_header/header_title"
	header_title=_label(title_text, Rect2(origin,Vector2(width,92)), page, 72, GREEN, header_slot)
	header_title.autowrap_mode=TextServer.AUTOWRAP_OFF
	header_title.name="TerminalHeaderTitle"
	header_title.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var title_font: Font=header_title.get_theme_font("font") if header_title.has_theme_font_override("font") else _boot_font(true)
	if title_font.resource_path=="res://assets/fonts/figma/DotGothic16-Regular.ttf": title_font=_boot_font(true)
	header_title.add_theme_font_override("font",title_font)
	var header_rect: Rect2=SceneLayout.rect(header_slot,Rect2(origin,Vector2(width,92)))
	var font_size: int=Access.fit_font(title_font,title_text+" ▌",SceneLayout.point(header_title,72),text_scale,header_rect.size,false)
	header_title.add_theme_font_size_override("font_size",font_size)
	header_title.position=header_rect.position
	header_title.size=header_rect.size
	var prefix_width: float=title_font.get_string_size(title_text+" ",HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	var title_width: float=title_font.get_string_size(title_text+" ▌",HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	header_cursor=_label("▌",Rect2(header_title.position.x+prefix_width,header_title.position.y,maxf(30.0,title_width-prefix_width+4.0),header_title.size.y),page,72)
	header_cursor.name="TerminalHeaderCursor"
	header_cursor.add_theme_font_override("font",title_font)
	header_cursor.add_theme_font_size_override("font_size",font_size)
	header_cursor.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header_cursor.autowrap_mode=TextServer.AUTOWRAP_OFF
	if screen=="campaign_boss" and campaign.reworked:
		var id: String=campaign.boss_pending(sector_number)
		var tint:=Color("d36c60") if id=="ADMIN" else (Color("a0c2c4") if id=="LOOP" else GREEN)
		for l in [header_title,header_cursor]: l.add_theme_color_override("font_color",Access.readable(tint,high_contrast))
	if screen=="campaign_intro" and campaign.act_index(sector_number)==3:
		for l in [header_title,header_cursor]: l.add_theme_color_override("font_color",Access.readable(Color("d36c60"),high_contrast))
	header_emblem_slot=Control.new()
	header_emblem_slot.name="HeaderEmblemSlot"
	header_emblem_slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
	# Center on the entire CRT raster, independent of title width or locale.
	var slot_x: float=1236.0 if screen in ["challenge","campaign_boss","free_boss","rewrite_trial"] else (page.size.x-110.0)*0.5
	var slot_rect:=Rect2(slot_x,44,110,88)
	if screen=="campaign_boss" and campaign.reworked:
		slot_rect=BossEmblem.CAMPAIGN_SLOTS.get(campaign.boss_pending(sector_number),slot_rect)
	_place(header_emblem_slot,slot_rect,page,"shared_header/HeaderEmblemSlot")
	_update_header_caret(0.0)
func _update_header_caret(delta: float) -> void:
	header_caret_elapsed=fposmod(header_caret_elapsed+delta,HEADER_CARET_INTERVAL*2.0)
	if not is_instance_valid(header_cursor): return
	# Cursor feedback is independent of the CRT filter and reduced-motion flags.
	# Keep the first-launch safety notice static; offer a smooth pulse in gentle modes.
	if warning_pending or startup_language_pending:
		header_cursor.visible=true
		header_cursor.modulate.a=1.0
	elif reduced or clear_display:
		header_cursor.visible=true
		header_cursor.modulate.a=0.5+0.5*cos(TAU*header_caret_elapsed/(HEADER_CARET_INTERVAL*2.0))
	else:
		header_cursor.modulate.a=1.0
		header_cursor.visible=header_caret_elapsed<HEADER_CARET_INTERVAL
# MainMenuScene owns all editable positions, sizes, fonts and visual styles.
# This adapter only connects the saved run, translated text and actions.
func _menu_label(node_name: String, value: String="") -> Label:
	var item:=page.get_node(node_name) as Label
	var rect: Rect2=SceneLayout.authored_rect(MainMenuScene,node_name,item.get_rect())
	var base: int=item.get_theme_font_size("font_size")
	if item.has_meta("translation_key") and not str(item.get_meta("translation_key")).is_empty():
		item.text=tr(str(item.get_meta("translation_key")))
	if not value.is_empty(): item.text=value
	var face: Font=item.get_theme_font("font")
	item.add_theme_font_size_override("font_size",Access.fit_font(face,item.text,base,text_scale,rect.size,item.autowrap_mode!=TextServer.AUTOWRAP_OFF))
	if high_contrast:
		item.add_theme_color_override("font_color",Access.readable(item.get_theme_color("font_color"),true))
	item.size=rect.size
	return item
func _menu_button(node_name: String, action: Callable) -> Button:
	var item:=page.get_node(node_name) as Button
	var rect: Rect2=SceneLayout.authored_rect(MainMenuScene,node_name,item.get_rect())
	var base: int=item.get_theme_font_size("font_size")
	var key: String=str(item.get_meta("translation_key",""))
	if not key.is_empty(): item.text=tr(key)
	if key=="CH_MENU" and TranslationServer.get_locale().begins_with("uk"): item.text=item.text.replace(" ","\n")
	item.tooltip_text=item.text.replace("\n"," ")
	item.add_theme_font_size_override("font_size",Access.fit_font(item.get_theme_font("font"),item.text,base,text_scale,rect.size-Vector2(16,8),item.text.contains("\n")))
	item.size=rect.size
	item.pressed.connect(func():
		if protocol_active or not item.can_process(): return
		audio.play_event(TerminalAudio.button_event(screen))
		action.call())
	return item
func _menu() -> void:
	page.theme=theme
	var version:=_label(str(ProjectSettings.get_setting("application/config/version","")),Rect2(1148,62,188,60),page,24,DIM,"shared_chrome/version")
	version.name="MenuVersion"
	version.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	version.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	header_title=page.get_node("TerminalHeaderTitle") as Label
	header_cursor=page.get_node("TerminalHeaderCursor") as Label
	header_emblem_slot=page.get_node("HeaderEmblemSlot") as Control
	var title_face: Font=header_title.get_theme_font("font")
	if title_face.resource_path=="res://assets/fonts/figma/DotGothic16-Regular.ttf":
		title_face=_boot_font(true)
	header_title.add_theme_font_override("font",title_face)
	header_cursor.add_theme_font_override("font",title_face)
	var title_rect: Rect2=SceneLayout.authored_rect(MainMenuScene,"TerminalHeaderTitle",header_title.get_rect())
	var point: int=Access.fit_font(title_face,header_title.text+" "+header_cursor.text,header_title.get_theme_font_size("font_size"),text_scale,title_rect.size,false)
	header_title.add_theme_font_size_override("font_size",point)
	header_cursor.add_theme_font_size_override("font_size",point)
	header_title.position=title_rect.position
	header_title.size=title_rect.size
	var prefix: float=title_face.get_string_size(header_title.text+" ",HORIZONTAL_ALIGNMENT_LEFT,-1,point).x
	var full: float=title_face.get_string_size(header_title.text+" "+header_cursor.text,HORIZONTAL_ALIGNMENT_LEFT,-1,point).x
	header_cursor.position=header_title.position+Vector2(prefix,0)
	header_cursor.size=Vector2(maxf(30.0,full-prefix+4.0),title_rect.size.y)
	if high_contrast:
		for item in [header_title,header_cursor]:
			item.add_theme_color_override("font_color",Access.readable(item.get_theme_color("font_color"),true))
	_update_header_caret(0.0)
	_menu_label("BootCaption")
	_menu_label("Tagline")
	var resume:=_menu_button("ContinueButton",_continue_run)
	resume.disabled=not (campaign.active and campaign_failed) and not pending_sector and not sector_ready and (board==null or board.finished())
	_menu_button("NewGameButton",func(): _show("modes"))
	_menu_button("TutorialButton",func(): _show("tutorial"))
	_menu_button("SettingsButton",func(): settings_return="menu"; _show("settings"))
	_menu_button("PowerOff",_power_off)
	var first_time: bool=sessions==0 and not _has_run()
	_menu_label("GuideTitle").visible=first_time
	_menu_label("GuideBody").visible=first_time
	_menu_label("Statistics",tr("VIS_STATS")+"\n"+tr("VIS_RUNS")+" "+str(sessions)+"\n"+tr("VIS_WINS")+" "+str(wins)+"\n"+tr("VIS_LOSSES")+" "+str(losses)).visible=not first_time
	_menu_label("SaveError").visible=save_failed
	_menu_label("SaveRecovered").visible=not save_failed and save_recovered
	_menu_button("LabButton",func(): _show("challenges"))
	_menu_button("CollectionButton",func(): _show("collection"))
func _difficulty_name(i: int,endless: bool) -> String:
	if i==0: return tr("EASY_TITLE" if endless else "REF_PROFILE_GUIDED")
	return tr("VIS_PROFILE_"+Profiles.IDS[i].to_upper())
func _rule_name(i: int) -> String:
	return tr("RULE_NORMAL") if i==Rules.Rule.CLASSIC else Tools.NAMES[i]
func _profiles() -> void:
	if _has_run(): _label(tr("VIS_REPLACE_RUN"), Rect2(124,212,530,70), page, 27, AMBER, "profiles/vis_replace_run")
	var panel:=_panel(Rect2(684,312,610,414), "profiles/panel")
	profile_detail=_label("", Rect2(24,16,562,294), panel, 30, GREEN, "profiles/profile_detail")
	profile_detail.name="ProfileDetails"
	profile_hearts=Hearts.new()
	_place(profile_hearts, Rect2(24,325,562,65), panel, "profiles/profile_hearts")
	for i in range(4):
		var choice:=_button(_difficulty_name(i,not campaign_selected and not finite_selected), Rect2(124,319+i*104,530,88), page, _request_profile.bind(i,campaign_selected,finite_selected), 30, "profiles/choice")
		choice.name="ProfileChoice_"+str(i)
		choice.mouse_entered.connect(_profile_details.bind(i))
		choice.focus_entered.connect(_profile_details.bind(i))
	_profile_details(0)
	_figma_nav(tr("VIS_BACK"), Rect2(124,802,250,60), func(): _show("modes"), "profiles/vis_back")
func _profile_details(i: int) -> void:
	if not is_instance_valid(profile_detail) or not is_instance_valid(profile_hearts): return
	var caption: String=_difficulty_name(i,not campaign_selected and not finite_selected)
	if i==0: caption+="\n"+tr("REF_RECOMMENDED")
	profile_detail.text=caption+"\n\n"+tr("REF_PROFILE_DESC_"+str(i))+"\n\n"+tr("REF_BOARD")+" %d × %d\n" % [Profiles.SIZES[i],Profiles.SIZES[i]]+tr("GUIDE_MINES")+" %d" % Profiles.MINES[i]
	profile_detail.add_theme_font_size_override("font_size",Access.fit_font(profile_detail.get_theme_font("font"),profile_detail.text,SceneLayout.point(profile_detail,30),text_scale,profile_detail.size,true))
	profile_hearts.set_health(Profiles.HP[i],Profiles.HP[i],high_contrast)

func _start_profile(next_profile: int, story: bool = false, finite: bool = false, reward_mode: bool = false) -> void:
	if protocol_active: return
	bag.clear()
	bonus_heart=false
	badges.clean=true
	badges.helped=false
	badges.hurt=false
	badges.seen.clear()
	if story and not ending_gallery.is_empty(): badges.award(39)
	current_run_mode="CAMPAIGN" if story else ("FREE" if finite else "ENDLESS")
	free_boss_kind=""
	free_boss_defeated=false
	# Generate once per new run, before the initial checkpoint and save.
	var previous_seed: int = active_seed
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	active_seed = (int(rng.randi() & 0x7fffffff) << 32) | int(rng.randi())
	while active_seed == previous_seed:
		active_seed = (int(rng.randi() & 0x7fffffff) << 32) | int(rng.randi())
	seed_value = str(active_seed)
	if is_instance_valid(seed_input): seed_input.text = seed_value
	suspended_trial=null
	suspended_trial_key=""
	campaign=Campaign.new()
	campaign.active=story
	campaign.streamlined=story
	campaign.compact=story
	campaign.reworked=story and reward_mode
	finite_run=finite and not story
	finite_selected=false
	campaign_selected=false
	act_checkpoint.clear()
	campaign_failed=false
	sector_number = 1
	pending_sector = false
	sector_ready = true
	profile = next_profile
	economy.reset(profile)
	economy.streamlined=campaign.active and campaign.streamlined
	economy.compact=campaign.active and campaign.compact
	economy.choice_mode=reward_mode
	if reward_mode: economy.credits=0
	run_hp = Profiles.HP[profile]
	sector_start_hp = run_hp
	protected_hits = 0
	last_reward = 0
	_reset_tools()
	board = null
	certificate.clear()
	first_cell = -1
	last_hits = 0
	message_key = "CORE_READY"
	if campaign.active: _capture_checkpoint()
	_save_session()
	_show("campaign_intro" if campaign.active else "game")
func _continue_run() -> void:
	if campaign.active and not campaign.ending.is_empty(): _show("ending_scene")
	elif campaign.active and campaign_failed: _show("campaign_recovery")
	elif pending_sector: _advance_sector()
	elif campaign.needs_intro(sector_number): _show("campaign_intro")
	else: _show("game")
func _advance_sector() -> void:
	if protocol_active or not pending_sector: return
	if not campaign.active and current_run_mode in ["FREE","ENDLESS"]:
		_record_leaderboard(current_run_mode,sector_number)
	if finite_run and sector_number>0 and sector_number%10==0:
		if free_boss_kind.is_empty():
			var boss_rng:=RandomNumberGenerator.new()
			boss_rng.randomize()
			free_boss_kind=Challenge.KINDS[boss_rng.randi_range(0,Challenge.KINDS.size()-1)]
			_save_session()
		_launch_boss_intro(free_boss_kind,"free_boss")
		return
	if campaign.active:
		if campaign.archive_pending(sector_number):
			_show("campaign_route")
			return
		var boss: String=campaign.boss_pending(sector_number)
		if not boss.is_empty():
			_save_session()
			if boss=="ADMIN" and not campaign.admin_intro_seen: _show("admin_intro")
			else: _launch_boss_intro(boss,"campaign_boss")
			return
		if sector_number>=10:
			_show("ending_scene" if not campaign.ending.is_empty() else "ending_choice")
			return
	# Shared completion route for normal wins and the hidden protocol.
	pending_sector = false
	sector_ready = true
	sector_number += 1
	_new_sector_inventory()
	economy.begin_sector(sector_number)
	economy.replenish_campaign_stock()
	sector_start_hp = run_hp
	protected_hits = 0
	_reset_tools()
	active_seed = 0 if active_seed == 9223372036854775807 else active_seed+1
	seed_value = str(active_seed)
	if is_instance_valid(seed_input):
		seed_input.text = str(active_seed)
	seed_value = str(active_seed)
	board = null
	certificate.clear()
	first_cell = -1
	last_hits = 0
	message_key = "CORE_READY"
	if campaign.active and (profile==0 or sector_number in [4,7,10]): _capture_checkpoint()
	_save_session()
	_show("campaign_intro" if campaign.needs_intro(sector_number) else "game")
func _tutorial() -> void:
	tutorial = Tutorial.new()
	var view_rect: Rect2=SceneLayout.rect("tutorial_host/ViewHost",Rect2(80,180,1266,710))
	tutorial.position=view_rect.position
	tutorial.size=view_rect.size
	tutorial.theme = theme
	tutorial.high_contrast=high_contrast
	tutorial.colorblind_mode=colorblind_mode
	tutorial.large_symbols=large_symbols
	tutorial.start_at = 0
	tutorial.text_scale = text_scale
	tutorial.completed.connect(func(step: int):
		tutorial_done = maxi(tutorial_done,step+1)
		_save_session())
	tutorial.back.connect(func(): _show("menu"))
	tutorial.ui_clicked.connect(func(): audio.play_event("menu_click"))
	tutorial.cell_clicked.connect(func(): audio.play_event("key"))
	page.add_child(tutorial)
func _reward_claimed_on_resume() -> bool:
	# Compact boss sectors use pending_sector for an unfinished encounter.
	return pending_sector and not (campaign.active and campaign.compact and not campaign.boss_pending(sector_number).is_empty())
func _load_session() -> void:
	if session_path.is_empty():
		save_failed=true
	elif DisplayServer.get_name() != "headless" or session_path!=Store.PATH:
		var report: Dictionary=Store.load_report(session_path)
		cfg=report["config"]
		save_recovered=report["source"] in ["backup","staged"]
		save_failed=report["source"]=="invalid"
	badges.restore(cfg)
	var inventory=cfg.get_value("run","bag",{})
	if inventory is Dictionary:
		for id in ["STABILIZER","IMPULSE","REBOOT","GUARD","AID","UNDO"]:
			bag[id]=clampi(int(inventory.get(id,0)),0,9999)
	bonus_heart=bool(cfg.get_value("run","extra_heart",false))
	preferred_rule=clampi(int(cfg.get_value("settings","neighbor_rule",0)),0,Tools.NAMES.size()-1)
	var saved_resolution: Variant=cfg.get_value("settings","window_resolution",DEFAULT_WINDOW_RESOLUTION)
	window_resolution=saved_resolution if saved_resolution is Vector2i and WINDOW_RESOLUTIONS.has(saved_resolution) else DEFAULT_WINDOW_RESOLUTION
	window_fullscreen=bool(cfg.get_value("settings","window_fullscreen",true))
	is_uk = bool(cfg.get_value("settings","uk",false))
	player_name=str(cfg.get_value("player","name","")).strip_edges()
	current_run_mode=str(cfg.get_value("run","mode","ENDLESS"))
	free_boss_kind=str(cfg.get_value("run","free_boss_kind",""))
	free_boss_defeated=bool(cfg.get_value("run","free_boss_defeated",false))
	endless_records.clear()
	free_records.clear()
	var saved_endless: Variant=cfg.get_value("stats","endless_records",[])
	var saved_free: Variant=cfg.get_value("stats","free_records",[])
	if saved_endless is Array:
		for item in saved_endless:
			if item is Dictionary and not str(item.get("name","")).is_empty() and typeof(item.get("levels",0))==TYPE_INT: endless_records.append({"name":str(item["name"]),"levels":int(item["levels"])})
	if saved_free is Array:
		for item in saved_free:
			if item is Dictionary and not str(item.get("name","")).is_empty() and typeof(item.get("levels",0))==TYPE_INT: free_records.append({"name":str(item["name"]),"levels":int(item["levels"])})
	# Retired menu settings use the approved fixed defaults, even for old saves.
	# Preserve the explicitly chosen first-launch safety preset (including legacy saves).
	warning_acknowledged=bool(cfg.get_value("settings","warning_acknowledged",false))
	var legacy_safe: bool=warning_acknowledged and bool(cfg.get_value("settings","clear_display",false)) and bool(cfg.get_value("settings","reduced",false)) and not bool(cfg.get_value("settings","lamp_animation",true))
	var safe_preset: bool=bool(cfg.get_value("settings","warning_safe_preset",legacy_safe))
	cfg.set_value("settings","warning_safe_preset",safe_preset)
	high_contrast=false
	colorblind_mode=bool(cfg.get_value("settings","colorblind_mode",false))
	large_symbols=false
	clear_display=safe_preset
	text_scale=DEFAULT_TEXT_SCALE
	lamp_animation=not safe_preset
	amount=DEFAULT_CRT_STRENGTH
	glass=true
	reduced=safe_preset
	flicker=true
	glitches=true
	global_amount=DEFAULT_SCENE_GRADE
	tutorial_done = clampi(int(cfg.get_value("stats","tutorial",0)),0,9)
	sessions = maxi(0,int(cfg.get_value("stats","sessions",0)))
	wins = maxi(0,int(cfg.get_value("stats","wins",0)))
	losses = maxi(0,int(cfg.get_value("stats","losses",0)))
	sector_number = maxi(1,int(cfg.get_value("run","sector",1)))
	campaign=Campaign.new()
	finite_run=bool(cfg.get_value("run","finite",false)) and sector_number<=10
	var raw_campaign: Variant = cfg.get_value("run","campaign",{})
	if raw_campaign is Dictionary and not raw_campaign.is_empty():
		if not campaign.restore(raw_campaign,sector_number): save_failed=true
	if campaign.active:
		finite_run=false
		current_run_mode="CAMPAIGN"
	elif finite_run:
		current_run_mode="FREE"
	else:
		current_run_mode="ENDLESS"
	var saved_checkpoint: Variant=cfg.get_value("run","act_checkpoint",{})
	act_checkpoint=saved_checkpoint.duplicate(true) if saved_checkpoint is Dictionary else {}
	ending_gallery.clear()
	var saved_gallery: Variant=cfg.get_value("stats","endings",[])
	if saved_gallery is Array:
		for id in saved_gallery:
			if id in Campaign.ENDINGS and not ending_gallery.has(id): ending_gallery.append(id)
	collection.restore(cfg,campaign.records)
	campaign_failed=campaign.active and bool(cfg.get_value("run","campaign_failed",false))
	last_reward=clampi(int(cfg.get_value("run","last_reward",0)),0,Economy.MAX_CREDITS)
	pending_sector = bool(cfg.get_value("run","pending_sector",false))
	sector_ready = bool(cfg.get_value("run","sector_ready",false)) and not pending_sector
	profile = clampi(int(cfg.get_value("run","profile",1)),0,3)
	active_seed = int(cfg.get_value("run","seed",1701))
	seed_value = str(active_seed)
	economy.reset(profile)
	economy.streamlined=campaign.active and campaign.streamlined
	economy.compact=campaign.active and campaign.compact
	run_hp = clampi(int(cfg.get_value("run","hp",Profiles.HP[profile])),1,Profiles.HP[profile])
	sector_start_hp = run_hp
	protected_hits = 0
	var econ: Variant = cfg.get_value("run","economy",{})
	var reward_claimed: bool=_reward_claimed_on_resume()
	if econ is Dictionary and not econ.is_empty(): economy.restore(econ,sector_number,reward_claimed)
	else:
		economy.begin_sector(sector_number)
		economy.rewarded_sector = sector_number if reward_claimed else sector_number-1
	_apply_hp_cap()
	_reset_tools()
	if pending_sector and economy.choice_mode:
		hints_left=clampi(int(cfg.get_value("run","hints",hints_left)),0,_hint_limit())
		rewinds_left=clampi(int(cfg.get_value("run","rewinds",rewinds_left)),0,_rewind_limit())
	if economy.chosen_reward=="STABILIZER" and not cfg.has_section_key("run","bag") and not reward_claimed: bag["STABILIZER"]=1
	var raw: Variant = cfg.get_value("run","data",{})
	if raw is Dictionary and not raw.is_empty():
		var resumed: Dictionary = Store.restore(raw)
		if resumed.is_empty():
			save_failed = true
		else:
			board = resumed["board"]
			phantom = resumed["phantom"]
			parasite = resumed["parasite"]
			anomaly_plan=resumed["anomaly_plan"]
			pending_sector = false
			sector_ready = false
			profile = resumed["profile"]
			active_seed = resumed["seed"]
			seed_value = str(active_seed)
			first_cell = resumed["first"]
			certificate = resumed["certificate"]
			last_hits = board.hits
			run_hp = board.hp
			sector_start_hp = resumed["start_hp"]
			protected_hits = resumed["protected_hits"]
			message_key = "CORE_ACTIVE"
			hints_left = clampi(int(cfg.get_value("run","hints",_hint_limit())),0,_hint_limit())
			rewinds_left = clampi(int(cfg.get_value("run","rewinds",_rewind_limit())),0,_rewind_limit())
			var previous: Variant = cfg.get_value("run","rewind_data",{})
			if previous is Dictionary and rewinds_left>0 and not previous.is_empty():
				var checked: Dictionary = Store.restore(previous)
				if not checked.is_empty() and checked["profile"]==profile and checked["seed"]==active_seed and checked["first"]==first_cell:
					var prior: Board = checked["board"]
					if prior._mask==board._mask: rewind_data = previous.duplicate(true)
func _save_session() -> void:
	badges.sync(self)
	badges.save(cfg)
	cfg.set_value("run","bag",bag.duplicate())
	cfg.set_value("run","extra_heart",bonus_heart)
	if warning_pending or startup_language_pending or session_path.is_empty(): return
	if DisplayServer.get_name() == "headless" and session_path==Store.PATH: return
	cfg.set_value("settings","neighbor_rule",preferred_rule)
	cfg.set_value("settings","window_resolution",window_resolution)
	cfg.set_value("settings","window_fullscreen",window_fullscreen)
	cfg.set_value("settings","uk",is_uk)
	cfg.set_value("player","name",player_name)
	cfg.set_value("run","mode",current_run_mode)
	cfg.set_value("run","free_boss_kind",free_boss_kind)
	cfg.set_value("run","free_boss_defeated",free_boss_defeated)
	cfg.set_value("stats","endless_records",endless_records)
	cfg.set_value("stats","free_records",free_records)
	cfg.set_value("settings","contrast",high_contrast)
	cfg.set_value("settings","colorblind_mode",colorblind_mode)
	cfg.set_value("settings","large_symbols",large_symbols)
	cfg.set_value("settings","clear_display",clear_display)
	cfg.set_value("settings","text_scale",text_scale)
	cfg.set_value("settings","lamp_animation",lamp_animation)
	cfg.set_value("settings","warning_acknowledged",warning_acknowledged)
	cfg.set_value("settings","crt",amount)
	cfg.set_value("settings","glass",glass)
	if cfg.has_section_key("settings","curve"): cfg.erase_section_key("settings","curve")
	cfg.set_value("settings","reduced",reduced)
	cfg.set_value("settings","flicker_v2",flicker)
	cfg.set_value("settings","glitches",glitches)
	cfg.set_value("settings","grade",global_amount)
	cfg.set_value("settings","sfx",audio.sfx_level)
	cfg.set_value("settings","hum",audio.hum_level)
	cfg.set_value("settings","music",audio.music_level)
	cfg.set_value("settings","master",audio.master_level)
	cfg.set_value("settings","sound",audio.enabled)
	cfg.set_value("stats","tutorial",tutorial_done)
	cfg.set_value("stats","sessions",sessions)
	cfg.set_value("stats","wins",wins)
	cfg.set_value("stats","losses",losses)
	cfg.set_value("stats","endings",ending_gallery.duplicate())
	collection.write(cfg)
	cfg.set_value("run","sector",sector_number)
	cfg.set_value("run","campaign",campaign.snapshot())
	cfg.set_value("run","finite",finite_run)
	cfg.set_value("run","act_checkpoint",act_checkpoint)
	cfg.set_value("run","campaign_failed",campaign_failed)
	cfg.set_value("run","pending_sector",pending_sector)
	cfg.set_value("run","last_reward",last_reward)
	cfg.set_value("run","sector_ready",sector_ready)
	cfg.set_value("run","profile",profile)
	cfg.set_value("run","seed",active_seed)
	cfg.set_value("run","hp",run_hp)
	cfg.set_value("run","data",_snapshot_board())
	cfg.set_value("run","economy",economy.snapshot())
	cfg.set_value("run","hints",hints_left)
	cfg.set_value("run","rewinds",rewinds_left)
	cfg.set_value("run","rewind_data",rewind_data if board!=null and not board.finished() else {})
	save_failed = Store.write_config(cfg,session_path) != OK
	if not save_failed: save_recovered=false
func begin_boot() -> void:
	end_boot()
	if is_instance_valid(page): page.hide()
	boot_overlay=ColorRect.new()
	(boot_overlay as ColorRect).color=Color("081710")
	boot_overlay.size=size
	add_child(boot_overlay)
	var extent:=Vector2(1206,822)
	boot_log=_label("", Rect2(Vector2(110,65),extent), boot_overlay, 25, GREEN, "bios/boot_log")
	boot_log.name="BIOSConsole"
	boot_log.autowrap_mode=TextServer.AUTOWRAP_OFF
	# Fit the complete 24-line transcript before typing so layout never jumps.
	var point: int=maxi(12,roundi(25*text_scale))
	var font: Font=theme.default_font
	while point>12:
		var measured: Vector2=font.get_multiline_string_size(DOS_BOOT_TRANSCRIPT,HORIZONTAL_ALIGNMENT_LEFT,-1,point)
		if measured.x<=extent.x and measured.y+4.0*DOS_BOOT_TRANSCRIPT.count("\n")<=extent.y: break
		point-=1
	boot_log.add_theme_font_size_override("font_size",point)
	update_boot(0.0,false)
func update_boot(progress: float, aperture_open: bool=true) -> void:
	if not is_instance_valid(boot_overlay): return
	boot_log.visible=aperture_open
	if not aperture_open:
		boot_log.text=""
		return
	var typed: int=floori(DOS_BOOT_TRANSCRIPT.length()*clampf((progress-0.055)/0.84,0.0,1.0))
	boot_log.text=DOS_BOOT_TRANSCRIPT if typed>=DOS_BOOT_TRANSCRIPT.length() else DOS_BOOT_TRANSCRIPT.substr(0,typed)+"|"
func end_boot() -> void:
	if is_instance_valid(boot_overlay):
		remove_child(boot_overlay)
		boot_overlay.queue_free()
		boot_overlay = null
		if is_instance_valid(page): page.show()
func _show_outcome(won: bool) -> void:
	# Figma 63:9151 / 63:9226. Presentation only: render the real completed
	# board in native read-only cells. Keep the existing game state and route.
	if board==null or not board.finished() or protocol_active or screen!="game": return
	if is_instance_valid(outcome_banner): return
	if won:
		_victory(_game_next)
		return
	for child in page.get_children():
		if child is Control and child!=next_button: child.hide()
	var result:=Control.new()
	result.name="RoundResult"
	result.mouse_filter=Control.MOUSE_FILTER_IGNORE
	outcome_banner=result
	_place(result,Rect2(Vector2.ZERO,page.size),page)
	var tint: Color=GREEN if won else Color("f18b7d")
	_result_heading(tr("FIGMA_ROUND_WON" if won else "FIGMA_ROUND_LOST"), Rect2(124,88,1170,54), result, tint, "round_result/figma_round_won")
	var line:=ColorRect.new()
	line.color=DIM
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_place(line, Rect2(80,142,1266,2), result, "round_result/line")
	var review:=GridContainer.new()
	review.name="RoundReviewBoard"
	review.columns=board.width
	review.mouse_filter=Control.MOUSE_FILTER_IGNORE
	review.add_theme_constant_override("h_separation",4)
	review.add_theme_constant_override("v_separation",4)
	var cell:=Geometry.grid_metrics(Vector2(520,520),board.width,board.height,4.0)
	var extent:=Vector2(board.width,board.height)*cell+Vector2(board.width-1,board.height-1)*4.0
	if board.width==board.height: extent=Vector2(520,520)
	_place(review, Rect2(Vector2(124,240)+(Vector2(520,520)-extent)*0.5,extent), result, "round_result/review")
	for i in range(board.cells.size()):
		var state: int=board.cells[i]
		var ink: Color=DIM
		var fill:=Color("0c2117")
		var value: String="·"
		if state==Board.Cell.OPEN:
			var clue: int=board.clue(i,board.rule)
			value="" if clue==0 else str(clue)
			ink=GREEN
			fill=Color("244a30")
		elif state==Board.Cell.FLAG:
			value="⚑"
			ink=GREEN
		elif state==Board.Cell.NEUTRALIZED:
			value="×"
			ink=RED
			fill=Color("491e19")
		var tile:=Panel.new()
		tile.name="ReviewCell_"+str(i)
		tile.mouse_filter=Control.MOUSE_FILTER_IGNORE
		tile.custom_minimum_size=cell
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.size_flags_vertical=Control.SIZE_EXPAND_FILL
		var review_edge: Color=Access.readable(DIM,high_contrast)
		var review_width: int=1
		if colorblind_mode:
			var palette: Dictionary=Access.cvd_cell(state,high_contrast)
			fill=palette["fill"]
			ink=palette["ink"]
			review_edge=palette["edge"]
			review_width=palette["width"]
		tile.add_theme_stylebox_override("panel",_style(fill,review_edge,review_width))
		review.add_child(tile)
		if state==Board.Cell.FLAG:
			var flag:=TextureRect.new()
			flag.texture=NewUIAssets.texture("flag")
			flag.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			flag.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			flag.modulate=GREEN
			flag.mouse_filter=Control.MOUSE_FILTER_IGNORE
			_place(flag,Rect2(cell*0.22,cell*0.56),tile)
		elif state==Board.Cell.NEUTRALIZED and not high_contrast and not colorblind_mode:
			NewUIAssets.review_mine(tile,cell)
		else:
			var glyph:=_label(value,Rect2(Vector2.ZERO,cell),tile,maxi(14,int(minf(cell.x,cell.y)*(0.76 if large_symbols else 0.62))),ink)
			glyph.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			glyph.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			glyph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_heading(tr("FIGMA_ROUND_RESTORED" if won else "FIGMA_ROUND_EXHAUSTED"), Rect2(740,300,550,72), result, tint, "round_result/figma_round_restored")
	var hearts:=Hearts.new()
	hearts.name="RoundHealth"
	_place(hearts, Rect2(740,406,mini(_max_hp()*61,550),54), result, "round_result/hearts")
	hearts.set_health(board.hp,_max_hp(),high_contrast)
	# Reuse the primary button and its existing campaign/reward route.
	next_button.name="RoundPrimary"
	var primary_rect: Rect2=SceneLayout.rect("round_result/RoundPrimary",Rect2(740,650,550,70))
	next_button.position=primary_rect.position
	next_button.text=tr("REF_NEXT" if won else "TUT_REPEAT")
	next_button.tooltip_text=next_button.text
	next_button.add_theme_font_size_override("font_size",Access.fit_font(theme.default_font,next_button.text,SceneLayout.font_size("round_result/RoundPrimary",Rect2(740,650,550,70),27),text_scale,primary_rect.size-Vector2(16,8),false))
	next_button.size=primary_rect.size
	next_button.add_theme_stylebox_override("normal",_style(Color("0c2117"),AMBER,2))
	next_button.show()
	var back:=_button(tr("VIS_BACK"), Rect2(740,745,550,70), result, func(): _show("menu"), 27, "round_result/back")
	back.name="RoundBack"
	Access.quiet_buttons(result)
	Access.quiet_button(next_button)
	next_button.grab_focus()
var result_font: SystemFont
func _result_heading(value: String,rect: Rect2,parent: Control,tint: Color, slot: String="") -> void:
	if result_font==null:
		result_font=SystemFont.new()
		result_font.font_names=terminal_font.font_names
		result_font.font_weight=700
	var heading:=_label(value,rect,parent,38,tint,slot)
	rect=heading.get_rect()
	heading.add_theme_font_override("font",result_font)
	heading.add_theme_font_size_override("font_size",Access.fit_font(result_font,value,SceneLayout.font_size(slot,rect,38),text_scale,rect.size,true))
func _round_route_preview() -> String:
	if campaign.active:
		if campaign.archive_pending(sector_number): return tr("CAM_ROUTE")
		var boss: String=campaign.boss_pending(sector_number)
		if not boss.is_empty(): return tr("CAM_BOSS")+" // "+boss
		if sector_number>=10: return tr("CAM_FINAL_CHOICE")
	if finite_run and sector_number>0 and sector_number%10==0: return tr("CAM_BOSS")+" // "+(free_boss_kind if not free_boss_kind.is_empty() else tr("MODE_FREE_BOSS"))
	return tr("VIS_SECTOR")+" %02d" % (sector_number+1)

func _record_leaderboard(mode: String, levels: int) -> void:
	if player_name.strip_edges().is_empty() or mode not in ["FREE","ENDLESS"]: return
	var records: Array[Dictionary]=free_records if mode=="FREE" else endless_records
	var updated: bool=false
	for index in range(records.size()):
		if str(records[index].get("name",""))==player_name:
			records[index]["levels"]=maxi(int(records[index].get("levels",0)),levels)
			updated=true
			break
	if not updated: records.append({"name":player_name,"levels":levels})
	records.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return int(a.get("levels",0))>int(b.get("levels",0)))
	while records.size()>10: records.pop_back()
	if mode=="FREE": free_records=records
	else: endless_records=records
	_save_session()
var final_levels: int=0
var final_health: int=0
var final_opened: int=0
var from_summary: bool=false
func _endless() -> bool:
	return current_run_mode=="ENDLESS" and not campaign.active and not finite_run
func _finish_endless() -> void:
	if not _endless(): return
	if not pause_origin.is_empty(): _restore_frozen_page()
	final_levels=sector_number if pending_sector else maxi(0,sector_number-1)
	final_health=run_hp
	final_opened=board.opened if board!=null else 0
	bag.clear()
	pending_sector=false
	sector_ready=false
	board=null
	certificate.clear()
	rewind_data.clear()
	first_cell=-1
	_record_leaderboard("ENDLESS",final_levels)
	_save_session()
	_show("run_summary")
func _run_summary() -> void:
	var rows: Array[String]=[player_name,tr("VIS_DIFFICULTY")+"   "+_difficulty_name(profile,true),tr("SECTORS_CLEARED")+"   "+str(final_levels),tr("LAST_OPEN")+"   "+str(final_opened),tr("REF_YOUR_HEALTH")+"   %d / %d" % [final_health,_max_hp()]]
	for i in range(rows.size()):
		var row:=_label(rows[i],Rect2(130,228+i*92,1166,74),page,38 if i==0 else 29,GREEN if i==0 else DIM)
		row.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_button(tr("SHOW_RANKINGS"),Rect2(363,802,700,68),page,func(): _show("leaderboards"),26).name="ShowRankings"
	_figma_nav(tr("VIS_BACK"),Rect2(80,806,248,60),func(): _show("menu"))
func _leaderboards() -> void:
	_label(tr("LEADERBOARD_ENDLESS"),Rect2(124,205,520,52),page,30,GREEN,"settings_video/leaderboard_endless")
	_label(tr("LEADERBOARD_FREE"),Rect2(720,205,520,52),page,30,GREEN,"settings_video/leaderboard_free")
	for i in range(10):
		var left: String="%02d  %s  —  %d" % [i+1,str(endless_records[i].get("name","")),int(endless_records[i].get("levels",0))] if i<endless_records.size() else "%02d  —" % (i+1)
		var right: String="%02d  %s  —  %d" % [i+1,str(free_records[i].get("name","")),int(free_records[i].get("levels",0))] if i<free_records.size() else "%02d  —" % (i+1)
		_label(left,Rect2(124,270+i*48,520,42),page,20,DIM,"settings_video/leaderboard_endless_row")
		_label(right,Rect2(720,270+i*48,520,42),page,20,DIM,"settings_video/leaderboard_free_row")
	_figma_nav(tr("VIS_BACK"),Rect2(124,810,250,60),func(): _show("run_summary" if from_summary else "settings"),"settings_video/leaderboard_back")

func _language() -> void:
	if screen!="settings" or protocol_active: return
	is_uk = not is_uk
	cfg.set_value("settings","uk",is_uk)
	TranslationServer.set_locale("uk" if is_uk else "en")
	_save_session()
	_show(screen)
func _help() -> void:
	_label(tr("VIS_HELP_TEXT"), Rect2(124,215,1170,500), page, 34, GREEN, "help/vis_help_text")
	_button(tr("VIS_BACK"), Rect2(124,790,350,62), page, func(): _show("menu"), 27, "help/vis_back")
	# No player-facing diagnostics entry; direct QA access is retained.
func _settings_back() -> void:
	_show("pause" if not pause_origin.is_empty() else settings_return)
func _settings_nav(category: String) -> void:
	var group: String="settings_video" if category=="settings" else "settings_audio"
	var back:=_figma_nav(tr("VIS_BACK"), Rect2(124,835,250,57), _settings_back, group+"/back")
	back.name="SettingsBack"
	var ids: Array[String]=["settings","audio"]
	var keys: Array[String]=["REF_VIDEO","VIS_AUDIO"]
	for i in range(ids.size()):
		var tab:=_button(tr(keys[i]), Rect2((size.x-580.0)*0.5+i*295,242,285,58), page, _show.bind(ids[i]), 26, group+"/tab")
		tab.name="SettingsTab_"+ids[i]
		if ids[i]==category:
			tab.disabled=true
			tab.add_theme_color_override("font_disabled_color",AMBER)
			tab.add_theme_stylebox_override("disabled",_style(Color("1d2c1c"),AMBER,3))
func _settings() -> void:
	_settings_nav("settings")
	var language_button := _button(tr("VIS_LANGUAGE")+": "+("Українська" if is_uk else "English"), Rect2(124,356,1170,62), page, _language, 27, "settings_video/language_button")
	language_button.name = "LanguageSetting"
	_button(tr("FIGMA_FULLSCREEN")+": "+_on_off(window_fullscreen), Rect2(124,446,1170,62), page, func(): fullscreen_requested.emit(); _show("settings"), 27, "settings_video/figma_fullscreen")
	var resolution_button:=_button(tr("VIS_RESOLUTION")+": "+(tr("VIS_DESKTOP_NATIVE") if window_fullscreen else resolution_name(window_resolution)), Rect2(124,536,1170,62), page, func(): _show("resolution"), 27, "settings_video/resolution_button")
	resolution_button.name="ResolutionSetting"
	var cvd:=_button(tr("ACC_COLORBLIND")+": "+_on_off(colorblind_mode),Rect2(124,626,1170,62),page,func():
		colorblind_mode=not colorblind_mode
		_apply()
		_show("settings"),27,"settings_video/colorblind_button")
	cvd.name="ColorblindSetting"
	var records_button:=_button(tr("LEADERBOARD_BUTTON"),Rect2(744,835,550,57),page,func(): _show("leaderboards"),26,"settings_video/leaderboards")
	records_button.name="LeaderboardButton"
	_button(tr("ACH_TITLE"),Rect2(390,835,336,57),page,_show.bind("achievements"),24).name="AchievementsButton"
	cvd.tooltip_text=tr("ACC_COLORBLIND_HELP")
	var restricted: bool=pause_origin=="game" and _simple_campaign()
	var current: int=board.rule if pause_origin=="game" and board!=null else (_allowed_rule(preferred_rule) if restricted else preferred_rule)
	var rule:=_button(tr("NEIGHBOR_SETTING")+"  /  "+_rule_name(current),Rect2(124,716,1170,62),page,_settings_rule,26,"settings_video/neighbor_rule")
	rule.name="NeighborRuleSetting"
	rule.disabled=restricted and sector_number<4
	rule.tooltip_text=tr("NEIGHBOR_LOCKED" if rule.disabled else "NEIGHBOR_HELP")

func _allowed_rule(value: int) -> int:
	if _simple_campaign() and (sector_number<4 or value>Rules.Rule.CROSS): return Rules.Rule.CLASSIC
	return value

func _settings_rule() -> void:
	var in_game:=pause_origin=="game"
	if in_game and _simple_campaign() and sector_number<4: return
	var current: int=board.rule if in_game and board!=null else (_allowed_rule(preferred_rule) if in_game else preferred_rule)
	preferred_rule=(current+1)%(2 if in_game and _simple_campaign() else Tools.NAMES.size())
	if (in_game or pause_origin.is_empty()) and board!=null and not board.finished():
		board.rule=_allowed_rule(preferred_rule)
		_clear_inspection()
		hint_cell=-1
		hint_sources.clear()
		if not rewind_data.is_empty(): rewind_data["rule"]=board.rule
	audio.play_event("rule")
	_save_session()
	_show("settings")

static func resolution_name(value: Vector2i) -> String:
	return "%d × %d" % [value.x,value.y]
static func fit_window_resolution(requested: Vector2i, available: Vector2i) -> Vector2i:
	var factor: float=minf(1.0,minf(float(maxi(1,available.x))/maxi(1,requested.x),float(maxi(1,available.y))/maxi(1,requested.y)))
	return Vector2i(maxi(1,floori(requested.x*factor)),maxi(1,floori(requested.y*factor)))
func available_window_size() -> Vector2i:
	if DisplayServer.get_name()=="headless": return Vector2i(7680,4320)
	var usable: Rect2i=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	return Vector2i(maxi(1,usable.size.x-24),maxi(1,usable.size.y-56))
func _select_resolution(value: Vector2i) -> void:
	if not WINDOW_RESOLUTIONS.has(value) or fit_window_resolution(value,available_window_size())!=value: return
	window_resolution=value
	window_fullscreen=false
	resolution_requested.emit()
	_save_session()
	_show("resolution")
func _resolution_settings() -> void:
	_figma_nav(tr("VIS_BACK"), Rect2(124,835,250,57), func(): _show("settings"), "settings_resolution/vis_back")
	_label(tr("VIS_RESOLUTION"), Rect2(114,204,880,66), page, 37, GREEN, "settings_resolution/vis_resolution")
	var native_size: Vector2i=Vector2i.ZERO if DisplayServer.get_name()=="headless" else DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	var native_text: String=tr("VIS_NATIVE_FULLSCREEN")
	if native_size!=Vector2i.ZERO: native_text+=" — "+resolution_name(native_size)
	var full:=_button(("✓ " if window_fullscreen else "")+native_text, Rect2(124,290,1040,62), page, func():
		window_fullscreen=true
		resolution_requested.emit()
		_save_session()
		_show("resolution"), 26, "settings_resolution/full")
	full.name="NativeFullscreen"
	_label(tr("VIS_RESOLUTION_HELP"), Rect2(124,365,1040,70), page, 24, DIM, "settings_resolution/vis_resolution_help")
	var available: Vector2i=available_window_size()
	for i in range(WINDOW_RESOLUTIONS.size()):
		var value: Vector2i=WINDOW_RESOLUTIONS[i]
		var col: int=i%3
		var row: int=floori(i/3.0)
		var selected: bool=not window_fullscreen and window_resolution==value
		var b:=_button(("✓ " if selected else "")+resolution_name(value), Rect2(124+col*350,444+row*70,340,58), page, func(): _select_resolution(value), 27, "settings_resolution/b")
		b.name="Resolution_%dx%d" % [value.x,value.y]
		if fit_window_resolution(value,available)!=value:
			b.disabled=true
			b.tooltip_text=tr("VIS_RESOLUTION_UNAVAILABLE")
			b.add_theme_color_override("font_disabled_color",Color("737973"))
	_label(tr("VIS_RESOLUTION_NOTE"), Rect2(124,732,1040,62), page, 23, DIM, "settings_resolution/vis_resolution_note")
func _audio_settings() -> void:
	_settings_nav("audio")
	_button(tr("VIS_SOUND")+": "+_on_off(audio.enabled), Rect2(124,316,1040,54), page, func(): audio.set_levels(audio.sfx_level,audio.hum_level,not audio.enabled); _save_session(); _show("audio"), 27, "settings_audio/vis_sound")
	_audio_slider(tr("VIS_MASTER"),audio.master_level,378,"master")
	_audio_slider(tr("VIS_SFX"),audio.sfx_level,465,"sfx")
	_audio_slider(tr("VIS_HUM"),audio.hum_level,552,"hum")
	_audio_slider(tr("VIS_MUSIC"),audio.music_level,639,"music")
func _audio_slider(caption: String, value: float, y: float, channel: String) -> void:
	var readout := _label(caption+": "+str(roundi(value*100))+"%", Rect2(124,y,1040,42), page, 28, GREEN, "settings_audio/readout")
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.name="AudioSlider_"+channel
	_figma_slider(slider,false)
	_place(slider, Rect2(124,y+45,1040,34), page, "settings_audio/slider")
	slider.value_changed.connect(func(v: float):
		readout.text = caption+": "+str(roundi(v*100))+"%"
		if channel=="sfx": audio.set_levels(v,audio.hum_level,audio.enabled)
		elif channel=="hum": audio.set_levels(audio.sfx_level,v,audio.enabled)
		elif channel=="master": audio.set_master(v)
		else: audio.set_music_level(v)
		_save_session())
func _fullscreen_active() -> bool:
	if DisplayServer.get_name() == "headless": return int(ProjectSettings.get_setting("display/window/size/mode",0)) == 3
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
func _on_off(value: bool) -> String:
	return tr("VIS_ON" if value else "VIS_OFF")
func _apply() -> void:
	effects_changed.emit(0.0 if clear_display else amount,glass,reduced,flicker and not clear_display,0.0 if clear_display else global_amount,glitches and not clear_display)
	_save_session()
func _game() -> void:
	# Figma 63:6871. Preserve all existing gameplay bindings and real model values.
	var left := _panel(Rect2(80,88,405,786), "game/left")
	left.name="GameHud"
	_label(tr("VIS_SECTOR")+(" %02d/10" if _simple_campaign() else " %02d") % sector_number, Rect2(30,12,345,55), left, 32, GREEN, "game/vis_sector")
	if campaign.active:
		_label("ACT %d // %s" % [campaign.act_index(sector_number)+1,Campaign.ACT_IDS[campaign.act_index(sector_number)]], Rect2(30,72,345,30), left, 17, AMBER, "game/label")
		_label(tr("VIS_PROFILE_"+Profiles.IDS[profile].to_upper()), Rect2(30,104,345,38), left, 21, DIM, "game/vis_profile_")
		narrative_label=_label("", Rect2(30,150,345,110), left, 21, AMBER, "game/narrative_label")
		narrative_label.name="LiveTransmission"
	else:
		_label(tr("VIS_DIFFICULTY")+"\n"+_difficulty_name(profile,true) if _endless() else tr("VIS_DIFFICULTY")+"\n"+tr("VIS_PROFILE_"+Profiles.IDS[profile].to_upper()), Rect2(30,78,345,84), left, 30, GREEN, "game/vis_difficulty")
	var track := Panel.new()
	track.name="GameProgressTrack"
	track.add_theme_stylebox_override("panel",_style(Color("09170f"),DIM,1))
	track.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var progress_y: float=222.0 if _endless() else 386.0
	_place(track, Rect2(23,progress_y,362,18), left, "game/track")
	recovered=_label(tr("SIMPLE_PROGRESS"), Rect2(23,progress_y-38,362,36), left, 22, DIM, "game/recovered")
	recovered.name="ProgressCaption"
	integrity=null
	health_hearts=Hearts.new()
	health_hearts.name="RunHealthHearts"
	_place(health_hearts, Rect2(60,644,285,70), left, "game/health_hearts")
	_label(tr("REF_YOUR_HEALTH"), Rect2(16,596,370,38), left, 20, DIM, "game/ref_your_health")
	progress_fill = ColorRect.new()
	progress_fill.color = GREEN
	progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(progress_fill,Rect2(0,0,0,track.size.y),track)
	progress_target=0.0
	# These real game messages and advanced actions are not all pictured by Figma.
	# Keep them accessible in the unused sidebar space, without a second panel.
	status = _label("", Rect2(22,264,362,32), left, 21, GREEN, "game/status")
	status.name="SystemMessage"
	flag_count = _label("", Rect2(515,881,180,52), page, 21, GREEN, "game/flag_count")
	credit_label = _label("", Rect2(701,881,202,52), page, 20, AMBER, "game/credit_label")
	journal_button = _button(tr("VIS_JOURNAL"), Rect2(16,306,180,30), left, _open_journal, 18, "game/journal_button")
	cleanse_button = _button(tr("VIS_CLEANSE"), Rect2(206,306,180,30), left, _cleanse, 18, "game/cleanse_button")
	portal_button = _button("PORTAL", Rect2(206,410,180,26), left, _toggle_portal, 18, "game/portal_button")
	portal_button.hide()
	hint_button = _button("", Rect2(16,439,370,62), left, _request_hint, 25, "game/hint_button")
	hint_button.name="GameHint"
	rewind_button = _button("", Rect2(16,539,370,46), left, _rewind, 23, "game/rewind_button")
	rewind_button.name="GameUndo"
	shield_button = _button("", Rect2(16,507,180,26), left, _arm_shield, 18, "game/shield_button")
	analyzer_button = _button("", Rect2(206,507,180,26), left, _select_inspection.bind("analyzer"), 18, "game/analyzer_button")
	third_button = _button("", Rect2(16,714,180,26), left, _select_inspection.bind("third"), 18, "game/third_button")
	if _guided_early():
		guide_label=_label("", Rect2(22,264,362,68), left, 20, AMBER, "game/guide_label")
		guide_label.name="FieldGuide"
		guide_label.add_theme_constant_override("line_spacing",-2)
		guide_label.clip_text=true
	grid = GridContainer.new()
	grid.name="GameBoard"
	var w: int = Profiles.SIZES[profile] if board == null else board.width
	var h: int = Profiles.SIZES[profile] if board == null else board.height
	grid.columns = w
	grid.add_theme_constant_override("h_separation",Geometry.GAME_CELL_GAP)
	grid.add_theme_constant_override("v_separation",Geometry.GAME_CELL_GAP)
	var gap: float = float(Geometry.GAME_CELL_GAP)
	var board_area: Rect2=SceneLayout.rect("game/GameBoard",Rect2(Geometry.GAME_GRID_CENTER-Geometry.GAME_GRID_AREA*0.5,Geometry.GAME_GRID_AREA))
	var cell: Vector2 = Geometry.grid_metrics(board_area.size,w,h,gap)
	var extent: Vector2 = board_area.size if w==h else Vector2(w,h)*cell+Vector2(w-1,h-1)*gap
	_place(grid,Rect2(board_area.get_center()-extent*0.5,extent),page)
	left.size.y=grid.position.y+extent.y-left.position.y
	_add_log_button(left,Rect2(16,473,373,72))
	last_states.clear()
	last_visual_styles.clear()
	var grid_focus: StyleBoxFlat=Access.focus_style(high_contrast)
	for i in range(w*h):
		var btn := Button.new()
		btn.custom_minimum_size = cell
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical=Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size",maxi(14,int(minf(cell.x,cell.y)*(0.76 if large_symbols else 0.62))))
		for style_name in ["normal","hover","pressed","disabled"]:
			btn.add_theme_stylebox_override(style_name,style_bank.get_style(Color("183b27"),DIM,2))
		btn.add_theme_stylebox_override("focus",grid_focus)
		btn.pressed.connect(_reveal.bind(i))
		btn.gui_input.connect(_cell_input.bind(i))
		grid.add_child(btn)
		buttons.append(btn)
		var mark := Panel.new()
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(mark)
		mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mark.hide()
		marks.append(mark)
		btn.mouse_entered.connect(_inspect_cell.bind(i))
		btn.mouse_exited.connect(_leave_cell.bind(i))
		last_states.append(-1)
		last_visual_styles.append([])
	var seed_caption:=_label(tr("CORE_SEED"), Rect2(80,898,100,36), page, 28, GREEN, "game/seed_caption")
	seed_caption.name="GameSeedCaption"
	seed_caption.hide()
	seed_input = LineEdit.new()
	seed_input.text = str(active_seed) if board != null else seed_value
	seed_input.editable = board == null
	seed_input.name="GameSeed"
	# Fit the longest signed 64-bit seed and account for LineEdit minimum height.
	# Leave the approved field and sidebar untouched; the advanced footer is not in Figma.
	seed_input.add_theme_font_size_override("font_size",Access.fit_font(theme.default_font,"-9223372036854775808",22,text_scale,Vector2(218,36),false))
	_place(seed_input, Rect2(184,892,230,44), page, "game/seed_input")
	# Internal seed control retained for deterministic regression fixtures only.
	seed_input.focus_mode=Control.FOCUS_NONE
	seed_input.mouse_filter=Control.MOUSE_FILTER_IGNORE
	seed_input.hide()
	next_button = _button(tr("CORE_NEW"), Rect2(910,881,391,52), page, _game_next, 28, "game/next_button")
	_refresh()
	progress_fill.size.x=progress_target
	if board!=null and board.finished() and not protocol_active: _show_outcome(board.won())
func _game_next() -> void:
	if is_instance_valid(outcome_banner) and board!=null and board.finished() and not board.won():
		if campaign.active and campaign_failed: _show("campaign_recovery")
		else: _start_profile(profile,false,finite_run,economy.choice_mode)
	elif pending_sector:
		_advance_sector()
		if screen=="game" and _shop_available(): _show("shop")
	elif _shop_available(): _show("shop")
	elif campaign.active and campaign_failed: _show("campaign_recovery")
	else: _show("modes")
func _reset() -> void:
	if protocol_active: return
	pending_sector = false
	sector_ready = true
	_reset_tools()
	var had_result: bool=is_instance_valid(outcome_banner)
	if had_result: outcome_banner.queue_free()
	board = null
	certificate.clear()
	last_hits = 0
	message_key = "CORE_READY"
	first_cell = -1
	if is_instance_valid(seed_input): seed_input.editable = true
	_save_session()
	if had_result: _show("game")
	else: _refresh()
func _reveal(i: int) -> void:
	if not pause_origin.is_empty() or protocol_active or pending_sector: return
	if not inspect_mode.is_empty():
		_inspect_target(i)
		return
	if board == null:
		if not seed_input.text.is_valid_int():
			message_key = "CORE_SEED_BAD"
			audio.play_event("invalid")
			_refresh()
			return
		var generated: Dictionary = Profiles.generate(profile,seed_input.text.to_int(),i)
		if generated.is_empty():
			message_key = "CORE_FAIL"
			audio.play_event("invalid")
			_refresh()
			return
		certificate = generated["certificate"]
		active_seed = seed_input.text.to_int()
		first_cell = i
		# Story checkpoint includes the chosen seed and purchases before opening.
		if campaign.active and profile==0: _capture_checkpoint()
		seed_input.editable = false
		sector_start_hp = clampi(run_hp,1,_max_hp())
		protected_hits = 0
		board = Board.new(Profiles.SIZES[profile],Profiles.SIZES[profile],generated["mask"],sector_start_hp)
		board.rule=_allowed_rule(preferred_rule)
		anomaly_plan=_sector_anomalies()
		sessions += 1
		sector_ready = false
	if board.finished() or board.cells[i] != Board.Cell.CLOSED: return
	if i==board.blocked_cell:
		message_key = "VIS_PARASITE_BLOCKED"
		_refresh()
		return
	var saved: Dictionary = _before_move()
	var before: int = board.opened
	protected_this_move = 0
	_guarded_reveal(i)
	# Activate only after the certified initial reveal; the link is freely reversible.
	if before==0 and (anomaly_plan&Synergy.PORTAL)!=0 and not board.finished():
		board.configure_portal(0,board.cells.size()-1)
	economy.observe(board.opened-before,board.hits==last_hits,board.clue(i,board.rule) if board.cells[i]==Board.Cell.OPEN else 0)
	_remember_move(saved)
	_after_action("flood" if board.opened-before > 1 else ("reveal" if board.opened > before else ""))
func _cell_input(event: InputEvent, i: int) -> void:
	if not pause_origin.is_empty(): return
	if protocol_active: return
	if Access.grid_key(event,buttons,i,grid.columns): return
	if board == null or board.finished(): return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_flag_action(i)
			buttons[i].accept_event()
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			_chord_action(i)
			buttons[i].accept_event()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE and board.cells[i] == Board.Cell.OPEN:
			_chord_action(i)
			buttons[i].accept_event()
		elif Access.physical(event) == KEY_F:
			_flag_action(i)
			buttons[i].accept_event()
func _flag_action(i: int) -> void:
	if protocol_active or board == null or board.finished(): return
	var saved: Dictionary = _before_move()
	var previous: int = board.cells[i]
	board.flag(i)
	if previous != board.cells[i]:
		_remember_move(saved)
		_after_action("flag" if board.cells[i] == Board.Cell.FLAG else "unflag")
func _chord_action(i: int) -> void:
	if protocol_active or board == null or board.finished(): return
	var saved: Dictionary = _before_move()
	var before: int = board.opened
	var hits: int = board.hits
	protected_this_move = 0
	_guarded_chord(i)
	if board.opened != before or board.hits != hits:
		economy.observe(board.opened-before,board.hits==hits,board.clue(i,board.rule))
		_remember_move(saved)
		_after_action("flood" if board.opened-before > 1 else "reveal")
func _after_action(sound: String = "", stabilized_now: bool=false) -> void:
	var anomaly_event: String = ""
	var infection_event: String = ""
	if not protocol_active:
		var parasite_sector: bool=false
		var phantom_sector: bool=false
		if anomaly_plan==Synergy.LEGACY:
			# Existing active saves keep their original single-anomaly schedule.
			parasite_sector=sector_number>=4 and sector_number%2==0 and not phantom.triggered and not board.has_portal()
			phantom_sector=sector_number>=3 and not parasite_sector and parasite.cell<0 and not board.has_portal()
		else:
			parasite_sector=(anomaly_plan&Synergy.PARASITE)!=0
			phantom_sector=(anomaly_plan&Synergy.PHANTOM)!=0
		anomaly_event=phantom.advance(board,phantom_sector,economy.owned.has("SHIELDING") or _module_stabilizer())
		infection_event=parasite.advance(board,parasite_sector,_module_stabilizer())
	_clear_inspection()
	hint_cell = -1
	hint_sources.clear()
	if board.finished(): rewind_data.clear()
	message_key = "CORE_ACTIVE"
	if stabilized_now:
		message_key="RC7_STABILIZED"
	if anomaly_event=="hidden": message_key = "VIS_PHANTOM_ALERT"
	elif anomaly_event=="shielded": message_key = "VIS_PHANTOM_SHIELDED"
	elif anomaly_event=="expired": message_key = "VIS_PHANTOM_CLEAR"
	if infection_event=="warning": message_key = "VIS_PARASITE_WARNING"
	elif infection_event=="blocked": message_key = "VIS_PARASITE_BLOCKED"
	elif infection_event=="escaped": message_key = "VIS_PARASITE_CLEAR"
	if board.hits > last_hits:
		message_key = "VIS_PROTECTED" if protected_this_move==board.hits-last_hits else "CORE_HIT"
		fault_triggered.emit()
		sound = "fault"
	last_hits = board.hits
	run_hp = board.hp
	protected_this_move = 0
	if board.won():
		message_key = "CORE_WIN"
		sound = "win"
	elif board.hp <= 0:
		message_key = "CORE_LOSS"
		sound = "loss"
	if not sound.is_empty() and sound!="win": audio.play_event(sound)
	if not board.finished() and infection_event in ["warning","blocked"]: _play_immersion("PARASITE",true)
	elif not board.finished() and anomaly_event=="hidden": _play_immersion("PHANTOM",true)
	_refresh()
	if not protocol_active: badges.track(board,"grid",campaign.active)
	if board.hp<sector_start_hp: badges.hurt=true
	if board.finished() and not pending_sector:
		sector_ready = false
		if board.won():
			wins += 1
			if not protocol_active:
				if not badges.hurt: badges.award(18)
				if not badges.helped: badges.award(19)
				if board.hp==1 and not bonus_heart: badges.award(20)
			last_reward = economy.reward(sector_number,board.opened,board.hits)
			pending_sector = true
		else:
			losses += 1
			bag.clear()
			bonus_heart=false
			if campaign.active: campaign_failed=true

		outcome_triggered.emit(board.won())
		_refresh()
		if not protocol_active: _show_outcome(board.won())
	_save_session()
func _refresh() -> void:
	if is_instance_valid(next_button):
		next_button.text = tr("CAM_RETRY") if campaign.active and campaign_failed else tr("CAM_ROUTE") if pending_sector and campaign.archive_pending(sector_number) else tr("CAM_BOSS") if pending_sector and not campaign.boss_pending(sector_number).is_empty() else tr(("RC7_REWARD_TITLE" if economy.choice_mode else "VIS_SHOP") if pending_sector or _shop_available() else "CORE_NEW")
	if is_instance_valid(credit_label):
		credit_label.visible=not protocol_active and not economy.owned.has("STABILIZER") and (not economy.choice_mode or (not economy.owned.is_empty() and economy.owned[0]!="ASSISTANT"))
		credit_label.text=tr("MOD_"+economy.owned[0]) if economy.choice_mode and not economy.owned.is_empty() else ("" if economy.choice_mode else "CR %d" % economy.credits)
	var max_hp: int = _max_hp()
	var hp: int = run_hp if board == null else board.hp

	var opened: int = 0 if board == null else board.opened
	var total: int = Profiles.SIZES[profile]*Profiles.SIZES[profile]-Profiles.MINES[profile] if board == null else board.width * board.height - board.mine_total
	progress_target=(progress_fill.get_parent() as Control).size.x*clampf(float(opened)/float(maxi(total,1)),0.0,1.0)
	if reduced: progress_fill.size.x=progress_target
	var flags: int = 0
	refresh_style_writes=0
	status.text = "> " + tr(message_key)
	if hint_cell >= 0: status.text += "  #%d" % (hint_cell+1)
	if not inspect_result.is_empty(): status.text = "> "+inspect_result
	elif phantom.active() and not protocol_active and board!=null and not board.finished():
		status.text += " // PHANTOM #%d [%d]" % [phantom.cell+1,phantom.until_action-phantom.actions]
	if inspect_result.is_empty() and parasite.active() and not protocol_active and board!=null and not board.finished():
		status.text += " // PARASITE #%d [%s]" % [parasite.cell+1,"LOCK" if parasite.blocked() else str(parasite.remaining())]
	if board!=null and board.has_portal() and not protocol_active and not board.finished() and inspect_result.is_empty():
		status.text += " // PORTAL %s [%d-%d]" % [_on_off(board.portal_enabled),board.portal_pair.x+1,board.portal_pair.y+1]
	if not economy.choice_mode and pending_sector and last_reward>0: status.text += "  +%d CR" % last_reward
	status.add_theme_font_size_override("font_size",Access.fit_font(status.get_theme_font("font"),status.text,SceneLayout.point(status,21),text_scale,status.size,true))
	status.tooltip_text=status.text
	status.visible=message_key!="CORE_READY" and not (is_instance_valid(guide_label) and guide_label.visible)
	status.add_theme_color_override("font_color",Access.readable(RED if message_key == "CORE_LOSS" else (AMBER if message_key in ["CORE_HIT","CORE_FAIL","CORE_SEED_BAD"] else GREEN),high_contrast))
	var flag_tex:=NewUIAssets.texture("flag")
	var mine_tex: Texture2D=NewUIAssets.mine_texture() if not high_contrast and not colorblind_mode else null
	for i in range(buttons.size()):
		var b: Button = buttons[i]
		var state: int = Board.Cell.CLOSED if board == null else board.cells[i]
		var color: Color = DIM
		var fill: Color = Color("183b27")
		var edge: Color = Color("53775d")
		var cell_text: String="·"
		var cell_disabled: bool=protocol_active or (board != null and board.finished())
		var desc: String = tr("CORE_CLOSED")
		if state == Board.Cell.OPEN:
			var clue: int = board.clue(i,board.rule)
			cell_text = "" if clue==0 else str(clue)
			color = GREEN
			fill = Color("081a11")
			edge = Color("53775d")
			desc = str(clue)
			if not protocol_active and not board.finished() and phantom.hidden(i,board.rule):
				cell_text = "?"
				color = AMBER
				edge = AMBER
				desc = tr("VIS_PHANTOM_HIDDEN")
		elif state == Board.Cell.FLAG:
			cell_text = "⚑"
			color = GREEN
			fill = Color("081a11")
			edge = Color("53775d")
			flags += 1
			desc = tr("CORE_FLAG")
		elif state == Board.Cell.NEUTRALIZED:
			cell_text = "×"
			color = RED
			fill = Color("491e19")
			edge = Color("b15a50")
			desc = tr("CORE_NEUTRAL")
		var visual: Dictionary=CellPalette.overrides("game",state)
		fill=visual.get("fill",fill)
		if cell_text!="?":
			color=visual.get("ink",color)
			edge=visual.get("edge",edge)
		if board!=null and not protocol_active and not board.finished() and parasite.active() and i==parasite.cell:
			cell_text = "X" if parasite.blocked() else (("⚑" if state==Board.Cell.FLAG else "!")+str(parasite.remaining()))
			color = RED if parasite.blocked() else AMBER
			edge = color
			fill = Color("49221a") if parasite.blocked() else Color("382e15")
			desc = tr("VIS_PARASITE_BLOCKED" if parasite.blocked() else "VIS_PARASITE_WARNING")
			cell_disabled = parasite.blocked()
		if board!=null and board.has_portal() and i in [board.portal_pair.x,board.portal_pair.y] and not protocol_active:
			edge = Color("7ac5d0")
			desc += " / PORTAL #%d" % ((board.portal_pair.y if i==board.portal_pair.x else board.portal_pair.x)+1)
		var width: int=3 if board!=null and board.has_portal() and i in [board.portal_pair.x,board.portal_pair.y] else int(visual.get("width",2))
		if high_contrast:
			color=Access.readable(color,true)
			edge=Access.readable(edge,true)
			fill=fill.darkened(0.32)
		if colorblind_mode:
			var palette: Dictionary=Access.cvd_cell(state,high_contrast)
			fill=palette["fill"]
			color=palette["ink"]
			edge=palette["edge"]
			width=palette["width"]
			if cell_text=="?" or cell_text.begins_with("!") or cell_text.begins_with("⚑") or cell_text=="X":
				color=Color("fff0b0")
				edge=Color.WHITE
				width=3
			if board!=null and board.has_portal() and i in [board.portal_pair.x,board.portal_pair.y] and not protocol_active:
				edge=Color.WHITE
				width=4
				cell_text="L"+cell_text
		var signature: Array=[fill,edge,color,width]
		if last_visual_styles[i]!=signature:
			b.add_theme_stylebox_override("normal",style_bank.get_style(fill,edge,width))
			b.add_theme_stylebox_override("disabled",style_bank.get_style(fill,edge,width if colorblind_mode else int(visual.get("width",2))))
			b.add_theme_stylebox_override("hover",style_bank.get_style(fill.lightened(0.13),color,width))
			b.add_theme_stylebox_override("pressed",style_bank.get_style(fill.lightened(0.25),color,3))
			for key in ["font_color","font_disabled_color","font_hover_color","font_pressed_color","font_focus_color"]:
				b.add_theme_color_override(key,color)
			last_visual_styles[i]=signature
			refresh_style_writes+=1
		var show_flag: bool=flag_tex!=null and cell_text=="⚑"
		var show_mine: bool=mine_tex!=null and state==Board.Cell.NEUTRALIZED and cell_text=="×"
		if show_flag or show_mine: cell_text=""
		# Match Classic clue sizing; keep compound mechanic markers inside the tile.
		var cell_extent: float=minf(b.custom_minimum_size.x,b.custom_minimum_size.y)
		var clue_point: int=maxi(14,int(cell_extent*(0.76 if large_symbols else 0.62)))
		var point: int=Access.fit_font(b.get_theme_font("font"),cell_text,clue_point,1.0,b.custom_minimum_size-Vector2(8,8),false) if cell_text.length()>1 else clue_point
		if b.get_theme_font_size("font_size")!=point: b.add_theme_font_size_override("font_size",point)
		if b.text!=cell_text: b.text=cell_text
		NewUIAssets.cell_icon(b,flag_tex,mine_tex,show_flag,show_mine)
		if b.disabled!=cell_disabled: b.disabled=cell_disabled
		if last_states[i] >= 0 and last_states[i] != state and not reduced:
			b.self_modulate = Color(1.4,1.4,1.4,1.0)
			b.create_tween().tween_property(b,"self_modulate",Color.WHITE,0.18)
		last_states[i] = state
		var tooltip: String="%s %d: %s" % [tr("CORE_CELL"),i+1,desc]
		if b.tooltip_text!=tooltip: b.tooltip_text=tooltip
	flag_count.text = tr("VIS_FLAGS")+"\n%d / %d" % [flags,Profiles.MINES[profile] if board == null else board.mine_total]
	flag_count.add_theme_font_size_override("font_size",Access.fit_font(flag_count.get_theme_font("font"),flag_count.text,SceneLayout.point(flag_count,21),text_scale,flag_count.size,true))
	_refresh_tools()
	_refresh_field_guide()
	_refresh_simple_hud()
	for item in [journal_button,cleanse_button,shield_button,analyzer_button,third_button,flag_count,credit_label,hint_button,rewind_button,status]:
		item.hide()
	if not inspect_result.is_empty() and not is_instance_valid(guide_label):
		status.text=inspect_result
		status.position=Vector2(20,268)
		status.size=Vector2(365,66)
		status.show()
	portal_button.position=Vector2(16,410)
	portal_button.size=Vector2(373,44)
	next_button.visible=is_instance_valid(outcome_banner) and board!=null and board.finished() and not board.won()
	_refresh_transmission()
	if is_instance_valid(health_hearts): health_hearts.set_health(hp+int(bonus_heart),max_hp+int(bonus_heart),high_contrast)

func _menu_code(event: InputEventKey) -> bool:
	if not event.pressed or event.echo: return false
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		unlock_prefix=""
		return false
	var key:=Access.physical(event)
	if key in [KEY_SHIFT,KEY_CAPSLOCK]: return false
	if key<KEY_A or key>KEY_Z:
		unlock_prefix=""
		return false
	var letter:=String.chr(key)
	unlock_prefix+=letter
	if not ALL_MODES_CODE.begins_with(unlock_prefix):
		unlock_prefix="S" if letter=="S" else ""
	if unlock_prefix!=ALL_MODES_CODE: return false
	if not cfg.get_value("player","all_modes",false):
		cfg.set_value("player","all_modes",true)
		_save_session()
	audio.play_event("k30")
	_show("modes")
	return true

# Hidden input is intercepted before forwarding normal UI key events.
func protocol_input(event: InputEventKey) -> bool:
	if not pause_origin.is_empty(): return false
	if protocol_active or (is_instance_valid(outcome_banner) and outcome_banner.name=="Victory"): return true
	if event.keycode==KEY_TAB and _log_allowed():
		if event.pressed and not event.echo: _toggle_log()
		return true
	if is_instance_valid(log_overlay): return event.keycode not in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]
	if screen=="menu": return _menu_code(event)
	if screen in ["challenge","campaign_boss","campaign_archive","rewrite_trial"] and is_instance_valid(active_trial):
		if not active_trial.can_protocol_complete():
			protocol.reset_input()
			return false
		if protocol.feed(event):
			badges.award(37)
			audio.play_event("k30")
			active_trial.complete_with_protocol()
			return true
		return false
	if screen != "game" or board == null or board.finished() or pending_sector:
		protocol.reset_input()
		return false
	if protocol.feed(event):
		_begin_protocol()
		return true
	return false
func _begin_protocol() -> void:
	if protocol_active or screen != "game" or not protocol.prepare(board): return
	badges.award(37)
	protocol_active = true
	page.get_node("GameHud").hide()
	_clear_inspection()
	hint_cell = -1
	hint_sources.clear()
	protocol_elapsed = 0.0
	protocol_finished = false
	protocol_finish_elapsed = 0.0
	protocol_scan = 0.0
	protocol_panel = Panel.new()
	protocol_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	protocol_panel.add_theme_stylebox_override("panel",_style(Color("061b0f"),GREEN,3))
	_place(protocol_panel, Rect2(80,71,284,820), page, "protocol_k30/protocol_panel")
	_label("PROTOCOL K-30", Rect2(14,12,256,54), protocol_panel, 26, GREEN, "protocol_k30/label")
	protocol_log = _label("", Rect2(14,72,256,720), protocol_panel, 23, GREEN, "protocol_k30/protocol_log")
	audio.play_event("k30")
	protocol_triggered.emit()
	_refresh()
	_protocol_lines(1)
func _protocol_lines(count: int) -> void:
	if not is_instance_valid(protocol_log): return
	var lines := PackedStringArray()
	for i in range(clampi(count,0,5)):
		lines.append("> "+tr("K30_"+str(i)))
	protocol_log.text = "\n\n".join(lines)
# Presentation-only adapter: no change to gameplay rules.
# Preserve a result during inter-sector screens; menus clear all three lamps.
func live_environment_status() -> String:
	if not pause_origin.is_empty(): return ""
	match screen:
		"game":
			if board!=null and board.finished(): return "LEVEL_COMPLETE" if board.won() else "ROUND_LOST"
			return "MATCH_ACTIVE"
		"classic_play":
			if classic.board!=null and classic.board.finished(): return "LEVEL_COMPLETE" if classic.board.won() else "ROUND_LOST"
			return "MATCH_ACTIVE"
		"challenge","campaign_boss","campaign_archive","rewrite_trial":
			if is_instance_valid(active_trial) and active_trial.model.valid:
				if active_trial.model.won(): return "LEVEL_COMPLETE"
				if active_trial.model.lost(): return "ROUND_LOST"
				return "MATCH_ACTIVE"
			return ""
		"tutorial": return "MATCH_ACTIVE"
		"campaign_recovery": return "ROUND_LOST"
		"free_complete","ending_scene","ending_choice": return "LEVEL_COMPLETE"
		"shop","campaign_route","campaign_intro","admin_intro","campaign_boundary","journal","boss_intro": return ""
	return "MAIN_MENU"
func _center(value: String,y: float,h: float,px: int,ink: Color) -> Label:
	var l:=_label(value,Rect2(123,y,1180,h),page,px,ink)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return l
func _start_speech(target: Label) -> void:
	speech=target
	speech_index=0
	speech_clock=0.0
	speech_wait=0.0
	target.visible_characters=target.get_total_character_count() if reduced else 0
func _tick_speech(delta: float) -> void:
	var total:=speech.get_total_character_count()
	speech_clock+=delta
	archive_elapsed+=delta
	var old:=speech_index
	while speech_index<total and speech_clock>=ARCHIVE_CHAR_SECONDS:
		speech_clock-=ARCHIVE_CHAR_SECONDS
		speech_index+=1
		if speech.text[speech_index-1] in [".","!","?",",","\n"]: speech_clock-=0.14
	if not reduced:
		speech.visible_characters=speech_index
		if old!=speech_index and speech_index%2==1 and not speech.text[speech_index-1] in [" ",".","!","?",",","\n"]:
			audio.play_event("boss_blip",0.80+float(speech.text.unicode_at(speech_index-1)%9)*0.065)
	if speech_index<total: return
	speech_wait+=maxf(0.0,speech_clock)
	speech_clock=0.0
	if speech_wait<ARCHIVE_READ_PAUSE: return
	speech=null
	if screen=="admin_intro": _launch_boss_intro("ADMIN","campaign_boss")
	elif screen=="campaign_archive": _keep_compact_archive()
func _victory(advance: Callable) -> void:
	if is_instance_valid(outcome_banner): return
	var cover:=ColorRect.new()
	cover.name="Victory"
	cover.color=Color("081710")
	cover.z_index=20
	_place(cover,Rect2(Vector2.ZERO,size),page)
	outcome_banner=cover
	var title:=_label(tr("WIN_126"),Rect2(60,300,1306,362),cover,128,GREEN)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var seq:=cover.create_tween()
	for i in range(3):
		seq.tween_callback(audio.play_event.bind("boss_blip",[1.0,1.26,1.5][i]))
		if reduced or clear_display or not flicker: seq.tween_interval(0.76)
		else:
			seq.tween_property(title,"modulate:a",0.15,0.38)
			seq.tween_property(title,"modulate:a",1.0,0.38)
	seq.tween_callback(advance)
func _process(delta: float) -> void:
	badges.tick(self,delta)
	if not pause_origin.is_empty() or is_instance_valid(log_overlay): return
	if is_instance_valid(speech):
		var previous:=screen
		_tick_speech(delta)
		if screen!=previous: return
	if screen=="boss_intro" and is_instance_valid(intro_button):
		intro_elapsed+=delta
		if intro_elapsed>=5.0:
			_show(intro_target)
			return
		var count:=mini(intro_sentence.length(),1+int(intro_elapsed*maxf(22.0,intro_sentence.length()/3.5)))
		if count>intro_button.text.length():
			intro_button.text=intro_sentence.left(count)
			if not intro_button.text.ends_with(" "): audio.play_event("boss_blip")
	if screen=="game" and pause_origin.is_empty() and is_instance_valid(progress_fill):
		progress_fill.size.x=progress_target if reduced else move_toward(progress_fill.size.x,progress_target,delta*520.0)
	immersion_cooldown=maxf(0.0,immersion_cooldown-delta)
	_update_header_caret(delta)
	if not pause_origin.is_empty() or not protocol_active: return
	if protocol_finished:
		protocol_finish_elapsed += delta
		if protocol_finish_elapsed >= (0.6 if reduced else 1.35):
			protocol_active = false
			protocol_scan = -1.0
			protocol.reset_input()
			_advance_sector()
		return
	protocol_elapsed += delta
	var intro: float = 0.35 if reduced else 1.0
	if protocol_elapsed < intro:
		_protocol_lines(clampi(int(protocol_elapsed/intro*4.0)+1,1,4))
		return
	_protocol_lines(4)
	var duration: float = 0.65 if reduced else 1.85
	var target: int = mini(protocol.queue.size(),ceili(clampf((protocol_elapsed-intro)/duration,0.0,1.0)*protocol.queue.size()))
	if target > protocol.cursor:
		protocol.advance(board,target-protocol.cursor)
		protocol_scan = protocol.progress()
		_refresh()
	if board.won() and protocol.done():
		protocol_finished = true
		protocol_scan = -1.0
		_protocol_lines(5)
		_after_action()

func _new_sector_inventory() -> void:
	if economy.choice_mode:
		bag["AID"]=mini(hints_left,999)
		bag["UNDO"]=mini(rewinds_left,999)
	bonus_heart=false
	badges.helped=false
	badges.hurt=false
	badges.seen.clear()
func _reset_tools() -> void:
	phantom = Phantom.new()
	parasite = Parasite.new()
	anomaly_plan=Synergy.LEGACY
	journal_index=0
	hints_left = _hint_limit()
	rewinds_left = _rewind_limit()
	rewind_data.clear()
	hint_cell = -1
	hint_sources.clear()
func _before_move() -> Dictionary:
	if rewinds_left<=0 or board==null or first_cell<0 or first_cell>=board.cells.size(): return {}
	if board.cells[first_cell]!=Board.Cell.OPEN: return {}
	var state: Dictionary = _snapshot_board()
	if not state.is_empty():
		state["economy_move"] = economy.move_state()
		state["extra_heart"]=bonus_heart
	return state
func _remember_move(previous: Dictionary) -> void:
	if rewinds_left>0 and not previous.is_empty() and not board.finished(): rewind_data = previous
func _rewind() -> void:
	if protocol_active or board==null or board.finished() or rewinds_left<=0 or rewind_data.is_empty(): return
	_clear_inspection()
	var restored: Dictionary = Store.restore(rewind_data)
	if restored.is_empty(): return
	board = restored["board"]
	phantom = restored["phantom"]
	parasite = restored["parasite"]
	anomaly_plan=restored["anomaly_plan"]
	run_hp = board.hp
	sector_start_hp = restored["start_hp"]
	protected_hits = restored["protected_hits"]
	bonus_heart=bool(rewind_data.get("extra_heart",false))
	if rewind_data.has("economy_move") and rewind_data["economy_move"] is Dictionary: economy.restore_move(rewind_data["economy_move"])
	last_hits = board.hits
	badges.helped=true
	rewinds_left -= 1
	rewind_data.clear()
	hint_cell = -1
	hint_sources.clear()
	message_key = "VIS_REWOUND"
	audio.play_event("rewind")
	_refresh()
	_save_session()
func _request_hint() -> void:
	if _endless() and not protocol_active and board!=null and not board.finished() and parasite.blocked() and hints_left+economy.stock<=0:
		_cleanse()
		return
	if protocol_active or board==null or board.finished() or (hints_left<=0 and economy.stock<=0) or hint_cell>=0: return
	_clear_inspection()
	if parasite.blocked():
		badges.helped=true
		if hints_left>0: hints_left -= 1
		else: economy.stock -= 1
		parasite.cleanse(board)
		rewind_data.clear()
		message_key = "VIS_PARASITE_CLEAR"
		audio.play_event("cleanse")
		_refresh()
		_save_session()
		return
	if phantom.active():
		badges.helped=true
		if hints_left>0: hints_left -= 1
		else: economy.stock -= 1
		phantom.clear_zone()
		rewind_data.clear()
		message_key = "VIS_PHANTOM_CLEAR"
		audio.play_event("cleanse")
		_refresh()
		_save_session()
		return
	var available: Array[int] = [board.rule]
	var result: Dictionary = Tools.safe_hint(board.observation(available))
	if result.is_empty():
		message_key = "VIS_NO_PROOF"
	else:
		badges.helped=true
		if hints_left>0: hints_left -= 1
		else: economy.stock -= 1
		# A spent hint is never refunded by restoring an earlier move.
		rewind_data.clear()
		hint_cell = result["cell"]
		hint_sources.clear()
		for item in result["proof"]["premises"]:
			var source: int = item["source"]
			if source>=0 and not hint_sources.has(source): hint_sources.append(source)
		message_key = "VIS_PROVEN_SAFE"
	audio.play_event("scanner" if not result.is_empty() else "invalid")
	_refresh()
	_save_session()
func _cycle_rule() -> void:
	if protocol_active or board==null or board.finished(): return
	_clear_inspection()
	if _simple_campaign() and sector_number<4 and board.rule==Rules.Rule.CLASSIC: return
	board.rule = (board.rule+1)%(2 if _simple_campaign() else Tools.NAMES.size())
	hint_cell = -1
	hint_sources.clear()
	message_key = "VIS_RULE_CHANGED"
	audio.play_event("rule")
	_refresh()
	_save_session()
func _inspect_cell(i: int) -> void:
	hover_cell = i
	_refresh_marks()
func _leave_cell(i: int) -> void:
	if hover_cell==i:
		hover_cell = -1
		_refresh_marks()
func _transmission_key() -> String:
	if board!=null:
		if board.won(): return "NARR_CLEAR_%02d" % clampi(sector_number,1,10)
		if board.hp<=0: return "NARR_LOSS"
		if message_key=="CORE_HIT": return "NARR_HIT_FIRST" if board.hits==1 else "NARR_HIT_REPEAT"
		if message_key=="VIS_PHANTOM_ALERT": return "NARR_PHANTOM"
		if message_key in ["VIS_PARASITE_WARNING","VIS_PARASITE_BLOCKED"]: return "NARR_PARASITE"
	return "NARR_SECTOR_%02d" % clampi(sector_number,1,10)
func _animate_transmission(target: Label) -> Tween:
	target.visible_ratio=1.0
	if reduced or target.text.is_empty(): return null
	target.visible_ratio=0.0
	var animation:=target.create_tween()
	animation.tween_property(target,"visible_ratio",1.0,clampf(float(target.text.length())/52.0,0.25,2.4))
	return animation
func _play_immersion(id: String, force: bool=false) -> void:
	if warning_pending or not Immersion.IDS.has(id): return
	if immersion_cooldown>0.0 and not force: return
	immersion_cooldown=0.30
	audio.play_event(Immersion.sound(id))
	immersion_triggered.emit(id)
func _trial_key(where: String,kind: String) -> String:
	return "%d:%d:%s:%s" % [campaign.get_instance_id(),sector_number,where,kind]
func _restore_trial_view(trial: ChallengeUI) -> void:
	if suspended_trial!=null and suspended_trial_key==_trial_key(screen,trial.kind):
		trial.model=suspended_trial
		trial.keep_model_on_ready=true
		suspended_trial=null
		suspended_trial_key=""
func _wire_trial_immersion(trial: ChallengeUI) -> void:
	trial.victory_pulse=flicker and not clear_display and not reduced
	trial.immersion_event.connect(func(id: String):
		if active_trial==trial: _play_immersion(id))
func _refresh_transmission() -> void:
	if not campaign.active or not is_instance_valid(narrative_label): return
	var value: String=tr(_transmission_key())
	if narrative_label.text==value: return
	var first_line: bool=narrative_label.text.is_empty()
	if narrative_tween!=null and narrative_tween.is_valid(): narrative_tween.kill()
	narrative_label.text=value
	narrative_label.tooltip_text=value
	narrative_label.add_theme_font_size_override("font_size",Access.fit_font(narrative_label.get_theme_font("font"),value,SceneLayout.point(narrative_label,21),text_scale,narrative_label.size,true))
	narrative_label.add_theme_color_override("font_color",Access.readable(AMBER,high_contrast))
	narrative_tween=_animate_transmission(narrative_label)
	if first_line and board==null and not pending_sector: _play_immersion("ECHO" if value.begins_with("ECHO:") else "VOICE_ADMIN")
func _simple_campaign() -> bool:
	return campaign.active and campaign.streamlined
func _guided_early() -> bool:
	return campaign.active and profile==0 and sector_number<=3
func _refresh_simple_hud() -> void:
	if not _simple_campaign(): return
	hint_button.visible=true
	hint_button.text=tr("SIMPLE_HINT")+" [%d]" % (hints_left+economy.stock)
	rewind_button.visible=rewinds_left>0 and (not _guided_early() or sector_number>=2 or (board!=null and board.hits>0))
	rewind_button.text=tr("SIMPLE_UNDO")+" [%d]" % rewinds_left
	analyzer_button.visible=false
	shield_button.visible=economy.shield_stock>0 or economy.shield_armed
	third_button.visible=economy.owned.has("THIRD_EYE")
	journal_button.visible=phantom.active() or not _journal_entries().is_empty()
	cleanse_button.visible=phantom.active() or parasite.active()
	flag_count.visible=false
	if campaign.compact: recovered.tooltip_text=tr("BALANCE_MINES")+" "+(flag_count.text.split("\n")[-1])

	next_button.visible=pending_sector or campaign_failed or (not campaign.compact and board==null) or _shop_available()
	if pending_sector: next_button.text=tr("GUIDE_NEXT")
func _set_field_guide_text(value: String) -> void:
	if guide_label.text==value: return
	var extent:=SceneLayout.rect("game/guide_label",Rect2(22,264,362,68)).size
	guide_label.text=value
	var point:=Access.fit_font(guide_label.get_theme_font("font"),value,SceneLayout.point(guide_label,20),text_scale,extent,true)
	# Use the rendered label height so wrapped lines and font fallback stay above progress.
	while point>=11:
		guide_label.add_theme_font_size_override("font_size",point)
		guide_label.size=extent
		var height:=0
		for line in guide_label.get_line_count():
			height+=guide_label.get_line_height(line)
			if line>0: height+=guide_label.get_theme_constant("line_spacing")
		if height<=extent.y: break
		point-=1
func _refresh_field_guide() -> void:
	if not _guided_early() or not is_instance_valid(guide_label): return
	var advanced_rule: bool=board!=null and board.rule!=Rules.Rule.CLASSIC
	guide_label.visible=not advanced_rule
	var key: String="GUIDE_FIRST"
	if pending_sector: key="GUIDE_WIN"
	elif board!=null:
		if board.hp<=0: key="GUIDE_LOSS"
		elif message_key=="CORE_HIT": key="GUIDE_HIT"
		elif hint_cell>=0: key="GUIDE_HINT"
		elif phantom.active(): key="GUIDE_PHANTOM"
		elif sector_number==1: key="GUIDE_NUMBERS"
		elif sector_number==2: key="GUIDE_ECHO"
		else: key="GUIDE_WATCHER"
	_set_field_guide_text(tr(key))
	guide_label.tooltip_text=guide_label.text
	if guide_label.visible: status.hide()
	hint_button.visible=true
	rewind_button.visible=sector_number>=2 or (board!=null and board.hits>0)
	shield_button.visible=economy.shield_stock>0 or economy.shield_armed
	analyzer_button.visible=sector_number>=2 and economy.stock>0
	third_button.visible=economy.owned.has("THIRD_EYE")
	journal_button.visible=sector_number>=3 or phantom.active()
	cleanse_button.visible=sector_number>=3 or phantom.active() or parasite.active()
	if pending_sector:
		next_button.text=tr("GUIDE_NEXT")
# No second sidebar in the approved design. Pack only the existing visible
# advanced controls into the spare rows, retaining full labels as tooltips.
func _refresh_tools() -> void:
	var active: bool = board!=null and not board.finished() and not protocol_active
	if is_instance_valid(portal_button):
		portal_button.visible = board!=null and board.has_portal()
		portal_button.disabled = not active
		portal_button.text = "PORTAL: "+_on_off(board.portal_enabled) if board!=null else "PORTAL"
	if is_instance_valid(journal_button):
		var entries: Array[String]=_journal_entries()
		journal_button.disabled=not active or entries.is_empty()
		journal_button.text=tr("VIS_JOURNAL")+((" [%d]" % entries.size()) if entries.size()>1 else "")
		journal_button.tooltip_text=tr("SYNERGY_JOURNAL")
	if is_instance_valid(cleanse_button):
		cleanse_button.tooltip_text=tr("SYNERGY_CLEANSE")
		cleanse_button.disabled = not active or not (phantom.active() or parasite.active()) or (economy.stock<=0 and not _free_cleanse() and not parasite.blocked())
	if is_instance_valid(hint_button):
		hint_button.text = tr("VIS_HINT")+" [%d]" % (hints_left+economy.stock)
		hint_button.disabled = not active or (hints_left<=0 and economy.stock<=0) or hint_cell>=0
	if is_instance_valid(analyzer_button):
		analyzer_button.text = tr("VIS_ANALYZER")+" [%d]" % economy.stock
		analyzer_button.disabled = not active or economy.stock<=0
	if is_instance_valid(third_button):
		third_button.text = tr("MOD_THIRD_EYE")+" [%d]" % (1 if economy.owned.has("THIRD_EYE") and not economy.third_used else 0)
		third_button.disabled = not active or not economy.owned.has("THIRD_EYE") or economy.third_used
	if is_instance_valid(shield_button):
		shield_button.text = tr("VIS_ARMED") if economy.shield_armed else tr("VIS_SHIELD")+" [%d]" % economy.shield_stock
		shield_button.disabled = not active or economy.shield_stock<=0 or economy.shield_armed
	if is_instance_valid(rewind_button):
		rewind_button.text = tr("VIS_REWIND")+" [%d]" % rewinds_left
		rewind_button.disabled = not active or rewinds_left<=0 or rewind_data.is_empty()
	_refresh_marks()
func _refresh_marks() -> void:
	var neighbors: Array[int] = []
	if board!=null and hover_cell>=0 and hover_cell<board.cells.size() and board.cells[hover_cell]==Board.Cell.OPEN and not protocol_active:
		neighbors = board.neighbors(hover_cell,board.rule)
	for i in range(marks.size()):
		if not is_instance_valid(marks[i]): continue
		var target: bool = i==hint_cell
		var premise: bool = hint_sources.has(i)
		var adjacent: bool = neighbors.has(i) or inspect_marks.has(i)
		marks[i].visible = not protocol_active and (target or premise or adjacent)
		if marks[i].visible:
			var style: StyleBoxFlat=style_bank.get_style(Color(0,0,0,0),GREEN if target else (AMBER if premise else Color("81b6a6")),5 if target else 3)
			if marks[i].get_theme_stylebox("panel")!=style: marks[i].add_theme_stylebox_override("panel",style)

func _hint_limit() -> int:
	return int(bag.get("AID",0))+Tools.HINT_LIMITS[profile]+(1 if campaign.active and campaign.compact and profile==1 else 0)+((2 if economy.choice_mode else 1) if economy.owned.has("ASSISTANT") else 0)
func _rewind_limit() -> int:
	return int(bag.get("UNDO",0))+Tools.REWIND_LIMITS[profile]+(1 if economy.owned.has("CHRONOMANCER") else 0)
func _shop_available() -> bool:
	if economy.choice_mode: return sector_number>1 and sector_ready and board==null and not protocol_active and economy.chosen_reward.is_empty() and not economy.reward_skipped
	return sector_number>1 and sector_ready and board==null and not protocol_active and (not campaign.active or not campaign.compact or sector_number in [2,4,7,8])
func _lock_shop_offer(button: Button, unaffordable: bool) -> void:
	button.disabled=unaffordable or economy.shop_locked()
	if economy.shop_locked():
		var grey: Color=Access.readable(Color("737973"),high_contrast)
		button.add_theme_color_override("font_disabled_color",grey)
		button.add_theme_stylebox_override("disabled",_style(Color("171b18"),grey.darkened(0.45)))
		button.tooltip_text=tr("SHOP_FULL")
func _shop() -> void:
	if economy.choice_mode and sector_number>1 and sector_ready and board==null and not protocol_active:
		_reward_shop()
		return
	if not _shop_available():
		_show("game")
		return
	if _simple_campaign():
		_simple_shop()
		return
	_label((tr("GUIDE_SHOP") if campaign.active and profile==0 else tr("VIS_SHOP"))+" // %02d" % sector_number, Rect2(124,185,1160,65), page, 40, GREEN, "shop_modules/guide_shop")
	_label("CR %d  |  HP %d/%d  |  %s %d/%d  |  %s %d/%d" % [economy.credits,run_hp,_max_hp(),tr("VIS_STOCK"),economy.stock,economy.capacity(),tr("VIS_MODULES"),economy.owned.size(),economy.slot_limit()], Rect2(124,256,1170,60), page, 27, AMBER, "shop_modules/vis_stock")
	var offers: Array[String] = economy.offers()
	for i in range(offers.size()):
		var id: String = offers[i]
		var y: int = 340+i*110
		var buy := _button(tr("MOD_"+id)+"  /  "+str(economy.price(id))+" CR", Rect2(124,y,510,86), page, _buy_module.bind(id), 26, "shop_modules/buy")
		buy.name="ModuleOffer_"+id
		_lock_shop_offer(buy,economy.credits<economy.price(id))
		_label(tr("DESC_PROFIT_HARD" if id=="PROFIT" and profile==3 else "DESC_"+id), Rect2(654,y,630,100), page, 25, DIM if economy.shop_locked() else GREEN, "shop_modules/desc_profit_hard")
	var charge := _button(tr("VIS_BUY_CHARGE")+" / 12", Rect2(124,684,275,60), page, _buy_charge, 21, "shop_modules/charge")
	_lock_shop_offer(charge,economy.stock>=economy.capacity() or economy.credits<12)
	var repair := _button(tr("VIS_REPAIR")+" / %d" % economy.repair_price(), Rect2(419,684,275,60), page, _repair, 21, "shop_modules/repair")
	repair.disabled = run_hp>=_max_hp() or economy.credits<economy.repair_price()
	var shield := _button(tr("VIS_SHIELD")+" / 18", Rect2(714,684,275,60), page, _buy_shield, 21, "shop_modules/shield")
	_lock_shop_offer(shield,economy.shield_stock>=1 or economy.credits<18)
	var reroll := _button(tr("VIS_REROLL")+" / %d" % economy.reroll_price(), Rect2(1009,684,275,60), page, _reroll_shop, 21, "shop_modules/reroll")
	_lock_shop_offer(reroll,economy.credits<economy.reroll_price() or economy.rerolls>=100)
	var installed := PackedStringArray()
	for id in economy.owned: installed.append(tr("MOD_"+id))
	_label(tr("VIS_MODULES")+": "+(", ".join(installed) if not installed.is_empty() else "—"), Rect2(124,754,1160,68), page, 24, DIM, "shop_modules/vis_modules")
	if economy.shop_locked(): _label(tr("SHOP_FULL"), Rect2(124,316,1160,24), page, 18, DIM, "shop_modules/shop_full")
	_button(tr("GUIDE_SHOP_NEXT" if campaign.active and profile==0 else "VIS_NEXT_SECTOR"), Rect2(124,836,570,64), page, func(): _show("game"), 28, "shop_modules/guide_shop_next")
	_button(tr("VIS_BACK"), Rect2(714,836,570,64), page, func(): _show("menu"), 28, "shop_modules/vis_back")
func _module_stabilizer() -> bool:
	return economy.owned.has("STABILIZER") and not economy.choice_mode
func _sector_anomalies() -> int:
	return Synergy.campaign_plan(profile,sector_number) if _simple_campaign() else Synergy.plan(profile,sector_number)
func _reward_shop() -> void:
	economy.prepare_rewards(active_seed,run_hp<_max_hp())
	_label(tr("RC7_REWARD_TITLE")+" %02d" % sector_number, Rect2(124,185,1170,65), page, 40, GREEN, "shop_rewards/rc7_reward_title")
	var locked: bool=not economy.chosen_reward.is_empty() or economy.reward_skipped
	if (economy.pending_reward=="REPAIR" and run_hp>=_max_hp()): economy.select_reward("")
	var selected: String=economy.chosen_reward if locked else economy.pending_reward
	var hearts:=Hearts.new()
	hearts.name="RewardHealthHearts"
	_place(hearts, Rect2(735,52,470,82), page, "shop_rewards/hearts")
	hearts.set_health(run_hp,_max_hp(),high_contrast)
	_label(tr("REF_YOUR_HEALTH"), Rect2(88,52,645,92), page, 72, GREEN, "shop_rewards/ref_your_health")
	var prompt: String="RC7_REWARD_LOCKED" if locked else ("RC7_REWARD_CHOOSE" if selected.is_empty() else "RC7_REWARD_SELECTED")
	_label(tr(prompt), Rect2(124,260,1170,60), page, 28, AMBER, "shop_rewards/label")
	for i in range(economy.reward_choices.size()):
		var id: String=economy.reward_choices[i]
		var y: int=340+i*145
		var name_text: String=tr("RC7_REPAIR" if id=="REPAIR" else "MOD_"+id)
		var rarity:=_rarity(id)
		var b:=_button(("✓ " if selected==id else "")+name_text, Rect2(124,y,348,112), page, _select_reward.bind(id), 30, "shop_rewards/b")
		b.name="Reward_"+id
		b.disabled=locked or (id=="REPAIR" and run_hp>=_max_hp())
		if b.disabled: b.add_theme_color_override("font_disabled_color",AMBER if selected==id else Color("737973"))
		elif selected==id:
			var ink: Color=Access.readable(AMBER,high_contrast)
			for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: b.add_theme_color_override(state,ink)
			b.add_theme_stylebox_override("normal",_style(Color("0c2117"),ink))
			b.grab_focus()
		_label(tr("LOG_R"+str(rarity))+"  /  "+tr("RC7_REWARD_"+id), Rect2(568,y,630,112), page, 27, DIM if locked and selected!=id else GREEN, "shop_rewards/rc7_reward_").vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var onward:=_figma_nav(tr("REF_NEXT"), Rect2(1050,836,250,64), _leave_reward_shop, "shop_rewards/onward")
	onward.name="RewardContinue"
func _leave_reward_shop() -> void:
	if screen!="shop" or not economy.choice_mode: return
	if economy.chosen_reward.is_empty() and not economy.reward_skipped:
		if not economy.pending_reward.is_empty():
			if not _claim_reward(economy.pending_reward): return
		else:
			if not economy.skip_reward(): return
			if campaign.active and int(act_checkpoint.get("sector",0))==sector_number: _capture_checkpoint()
			_save_session()
	_show("game")
func _select_reward(id: String) -> void:
	if screen!="shop" or not _shop_available() or not economy.choice_mode: return
	if not economy.reward_choices.has(id) or (id=="REPAIR" and run_hp>=_max_hp()): return
	if not economy.select_reward("" if economy.pending_reward==id else id): return
	_save_session()
	_show("shop")
func _claim_reward(id: String) -> bool:
	if screen!="shop" or not _shop_available() or not economy.choice_mode: return false
	if id!=economy.pending_reward or (id=="REPAIR" and run_hp>=_max_hp()): return false
	if not economy.claim_reward(id): return false
	if id in ["STABILIZER","REBOOT","IMPULSE","GUARD"]: bag[id]=int(bag.get(id,0))+1
	if id=="REPAIR": run_hp=mini(_max_hp(),run_hp+1)
	sector_start_hp=run_hp
	_reset_tools()
	audio.play_event("repair" if id=="REPAIR" else "module")
	if campaign.active and int(act_checkpoint.get("sector",0))==sector_number: _capture_checkpoint()
	_save_session()
	return true
func _simple_shop() -> void:
	_label(tr("GUIDE_SHOP")+" // %02d" % sector_number, Rect2(124,185,1160,65), page, 40, GREEN, "shop_guided/guide_shop")
	_label("%d CR  |  %s %d/%d  |  %s %d/%d" % [economy.credits,tr("SIMPLE_HEALTH"),run_hp,_max_hp(),tr("VIS_MODULES"),economy.owned.size(),economy.slot_limit()], Rect2(124,256,1170,60), page, 27, AMBER, "shop_guided/simple_health")
	var repair:=_button(tr("SIMPLE_REPAIR")+" / %d CR" % economy.repair_price(), Rect2(124,340,510,86), page, _repair, 26, "shop_guided/repair")
	repair.name="SimpleRepair"
	repair.disabled=run_hp>=_max_hp() or economy.credits<economy.repair_price()
	_label(tr("SIMPLE_REPAIR_DESC"), Rect2(654,340,630,86), page, 25, GREEN, "shop_guided/simple_repair_desc")
	if campaign.compact and profile<=1:
		_label(tr("BALANCE_STOCK_NOTE"), Rect2(124,310,1160,28), page, 18, DIM, "shop_guided/balance_stock_note")
	var offers: Array[String]=economy.offers()
	for i in range(offers.size()):
		var id: String=offers[i]
		var y: int=450+i*110
		var buy:=_button(tr("MOD_"+id)+" / %d CR" % economy.price(id), Rect2(124,y,510,86), page, _buy_module.bind(id), 26, "shop_guided/buy")
		buy.name="SimpleOffer_"+id
		_lock_shop_offer(buy,economy.credits<economy.price(id))
		_label(tr("SIMPLE_DESC_"+id), Rect2(654,y,630,100), page, 25, DIM if economy.shop_locked() else GREEN, "shop_guided/simple_desc_")
	var installed:=PackedStringArray()
	for id in economy.owned: installed.append(tr("MOD_"+id))
	_label(tr("VIS_MODULES")+": "+(", ".join(installed) if not installed.is_empty() else "—"), Rect2(124,690,1160,74), page, 24, DIM, "shop_guided/vis_modules")
	if economy.shop_locked(): _label(tr("SHOP_FULL"), Rect2(124,766,1160,54), page, 23, DIM, "shop_guided/shop_full")
	_button(tr("GUIDE_SHOP_NEXT"), Rect2(124,836,570,64), page, func(): _show("game"), 28, "shop_guided/guide_shop_next")
	_button(tr("VIS_BACK"), Rect2(714,836,570,64), page, func(): _show("menu"), 28, "shop_guided/vis_back")
func _buy_module(id: String) -> void:
	if not _shop_available() or screen!="shop": return
	if economy.shop_locked(): return
	if economy.buy(id):
		audio.play_event("module")
		_apply_hp_cap()
		hints_left = _hint_limit()
		rewinds_left = _rewind_limit()
		_save_session()
		_show("shop")
func _buy_charge() -> void:
	if _shop_available() and screen=="shop" and economy.buy_charge():
		audio.play_event("purchase")
		_save_session()
		_show("shop")
func _reroll_shop() -> void:
	if _shop_available() and screen=="shop" and economy.reroll():
		audio.play_event("reroll")
		_save_session()
		_show("shop")

func _snapshot_board() -> Dictionary:
	var data: Dictionary = Store.snapshot(board,profile,active_seed,first_cell,sector_start_hp,protected_hits)
	if not data.is_empty():
		data["phantom"] = phantom.snapshot()
		data["parasite"] = parasite.snapshot()
		if anomaly_plan!=Synergy.LEGACY: data["anomaly_plan"]=anomaly_plan
	return data
func _guarded_reveal(i: int) -> void:
	if board.finished() or i<0 or i>=board.cells.size() or board.cells[i]!=Board.Cell.CLOSED or i==board.blocked_cell: return
	if not bonus_heart and not economy.can_protect():
		board.reveal(i)
		return
	# Temporarily reserve one integrity point; only consume protection on a real hit.
	var hp: int = board.hp
	var hits: int = board.hits
	board.hp += 1
	board.reveal(i)
	if board.hits>hits:
		if bonus_heart: bonus_heart=false
		else: economy.consume_protection()
		protected_hits += 1
		protected_this_move += 1
	else:
		board.hp = hp
func _guarded_chord(i: int) -> void:
	if board.finished() or board.cells[i]!=Board.Cell.OPEN: return
	var neighbors: Array[int] = board.neighbors(i,board.rule)
	var count: int = 0
	for n in neighbors:
		if board.cells[n] in [Board.Cell.FLAG,Board.Cell.NEUTRALIZED]: count += 1
	if count!=Rules.mine_count(board.clue(i,board.rule),neighbors.size(),board.rule): return
	for n in neighbors:
		if board.finished(): break
		_guarded_reveal(n)
func _arm_shield() -> void:
	if protocol_active or board==null or board.finished() or not economy.arm_shield(): return
	_clear_inspection()
	rewind_data.clear()
	message_key = "VIS_ARMED"
	audio.play_event("shield")
	_refresh()
	_save_session()
func _repair() -> void:
	if not _shop_available() or screen!="shop": return
	var old_hp: int=run_hp
	run_hp = economy.repair(run_hp,_max_hp())
	if run_hp>old_hp: audio.play_event("repair")
	sector_start_hp = run_hp
	_save_session()
	_show("shop")
func _buy_shield() -> void:
	if _shop_available() and screen=="shop" and economy.buy_shield():
		audio.play_event("purchase")
		_save_session()
		_show("shop")
func _max_hp() -> int:
	return economy.max_hp(Profiles.HP[profile])
func _apply_hp_cap() -> void:
	run_hp = clampi(run_hp,1,_max_hp())
	sector_start_hp = run_hp
func _clear_inspection() -> void:
	inspect_mode = ""
	inspect_result = ""
	inspect_marks.clear()
func _select_inspection(mode: String) -> void:
	if protocol_active or board==null or board.finished(): return
	if mode=="analyzer" and economy.stock<=0: return
	if mode=="third" and (not economy.owned.has("THIRD_EYE") or economy.third_used): return
	var same: bool = inspect_mode==mode
	_clear_inspection()
	hint_cell = -1
	hint_sources.clear()
	if not same:
		inspect_mode = mode
		inspect_result = tr("VIS_SELECT_OPEN" if mode=="analyzer" else "VIS_SELECT_GROUP")
	_refresh()
func _inspect_target(i: int) -> void:
	if board==null or board.finished() or protocol_active: return
	var result: Dictionary = Tools.analyzer(board,i) if inspect_mode=="analyzer" else Tools.third_eye(board,i)
	if result.is_empty(): return
	if inspect_mode=="analyzer":
		if not economy.use_analyzer(): return
		inspect_result = "%s #%d: %s = %d" % [tr("VIS_ANALYZER"),i+1,_rule_name(result["rule"]),result["value"]]
	else:
		if not economy.use_third(): return
		inspect_result = "%s #%d: %d %s" % [tr("MOD_THIRD_EYE"),i+1,result["value"],tr("VIS_GROUP_MINES")]
	inspect_marks.assign(result["cells"])
	inspect_mode = ""
	rewind_data.clear()
	audio.play_event("scanner")
	_refresh()
	_save_session()

func _free_cleanse() -> bool:
	return (economy.owned.has("HOTFIX") or _module_stabilizer()) and not phantom.hotfix_used and not parasite.hotfix_used
func _journal_entries() -> Array[String]:
	var entries: Array[String]=[]
	if board==null: return entries
	if phantom.cell>=0: entries.append("PHANTOM")
	if parasite.cell>=0: entries.append("PARASITE")
	if board.has_portal(): entries.append("PORTAL")
	return entries
func _open_journal() -> void:
	if protocol_active or board==null or board.finished(): return
	var entries: Array[String]=_journal_entries()
	if entries.is_empty(): return
	_clear_inspection()
	journal_index=posmod(journal_index,entries.size())
	var entry: String=entries[journal_index]
	var prefix: String="%d/%d " % [journal_index+1,entries.size()] if entries.size()>1 else ""
	journal_index=posmod(journal_index+1,entries.size())
	if entry=="PORTAL":
		inspect_result=prefix+"PORTAL #%d <-> #%d / %s" % [board.portal_pair.x+1,board.portal_pair.y+1,tr("VIS_PORTAL_HELP")]
		inspect_marks.assign([board.portal_pair.x,board.portal_pair.y])
	elif entry=="PARASITE":
		inspect_result=prefix+"PARASITE #%d / %s" % [parasite.cell+1,tr("VIS_PARASITE_SAFE")]
		inspect_marks.append(parasite.cell)
	else:
		inspect_result=prefix+"PHANTOM #%d / %s = %d" % [phantom.cell+1,_rule_name(phantom.rule),phantom.value]
		inspect_marks.assign(Rules.neighbors(board.width,board.height,phantom.cell,phantom.rule))
		inspect_marks.append(phantom.cell)
	audio.play_event("key")
	_refresh()

func _cleanse() -> void:
	if protocol_active or board==null or board.finished() or not (phantom.active() or parasite.active()): return
	var infection: bool = parasite.active()
	var free: bool = _free_cleanse()
	# Fail-safe: no stock or Hotfix must never make a proven safe cell permanently inaccessible.
	var emergency: bool = infection and parasite.blocked() and economy.stock<=0 and not free
	if not free and not emergency and economy.stock<=0: return
	var cleared: bool = parasite.cleanse(board,free) if infection else phantom.clear_zone(free)
	if not cleared: return
	if not free and not emergency: economy.stock -= 1
	rewind_data.clear()
	_clear_inspection()
	message_key = "VIS_PARASITE_CLEAR" if infection else "VIS_PHANTOM_CLEAR"
	audio.play_event("cleanse")
	_refresh()
	_save_session()

func _toggle_portal() -> void:
	if protocol_active or board==null or board.finished() or not board.has_portal(): return
	board.portal_enabled = not board.portal_enabled
	_clear_inspection()
	hint_cell = -1
	hint_sources.clear()
	message_key = "VIS_PORTAL_CHANGED"
	audio.play_event("portal")
	immersion_triggered.emit("PORTAL")
	_refresh()
	_save_session()

func _challenges() -> void:
	var title:=_label(tr("CH_MENU")+" %d/%d" % [collection.trials.size(),Challenge.KINDS.size()], Rect2(88,52,1260,92), page, 72, GREEN, "anomaly_lab/title")
	_title_face(title,72)
	_label(tr("CH_MENU_INTRO"), Rect2(124,232,1170,90), page, 28, DIM, "anomaly_lab/ch_menu_intro")
	for i in range(Challenge.KINDS.size()):
		var id: String = Challenge.KINDS[i]
		var completed: bool=collection.trials.has(id)
		var item:=_button(id+("  ✓" if completed else ""), Rect2(124+float(i%2)*570,335+float(floori(float(i)/2.0))*97,540,76), page, _launch_boss_intro.bind(id,"challenge"), 30, "anomaly_lab/item")
		item.name="LabCard_"+id
	_figma_nav(tr("VIS_BACK"), Rect2(124,810,250,60), func(): _show("menu"), "anomaly_lab/vis_back")
func _title_face(item: Label,point: int,extra_px: int=0) -> void:
	var face: Font=item.get_theme_font("font") if item.has_theme_font_override("font") else _boot_font(true)
	item.add_theme_font_override("font",face)
	item.add_theme_font_size_override("font_size",Access.fit_font(face,item.text,roundi(SceneLayout.point(item,point)*text_scale)+extra_px,1.0,item.size,false))
func _launch_boss_intro(id: String,target: String) -> void:
	if target=="challenge":
		if not Challenge.KINDS.has(id): return
		challenge_kind=id
	var identity: String=BossEmblem.resolve(id)
	if identity.is_empty():
		_show(target)
		return
	intro_boss_id=identity
	intro_target=target
	_show("boss_intro")
func _boss_intro() -> void:
	var title:=_label(intro_boss_id, Rect2(88,44,1250,96), page, 72, Color("d36c60") if intro_boss_id=="ADMIN" else GREEN, "boss_intro/title")
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_title_face(title,72)
	var emblem:=BossEmblem.new()
	emblem.name="BossIntroASCII"
	emblem.boss_id=intro_boss_id
	emblem.reduced_motion=reduced or clear_display
	_place(emblem, Rect2(300,175,826,580), page, "boss_intro/emblem")
	var previous: int=last_intro_lines.get(intro_boss_id,-1)
	var variant:=intro_rng.randi_range(0,2) if previous<0 else (previous+intro_rng.randi_range(1,2))%3
	last_intro_lines[intro_boss_id]=variant
	var caption:=tr("BOSS_LINE_%s_%d" % [intro_boss_id,variant])
	caption=caption.replace("{name}",player_name.strip_edges() if not player_name.strip_edges().is_empty() else ("операторе" if is_uk else "operator"))
	var start:=_button(caption, Rect2(173,790,1080,72), page, func(): _show(intro_target), 30, "boss_intro/start")
	start.name="BossIntroContinue"
	start.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	start.add_theme_font_size_override("font_size",26)
	start.size.y=117
	# The default button tooltip would reveal the line before it is typed.
	start.tooltip_text=""
	intro_button=start
	intro_elapsed=0.0
	intro_sentence=caption
	if not reduced:
		start.text=caption.left(1)
		audio.play_event("boss_blip")
	start.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	start.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	start.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
func _start_challenge(id: String) -> void:
	if not Challenge.KINDS.has(id): return
	challenge_kind=id
	_show("challenge")
func _challenge() -> void:
	var challenge := ChallengeUI.new()
	challenge.emblem_host=header_emblem_slot
	challenge.reduced_motion=reduced
	challenge.kind=challenge_kind
	challenge.encounter_profile=profile
	challenge.player_name=player_name
	var view_rect: Rect2=SceneLayout.rect("challenge_host/ViewHost",Rect2(80,180,1266,710))
	challenge.position=view_rect.position
	challenge.size=view_rect.size
	challenge.theme=theme
	challenge.high_contrast=high_contrast
	challenge.colorblind_mode=colorblind_mode
	challenge.large_symbols=large_symbols
	challenge.text_scale=text_scale
	challenge.back.connect(func(): _show("challenges"))
	challenge.clicked.connect(func(): audio.play_event("key"))
	challenge.ui_clicked.connect(func(): audio.play_event("menu_click"))
	challenge.trial_completed.connect(func(id: String):
		if screen=="challenge" and challenge.model.won() and collection.finish_trial(id): _save_session())
	active_trial=challenge
	_wire_trial_immersion(challenge)
	page.add_child(challenge)
	_attach_log(challenge)
	_play_immersion(Immersion.identity(challenge_kind),true)

func _modes() -> void:
	var unlocked: bool=cfg.get_value("player","all_modes",false)==true
	_label(tr("CAM_MODE"), Rect2(124,96,1170,65), page, 42, GREEN, "mode_select/cam_mode")
	_label(tr("ALL_MODES_READY" if unlocked else "MODE_DESC"), Rect2(124,170,1170,125), page, 26, DIM, "mode_select/mode_desc")
	_button(tr("CAM_CAMPAIGN"), Rect2(124,324,1170,96), page, func():
		campaign_selected=true
		finite_selected=false
		_show("profiles"), 30, "mode_select/cam_campaign")
	var free := _button(tr("MODE_FREE_TEN"), Rect2(124,436,1170,96), page, func():
		campaign_selected=false
		finite_selected=true
		_show("profiles"), 30, "mode_select/free")
	free.disabled=not unlocked and ending_gallery.size()<1
	var endless := _button(tr("MODE_ENDLESS"), Rect2(124,548,1170,96), page, func():
		campaign_selected=false
		finite_selected=false
		_show("profiles"), 30, "mode_select/mode_endless")
	endless.disabled=not unlocked and ending_gallery.size()<3
	_button(tr("MODE_CLASSIC"), Rect2(124,660,1170,96), page, func(): _show("classic"), 30, "mode_select/button")
	_figma_nav(tr("VIS_BACK"), Rect2(124,802,250,60), func(): _show("menu"), "mode_select/vis_back")

# New UI export: use the supplied typefaces throughout the terminal.
# Previously verified repository copies are the development fallback.
func _boot_font(title: bool) -> Font:
	var cached: Font=figma_boot_title_font if title else figma_boot_body_font
	if cached!=null: return cached
	var source: Font=NewUIAssets.face("DotGothic16-Regular" if title else "PublicPixel")
	var path: String="res://assets/fonts/figma/DotGothic16-Regular.ttf" if title else "res://assets/fonts/figma/PublicPixel.ttf"
	if source==null and ResourceLoader.exists(path): source=load(path) as Font
	if source!=null:
		if terminal_font!=null: source.fallbacks=[terminal_font]
		if title: figma_boot_title_font=source
		else: figma_boot_body_font=source
		return source
	return terminal_font
func _boot_label(value: String,rect: Rect2,point: int,tint: Color,center: bool, slot: String="") -> Label:
	var item:=_label(value,rect,page,point,tint,slot)
	point=SceneLayout.font_size(slot,rect,point)
	rect=item.get_rect()
	var face: Font=item.get_theme_font("font") if item.has_theme_font_override("font") else _boot_font(false)
	item.add_theme_font_override("font",face)
	item.add_theme_font_size_override("font_size",Access.fit_font(face,value,point,text_scale,rect.size,true))
	if center: item.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	item.size=rect.size
	return item
func _boot_button_style(item: Button,rect: Rect2,wrapped: bool) -> void:
	var face: Font=item.get_theme_font("font") if item.has_theme_font_override("font") else _boot_font(false)
	var actual: Rect2=item.get_rect()
	item.add_theme_font_override("font",face)
	item.add_theme_font_size_override("font_size",Access.fit_font(face,item.text,SceneLayout.point(item,27),text_scale,actual.size-Vector2(16,8),wrapped))
	item.size=actual.size
func _campaign_boot_intro() -> void:
	var signal_text:=_boot_label(tr("CAM_ACT_RANGE")+" 01–03  //  "+tr("CAM_ACT_SIGNAL_0"), Rect2(88,230,1258,48), 25, Color("a1d8a0"), true, "act_boot/signal_text")
	signal_text.name="BootSignal"
	var dialogue:=_boot_label(tr("CAM_ACT_0"), Rect2(124,381,1170,300), 30, GREEN, true, "act_boot/dialogue")
	dialogue.name="ActDialogue"
	_start_speech(dialogue)
	var records:=_boot_label(tr("CAM_RECORDS")+" %d / 3" % campaign.records.size(), Rect2(124,705,1170,52), 27, DIM, true, "act_boot/records")
	records.name="BootRecords"
	var start_rect:=Rect2(987,810,300,90)
	var start:=_button(tr("GUIDE_START").replace(" ","\n"), start_rect, page, func():
		campaign.acknowledge(sector_number)
		_save_session()
		_show("shop" if _shop_available() else "game"), 27, "act_boot/start")
	start.name="BootStart"
	start.tooltip_text=tr("GUIDE_START")
	_boot_button_style(start,start_rect,true)
	var back_rect:=Rect2(124,825,250,60)
	var back:=_figma_nav(tr("VIS_BACK"), back_rect, func(): _show("menu"), "act_boot/back")
	back.name="BootBack"
	_boot_button_style(back,back_rect,false)
func _campaign_intro() -> void:
	var act: int=campaign.act_index(sector_number)
	if act==0:
		_campaign_boot_intro()
		return
	if act==3:
		var signal_text:=_boot_label(tr("CAM_ACT_RANGE")+" 10  //  "+tr("CAM_ACT_SIGNAL_3"), Rect2(88,230,1258,48), 25, Color("d36c60"), true, "act_other/signal_text")
		signal_text.name="AdminSignal"
		var text:=_boot_label(tr("CAM_ACT_3"), Rect2(124,367,1170,285), 30, GREEN, true, "act_other/text")
		text.name="ActDialogue"
		_start_speech(text)
		_boot_label(tr("CAM_RECORDS")+" %d / 3" % campaign.records.size(), Rect2(124,705,1170,52), 27, DIM, true, "act_other/cam_records")
		_button(tr("CAM_ENTER"), Rect2(987,803,300,60), page, func():
			campaign.acknowledge(sector_number)
			_save_session()
			_show("shop" if _shop_available() else "game"), 27, "act_other/cam_enter")
		_figma_nav(tr("VIS_BACK"), Rect2(124,803,250,60), func(): _show("menu"), "act_other/vis_back")
		return
	var tint: Color=[Color("a1d8a0"),Color("e5b86c"),Color("a0c2c4"),Color("d36c60")][act]
	var ranges: Array[String]=["01–03","04–06","07–09","10"]
	_center(tr("CAM_ACT_RANGE")+" "+ranges[act]+"  //  "+tr("CAM_ACT_SIGNAL_%d" % act),235,58,26,tint)
	var dialogue:=_center(tr("CAM_ACT_%d" % act),330,330,30,GREEN)
	dialogue.name="ActDialogue"
	_start_speech(dialogue)
	_center(tr("CAM_RECORDS")+" %d / 3" % campaign.records.size(),706,52,27,DIM)
	_button(tr("GUIDE_START" if act==0 else "CAM_ENTER"), Rect2(714,810,570,60), page, func():
		campaign.acknowledge(sector_number)
		_save_session()
		_show("shop" if _shop_available() else "game"), 27, "act_other/guide_start")
	_button(tr("VIS_BACK"), Rect2(124,810,570,60), page, func(): _show("menu"), 27, "act_other/vis_back_2")
func _campaign_boss() -> void:
	var id: String=campaign.boss_pending(sector_number)
	var kind: String=campaign.phase_kind(sector_number)
	if kind.is_empty():
		_show("ending_choice" if sector_number==10 else "menu")
		return
	var trial := ChallengeUI.new()
	trial.emblem_host=header_emblem_slot
	trial.reduced_motion=reduced
	trial.kind=kind
	trial.boss_identity=id
	trial.guided_encounter=campaign.compact
	trial.reworked_encounter=campaign.reworked
	trial.campaign_encounter=true
	trial.encounter_hp=run_hp if campaign.reworked else Profiles.HP[profile]
	trial.encounter_profile=profile
	trial.encounter_seed=active_seed
	trial.reward_id=economy.chosen_reward if campaign.reworked and economy.chosen_reward!="STABILIZER" else ""
	trial.player_name=player_name
	if campaign.reworked: trial.encounter_title=id
	elif id=="LOOP": trial.encounter_title="LOOP // %d/2" % (campaign.loop_phase+1)
	elif id=="ADMIN": trial.encounter_title="ADMIN // %d/3" % (campaign.admin_phase+1)
	var view_rect: Rect2=SceneLayout.rect("campaign_boss_host/ViewHost",Rect2(80,180,1266,710))
	trial.position=view_rect.position
	trial.size=view_rect.size
	trial.theme=theme
	trial.high_contrast=high_contrast
	trial.colorblind_mode=colorblind_mode
	trial.large_symbols=large_symbols
	trial.text_scale=text_scale
	trial.back.connect(func(): _show("menu"))
	trial.clicked.connect(func(): audio.play_event("key"))
	trial.ui_clicked.connect(func(): audio.play_event("menu_click"))
	trial.encounter_won.connect(func():
		if screen!="campaign_boss" or not pending_sector or not trial.model.won(): return
		if not campaign.advance_phase(sector_number,kind): return
		if campaign.cleared.has(sector_number):
			badges.boss(id)
			if sector_number in [3,6,9,10]: badges.award(2+[3,6,9,10].find(sector_number))
		if campaign.reworked: run_hp=trial.model.board().hp
		if campaign.compact and campaign.cleared.has(sector_number):
			# Fixed reward after the complete encounter; no misleading last-phase clean bonus.
			last_reward=economy.boss_reward(sector_number)
		audio.play_event("phase")
		_save_session()
		_advance_sector()
		if screen=="game" and _shop_available(): _show("shop"))
	_restore_trial_view(trial)
	active_trial=trial
	_wire_trial_immersion(trial)
	page.add_child(trial)
	_attach_log(trial)
	if trial.kind!="ADMIN_LINK": _play_immersion(Immersion.identity(trial.kind),true)

func _free_boss() -> void:
	if current_run_mode!="FREE" or free_boss_kind not in Challenge.KINDS:
		_show("free_complete")
		return
	var trial:=ChallengeUI.new()
	trial.emblem_host=header_emblem_slot
	trial.reduced_motion=reduced
	trial.kind=free_boss_kind
	trial.encounter_profile=profile
	trial.boss_identity=BossEmblem.resolve(free_boss_kind)
	trial.player_name=player_name
	trial.campaign_encounter=true
	trial.encounter_hp=Profiles.HP[profile]
	trial.encounter_seed=active_seed
	var view_rect: Rect2=SceneLayout.rect("campaign_boss_host/ViewHost",Rect2(80,180,1266,710))
	trial.position=view_rect.position
	trial.size=view_rect.size
	trial.theme=theme
	trial.high_contrast=high_contrast
	trial.colorblind_mode=colorblind_mode
	trial.large_symbols=large_symbols
	trial.text_scale=text_scale
	trial.back.connect(func(): _show("menu"))
	trial.clicked.connect(func(): audio.play_event("key"))
	trial.ui_clicked.connect(func(): audio.play_event("menu_click"))
	trial.encounter_won.connect(func():
		if screen!="free_boss" or not trial.model.won(): return
		badges.boss(trial.kind)
		badges.award(29)
		free_boss_defeated=true
		_advance_free_after_boss(trial))
	_restore_trial_view(trial)
	active_trial=trial
	_wire_trial_immersion(trial)
	page.add_child(trial)
	_attach_log(trial)
	_play_immersion(Immersion.identity(free_boss_kind),true)

func _advance_free_after_boss(trial: ChallengeUI) -> void:
	run_hp=trial.model.board().hp
	free_boss_kind=""
	free_boss_defeated=false
	pending_sector=false
	sector_ready=true
	sector_number+=1
	_new_sector_inventory()
	economy.begin_sector(sector_number)
	economy.replenish_campaign_stock()
	sector_start_hp=run_hp
	protected_hits=0
	_reset_tools()
	active_seed=0 if active_seed==9223372036854775807 else active_seed+1
	seed_value=str(active_seed)
	board=null
	certificate.clear()
	first_cell=-1
	last_hits=0
	message_key="CORE_READY"
	_save_session()
	_show("game")
func _campaign_boundary() -> void:
	_label("ACT IV // ADMIN", Rect2(124,215,1170,80), page, 42, AMBER, "campaign_boundary/label")
	_label(tr("CAM_BOUNDARY"), Rect2(124,320,1170,300), page, 32, GREEN, "campaign_boundary/cam_boundary")
	_button(tr("VIS_BACK"), Rect2(124,810,350,60), page, func(): _show("menu"), 27, "campaign_boundary/vis_back")

func _capture_checkpoint() -> void:
	act_checkpoint={"sector":sector_number,"profile":profile,"hp":run_hp,"seed":active_seed,"economy":economy.snapshot(),"campaign":campaign.snapshot()}
func _retry_checkpoint() -> void:
	if not campaign.active or not campaign_failed: return
	if profile==3 or act_checkpoint.is_empty():
		_start_profile(profile,true,false,economy.choice_mode)
		return
	var target: int=int(act_checkpoint.get("sector",0))
	var saved := Campaign.new()
	if target<1 or target>10 or (profile!=0 and target not in [1,4,7,10]) or target>sector_number or int(act_checkpoint.get("profile",-1))!=profile or not saved.restore(act_checkpoint.get("campaign",{}),target):
		_start_profile(profile,true,false,economy.choice_mode)
		return
	var data: Variant=act_checkpoint.get("economy",{})
	if not data is Dictionary:
		_start_profile(profile,true,false,economy.choice_mode)
		return
	campaign=saved
	sector_number=target
	active_seed=int(act_checkpoint.get("seed",1701))
	seed_value=str(active_seed)
	economy.reset(profile)
	economy.streamlined=campaign.active and campaign.streamlined
	economy.compact=campaign.active and campaign.compact
	economy.restore(data,target,false)
	run_hp=clampi(int(act_checkpoint.get("hp",1)),1,_max_hp())
	sector_start_hp=run_hp
	protected_hits=0
	board=null
	certificate.clear()
	first_cell=-1
	last_hits=0
	pending_sector=false
	sector_ready=true
	campaign_failed=false
	_reset_tools()
	message_key="CORE_READY"
	_save_session()
	_show("campaign_intro" if campaign.needs_intro(sector_number) else "game")
func _campaign_recovery() -> void:
	_label(tr("CAM_RETRY"), Rect2(124,215,1170,80), page, 42, RED, "campaign_recovery/cam_retry")
	_label(tr("CAM_RETRY_HARD" if profile==3 else ("CAM_RETRY_SECTOR" if profile==0 else "CAM_RETRY_ACT")), Rect2(124,320,1170,280), page, 32, GREEN, "campaign_recovery/cam_retry_hard")
	_button(tr("CAM_ENTER"), Rect2(124,810,570,60), page, _retry_checkpoint, 27, "campaign_recovery/cam_enter")
	_button(tr("VIS_BACK"), Rect2(714,810,570,60), page, func(): _show("menu"), 27, "campaign_recovery/vis_back")
func _campaign_route() -> void:
	if not pending_sector or not campaign.archive_pending(sector_number): return
	_label(tr("MEMORY_STATUS_GUIDE"),Rect2(124,240,1170,56),page,22,DIM)
	var route_dialogue:=_label(tr("NARR_ARCHIVE_%02d" % sector_number)+"\n\n"+tr("RC7_ARCHIVE_DESC" if economy.choice_mode else ("COMPACT_ROUTE_DESC" if campaign.compact else "CAM_ROUTE_DESC")), Rect2(124,310,1170,220), page, 30, GREEN, "campaign_route/route_dialogue")
	route_dialogue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_animate_transmission(route_dialogue)
	_button(tr("COMPACT_READ" if campaign.compact else "CAM_ARCHIVE"), Rect2(124,575,1170,80), page, func(): _show("campaign_archive"), 27, "campaign_route/compact_read")
	var skip:=_button(tr("COMPACT_SKIP" if campaign.compact else "CAM_SKIP"), Rect2(124,680,1170,80), page, _show.bind("campaign_skip_confirm"), 27, "campaign_route/compact_skip")
	skip.name="MemorySkipRequest"
func _campaign_skip_confirm() -> void:
	if not campaign.active or not pending_sector or not campaign.archive_pending(sector_number): return
	_label(tr("MEMORY_SKIP_TITLE"),Rect2(124,285,1170,80),page,42,AMBER)
	_label(tr("MEMORY_SKIP_WARNING"),Rect2(124,390,1170,210),page,32,GREEN)
	var cancel:=_button(tr("MEMORY_SKIP_CANCEL"),Rect2(124,665,1170,80),page,_show.bind("campaign_route"),27)
	cancel.name="MemorySkipCancel"
	var confirm:=_button(tr("MEMORY_SKIP_CONFIRM"),Rect2(124,770,1170,80),page,_confirm_memory_skip,27)
	confirm.name="MemorySkipConfirm"
func _confirm_memory_skip() -> void:
	if screen!="campaign_skip_confirm" or not pending_sector or not campaign.archive_pending(sector_number): return
	if campaign.choose_route(sector_number,false):
		_save_session()
		_advance_sector()
		if screen=="game" and _shop_available(): _show("shop")
func _keep_compact_archive() -> void:
	if screen!="campaign_archive" or not campaign.active or not campaign.compact or not pending_sector or not campaign.choose_route(sector_number,true): return
	collection.recover("MEMORY_%02d" % sector_number)
	last_reward=economy.archive_reward()
	audio.play_event("archive")
	_save_session()
	_advance_sector()
	if screen=="game" and _shop_available(): _show("shop")
func _campaign_archive() -> void:
	if not pending_sector or not campaign.archive_pending(sector_number): return
	if campaign.compact:
		var record: String="MEMORY_%02d" % sector_number
		var lines: PackedStringArray=tr("COL_BODY_"+record).split("\n",true)
		var record_heading:=_label(lines[0] if not lines.is_empty() else "",Rect2(124,226,1170,58),page,27,AMBER,"campaign_archive/text_heading")
		record_heading.name="RecoveredRecordHeading"
		var body_text: String="\n".join(lines.slice(1)) if lines.size()>1 else ""
		var text_record:=_label(body_text,Rect2(124,300,1170,390),page,28,GREEN,"campaign_archive/text_record")
		text_record.name="RecoveredRecord"
		archive_body=text_record
		archive_elapsed=0.0
		_start_speech(text_record)
		return
	var trial := ChallengeUI.new()
	trial.emblem_host=header_emblem_slot
	trial.reduced_motion=reduced
	trial.kind=Campaign.ARCHIVES[sector_number]
	trial.boss_identity=trial.kind
	trial.player_name=player_name
	trial.campaign_encounter=true
	trial.encounter_hp=Profiles.HP[profile]
	var view_rect: Rect2=SceneLayout.rect("campaign_archive/ViewHost",Rect2(80,180,1266,710))
	trial.position=view_rect.position
	trial.size=view_rect.size
	trial.theme=theme
	trial.high_contrast=high_contrast
	trial.colorblind_mode=colorblind_mode
	trial.large_symbols=large_symbols
	trial.text_scale=text_scale
	trial.back.connect(func(): _show("campaign_route"))
	trial.clicked.connect(func(): audio.play_event("key"))
	trial.ui_clicked.connect(func(): audio.play_event("menu_click"))
	trial.encounter_won.connect(func():
		if screen!="campaign_archive" or not trial.model.won() or not campaign.choose_route(sector_number,true): return
		collection.recover("MEMORY_%02d" % sector_number)
		last_reward=economy.archive_reward()
		audio.play_event("archive")
		_save_session()
		_advance_sector()
		if screen=="game" and _shop_available(): _show("shop"))
	_restore_trial_view(trial)
	active_trial=trial
	_wire_trial_immersion(trial)
	page.add_child(trial)
	_attach_log(trial)
	if trial.kind!="ADMIN_LINK": _play_immersion(Immersion.identity(trial.kind),true)

func _admin_intro() -> void:
	if not campaign.active or not pending_sector or campaign.boss_pending(sector_number)!="ADMIN": return
	_center("ADMIN // ROOT ACCESS",236,90,48,RED)
	_start_speech(_center(tr("RC7_ADMIN_INTRO" if campaign.reworked else "CAM_ADMIN_INTRO"),350,390,32,GREEN))
	if not campaign.admin_intro_seen:
		campaign.admin_intro_seen=true
		audio.play_event("admin_intro")
		fault_triggered.emit()
		_save_session()
func _ending_choice() -> void:
	if not campaign.active or not campaign.cleared.has(10): return
	if not campaign.ending.is_empty():
		_show("ending_scene")
		return
	_center(tr("CAM_FINAL_DESC"),180,128,27,GREEN)
	_center(tr("CAM_RECORDS")+" %d/3" % campaign.records.size(),313,45,24,DIM)
	for i in range(3):
		var id: String=Campaign.ENDINGS[i]
		var x:=100+420*i
		var choice:=_button("",Rect2(x,388,386,280),page,_select_final.bind(id),25)
		choice.name="EndingChoice_"+id
		choice.disabled=not campaign.can_end(id) and not (id=="REWRITE" and campaign.records.size()==3)
		choice.tooltip_text=tr("FIN_"+id)
		var art:=EndingPlate.new()
		art.ending_id=id
		art.reduced_motion=reduced or clear_display
		_place(art,Rect2(16,10,354,260),choice)
		if choice.disabled: art.modulate.a=0.32
		var title:=_label(tr("FIN_"+id),Rect2(x,685,386,52),page,29,DIM if choice.disabled else GREEN)
		title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var desc:=_label(tr("FINAL_ACTION_"+id),Rect2(x,750,386,162),page,22,DIM if choice.disabled else GREEN)
		desc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func _select_final(id: String) -> void:
	if id=="REWRITE" and not campaign.rewrite_done:
		if campaign.records.size()==3: _launch_boss_intro("REWRITE","rewrite_trial")
	else: _choose_ending(id)
func _rewrite_trial() -> void:
	if not campaign.cleared.has(10) or campaign.records.size()!=3 or campaign.rewrite_done or not campaign.ending.is_empty(): return
	var trial := ChallengeUI.new()
	trial.emblem_host=header_emblem_slot
	trial.reduced_motion=reduced
	trial.kind="REWRITE"
	trial.boss_identity="REWRITE"
	trial.player_name=player_name
	trial.campaign_encounter=true
	trial.encounter_hp=Profiles.HP[profile]
	var view_rect: Rect2=SceneLayout.rect("rewrite_trial_host/ViewHost",Rect2(80,180,1266,710))
	trial.position=view_rect.position
	trial.size=view_rect.size
	trial.theme=theme
	trial.high_contrast=high_contrast
	trial.colorblind_mode=colorblind_mode
	trial.large_symbols=large_symbols
	trial.text_scale=text_scale
	trial.back.connect(func(): _show("ending_choice"))
	trial.clicked.connect(func(): audio.play_event("key"))
	trial.ui_clicked.connect(func(): audio.play_event("menu_click"))
	trial.encounter_won.connect(func():
		if screen!="rewrite_trial" or not trial.model.won() or campaign.rewrite_done: return
		badges.boss("REWRITE")
		campaign.rewrite_done=true
		_save_session()
		_show("ending_choice"))
	_restore_trial_view(trial)
	active_trial=trial
	_wire_trial_immersion(trial)
	page.add_child(trial)
	_attach_log(trial)
	if trial.kind!="ADMIN_LINK": _play_immersion(Immersion.identity(trial.kind),true)
func _choose_ending(id: String) -> void:
	if not campaign.choose_ending(id): return
	if profile==3: badges.award(25)
	if badges.clean: badges.award(26)
	if not ending_gallery.has(id): ending_gallery.append(id)
	_save_session()
	audio.play_event("shutdown" if id=="SHUTDOWN" else "win")
	_show("ending_scene")
func _ending_scene(id: String) -> void:
	if id not in Campaign.ENDINGS: return
	var tint: Color=Color("d36c60") if id=="SHUTDOWN" else (Color("e5b86c") if id=="CONTAINMENT" else Color("a1d8a0"))

	var status_label:=_label(tr("CAM_FINAL_STATUS")+" // "+tr("CAM_END_STATUS_"+id), Rect2(124,190,1170,54), page, 25, tint, "ending_scene/status_label")
	status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var plate:=EndingPlate.new()
	plate.name="EndingIllustration"
	plate.ending_id=id
	plate.reduced_motion=reduced or clear_display
	_place(plate, Rect2(453,257,520,407), page, "ending_scene/plate")
	var dialogue:=_label(tr("CAM_END_"+id), Rect2(124,683,1170,110), page, 27, GREEN, "ending_scene/dialogue")
	dialogue.name="EndingDialogue"
	dialogue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_animate_transmission(dialogue)
	var gallery_button:=_button(tr("CAM_GALLERY"), Rect2(488,825,450,60), page, func():
		gallery_index=Campaign.ENDINGS.find(id)
		_show("gallery"), 27)
	gallery_button.name="EndingGallery"
# New UI: native ending carousel. The locked story remains inaccessible.
func _collection_menu() -> void:
	_label(tr("FIGMA_COLLECTION_INTRO"), Rect2(124,270,1170,65), page, 28, DIM, "collection/figma_collection_intro")
	var records:=_button(tr("FIGMA_MEMORY_RECORDS")+"  %d/3" % collection.archives.size(), Rect2(124,350,1170,110), page, func(): _show("archives"), 27, "collection/records")
	records.name="CollectionRecords"
	var endings:=_button(tr("FIGMA_ENDING_GALLERY")+"  %d/3" % ending_gallery.size(), Rect2(124,484,1170,110), page, func(): _show("gallery"), 27, "collection/endings")
	endings.name="CollectionEndings"
	_figma_nav(tr("VIS_BACK"), Rect2(124,810,250,60), func(): _show("menu"), "collection/vis_back")
func _gallery() -> void:
	gallery_index=posmod(gallery_index,Campaign.ENDINGS.size())
	var selected: String=Campaign.ENDINGS[gallery_index]
	var unlocked: bool=ending_gallery.has(selected)
	var plate:=EndingPlate.new()
	plate.name="GalleryArt"
	plate.ending_id=selected
	plate.reduced_motion=reduced or clear_display or not unlocked
	if not unlocked: plate.modulate.a=0.28
	_place(plate, Rect2(451,248,524,430), page, "ending_gallery/plate")
	for id in Campaign.ENDINGS:
		var card:=_button(id+" // "+tr("CAM_UNLOCKED" if ending_gallery.has(id) else "CAM_LOCKED"), Rect2(254,722,918,68), page, _show_gallery_ending.bind(id), 29, "ending_gallery/card")
		card.name="EndingCard_"+id
		card.disabled=not ending_gallery.has(id)
		card.visible=id==selected
		card.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
		card.add_theme_stylebox_override("disabled",StyleBoxEmpty.new())
	_gallery_arrow(-1, SceneLayout.rect("ending_gallery/gallery_arrow", Rect2(120,397,106,120)))
	_gallery_arrow(1, SceneLayout.rect("ending_gallery/gallery_arrow_2", Rect2(1200,397,106,120)))
	_figma_nav(tr("VIS_BACK"), Rect2(124,825,250,60), func(): _show("collection"), "ending_gallery/vis_back")
	_button(tr("COLLECTION_ARCHIVES")+" %d/3" % collection.archives.size(), Rect2(760,825,534,60), page, func(): _show("archives"), 24, "ending_gallery/collection_archives")
func _gallery_arrow(direction: int,rect: Rect2) -> void:
	var b:=_button("",rect,page,func():
		gallery_index=posmod(gallery_index+direction,Campaign.ENDINGS.size())
		_show("gallery"),72)
	b.name="GalleryPrevious" if direction<0 else "GalleryNext"
	b.tooltip_text=("Попередня" if direction<0 else "Наступна") if TranslationServer.get_locale().begins_with("uk") else ("Previous" if direction<0 else "Next")
	b.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
	var tex:=NewUIAssets.texture("gallery_arrow")
	if tex!=null:
		b.text=""
		var icon:=TextureRect.new()
		icon.texture=tex
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.flip_h=direction>0
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_place(icon,Rect2(Vector2.ZERO,rect.size),b)
func _show_gallery_ending(id: String) -> void:
	if not ending_gallery.has(id): return
	gallery_preview=id
	gallery_index=Campaign.ENDINGS.find(id)
	_show("gallery_preview")

func _classic() -> void:
	var view:=ClassicUI.new()
	view.model=classic
	view.playing=screen=="classic_play"
	view.text_scale=text_scale
	var view_rect: Rect2=SceneLayout.rect("classic_host/ViewHost",Rect2(80,180,1266,710))
	view.position=view_rect.position
	view.size=view_rect.size
	view.theme=theme
	view.high_contrast=high_contrast
	view.colorblind_mode=colorblind_mode
	view.large_symbols=large_symbols
	view.back.connect(func(): _show("modes"))
	view.start_requested.connect(func(): _show("classic_play"))
	view.clicked.connect(func():
		audio.play_event("key")
		if classic_match!=classic.board:
			classic_match=classic.board
			classic_seen.clear()
		_track_side_board(classic.board,classic_seen,"c")
		if classic.board!=null and classic.board.won():
			badges.award(28)
			if classic.width()==8 and classic.timer_enabled and classic.elapsed<60.0: badges.award(24)
		_save_session())
	view.ui_clicked.connect(func(): audio.play_event("menu_click"))
	page.add_child(view)
	if view.playing: _add_log_button(view,Rect2(0,470,315,65))
func _free_complete() -> void:
	_label(tr("MODE_FREE_COMPLETE"), Rect2(124,215,1170,100), page, 42, AMBER, "free_complete/mode_free_complete")
	_label(tr("MODE_FREE_RESULT")+("\nHP %d" % run_hp if economy.choice_mode else "\nCR %d / HP %d" % [economy.credits,run_hp]), Rect2(124,350,1170,300), page, 32, GREEN, "free_complete/mode_free_result")
	_button(tr("VIS_BACK"), Rect2(124,810,570,60), page, func(): _show("menu"), 27, "free_complete/vis_back")

func _update_music() -> void:
	if not is_instance_valid(audio): return
	var ending_id: String=gallery_preview if screen=="gallery_preview" else campaign.ending
	audio.select_music(Atmosphere.scene_theme("campaign_route" if screen=="campaign_skip_confirm" else screen,campaign.active,campaign.act_index(sector_number),campaign.boss_pending(sector_number),ending_id,challenge_kind))

func _archives() -> void:
	_label(tr("COLLECTION_ARCHIVE_DESC"), Rect2(124,280,1170,80), page, 25, DIM, "archives/collection_archive_desc")
	for i in range(Collection.RECORDS.size()):
		var id: String=Collection.RECORDS[i]
		var unlocked: bool=collection.archives.has(id)
		var item:=_button(id+" // "+tr("COL_TITLE_"+id if unlocked else "CAM_LOCKED"), Rect2(124,380+i*120,1170,92), page, _open_archive.bind(id), 28, "archives/item")
		item.name="ArchiveCard_"+id
		item.disabled=not unlocked
	_figma_nav(tr("VIS_BACK"),Rect2(124,810,250,60),func(): _show("collection"),"archives/vis_back")
func _open_archive(id: String) -> void:
	if not collection.archives.has(id) or not Collection.RECORDS.has(id): return
	archive_preview=id
	_show("archive_preview")
func _archive_preview() -> void:
	if not Collection.RECORDS.has(archive_preview) or not collection.archives.has(archive_preview):
		_show("archives")
		return
	var lines: PackedStringArray=tr("COL_BODY_"+archive_preview).split("\n",true)
	var record_heading:=_label(lines[0] if not lines.is_empty() else "",Rect2(124,226,1170,58),page,27,AMBER,"archive_preview/record_heading")
	record_heading.name="ArchiveHeading"
	var body_text: String="\n".join(lines.slice(1)) if lines.size()>1 else ""
	var record:=_label(body_text,Rect2(124,300,1170,390),page,28,GREEN,"archive_preview/record")
	record.name="ArchiveText"
	_animate_transmission(record_heading)
	_start_speech(record)
	_label(tr("COLLECTION_READ_ONLY"), Rect2(124,727,1170,50), page, 24, DIM, "archive_preview/collection_read_only")
	_figma_nav(tr("VIS_BACK"),Rect2(124,810,250,60),func(): _show("archives"),"archive_preview/vis_back")

func _performance() -> void:
	_label(tr("PERF_TITLE"), Rect2(124,205,1170,76), page, 42, GREEN, "performance/perf_title")
	var panel:=PerformancePanel.new()
	panel.name="PerformanceReadout"
	_place(panel, Rect2(124,310,1170,450), page, "performance/panel")
	_button(tr("VIS_BACK"), Rect2(124,810,350,60), page, func(): _show("menu"), 27, "performance/vis_back")

func _ui_preferences() -> Array:
	return [is_uk,high_contrast,large_symbols,clear_display,text_scale,reduced,colorblind_mode,preferred_rule,board.rule if board!=null else -1]
func _open_pause() -> bool:
	if not pause_origin.is_empty() or screen not in PAUSABLE or protocol_active or warning_pending: return false
	pause_origin=screen
	frozen_page=page
	frozen_header=[header_title,header_cursor,header_emblem_slot]
	frozen_focus=get_viewport().gui_get_focus_owner()
	frozen_settings=_ui_preferences()
	if is_instance_valid(frozen_focus): frozen_focus.release_focus()
	frozen_page.process_mode=Node.PROCESS_MODE_DISABLED
	protocol.reset_input()
	_pause_overlay()
	return true
func _replace_pause_page() -> void:
	if is_instance_valid(page) and page!=frozen_page:
		remove_child(page)
		page.queue_free()
	page=Control.new()
	page.size=size
	add_child(page)
	var shield:=ColorRect.new()
	shield.name="PauseInputShield"
	shield.color=Color(0.02,0.07,0.04,0.78) if screen=="pause" else Color("081710")
	shield.mouse_filter=Control.MOUSE_FILTER_STOP
	_place(shield,Rect2(Vector2.ZERO,size),page)
func _pause_overlay() -> void:
	screen="pause"
	frozen_page.show()
	_replace_pause_page()
	header_title=null
	header_cursor=null
	header_emblem_slot=null
	var panel:=_panel(Rect2(396,237,634,488), "pause/panel")
	panel.mouse_filter=Control.MOUSE_FILTER_STOP
	var caption:=_label(tr("REF_PAUSE"), Rect2(32,0,570,122), panel, 44, AMBER, "pause/caption")
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.name="PauseCaption"
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_title_face(caption,40,4)
	var resume:=_button(tr("REF_PAUSE_CONTINUE"), Rect2(42,122,550,82), panel, _resume_pause, 32, "pause/resume")
	resume.name="PauseContinue"
	var settings:=_button(tr("VIS_SETTINGS"), Rect2(42,222,550,82), panel, func(): _show("settings"), 32, "pause/settings")
	settings.name="PauseSettings"
	var exit:=_button(tr("REF_EXIT_LEVEL"), Rect2(42,322,550,82), panel, _exit_paused_level, 32, "pause/exit")
	exit.name="PauseExitLevel"
	if pause_origin=="game" and _endless() and (board==null or not board.finished()):
		panel.size.y=540
		_button(tr("END_RUN"),Rect2(42,422,550,82),panel,_finish_endless,30).name="EndRun"
	Access.quiet_buttons(page)
	resume.grab_focus()
func _pause_settings_page(next: String) -> void:
	screen=next
	frozen_page.hide()
	_replace_pause_page()
	_build_screen()
func _restore_frozen_page() -> String:
	var previous: String=pause_origin
	if is_instance_valid(page) and page!=frozen_page:
		remove_child(page)
		page.queue_free()
	page=frozen_page
	header_title=frozen_header[0] as Label
	header_cursor=frozen_header[1] as Label
	header_emblem_slot=frozen_header[2] as Control
	screen=previous
	pause_origin=""
	frozen_page=null
	frozen_header.clear()
	page.process_mode=Node.PROCESS_MODE_INHERIT
	page.show()
	return previous
func _resume_pause() -> void:
	if pause_origin.is_empty(): return
	var changed: bool=frozen_settings!=_ui_preferences()
	var previous: String=_restore_frozen_page()
	if changed:
		if previous in ["game","classic_play","campaign_intro","shop"]: _show(previous)
		elif is_instance_valid(active_trial):
			active_trial.high_contrast=high_contrast
			active_trial.colorblind_mode=colorblind_mode
			active_trial.large_symbols=large_symbols
			active_trial.text_scale=text_scale
			active_trial.reduced_motion=reduced
			active_trial.theme=theme
			active_trial.restart(false)
		else: _show(previous)
	elif is_instance_valid(frozen_focus): frozen_focus.grab_focus()
	else: Access.focus_first(page)
	frozen_focus=null
	frozen_settings.clear()
func _exit_paused_level() -> void:
	if pause_origin.is_empty(): return
	_restore_frozen_page()
	frozen_focus=null
	frozen_settings.clear()
	_save_session()
	_show("menu")
func back_shortcut() -> bool:
	if is_instance_valid(log_overlay):
		_close_log()
		return true
	if is_instance_valid(outcome_banner) and outcome_banner.name=="Victory": return true
	if protocol_active or warning_pending or startup_language_pending or screen=="name_prompt": return false
	if not pause_origin.is_empty():
		if screen=="pause": _resume_pause()
		elif screen in ["resolution","achievements"]: _show("settings")
		else: _pause_overlay()
		return true
	if screen=="boss_intro":
		_show("challenges" if intro_target=="challenge" else ("ending_choice" if intro_target=="rewrite_trial" else "menu"))
		return true
	if screen in PAUSABLE: return _open_pause()
	if screen=="menu": return false
	if screen in ["settings","audio","accessibility"]:
		_settings_back()
		return true
	var parent_screen: String={
		"achievements":"settings","audio":"settings","resolution":"settings","leaderboards":("run_summary" if from_summary else "settings"),"confirm_run":"profiles","performance":"menu",
		"classic":"modes","profiles":"modes","challenge":"challenges",
		"archive_preview":"archives","gallery_preview":"gallery","archives":"collection","gallery":"collection",
		"campaign_archive":"campaign_route","campaign_skip_confirm":"campaign_route","rewrite_trial":"ending_choice"
	}.get(screen,"menu")
	_save_session()
	_show(parent_screen)
	return true

func _startup_language() -> void:
	var caption:=_label(tr("START_LANGUAGE_PROMPT"),Rect2(124,255,1170,62),page,27,GREEN,"startup_language/prompt")
	caption.name="StartupLanguagePrompt"
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for i in range(2):
		var uk: bool=i==1
		var b:=_button("Українська" if uk else "English",Rect2(124+i*595,365,575,104),page,_select_startup_language.bind(uk),27,"startup_language/uk" if uk else "startup_language/en")
		b.name="StartupLanguageUK" if uk else "StartupLanguageEN"
	var note:=_label(tr("START_LANGUAGE_NOTE"),Rect2(124,520,1170,62),page,22,DIM,"startup_language/note")
	note.name="StartupLanguageNote"
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var next_button:=_button(tr("START_LANGUAGE_NEXT")+" →",Rect2(438,676,550,80),page,_accept_startup_language,27,"startup_language/next")
	next_button.name="StartupLanguageNext"
func _select_startup_language(uk: bool) -> void:
	if not startup_language_pending or screen!="startup_language": return
	is_uk=uk
	TranslationServer.set_locale("uk" if is_uk else "en")
	_show("startup_language")
	var selected:=page.find_child("StartupLanguageUK" if uk else "StartupLanguageEN",true,false) as Button
	if is_instance_valid(selected): selected.grab_focus()
func _accept_startup_language() -> void:
	if not startup_language_pending or screen!="startup_language": return
	startup_language_pending=false
	cfg.set_value("settings","uk",is_uk)
	cfg.set_value("settings","language_setup_complete",true)
	# If safety acknowledgement is still pending, its existing save path
	# records the locale together with the user's safe-display preferences.
	_save_session()
	_show("name_prompt" if name_prompt_pending else ("warning" if warning_pending else "menu"))
	startup_language_accepted.emit()

func _player_name_prompt() -> void:
	_label(tr("PLAYER_NAME_TITLE"),Rect2(124,220,1170,70),page,38,GREEN,"startup_language/prompt")
	_label(tr("PLAYER_NAME_DESC"),Rect2(124,315,1170,72),page,23,DIM,"startup_language/note")
	name_entry=LineEdit.new()
	name_entry.name="OperatorName"
	name_entry.text=player_name
	name_entry.placeholder_text=tr("PLAYER_NAME_PLACEHOLDER")
	name_entry.max_length=24
	name_entry.add_theme_font_size_override("font_size",28)
	_place(name_entry,Rect2(300,430,770,68),page,"startup_language/name_entry")
	var accept:=_button(tr("PLAYER_NAME_CONFIRM"),Rect2(438,590,550,76),page,_accept_player_name,28,"startup_language/next")
	accept.name="OperatorNameConfirm"
func _accept_player_name() -> void:
	if screen!="name_prompt" or not is_instance_valid(name_entry): return
	var candidate:=name_entry.text.strip_edges()
	if candidate.is_empty() or candidate.length()>24 or candidate.contains("Ё") or candidate.contains("ё") or candidate.contains("Ы") or candidate.contains("ы") or candidate.contains("Э") or candidate.contains("э") or candidate.contains("Ъ") or candidate.contains("ъ"):
		name_entry.text=""
		name_entry.placeholder_text=tr("PLAYER_NAME_INVALID")
		name_entry.grab_focus()
		name_entry.edit()
		return
	player_name=candidate
	name_prompt_pending=false
	_save_session()
	_show("warning" if warning_pending else "menu")

func _content_warning() -> void:
	_label(tr("RC_WARNING_TITLE"), Rect2(124,210,1170,74), page, 42, AMBER, "content_warning/rc_warning_title")
	_label(tr("RC_WARNING_TEXT"), Rect2(124,305,1170,230), page, 34, GREEN, "content_warning/rc_warning_text")
	_button(tr("VIS_LANGUAGE")+": "+("Українська" if is_uk else "English"), Rect2(124,560,1170,62), page, func():
		is_uk=not is_uk
		TranslationServer.set_locale("uk" if is_uk else "en")
		_show("warning"), 25, "content_warning/vis_language")
	var normal:=_button(tr("RC_WARNING_CONTINUE"), Rect2(124,650,1170,64), page, _accept_warning.bind(false), 30, "content_warning/normal")
	normal.name="WarningContinue"
	var safe:=_button(tr("RC_WARNING_SAFE"), Rect2(124,734,1170,72), page, _accept_warning.bind(true), 28, "content_warning/safe")
	safe.name="WarningSafe"
func _accept_warning(safe: bool) -> void:
	if not warning_pending: return
	warning_pending=false
	warning_acknowledged=true
	cfg.set_value("settings","warning_safe_preset",safe)
	if safe:
		clear_display=true
		reduced=true
		lamp_animation=false
		audio.set_levels(audio.sfx_level,audio.hum_level,false)
	else:
		audio.set_levels(audio.sfx_level,audio.hum_level,warning_sound)
	_apply()
	_show("startup_language" if startup_language_pending else ("name_prompt" if name_prompt_pending else "menu"))
	warning_accepted.emit()

func _has_run() -> bool:
	return sector_ready or pending_sector or (campaign.active and campaign_failed) or (board!=null and not board.finished())
func _request_profile(next_profile: int,story: bool,finite: bool) -> void:
	if not _has_run():
		_start_profile(next_profile,story,finite,true)
		return
	requested_profile=next_profile
	requested_campaign=story
	requested_finite=finite
	_show("confirm_run")
func _confirm_run() -> void:

	_label(tr("POLISH_REPLACE_TITLE"), Rect2(124,240,1170,100), page, 42, AMBER, "confirm_run/polish_replace_title")
	_label(tr("POLISH_REPLACE_BODY"), Rect2(124,365,1170,200), page, 32, GREEN, "confirm_run/polish_replace_body")
	var cancel:=_button(tr("POLISH_CANCEL"), Rect2(124,730,575,72), page, func(): _show("profiles"), 27, "confirm_run/cancel")
	cancel.name="ConfirmCancel"
	var confirm:=_button(tr("POLISH_REPLACE_CONFIRM"), Rect2(719,730,575,72), page, func(): _start_profile(requested_profile,requested_campaign,requested_finite,true), 27, "confirm_run/confirm")
	confirm.name="ConfirmAction"
func _power_off() -> void:
	if screen!="menu" or warning_pending or protocol_active: return
	_save_session()
	shutdown_requested.emit()

# Operator journal. Freeze the underlying page, including Classic's clock.
var log_focus: Control
var log_page:=0
const LOG_ITEMS:=["AID","UNDO","IMPULSE","REBOOT","STABILIZER","GUARD"]
const LOG_LABELS:={"AID":"LOG_AID","UNDO":"LOG_UNDO","STABILIZER":"MOD_STABILIZER","IMPULSE":"MOD_IMPULSE","REBOOT":"MOD_REBOOT","GUARD":"MOD_GUARD","SCAN":"VIS_ANALYZER","EYE":"MOD_THIRD_EYE","SHIELD":"VIS_SHIELD","CLEAN":"VIS_CLEANSE","SIGNAL":"RC7_RESTORE_SIGNAL","NULL":"VIS_HINT","WATCH":"VIS_JOURNAL"}
func _track_side_board(b: Board,seen: Dictionary,prefix: String):
	var previous:=badges.seen
	badges.seen=seen
	badges.track(b,prefix,false)
	badges.seen=previous
func _attach_log(trial: ChallengeUI):
	trial_seen.clear()
	var rect:=Rect2(16,611,373,78) if trial.figma_sidebar else Rect2(515,633,604,60)
	if trial.figma_sidebar:
		var health:=Hearts.new()
		health.name="EncounterHearts"
		_place(health,Rect2(47,332,310,68),trial)
		var update_hearts:=func():
			var model:=trial.model
			var plus:=int(model.extra_heart)
			health.set_health(model.board().hp+plus,model.starting_hp+plus,high_contrast)
		trial.board_refreshed.connect(update_hearts)
		update_hearts.call()
	_add_log_button(trial,rect)
	trial.clicked.connect(func():
		if trial!=active_trial: return
		var b:=trial.model.board()
		if trial.campaign_encounter:
			badges.track(b,trial.kind+str(trial.model.active_layer)+"/",screen=="campaign_boss")
		else: _track_side_board(b,trial_seen,str(trial.model.active_layer)+"/")
		_save_session())
	trial.resolved.connect(func(won: bool):
		if trial!=active_trial: return
		if not won:
			badges.award(21)
			if screen=="campaign_boss": badges.clean=false
			if not trial.campaign_encounter: return
			bag.clear()
			bonus_heart=false
			losses+=1
			_save_session()
			audio.play_event("loss")
			preload("res://scripts/ui/round_message.gd").show_on(trial.body,tr("BOSS_FAIL"),false)
			var timer:=trial.create_tween()
			timer.tween_interval(2.5)
			timer.tween_callback(func():
				if active_trial==trial: trial.restart())
		elif trial.campaign_encounter:
			if screen=="campaign_boss" and trial.model.board().hits>0: badges.clean=false
			_victory(trial._proceed))
func _add_log_button(parent: Control,rect: Rect2):
	var b:=_button(tr("LOG_NAME")+"  [TAB]",rect,parent,_toggle_log,23)
	b.name="OperatorJournal"
func _log_allowed() -> bool:
	if protocol_active or not pause_origin.is_empty() or is_instance_valid(outcome_banner): return false
	return screen in ["game","classic_play"] or (is_instance_valid(active_trial) and screen in ["challenge","campaign_boss","free_boss","rewrite_trial","campaign_archive"])
func _toggle_log():
	if is_instance_valid(log_overlay):
		_close_log()
		return
	if not _log_allowed(): return
	log_focus=get_viewport().gui_get_focus_owner()
	if is_instance_valid(log_focus): log_focus.release_focus()
	page.process_mode=Node.PROCESS_MODE_DISABLED
	audio.play_event("boss_blip",0.8)
	_render_log(0)
	if not reduced and not clear_display:
		var scan:=ColorRect.new()
		scan.color=Color(0.6,1.0,0.7,0.35)
		scan.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_place(scan,Rect2(100,72,1226,4),log_overlay)
		var tween:=scan.create_tween()
		tween.tween_property(scan,"position:y",885.0,0.28)
		tween.tween_callback(scan.queue_free)
func _close_log():
	if not is_instance_valid(log_overlay): return
	remove_child(log_overlay)
	log_overlay.queue_free()
	log_overlay=null
	page.process_mode=Node.PROCESS_MODE_INHERIT
	if is_instance_valid(log_focus) and log_focus.is_visible_in_tree(): log_focus.grab_focus()
	log_focus=null
func _rarity(id: String) -> int:
	return 2 if id=="GUARD" else 1 if id in ["REBOOT","STABILIZER"] else 0
func _log_items() -> Array:
	var items:=LOG_ITEMS.duplicate()
	if screen=="game":
		if phantom.active() or parasite.active(): items.push_front("CLEAN")
		if economy.stock>0: items.append("SCAN")
		if economy.shield_stock>0: items.append("SHIELD")
		if economy.owned.has("THIRD_EYE"): items.append("EYE")
	elif is_instance_valid(active_trial):
		var m:=active_trial.model
		if m.reworked: items.push_front("SIGNAL")
		elif m.kind=="NULL": items.push_front("NULL")
		elif m.kind=="WATCHER": items.push_front("WATCH")
	return items
func _log_quantity(id: String) -> int:
	if id in ["NULL","WATCH","SIGNAL"]:
		return int(id!="NULL" or not active_trial.model.scan_used)
	if screen in ["classic_play","challenge"]: return 0
	match id:
		"AID": return hints_left+economy.stock
		"UNDO": return rewinds_left
		"SCAN": return economy.stock
		"EYE": return int(not economy.third_used)
		"SHIELD": return economy.shield_stock
		"CLEAN": return int(not cleanse_button.disabled)
	return int(bag.get(id,0))
func _can_log_use(id: String) -> bool:
	if _log_quantity(id)<=0: return false
	if screen=="game":
		if board==null: return id=="GUARD" and not bonus_heart
		if board.finished(): return false
		match id:
			"STABILIZER": return false
			"GUARD": return not bonus_heart
			"UNDO": return not rewind_data.is_empty()
			"AID": return hint_cell<0
			"SHIELD": return not shield_button.disabled
		return true
	if not is_instance_valid(active_trial): return false
	var m:=active_trial.model
	if m.done(): return false
	match id:
		"SIGNAL": return not m.corruption.is_empty()
		"UNDO": return not m.undo_state.is_empty()
		"GUARD": return not m.extra_heart
		"STABILIZER": return not m.manual_block
		"AID","IMPULSE": return not m.board().finished() and (m.kind!="MAGNET" or m.magnet_committed) and m.kind!="NULL"
	return true
func _log_desc(id: String) -> String:
	var details:=tr(("RC7_REWARD_" if id in ["IMPULSE","GUARD","REBOOT","STABILIZER"] else "LOG_DESC_")+id)
	if id=="STABILIZER" and is_instance_valid(active_trial):
		var key: String="BLOCK_"+active_trial.kind
		if tr(key)!=key: return tr(key)
	if id=="WATCH" and is_instance_valid(active_trial):
		var m:=active_trial.model
		var was:=m.journal_open
		m.journal_open=true
		details=m.details()
		m.journal_open=was
	return details
func _render_log(offset: int,boss: int=-1):
	if is_instance_valid(log_overlay):
		remove_child(log_overlay)
		log_overlay.queue_free()
	log_page=offset
	log_overlay=ColorRect.new()
	log_overlay.name="JournalOverlay"
	log_overlay.z_index=40
	log_overlay.color=Color(0.01,0.045,0.025,0.979)
	_place(log_overlay,Rect2(Vector2.ZERO,size),self)
	_label(tr("LOG_NAME").to_upper(),Rect2(94,57,1100,80),log_overlay,48,GREEN)
	_button("×",Rect2(1220,57,95,70),log_overlay,_close_log,37)
	var current:=0
	if is_instance_valid(active_trial): current=maxi(0,Badges.BOSSES.find(active_trial.kind))
	var tools:=_button(tr("LOG_TOOLS"),Rect2(94,153,598,68),log_overlay,_render_log.bind(0),29)
	var index:=_button(tr("LOG_BOSSES"),Rect2(717,153,598,68),log_overlay,_render_log.bind(0,current),29)
	var selected:=tools if boss<0 else index
	selected.add_theme_stylebox_override("normal",_style(Color("26563f"),GREEN))
	if boss>=0:
		var id: String=Badges.BOSSES[boss]
		var emblem:=BossEmblem.new()
		emblem.boss_id=id
		emblem.reduced_motion=reduced or clear_display
		_place(emblem,Rect2(115,322,412,335),log_overlay)
		_label("%02d / 10    %s" % [boss+1,id],Rect2(587,300,710,80),log_overlay,40,AMBER)
		_label(tr("DOSSIER_"+id),Rect2(587,420,710,323),log_overlay,28,GREEN)
		_button("<",Rect2(105,769,165,66),log_overlay,_render_log.bind(0,(boss+9)%10))
		_button(">",Rect2(1143,769,165,66),log_overlay,_render_log.bind(0,(boss+1)%10))
	else:
		var items:=_log_items()
		log_detail=_label("",Rect2(278,709,867,148),log_overlay,23,GREEN)
		log_detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		if (screen=="game" and bonus_heart) or (is_instance_valid(active_trial) and active_trial.model.extra_heart): log_detail.text=tr("LOG_BONUS")
		if screen=="game" and phantom.active(): log_detail.text="PHANTOM #%d / %s = %d" % [phantom.cell+1,_rule_name(phantom.rule),phantom.value]
		if screen=="game" and not inspect_result.is_empty(): log_detail.text=inspect_result
		for i in range(offset,mini(offset+6,items.size())):
			var id: String=items[i]
			var x:=95+(i%2)*624
			var y:=256+floori(float(i-offset)/2)*140
			var usable:=_can_log_use(id)
			var item:=_button("",Rect2(x,y,598,122),log_overlay,_use_log.bind(id),23)
			item.name="Item_"+id
			item.tooltip_text=""
			var rank:=_rarity(id)
			var ink: Color=[GREEN,Color("80c9ed"),AMBER][rank] if usable else DIM
			var glyph:=Badges.icon(self,item,40+LOG_LABELS.keys().find(id),Rect2(13,13,96,96),usable)
			glyph.ink=ink
			_label(tr(LOG_LABELS[id]),Rect2(127,17,375,52),item,25,ink)
			_label("×%d" % _log_quantity(id),Rect2(496,17,99,48),item,24,ink)
			_label(tr("LOG_R"+str(rank)),Rect2(127,73,405,38),item,20,ink)
			if not usable: item.modulate.a=0.58
			var describe:=func(): log_detail.text=_log_desc(id)
			item.mouse_entered.connect(describe)
			item.focus_entered.connect(describe)
			item.gui_input.connect(func(event):
				if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT: _log_description(id))
		if offset>0: _button("<",Rect2(95,719,151,66),log_overlay,_render_log.bind(0))
		if items.size()>offset+6: _button(">",Rect2(1165,719,151,66),log_overlay,_render_log.bind(offset+6))
	_label(tr("LOG_INSTRUCTIONS"),Rect2(94,872,1220,51),log_overlay,21,DIM).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	Access.quiet_buttons(log_overlay)
	selected.grab_focus()
func _log_description(id: String):
	_render_log(log_page)
	for child in log_overlay.get_children():
		if child.name.begins_with("Item_") or (child is Button and child.text in ["<",">"]): child.hide()
	_label(tr(LOG_LABELS[id]),Rect2(158,285,1080,80),log_overlay,36,AMBER)
	_label(_log_desc(id),Rect2(158,390,1080,325),log_overlay,27,GREEN)
	log_detail.hide()
	_button(tr("VIS_BACK"),Rect2(157,760,260,63),log_overlay,_render_log.bind(log_page))
	Access.quiet_buttons(log_overlay)
func _safe_targets(b: Board) -> Array[int]:
	var result: Array[int]=[]
	for i in range(b.cells.size()):
		if b.cells[i]==Board.Cell.CLOSED and b._mask[i]==0 and i!=b.blocked_cell: result.append(i)
	result.shuffle()
	return result
func _use_log(id: String):
	if not is_instance_valid(log_overlay): return
	if not _can_log_use(id):
		log_detail.text=tr("LOG_NA")+"   /   "+_log_desc(id)
		audio.play_event("invalid")
		return
	if id=="WATCH":
		_log_description(id)
		return
	var trial:=active_trial
	var m:=trial.model if is_instance_valid(trial) else null
	if id in ["IMPULSE","AID"] and m!=null and _safe_targets(m.board()).is_empty():
		log_detail.text=tr("LOG_NA")
		return
	if id=="IMPULSE" and m==null and _safe_targets(board).is_empty():
		log_detail.text=tr("LOG_NA")
		return
	if id=="STABILIZER" and not m.block_effect():
		log_detail.text=tr("LOG_NA")
		return
	if id in ["IMPULSE","REBOOT","STABILIZER","GUARD"]: bag[id]=int(bag[id])-1
	_close_log()
	if m!=null:
		match id:
			"NULL": trial._scan()
			"SIGNAL": m.restore_signal()
			"REBOOT": trial.restart()
			"GUARD": m.extra_heart=true
			"UNDO":
				m.undo_move()
				rewinds_left-=1
			"AID":
				var picks:=_safe_targets(m.board())
				if not picks.is_empty():
					m.scan_cell=picks[0]
					if hints_left>0: hints_left-=1
					else: economy.stock-=1
			"IMPULSE": _pulse_cells(trial)
		if id not in ["UNDO","IMPULSE"]: m.undo_state.clear()
		trial.refresh()
	else:
		match id:
			"AID": _request_hint()
			"UNDO": _rewind()
			"GUARD":
				bonus_heart=true
				rewind_data.clear()
				_refresh()
			"REBOOT":
				run_hp=sector_start_hp
				var old_hints:=hints_left
				var old_undo:=rewinds_left
				var original:=first_cell
				_reset()
				hints_left=old_hints
				rewinds_left=old_undo
				_reveal(original)
			"IMPULSE": _pulse_cells(null)
			"CLEAN": _cleanse()
			"SHIELD": _arm_shield()
			"SCAN": _select_inspection("analyzer")
			"EYE": _select_inspection("third")
	_save_session()
func _pulse_cells(trial: ChallengeUI):
	var b:=trial.model.board() if trial!=null else board
	var count:=0
	for i in _safe_targets(b):
		if count>=3 or b.finished(): break
		if b.cells[i]!=Board.Cell.CLOSED: continue
		if trial!=null: trial._move(i,false,false)
		else: _reveal(i)
		count+=1
