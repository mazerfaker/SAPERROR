extends SceneTree
# Native framebuffer compared to six frames captured directly from the supplied V2.5 HTML canvas.
const Env=preload("res://scripts/environment/live_environment.gd")
const Clock=preload("res://scripts/environment/environment_clock.gd")
var failures: int=0
var checks: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("LIVE_RENDER FAIL: ",msg)
func _initialize() -> void:
	create_timer(60.0).timeout.connect(func(): printerr("LIVE_RENDER timeout"); quit(1))
	call_deferred("run")
func diff(a: Image,b: Image,area: Rect2i,step: int) -> float:
	var error: float=0.0
	var count: int=0
	for y in range(area.position.y,area.end.y,step):
		for x in range(area.position.x,area.end.x,step):
			var c: Color=a.get_pixel(x,y)
			var d: Color=b.get_pixel(x,y)
			error+=(absf(c.r-d.r)+absf(c.g-d.g)+absf(c.b-d.b))/3.0
			count+=1
	return error/float(maxi(1,count))
func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	var env:=Env.new()
	if not env.setup(12345):
		env.free()
		quit(1)
		return
	env.automatic=false
	var vp:=SubViewport.new()
	vp.size=Vector2i(1920,1080)
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	vp.transparent_bg=false
	root.add_child(vp)
	vp.add_child(env)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/logs"))
	var cases: Array=[["off","POWER_OFF",0,true,0.0,0.0,0.0],["off_lamp_dark","POWER_OFF",0,false,0.0,0.0,0.0],["active","MATCH_ACTIVE",3,true,0.0,-0.3,0.25],["lost_half","ROUND_LOST",5,false,1250.0,0.1,-0.2],["won_dark","LEVEL_COMPLETE",1,true,2500.0,0.4,-0.4],["won","LEVEL_COMPLETE",4,true,0.0,0.0,0.0]]
	for fixture in cases:
		env.clock.set_mode(str(fixture[1]))
		env.clock.level=int(fixture[2])
		env.clock.time_ms=10000.0
		env.clock.mode_since=10000.0-float(fixture[4])
		env.clock.meters[0].angle=float(fixture[5])
		env.clock.meters[1].angle=float(fixture[6])
		env._sync_visual(bool(fixture[3]))
		await process_frame
		await RenderingServer.frame_post_draw
		var actual: Image=vp.get_texture().get_image()
		var reference: Image=Image.load_from_file(Env.ROOT+"reference/"+str(fixture[0])+".png")
		if reference==null or reference.is_empty():
			check(false,"missing reference "+str(fixture[0]))
			continue
		check(actual.get_size()==Vector2i(1920,1080) and reference.get_size()==actual.get_size(),"full HD reference")
		var error: float=diff(actual,reference,Rect2i(0,0,1920,1080),6)
		check(error<0.018,"full canvas "+str(fixture[0])+" error="+str(error))
		for region in [Rect2i(35,390,180,120),Rect2i(800,750,320,85),Rect2i(1300,870,220,125),Rect2i(1540,680,105,35),Rect2i(1470,0,390,565)]:
			check(diff(actual,reference,region,2)<0.055,"device or lamp region "+str(fixture[0]))
		actual.save_png("res://build/logs/live_v25_"+str(fixture[0])+".png")
	# One real episode via scheduler. Sample actual audio playback position, not a second timer.
	env.clock.start(321)
	env.clock.next_episode=env.clock.time_ms+80.0
	env.set_audio_settings(1.0,true)
	env.automatic=true
	var played: int=0
	var start_count: int=env.audio_playbacks
	for _i in range(55):
		await create_timer(0.02).timeout
		if env.player.playing:
			played+=1
			check(env.drawn_lamp==Clock.lamp_at(env.audio_ms),"lamp follows actual audio head")
	check(played>0 and env.audio_playbacks==start_count+1,"one real ballast playback")
	check(not env.player.playing and env.drawn_lamp,"audio ends and lamp returns ON")
	check(absf(env.player.volume_db+20.0)<0.001,"ballast gain")
	print("LIVE_RENDER failures=",failures," checks=",checks," V2.5 HTML reference comparison")
	quit(0 if failures==0 else 1)
