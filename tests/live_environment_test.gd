extends SceneTree
const Clock=preload("res://scripts/environment/environment_clock.gd")
const Env=preload("res://scripts/environment/live_environment.gd")
const Geometry=preload("res://scripts/ui/crt_geometry.gd")
const Scene=preload("res://scenes/game/gameplay.tscn")
var checks: int=0
var failures: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		if failures<=30: printerr("LIVE_V25 FAIL: ",msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var clock:=Clock.new()
	clock.start(12345)
	check(clock.mode==Clock.POWER_OFF and clock.level==0 and clock.status_opacity()==0.0,"initial power off")
	# Fixtures sampled from supplied animation.js at 60Hz, same Park-Miller random generator.
	var samples: Array=[[1,0,-1.2149444379202736,-1.2095595314189356,"startup","startup",20966.16528507609],[60,4,-0.24237654084994115,0.3965352722561429,"startup","startup",20966.16528507609],[120,5,-0.34866271353252415,0.16205664063248337,"startup","startup",20966.16528507609],[240,3,-0.4084267563752902,0.13666396189492294,"idle","startup",20966.16528507609],[360,3,-0.418179631119374,0.06606686683564574,"idle","idle",20966.16528507609],[600,5,-0.38711096374405596,0.04303005179994816,"idle","idle",20966.16528507609],[1200,5,-0.3718722778942198,-0.035785633197996,"idle","idle",20966.16528507609],[1800,3,-0.3437465745397332,0.1141351419066365,"idle","idle",42606.74827853532]]
	check(clock.start_power() and not clock.start_power(),"one physical startup")
	var index: int=0
	for i in range(1,1801):
		clock.tick(float(i)*1000.0/60.0)
		if index<samples.size() and i==int(samples[index][0]):
			var s: Array=samples[index]
			check(clock.level==int(s[1]) and absf(clock.meters[0].angle-float(s[2]))<0.0001 and absf(clock.meters[1].angle-float(s[3]))<0.0001 and clock.meters[0].phase==s[4] and clock.meters[1].phase==s[5] and absf(clock.next_episode-float(s[6]))<0.01,"HTML fixture "+str(i))
			index+=1
	check(index==samples.size(),"all HTML fixtures")
	for i in range(Clock.CUE_TIMES.size()):
		var cue: float=float(Clock.CUE_TIMES[i])
		check(Clock.lamp_at(cue)==Clock.CUE_ON[i],"exact lamp cue "+str(cue))
		check(Clock.lamp_at(cue-0.001)==(true if i==0 else Clock.CUE_ON[i-1]),"before cue")
	for status in ["MATCH_ACTIVE","ROUND_LOST","LEVEL_COMPLETE"]:
		clock.set_mode(status)
		var start: float=clock.time_ms
		for fraction in [0.0,0.25,0.5,0.75,1.0,2.0]:
			clock.tick(start+fraction*5000.0)
			check(absf(clock.status_opacity()-(0.5+0.5*cos(TAU*fraction)))<0.00001,"5s status pulse "+status)
		var origin: float=clock.mode_since
		clock.set_mode(status)
		check(clock.mode_since==origin,"status not reset by repeated state")
	clock.set_mode("MAIN_MENU")
	check(clock.status().is_empty() and clock.status_opacity()==0.0,"menu lamps off")
	var scheduled: float=clock.next_episode
	clock.begin_power_off()
	check(not clock.powered() and clock.level==0 and clock.status().is_empty(),"shutdown physical equipment dark")
	clock.finish_power_off()
	clock.tick(scheduled+100.0)
	check(clock.episode_start==scheduled and not clock.lamp_on(),"lamp independent while powered off")
	var env:=Env.new()
	if not env.setup(54321):
		printerr("LIVE_V25 missing exact resources")
		env.free()
		quit(1)
		return
	env.automatic=false
	root.add_child(env)
	check(env.textures.size()==31 and env.get_child_count()==1,"all textures preloaded and one player")
	var tex: Dictionary=env.textures.duplicate()
	var player_id: int=env.player.get_instance_id()
	var center: Vector2=Vector2(1216,801)*Geometry.SCENE_SCALE+Geometry.SCENE_OFFSET
	check(env.power_hit(center) and not env.power_hit(center+Vector2(40,40)*Geometry.SCENE_SCALE),"exact ellipse hit")
	check(not env.drawn_powered and env.drawn_level==0,"cold renderer")
	env.clock.start_power()
	env.clock.set_mode("MATCH_ACTIVE")
	var previous_steps: int=0
	var dark: int=0
	var min_level: int=5
	var max_level: int=0
	for _i in range(51840):
		env.advance_virtual(100.0/60.0)
		var c=env.clock
		min_level=mini(min_level,c.level)
		max_level=maxi(max_level,c.level)
		if not env.drawn_lamp: dark+=1
		check(c.level>=0 and c.level<=5 and c.next_step>c.time_ms and c.next_episode>c.time_ms,"valid scheduler")
		check(c.meters[0].angle>=-1.28 and c.meters[0].angle<=1.28 and c.meters[1].angle>=-1.28 and c.meters[1].angle<=1.28 and absf(c.meters[0].jitter)<=0.0192 and absf(c.meters[1].jitter)<=0.0192,"bounded independent meters")
		check(c.steps>=previous_steps and env.drawn_level==c.level,"visual state")
		previous_steps=c.steps
	check(absf(env.clock.time_ms-86400000.0)<0.1 and env.clock.serial>=2880 and env.clock.serial<=4320,"24h virtual 100x")
	check(min_level==0 and max_level==5 and dark>0 and env.clock.steps>0,"full range of device and lamp activity")
	check(env.clock.meters[0].phase=="idle" and env.clock.meters[1].phase=="idle","meter stabilization remains active")
	check(env.textures==tex and env.player.get_instance_id()==player_id and env.get_child_count()==1,"no accumulating players or textures")
	env.set_audio_settings(1.0,true)
	check(absf(env.player.volume_db+20.0)<0.001,"nominal -20dB")
	env.set_audio_settings(0.5,true)
	check(absf(env.player.volume_db-linear_to_db(0.05))<0.001,"existing mixer level")
	env.set_audio_settings(1.0,false)
	check(env.player.volume_db<=-80.0,"mute respected")
	env.set_lamp_enabled(false)
	for _i in range(600): env.advance_virtual(0.1)
	check(env.drawn_lamp,"lamp accessibility switch")
	env.queue_free()
	var game=Scene.instantiate()
	game.force_cold_start=true
	game.skip_first_launch_warning=true
	root.add_child(game)
	game.set_process(false)
	check(game.cold_waiting and game.live.clock.mode=="POWER_OFF" and not game.display.visible and not game.power_layer.visible,"cold game no menu or BIOS")
	check(game._physical_power_on() and not game._physical_power_on(),"single physical power event")
	check(game.display.visible and game.lifecycle.accepts_input(),"headless QA ready after explicit power")
	check(game.frame==null and game.display.position.distance_to(Geometry.SCREEN.position)<0.01 and game.display.size.distance_to(Geometry.SCREEN.size)<0.01,"exact CRT, no duplicate background")
	var ui=game.ui
	ui._show("classic")
	game._process(0.016)
	check(game.live.clock.mode=="MAIN_MENU","classic setup has no active status")
	ui._show("classic_play")
	game._process(0.016)
	check(game.live.clock.mode=="MATCH_ACTIVE","classic field yellow")
	ui.classic.start(0,1701)
	ui.classic.act(0)
	if ui.classic.board!=null:
		var b=ui.classic.board
		for i in range(b.cells.size()):
			if b._mask[i]==1:
				ui.classic.act(i)
				break
		game._process(0.016)
		check(b.finished() and not b.won() and game.live.clock.mode=="ROUND_LOST","actual classic loss red")
	ui.classic.start(0,1702)
	game._process(0.016)
	check(game.live.clock.mode=="MATCH_ACTIVE","next match resets loss")
	ui.classic.act(0)
	if ui.classic.board!=null:
		var b=ui.classic.board
		for i in range(b.cells.size()):
			if b._mask[i]==0 and not b.finished(): ui.classic.act(i)
		game._process(0.016)
		check(b.won() and game.live.clock.mode=="LEVEL_COMPLETE","actual classic victory green")
	ui._show("menu")
	game._process(0.016)
	check(game.live.clock.mode=="MAIN_MENU" and game.live.clock.status().is_empty(),"menu clears outcomes")
	ui._start_profile(1)
	game._process(0.016)
	check(game.live.clock.mode=="MATCH_ACTIVE","endless field active")
	ui._show("menu")
	ui._start_challenge("WATCHER")
	game._process(0.016)
	check(game.live.clock.mode=="MATCH_ACTIVE","real lab trial active")
	ui._show("menu")
	ui._start_profile(1,true,false,true)
	game._process(0.016)
	ui._show("game")
	game._process(0.016)
	check(game.live.clock.mode=="MATCH_ACTIVE","campaign field active")
	ui._show("menu")
	ui._start_profile(1,false,true,true)
	game._process(0.016)
	check(game.live.clock.mode=="MATCH_ACTIVE","free run field active")
	game.queue_free()
	print("LIVE_QA checks=",checks," failures=",failures," assets=true stress_hours=24 speed=100 V2.5")
	quit(0 if failures==0 else 1)
