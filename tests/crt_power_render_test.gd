extends SceneTree
const Scene=preload("res://scenes/game/gameplay.tscn")
const Geometry=preload("res://scripts/ui/crt_geometry.gd")
const Life=preload("res://scripts/ui/crt_lifecycle.gd")
var failures: int=0
func check(ok: bool,msg: String) -> void:
	if not ok:
		failures+=1
		printerr("CRT_POWER FAIL: ",msg)
func _initialize() -> void:
	create_timer(45.0).timeout.connect(func(): quit(1))
	call_deferred("run")
func capture(v: SubViewport, name: String) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image=v.get_texture().get_image()
	img.save_png("res://build/logs/crt_"+name+".png")
	return img
func mean(img: Image, area: Rect2i) -> float:
	var total: float=0.0
	var n: int=0
	for y in range(area.position.y,area.end.y,3):
		for x in range(area.position.x,area.end.x,3):
			var c: Color=img.get_pixel(x,y)
			total+=(c.r+c.g+c.b)/3.0
			n+=1
	return total/float(maxi(n,1))
# Compare a visible patch at identical screen coordinates before and during shutdown.
# A stretched raster changes the pixels even where the aperture is fully open.
func mean_difference(a: Image,b: Image,area: Rect2i) -> float:
	var total: float=0.0
	var count: int=0
	for y in range(area.position.y,area.end.y,2):
		for x in range(area.position.x,area.end.x,2):
			var c: Color=a.get_pixel(x,y)
			var d: Color=b.get_pixel(x,y)
			total+=(absf(c.r-d.r)+absf(c.g-d.g)+absf(c.b-d.b))/3.0
			count+=1
	return total/float(maxi(count,1))
# Read the real native viewport while the ordinary process callback advances the cursor.
# No direct visibility toggling or fake rendered frames.
func check_cursor(game, mode: String) -> void:
	var ui=game.ui
	ui.reduced=mode=="reduced"
	ui.clear_display=mode=="clear"
	ui._show("menu")
	ui.set_process(true)
	var region:=Rect2i(ui.header_cursor.get_global_rect())
	var brightest: float=-1.0
	var darkest: float=2.0
	var bright: Image
	var dark: Image
	for i in range(16):
		await create_timer(0.08).timeout
		await RenderingServer.frame_post_draw
		var img: Image=game.raster.get_texture().get_image()
		var light: float=mean(img,region)
		if light>brightest:
			brightest=light
			bright=img
		if light<darkest:
			darkest=light
			dark=img
	check(brightest-darkest>0.018,"native cursor visible/hidden contrast "+mode)
	if bright!=null and dark!=null:
		bright.save_png("res://build/logs/cursor_"+mode+"_on.png")
		dark.save_png("res://build/logs/cursor_"+mode+"_off.png")
		var title_area:=Rect2i(88,52,mini(200,region.position.x-88),92)
		check(absf(mean(bright,title_area)-mean(dark,title_area))<0.008,"title stable "+mode)
	ui.reduced=false
	ui.clear_display=false
func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/logs"))
	var vp:=SubViewport.new()
	vp.size=Vector2i(1920,1080)
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var game=Scene.instantiate()
	game.skip_first_launch_warning=true
	vp.add_child(game)
	game.set_process(false)
	game.ui.reduced=false
	game.ui.clear_display=false
	game.ui.warning_pending=false
	game.ui.session_path="user://crt_power_test_%d.cfg" % OS.get_process_id()
	check(game.cold_waiting and not game.display.visible and not game.power_layer.visible and game.live.clock.mode=="POWER_OFF","native cold terminal hides UI before physical power")
	check(FileAccess.get_sha256("res://assets/ui/arror1.svg")=="5520ab834f3a61e2245af875ff60f028e35ae0d2802198ac8b31ec0b4293bfcf","exact supplied arrow SVG")
	var arrow: TextureRect=game.start_arrow
	check(is_instance_valid(arrow) and arrow.visible and arrow.mouse_filter==Control.MOUSE_FILTER_IGNORE,"startup arrow visible and noninteractive")
	if is_instance_valid(arrow):
		check(arrow.size==Vector2(60,100) and arrow.position==Vector2(1362,763),"arrow matches reference bounds")
		game._process(0.4)
		check(arrow.position.is_equal_approx(Vector2(1362,775)),"arrow lower endpoint")
		await capture(vp,"cold_arrow_low")
		game._process(0.8)
		check(arrow.position.is_equal_approx(Vector2(1362,751)),"arrow upper endpoint")
		await capture(vp,"cold_arrow_high")
		# Real frame processing, including persisted accessibility preferences.
		# Sample the ordinary _process path, not manually advanced endpoints.
		for mode in ["normal","clear","reduced","both"]:
			game.ui.reduced=mode in ["reduced","both"]
			game.ui.clear_display=mode in ["clear","both"]
			game.start_arrow_elapsed=0.0
			game._update_start_arrow(0.0)
			var low: float=arrow.position.y
			var high: float=low
			game.set_process(true)
			var until: int=Time.get_ticks_msec()+2200
			while Time.get_ticks_msec()<until:
				await process_frame
				low=minf(low,arrow.position.y)
				high=maxf(high,arrow.position.y)
				if high-low>(8.0 if game.ui.reduced else 16.0): break
			game.set_process(false)
			check(arrow.visible and high-low>(8.0 if game.ui.reduced else 16.0),"real startup arrow motion "+mode)
			check(is_equal_approx(arrow.position.x,1362.0) and arrow.size==Vector2(60,100),"arrow retains position and size "+mode)
			await capture(vp,"cold_arrow_"+mode+"_live")
		game.ui.reduced=false
		game.ui.clear_display=false
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=Vector2(100,100)
	game._input(click)
	check(game.cold_waiting and game.start_arrow.visible,"outside click does not power on or hide arrow")
	click.position=Vector2(1216,801)*Geometry.SCENE_SCALE+Geometry.SCENE_OFFSET
	game._input(click)
	check(not game.cold_waiting and game.lifecycle.phase==Life.Phase.BOOT and game.live.clock.mode=="BOOTING","physical power hit starts actual BIOS")
	check(not game.start_arrow.visible,"arrow disappears immediately on power on")
	var meter_start: float=game.live.clock.meters[0].start
	game._input(click)
	check(game.live.clock.meters[0].start==meter_start and game.lifecycle.phase==Life.Phase.BOOT,"second click cannot restart boot")
	game._finish_boot()
	game._set_effects(0.0,true,false,false,0.0,false)
	for mode in ["normal","reduced","clear"]:
		await check_cursor(game,mode)
	game.ui._start_challenge("WATCHER")
	var emblem_slot: Control=game.ui.header_emblem_slot
	check(is_instance_valid(emblem_slot),"boss header slot exists")
	if is_instance_valid(emblem_slot):
		check(emblem_slot.get_rect()==Rect2(1236,44,110,88),"challenge emblem uses current right header slot")
		check(emblem_slot.get_child_count()==1,"real boss emblem mounted in header")
		if emblem_slot.get_child_count()==1:
			var emblem: Control=emblem_slot.get_child(0) as Control
			check(is_instance_valid(emblem) and emblem.get_rect()==Rect2(Vector2.ZERO,emblem_slot.size),"boss emblem fills its assigned slot without overflow")
	await capture(vp,"boss_header")
	game.ui._show("menu")
	# Use the real menu and actual top-level composition, not an isolated shader fixture.
	var ready: Image=await capture(vp,"ready")
	game._start_power_on()
	var dark: Image=await capture(vp,"boot_dark")
	check(game.lifecycle.phase==Life.Phase.BOOT and game.power_layer.visible,"real boot layer")
	var screen:=Rect2i(590,180,710,465)
	check(mean(dark,screen)<0.012 and mean(ready,screen)>mean(dark,screen)+0.012,"dark boot differs from visible menu")
	# First line and blank partial-height screen, with top/bottom still black.
	while game.lifecycle.elapsed<Life.BOOT_LINE_TIME*0.9: game._process(0.025)
	var line: Image=await capture(vp,"boot_line")
	var center:=Rect2i(640,410,620,6)
	check(mean(line,center)>mean(dark,center)+0.015,"visible central phosphor line")
	check(is_instance_valid(game.ui.boot_overlay) and not game.ui.page.visible and game.ui.boot_log.text.is_empty() and not game.ui.boot_log.visible and game.ui.boot_overlay.get_child_count()==1,"no DOS text on first line")
	while game.lifecycle.elapsed<Life.BOOT_OPEN_TIME*0.55: game._process(0.025)
	var warm: Image=await capture(vp,"boot_warm")
	var top:=Rect2i(640,180,620,55)
	var bottom:=Rect2i(640,590,620,55)
	var middle:=Rect2i(640,350,620,120)
	check(mean(warm,middle)>mean(dark,middle)+0.012,"center illuminates while opening")
	check(mean(warm,top)<0.012 and mean(warm,bottom)<0.012,"unopened top and bottom stay black")
	check(not game.ui.boot_log.visible and game.ui.boot_log.text.is_empty(),"partial aperture has no text")
	while not game.lifecycle.bios_started(): game._process(0.05)
	await capture(vp,"bios_caret")
	check(game.lifecycle.beam()==1.0 and game.ui.boot_log.visible and game.ui.boot_log.text=="|" and not game.ui.page.visible,"first fully open frame contains only caret")
	while game.lifecycle.elapsed<Life.BOOT_OPEN_TIME+Life.BIOS_TIME*0.5: game._process(0.05)
	await capture(vp,"bios_typing")
	check(game.ui.boot_log.text.begins_with("IDE/ATAPI CD-ROM Device Driver") and game.ui.boot_log.text.ends_with("|") and not game.ui.page.visible,"DOS transcript types only after full aperture")
	while game.lifecycle.elapsed<Life.BOOT_OPEN_TIME+Life.BIOS_TIME+0.08: game._process(0.05)
	await capture(vp,"bios_complete")
	check(game.ui.boot_log.text==game.ui.DOS_BOOT_TRANSCRIPT and game.ui.boot_log.text.ends_with("C:\\>_") and not game.ui.page.visible,"hold complete DOS prompt before menu")
	while game.lifecycle.phase==Life.Phase.BOOT: game._process(0.05)
	check(game.ui.boot_overlay==null and game.ui.page.visible and game.lifecycle.accepts_input(),"automatic BIOS to menu transition")
	await capture(vp,"menu_after_bios")
	game.ui._show("menu")
	var power:=game.ui.page.find_child("PowerOff",true,false) as Button
	check(is_instance_valid(power),"real power button")
	if is_instance_valid(power): power.pressed.emit()
	check(game.lifecycle.phase==Life.Phase.SHUTDOWN,"actual button starts shutdown")
	check(game.ui.audio.last_event=="shutdown","shutdown sound requested")
	var shutdown_start: Image=await capture(vp,"shutdown_start")
	while game.lifecycle.elapsed<Life.SHUTDOWN_CLOSE_TIME*0.5: game._process(0.025)
	var fading: Image=await capture(vp,"shutdown")
	check(mean(fading,top)<0.012 and mean(fading,bottom)<0.012,"shutdown collapses from both edges")
	check(mean(fading,middle)>0.012 and game.lifecycle.power()==1.0,"middle remains illuminated without full-screen fade")
	var visible_patch:=Rect2i(640,350,620,45)
	check(mean(shutdown_start,visible_patch)>0.012,"comparison patch contains visible menu")
	check(mean_difference(shutdown_start,fading,visible_patch)<0.008,"visible menu pixels remain fixed during mask closure")
	while game.lifecycle.elapsed<Life.SHUTDOWN_CLOSE_TIME+0.03: game._process(0.05)
	var close_line: Image=await capture(vp,"shutdown_line")
	check(mean(close_line,center)>0.015 and mean(close_line,top)<0.012,"central line before power off")
	while game.lifecycle.phase==Life.Phase.SHUTDOWN: game._process(0.05)
	check(not game.ui.audio.is_event_playing("shutdown"),"shutdown sound stops at CRT off without waiting for full recording")
	var off: Image=await capture(vp,"off")
	check(mean(off,screen)<0.012,"actual final black frame")
	var outside:=Rect2i(20,30,150,150)
	check(absf(mean(off,outside)-mean(ready,outside))<0.05,"room not darkened")
	print("CRT_POWER_QA failures=",failures)
	game.queue_free()
	quit(0 if failures==0 else 1)
