extends Node2D
## V2.5 approved source assets, exact canvas transform and draw order from runtime.js.
const Clock = preload("res://scripts/environment/environment_clock.gd")
const ROOT := "res://assets/live_v25/"
const ROOM_COLORBLIND = preload("res://assets/shaders/room_colorblind.gdshader")
const NATIVE := Vector2(1920,1080)
const AUDIO_GAIN := 0.1
var clock := Clock.new()
var cfg: Dictionary={}
var layers: Array=[]
var textures: Dictionary={}
var player: AudioStreamPlayer
var stream: AudioStream
var ready_assets: bool=false
var drawn_level: int=0
var drawn_lamp: bool=true
var drawn_powered: bool=false
var drawn_status: String=""
var drawn_opacity: float=0.0
var drawn_angles: Array[float]=[0.0,0.0]
var scene_scale: float=1.1483253588516746
var scene_offset:=Vector2(0,-0.2870813397129268)
var seen_episode: int=0
var audio_episode: int=0
var audio_ms: float=0.0
var audio_enabled: bool=true
var sfx_level: float=1.0
var last_audio_db: float=-1000.0
var audio_gain_writes: int=0
var audio_playbacks: int=0
var minimized: bool=false
var automatic: bool=true
var lamp_enabled: bool=true
var colorblind_mode: bool=false
var colorblind_material: ShaderMaterial
func set_colorblind_mode(enabled: bool) -> void:
	if colorblind_mode==enabled: return
	colorblind_mode=enabled
	if enabled and colorblind_material==null:
		colorblind_material=ShaderMaterial.new()
		colorblind_material.shader=ROOM_COLORBLIND
	# The original environment uses one Node2D with 31 draw layers. Apply
	# once to that node, not to CRT or decorative screen-space grade.
	material=colorblind_material if enabled else null
	queue_redraw()
func setup(seed_value: int=0) -> bool:
	if ready_assets: return true
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"config.json"))
	if not raw is Dictionary: return false
	cfg=raw
	if int(cfg.get("width",0))!=1920 or int(cfg.get("height",0))!=1080 or int(cfg.get("nativeWidth",0))!=1672 or int(cfg.get("nativeHeight",0))!=941: return false
	layers=cfg["assets"]
	if layers.size()!=31 or int(cfg["backgrounds"][0])!=29 or int(cfg["backgrounds"][1])!=30: return false
	scene_scale=float(cfg["scale"])
	scene_offset=Vector2(float(cfg["offset"][0]),float(cfg["offset"][1]))
	for layer in layers:
		var file: String=layer["file"]
		var tex:=load(ROOT+"assets/"+file) as Texture2D
		if tex==null or tex.get_size()!=Vector2(float(layer["size"][0]),float(layer["size"][1])): return false
		textures[file]=tex
	stream=load(ROOT+"assets/"+str(cfg["lamp"]["audio"])) as AudioStream
	if stream==null or absf(stream.get_length()-0.5)>0.001: return false
	clock.start(seed_value)
	ready_assets=true
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	return true
func _ready() -> void:
	if not ready_assets: return
	player=AudioStreamPlayer.new()
	player.name="LampBallast"
	player.stream=stream
	player.max_polyphony=1
	add_child(player)
	set_audio_settings(sfx_level,audio_enabled)
	_sync_visual(true)
	queue_redraw()
func power_hit(local: Vector2) -> bool:
	var p: Vector2=(local-scene_offset)/scene_scale
	var center:=Vector2(float(cfg["powerHit"]["center"][0]),float(cfg["powerHit"]["center"][1]))
	var radius:=Vector2(float(cfg["powerHit"]["radius"][0]),float(cfg["powerHit"]["radius"][1]))
	return ((p-center)/radius).length_squared()<=1.0
func _draw_layer(index: int, alpha: float=1.0) -> void:
	var layer: Dictionary=layers[index]
	var pos:=Vector2(float(layer["xy"][0]),float(layer["xy"][1]))
	draw_texture(textures[layer["file"]],pos,Color(1,1,1,float(layer["opacity"])*alpha))
func _scene_transform() -> void:
	draw_set_transform(scene_offset,0.0,Vector2.ONE*scene_scale)
func _draw() -> void:
	if not ready_assets: return
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO,NATIVE),Color("090c09"))
	_scene_transform()
	_draw_layer(30 if drawn_lamp else 29)
	_draw_layer(17)
	if drawn_powered:
		for i in range(drawn_level): _draw_layer(16-i)
		_draw_layer(8)
		_draw_layer(7)
		_draw_layer(11)
	else:
		_draw_layer(11)
		_draw_layer(0)
		_draw_layer(10)
		_draw_layer(9)
	for i in range(2):
		var m: Dictionary=cfg["meters"][i]
		if not drawn_powered:
			_draw_layer(int(m["restSprite"]))
		else:
			var pivot:=Vector2(float(m["pivot"][0]),float(m["pivot"][1]))
			var origin:=Vector2(float(m["origin"][0]),float(m["origin"][1]))
			draw_set_transform(scene_offset+pivot*scene_scale,drawn_angles[i],Vector2.ONE*scene_scale)
			draw_texture(textures[layers[int(m["sprite"])]["file"]],-origin)
			_scene_transform()
	if not drawn_status.is_empty():
		var index: int=18 if drawn_status=="yellow" else (25 if drawn_status=="red" else 24)
		_draw_layer(index,drawn_opacity)
	draw_set_transform(Vector2.ZERO)
func set_audio_settings(level: float, enabled: bool) -> void:
	sfx_level=clampf(level,0.0,1.0)
	audio_enabled=enabled
	if is_instance_valid(player):
		var gain: float=AUDIO_GAIN*sfx_level if audio_enabled else 0.0
		var db: float=linear_to_db(gain) if gain>0.0 else -80.0
		if last_audio_db!=db:
			player.volume_db=db
			last_audio_db=db
			audio_gain_writes+=1
func _sync_visual(lamp: bool) -> void:
	var angles: Array[float]=[clock.meters[0].angle,clock.meters[1].angle]
	var powered: bool=clock.powered()
	var status: String=clock.status()
	var opacity: float=clock.status_opacity()
	if drawn_level==clock.level and drawn_lamp==lamp and drawn_powered==powered and drawn_status==status and absf(drawn_opacity-opacity)<0.0001 and (not powered or (absf(drawn_angles[0]-angles[0])<0.0001 and absf(drawn_angles[1]-angles[1])<0.0001)): return
	drawn_level=clock.level
	drawn_lamp=lamp
	drawn_powered=powered
	drawn_status=status
	drawn_opacity=opacity
	drawn_angles=angles
	queue_redraw()
func refresh() -> void:
	_sync_visual(clock.lamp_on() if lamp_enabled else true)
func advance_virtual(delta: float) -> void:
	# Accelerated scheduler stress is separate from real renderer/audio QA.
	clock.tick(clock.time_ms+maxf(0.0,delta)*1000.0,true)
	refresh()
func _process(delta: float) -> void:
	if not ready_assets or not automatic: return
	var hidden: bool=DisplayServer.get_name()!="headless" and get_tree().root.mode==Window.MODE_MINIMIZED
	if hidden!=minimized:
		minimized=hidden
		player.stream_paused=hidden
	if minimized: return
	clock.tick(clock.time_ms+clampf(delta,0.0,0.1)*1000.0)
	if not lamp_enabled:
		seen_episode=clock.serial
		_sync_visual(true)
		return
	if clock.episode_start>=0.0 and clock.serial!=seen_episode:
		seen_episode=clock.serial
		var offset: float=(clock.time_ms-clock.episode_start)/1000.0
		if DisplayServer.get_name()!="headless" and offset<stream.get_length():
			player.play(offset)
			audio_playbacks+=1
			audio_episode=seen_episode
			audio_ms=offset*1000.0
	var lamp: bool=clock.lamp_on()
	if audio_episode==clock.serial and audio_episode>0:
		if player.playing:
			var heard: float=(player.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())*1000.0
			audio_ms=maxf(audio_ms,clampf(heard,0.0,500.0))
			lamp=Clock.lamp_at(audio_ms)
		else:
			lamp=true
			audio_episode=0
	_sync_visual(lamp)
func set_lamp_enabled(value: bool) -> void:
	if lamp_enabled==value: return
	lamp_enabled=value
	if not value:
		if is_instance_valid(player): player.stop()
		audio_episode=0
		seen_episode=clock.serial
		_sync_visual(true)
