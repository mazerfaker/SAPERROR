extends Control
const Geometry = preload("res://scripts/ui/crt_geometry.gd")
const TerminalUI = preload("res://scripts/ui/terminal_ui.gd")
const CRT = preload("res://assets/shaders/crt.gdshader")
const Grade = preload("res://assets/shaders/scene_grade.gdshader")
const Lifecycle = preload("res://scripts/ui/crt_lifecycle.gd")
const Immersion = preload("res://scripts/ui/immersion.gd")
const PowerMask = preload("res://assets/shaders/crt_power.gdshader")
const ART_PATH := "res://assets/art/terminal_original.png"
const MOUSE_CURSOR_PATH := "res://assets/ui/mouse_cursor_glitch_plus.png"
var mouse_cursor_texture: Texture2D
var mouse_cursor_installed: bool=false
const MOUSE_HOTSPOT := Vector2(12,3)
const CUSTOM_CURSOR_SHAPES := [Input.CURSOR_ARROW,Input.CURSOR_POINTING_HAND,Input.CURSOR_IBEAM,Input.CURSOR_CROSS,Input.CURSOR_HELP,Input.CURSOR_FORBIDDEN]
const LiveEnvironment = preload("res://scripts/environment/live_environment.gd")
var live: LiveEnvironment
var skip_first_launch_warning: bool=false
# Production always asks at physical power-on; headless fixtures can opt in.
var force_startup_language: bool=false
# Headless QA can bypass the physical click; every native launch starts cold.
var force_cold_start: bool=false
var cold_waiting: bool=false
# Original supplied SVG is a 54x54 canvas; the visible pixels occupy 17x29.
const START_ARROW_TEXTURE = preload("res://assets/ui/arror1.svg")
const START_ARROW_ORIGIN := Vector2(1362,763)
const START_ARROW_SIZE := Vector2(60,100)
const START_ARROW_TRAVEL: float=12.0
const START_ARROW_PERIOD: float=1.6
var start_arrow: TextureRect
var start_arrow_elapsed: float=0.0
var frame: TextureRect
var display: TextureRect
var raster: SubViewport
var crt_material: ShaderMaterial
var grade_material: ShaderMaterial
var grade_layer: ColorRect
var power_layer: ColorRect
var power_material: ShaderMaterial
var power_first_frame: bool=false
var power_dark_frames: int=0
var crt_values: Dictionary={}
var crt_parameter_writes: int=0
var ui: TerminalUI
var effects: float = 0.45
var glitches_enabled: bool = true
var signal_fault: float = 0.0
var next_glitch: float = 14.0
var visual_rng := RandomNumberGenerator.new()
var reduced_motion: bool = false
var flicker_enabled: bool = false
var glass_enabled: bool = true
var scene_effects: float = 0.0
var pointer_captured: bool = false
var fault: float = 0.0
var lifecycle := Lifecycle.new()
var outcome: float = 0.0
var outcome_sign: float = 0.0
var immersion_pulse: float=0.0
var immersion_id: String=""
func _ready() -> void:
	_install_mouse_cursor()
	# Never silently substitute the previous room or run two environments.
	var candidate := LiveEnvironment.new()
	if not candidate.setup():
		candidate.free()
		push_error("SAPERROR: approved Live Environment V2.5 assets missing or invalid")
		get_tree().quit(2)
		return
	live=candidate
	live.name="LiveEnvironmentV25"
	add_child(live)
	raster = SubViewport.new()
	raster.name = "CRTViewport"
	raster.size = Geometry.RASTER
	raster.transparent_bg = false
	raster.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	raster.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	add_child(raster)
	ui = TerminalUI.new()
	ui.require_content_warning=DisplayServer.get_name()!="headless" and not skip_first_launch_warning
	ui.require_startup_language=force_startup_language or (DisplayServer.get_name()!="headless" and not skip_first_launch_warning)
	ui.size = Vector2(Geometry.RASTER)
	raster.add_child(ui)
	display = TextureRect.new()
	display.name = "CRTDisplay"
	display.texture = raster.get_texture()
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.position = Geometry.SCREEN.position
	display.size = Geometry.SCREEN.size
	display.mouse_filter = Control.MOUSE_FILTER_STOP
	display.focus_mode = Control.FOCUS_ALL
	add_child(display)
	crt_material = ShaderMaterial.new()
	crt_material.shader = CRT
	crt_material.set_shader_parameter("contour", Geometry.mask_points())
	display.material = crt_material
	display.gui_input.connect(_crt_input)
	display.mouse_exited.connect(_mouse_exit)
	var post := ColorRect.new()
	grade_layer=post
	post.name = "GlobalPostProcessing"
	post.size = Geometry.SCREEN.size
	post.position = Geometry.SCREEN.position
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade_material = ShaderMaterial.new()
	grade_material.shader = Grade
	grade_material.set_shader_parameter("clip_to_crt",true)
	grade_material.set_shader_parameter("contour",Geometry.mask_points())
	post.material = grade_material
	add_child(post)
	# Last canvas layer, above all monitor post-processing; never affects the room.
	power_layer=ColorRect.new()
	power_layer.name="CRTPowerMask"
	power_layer.position=Geometry.SCREEN.position
	power_layer.size=Geometry.SCREEN.size
	power_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	power_material=ShaderMaterial.new()
	power_material.shader=PowerMask
	power_material.set_shader_parameter("contour",Geometry.mask_points())
	power_layer.material=power_material
	power_layer.z_index=50
	power_layer.hide()
	add_child(power_layer)
	_create_start_arrow()
	ui.connect("effects_changed", _set_effects)
	ui.connect("fault_triggered", _on_fault)
	ui.connect("fullscreen_requested", _toggle_fullscreen)
	ui.connect("resolution_requested", _apply_window_settings)
	ui.connect("shutdown_requested", _shutdown)
	ui.connect("warning_accepted", _after_warning)
	ui.startup_language_accepted.connect(_focus_operator_name, CONNECT_DEFERRED)
	ui.connect("outcome_triggered", _on_outcome)
	ui.connect("protocol_triggered", _on_protocol)
	ui.connect("immersion_triggered", _on_immersion)
	visual_rng.randomize()
	var quiet: bool=ui.clear_display or ui.warning_pending
	_set_effects(0.0 if quiet else ui.amount, ui.glass and not ui.warning_pending, ui.reduced or ui.warning_pending, ui.flicker and not quiet, 0.0 if quiet else ui.global_amount, ui.glitches and not quiet)
	if ui.cfg.has_section_key("settings","window_fullscreen"): _apply_window_settings()
	if DisplayServer.get_name()=="headless" and not force_cold_start:
		live.clock.start_power()
		_start_power_on()
	else:
		_enter_cold()
	_apply_lifecycle()
func _power_animation_allowed() -> bool:
	return DisplayServer.get_name()!="headless" or force_startup_language
func _install_mouse_cursor() -> void:
	if DisplayServer.get_name()=="headless": return
	mouse_cursor_texture=load(MOUSE_CURSOR_PATH) as Texture2D
	if mouse_cursor_texture==null: return
	for shape in CUSTOM_CURSOR_SHAPES:
		Input.set_custom_mouse_cursor(mouse_cursor_texture,shape,MOUSE_HOTSPOT)
	mouse_cursor_installed=true
func _release_mouse_cursor() -> void:
	if mouse_cursor_installed:
		for shape in CUSTOM_CURSOR_SHAPES:
			Input.set_custom_mouse_cursor(null,shape)
		mouse_cursor_installed=false
	mouse_cursor_texture=null
func _exit_tree() -> void:
	_release_mouse_cursor()
func _create_start_arrow() -> void:
	var atlas:=AtlasTexture.new()
	atlas.atlas=START_ARROW_TEXTURE
	atlas.region=Rect2(18,17,17,29)
	start_arrow=TextureRect.new()
	start_arrow.name="StartPowerArrow"
	start_arrow.texture=atlas
	start_arrow.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	start_arrow.stretch_mode=TextureRect.STRETCH_SCALE
	start_arrow.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	start_arrow.mouse_filter=Control.MOUSE_FILTER_IGNORE
	start_arrow.focus_mode=Control.FOCUS_NONE
	start_arrow.position=START_ARROW_ORIGIN
	start_arrow.size=START_ARROW_SIZE
	start_arrow.z_index=51
	start_arrow.hide()
	add_child(start_arrow)
func _update_start_arrow(delta: float) -> void:
	if not is_instance_valid(start_arrow): return
	start_arrow.visible=cold_waiting
	if not cold_waiting: return
	start_arrow_elapsed=fposmod(start_arrow_elapsed+maxf(delta,0.0),START_ARROW_PERIOD)
	# The startup cue is outside the CRT effects. Clear Display must not freeze it.
	# Keep a smaller, smooth motion in reduced-motion mode, without flashing.
	var travel: float=START_ARROW_TRAVEL*0.5 if ui.reduced else START_ARROW_TRAVEL
	var offset: float=sin(TAU*start_arrow_elapsed/START_ARROW_PERIOD)*travel
	start_arrow.position=START_ARROW_ORIGIN+Vector2(0,offset)
func _enter_cold() -> void:
	cold_waiting=true
	start_arrow_elapsed=0.0
	_update_start_arrow(0.0)
	lifecycle.phase=Lifecycle.Phase.OFF
	lifecycle.elapsed=0.0
	ui.set_process(false)
	ui.audio.fade_hum(0.0)
	ui.audio.fade_music(0.0)
	display.hide()
	grade_layer.hide()
	power_layer.hide()
	raster.render_target_update_mode=SubViewport.UPDATE_DISABLED
	live.refresh()
func _physical_power_on() -> bool:
	if not cold_waiting or not live.clock.start_power(): return false
	cold_waiting=false
	_update_start_arrow(0.0)
	lifecycle.phase=Lifecycle.Phase.READY
	lifecycle.elapsed=0.0
	ui.set_process(true)
	ui.audio.fade_hum(1.0)
	ui.audio.fade_music(1.0)
	raster.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	display.show()
	grade_layer.visible=scene_effects>0.0
	if DisplayServer.get_name()!="headless": display.grab_focus()
	ui.audio.play_event("power_on")
	_start_power_on()
	live.refresh()
	return true
func _start_power_on() -> void:
	if cold_waiting:
		_physical_power_on()
		return
	ui.badges.award(0)
	# First-launch safety notice stays ahead of animated CRT effects.
	# BIOS covers the prepared language page until its natural completion.
	if ui.warning_pending or not _power_animation_allowed():
		lifecycle.skip_boot()
		if not ui.warning_pending: live.clock.set_mode("MAIN_MENU")
	else:
		live.clock.set_mode("BOOTING")
		lifecycle.begin_boot()
		power_first_frame=true
		power_dark_frames=0
		# BIOS is the only visible source from the first illuminated line onward.
		ui.begin_boot()
	_apply_lifecycle()
	_focus_operator_name.call_deferred()
func _focus_operator_name() -> void:
	if ui.screen != "name_prompt" or not is_instance_valid(ui.name_entry): return
	ui.name_entry.grab_focus()
	ui.name_entry.edit()
func _after_warning() -> void:
	if not _power_animation_allowed(): return
	_start_power_on()
func _set_effects(amount: float, glass: bool, reduced: bool, flicker: bool, global_amount: float, glitches: bool = true) -> void:
	effects = amount
	glass_enabled = glass
	reduced_motion = reduced
	flicker_enabled = flicker
	glitches_enabled = glitches
	_set_crt("colorblind_mode",1.0 if ui.colorblind_mode else 0.0)
	if is_instance_valid(live): live.set_colorblind_mode(ui.colorblind_mode)
	if reduced_motion or not glitches_enabled or effects<=0.0:
		immersion_pulse=0.0
		_set_crt("immersion_pulse",0.0)
	crt_material.set_shader_parameter("bulge",Geometry.FIXED_BULGE)
	scene_effects = global_amount
	# At zero strength, grade returns the original screen unchanged.
	# Hide the pass to avoid an unnecessary screen-texture copy.
	if is_instance_valid(grade_layer): grade_layer.visible=not cold_waiting and scene_effects>0.0
	crt_material.set_shader_parameter("glass",1.0 if glass_enabled else 0.0)
	crt_material.set_shader_parameter("strength",effects)
	crt_material.set_shader_parameter("motion",0.0 if reduced_motion else 1.0)
	crt_material.set_shader_parameter("flicker",1.0 if flicker_enabled and not reduced_motion else 0.0)
	grade_material.set_shader_parameter("strength",scene_effects)
	grade_material.set_shader_parameter("motion",0.0 if reduced_motion else 1.0)
func _on_immersion(id: String) -> void:
	if not lifecycle.accepts_input() or reduced_motion or not glitches_enabled or effects<=0.0 or ui.warning_pending or ui.high_contrast: return
	if not Immersion.IDS.has(id): return
	immersion_id=id
	immersion_pulse=0.72
	crt_material.set_shader_parameter("immersion_tint",Immersion.tint(id))
	_set_crt("immersion_mode",Immersion.mode(id))
	_set_crt("immersion_pulse",immersion_pulse)
func _on_protocol() -> void:
	if glitches_enabled and not reduced_motion and effects > 0.0: signal_fault = 1.0
func _on_fault() -> void:
	fault = 1.0
func _on_outcome(won: bool) -> void:
	if is_instance_valid(live) and not cold_waiting and lifecycle.accepts_input() and not ui.warning_pending:
		live.clock.set_mode("LEVEL_COMPLETE" if won else "ROUND_LOST")
	outcome = 1.0
	outcome_sign = 1.0 if won else -1.0
func _apply_lifecycle() -> void:
	# The fixed-size raster is never transformed by power transitions.
	# Only the separate foreground mask reveals or covers the image from its center.
	_set_crt("power",1.0)
	_set_crt("beam",1.0)
	var active: bool=lifecycle.phase!=Lifecycle.Phase.READY
	var aperture: float=lifecycle.beam() if active else 1.0
	if not is_instance_valid(power_layer): return
	if cold_waiting:
		power_layer.hide()
		return
	power_layer.visible=active
	if not active: return
	var level: float=lifecycle.power()
	var gentle: bool=ui.reduced or ui.clear_display
	power_material.set_shader_parameter("screen_power",level)
	power_material.set_shader_parameter("screen_beam",aperture)
	power_material.set_shader_parameter("line_strength",lifecycle.line_strength()*(0.30 if gentle else 0.75))
func _finish_boot() -> void:
	if cold_waiting: _physical_power_on()
	if ui.warning_pending: return
	lifecycle.skip_boot()
	live.clock.set_mode("MAIN_MENU")
	power_first_frame=false
	ui.audio.stop_event("boot")
	ui.end_boot()
	_apply_lifecycle()
func _shutdown() -> void:
	if not lifecycle.accepts_input(): return
	pointer_captured = false
	live.clock.begin_power_off()
	live.refresh()
	if not _power_animation_allowed():
		get_tree().quit()
		return
	lifecycle.begin_shutdown()
	power_first_frame=true
	power_dark_frames=0
	_apply_lifecycle()
	ui.audio.play_event("shutdown")
func _process(delta: float) -> void:
	if crt_material == null: return
	if is_instance_valid(live):
		# The room lamp is independent of terminal power; retain the user's safety/mute settings.
		live.set_lamp_enabled(ui.lamp_animation)
		live.set_audio_settings(ui.audio.effective_sfx(),ui.audio.enabled)
	_update_start_arrow(delta)
	if cold_waiting: return
	var previous: int = lifecycle.phase
	# Do not let a long loading/render stall skip the entire visible transition.
	if power_first_frame:
		power_first_frame=false
	elif lifecycle.phase in [Lifecycle.Phase.BOOT,Lifecycle.Phase.SHUTDOWN]:
		lifecycle.advance(minf(delta,0.05))
	else:
		lifecycle.advance(delta)
	if lifecycle.phase == Lifecycle.Phase.BOOT:
		if lifecycle.bios_started() and not ui.boot_log.visible: ui.audio.play_event("boot")
		ui.update_boot(lifecycle.bios_progress(),lifecycle.bios_started())
	elif previous == Lifecycle.Phase.BOOT:
		ui.end_boot()
		live.clock.set_mode("MAIN_MENU")
	if lifecycle.phase == Lifecycle.Phase.SHUTDOWN:
		ui.audio.fade_hum(1.0-lifecycle.progress())
		ui.audio.fade_music(1.0-lifecycle.progress())
		# Fade only the tail of the physical shutdown; never extend its animation for SFX.
		ui.audio.fade_event("shutdown",clampf((Lifecycle.SHUTDOWN_TIME-lifecycle.elapsed)/0.15,0.0,1.0))
	elif lifecycle.phase == Lifecycle.Phase.OFF:
		live.clock.finish_power_off()
		# Present at least two black frames before destroying the window.
		power_dark_frames+=1
		ui.audio.fade_hum(0.0)
		ui.audio.fade_music(0.0)
		ui.audio.stop_event("shutdown")
		if power_dark_frames>=3:
			_release_mouse_cursor()
			get_tree().quit()
	if lifecycle.accepts_input() and not ui.warning_pending:
		var status: String=ui.live_environment_status()
		if not status.is_empty(): live.clock.set_mode(status)
	_apply_lifecycle()
	fault = move_toward(fault,0.0,delta*1.7)
	if glitches_enabled and not reduced_motion and effects > 0.0 and lifecycle.accepts_input():
		next_glitch -= delta
		if next_glitch <= 0.0:
			signal_fault = maxf(signal_fault,visual_rng.randf_range(0.30,0.65))
			next_glitch = visual_rng.randf_range(12.0,28.0)
	else: signal_fault = 0.0
	signal_fault = move_toward(signal_fault,0.0,delta*5.0)
	_set_crt("signal_fault",signal_fault)
	immersion_pulse=move_toward(immersion_pulse,0.0,delta*1.4) if lifecycle.accepts_input() and not reduced_motion and glitches_enabled and effects>0.0 and not ui.high_contrast else 0.0
	_set_crt("immersion_pulse",immersion_pulse)
	_set_crt("scan_wave",ui.protocol_scan if not reduced_motion else -1.0)
	outcome = move_toward(outcome,0.0,delta*0.85)
	_set_crt("fault",fault if not reduced_motion else 0.0)
	_set_crt("outcome",outcome*outcome_sign if not reduced_motion else 0.0)
func _apply_window_settings() -> void:
	if DisplayServer.get_name()=="headless" or get_viewport()!=get_tree().root: return
	if ui.window_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var usable: Rect2i=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var target: Vector2i=ui.fit_window_resolution(ui.window_resolution,ui.available_window_size())
		DisplayServer.window_set_size(target)
		DisplayServer.window_set_position(usable.position+Vector2i(Vector2(usable.size-target)*0.5))
func _toggle_fullscreen() -> void:
	ui.window_fullscreen=not ui.window_fullscreen
	_apply_window_settings()
	ui._save_session()
# Capture secret physical keys at the root input stage, before GUI focus
# or the manually forwarded SubViewport can consume them. Feed exactly once.
func _input(event: InputEvent) -> void:
	if is_instance_valid(ui): ui.badges.idle=0.0
	if not is_instance_valid(ui) or not is_instance_valid(live): return
	if cold_waiting:
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			var local: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
			if live.power_hit(local): _physical_power_on()
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey: return
	if not lifecycle.accepts_input():
		ui.protocol.reset_input()
		if lifecycle.phase==Lifecycle.Phase.BOOT and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]: _finish_boot()
		get_viewport().set_input_as_handled()
		return
	if ui.protocol_input(event):
		get_viewport().set_input_as_handled()
		return
	# ESC is a window-level shortcut: focus on the CRT or its child controls
	# must never be a prerequisite. Consume releases and auto-repeat as well.
	if event.keycode==KEY_ESCAPE or event.physical_keycode==KEY_ESCAPE:
		if event.pressed and not event.echo: ui.back_shortcut()
		get_viewport().set_input_as_handled()
		return
	# The nested LineEdit can own focus even when the outer CRT has lost it.
	if ui.screen == "name_prompt" and is_instance_valid(ui.name_entry) and event.keycode != KEY_F11:
		if raster.gui_get_focus_owner() == null:
			_focus_operator_name()
		raster.push_input(event.duplicate(), true)
		get_viewport().set_input_as_handled()
		return
	if not is_instance_valid(display) or not display.has_focus(): return
	if event.pressed and not event.echo:
		if event.keycode==KEY_F11:
			_toggle_fullscreen()
			if ui.screen in ["settings","resolution"]: ui._show(ui.screen)
			get_viewport().set_input_as_handled()
			return
	raster.push_input(event.duplicate(),true)
	get_viewport().set_input_as_handled()
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# Alt+F4/native close bypasses the in-game power button.
		if is_instance_valid(ui) and is_instance_valid(ui.audio): ui._save_session()
		_release_mouse_cursor()
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and is_instance_valid(ui):
		ui.unlock_prefix=""
		ui.protocol.reset_input()
func _crt_input(event: InputEvent) -> void:
	if not lifecycle.accepts_input():
		if lifecycle.phase == Lifecycle.Phase.BOOT and event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]: _finish_boot()
		display.accept_event()
		return
	if ui.protocol_active:
		display.accept_event()
		return
	if event is InputEventMouse:
		var m: InputEventMouse = event.duplicate() as InputEventMouse
		var captured_before: bool = pointer_captured
		var inside: bool = Geometry2D.is_point_in_polygon(m.position / Geometry.SCREEN.size, Geometry.mask_points())
		if event is InputEventMouseButton and event.button_index <= MOUSE_BUTTON_MIDDLE:
			if event.pressed:
				if not inside: return
				display.grab_focus()
				pointer_captured = true
			else:
				if not inside and not pointer_captured: return
				pointer_captured = false
		if not inside and not pointer_captured and not captured_before:
			_mouse_exit()
			return
		var previous: Vector2 = m.position
		if m is InputEventMouseMotion: previous -= m.relative
		m.position = Geometry.to_raster(m.position)
		m.global_position = m.position
		if m is InputEventMouseMotion:
			m.relative = m.position - Geometry.to_raster(previous)
		raster.push_input(m,true)
		display.accept_event()
	elif event is InputEventKey:
		raster.push_input(event.duplicate(),true)
		display.accept_event()
func _mouse_exit() -> void:
	if raster == null: return
	var m := InputEventMouseMotion.new()
	m.position = Vector2(-100,-100)
	m.global_position = m.position
	raster.push_input(m,true)

func _set_crt(key: String,value: float) -> void:
	if crt_values.has(key) and crt_values[key]==value: return
	crt_values[key]=value
	crt_material.set_shader_parameter(key,value)
	crt_parameter_writes+=1
