extends RefCounted
## Native port of the supplied V2.5 animation.js. All event times are milliseconds.
const CUE_TIMES := [0,10,130,160,240,280,450]
const CUE_ON := [true,false,true,false,true,false,true]
const POWER_OFF := "POWER_OFF"
const BOOTING := "BOOTING"
const MAIN_MENU := "MAIN_MENU"
const MATCH_ACTIVE := "MATCH_ACTIVE"
const ROUND_LOST := "ROUND_LOST"
const LEVEL_COMPLETE := "LEVEL_COMPLETE"
const POWERING_OFF := "POWERING_OFF"
const METER_MIN: float = -1.28
const METER_MAX: float = 1.28
const JITTER_MAX: float = 0.0192
const STATUS_PERIOD: float = 5000.0
class Meter:
	var angle: float = -1.28
	var velocity: float = 0.0
	var target: float = -1.28
	var base: float = 0.0
	var jitter: float = 0.0
	var next_hold: float = INF
	var next_jitter: float = INF
	var start: float = 0.0
	var end: float = 0.0
	var sweep_until: float = 0.0
	var next_sweep: float = INF
	var phase: String = "off"
var meters: Array[Meter] = [Meter.new(),Meter.new()]
var time_ms: float = 0.0
var mode: String = POWER_OFF
var mode_since: float = 0.0
var level: int = 0
var target: int = 0
var next_step: float = INF
var next_episode: float = 0.0
var episode_start: float = -1.0
var serial: int = 0
var steps: int = 0
var rng := RandomNumberGenerator.new()
var fixture_seed: int = 0
func start(seed_value: int = 0) -> void:
	rng.randomize()
	fixture_seed=seed_value
	time_ms=0.0
	mode=POWER_OFF
	mode_since=0.0
	level=0
	target=0
	next_step=INF
	episode_start=-1.0
	serial=0
	steps=0
	next_episode=_range(20000.0,30000.0)
	meters=[Meter.new(),Meter.new()]
func _random() -> float:
	if fixture_seed>0:
		fixture_seed=(fixture_seed*16807)%2147483647
		return float(fixture_seed)/2147483647.0
	return minf(rng.randf(),0.999999999)
func _range(low: float, high: float) -> float:
	return low+(high-low)*_random()
func powered() -> bool:
	return mode!=POWER_OFF and mode!=POWERING_OFF
func set_mode(value: String) -> void:
	if mode==value: return
	mode=value
	mode_since=time_ms
func start_power() -> bool:
	if mode!=POWER_OFF: return false
	set_mode(BOOTING)
	target=1+floori(_random()*5.0)
	next_step=time_ms+_range(120.0,300.0)
	for m in meters:
		m.angle=METER_MIN
		m.velocity=0.0
		m.base=_range(-0.44,0.44)
		m.jitter=0.0
		m.start=time_ms
		m.end=time_ms+_range(3800.0,5800.0)
		m.sweep_until=m.end-1300.0
		m.target=METER_MAX*_range(0.76,0.96)
		m.next_sweep=time_ms+_range(180.0,360.0)
		m.phase="startup"
		m.next_hold=INF
		m.next_jitter=INF
	return true
func begin_power_off() -> void:
	if not powered(): return
	set_mode(POWERING_OFF)
	level=0
	target=0
	next_step=INF
	for m in meters:
		m.angle=METER_MIN
		m.velocity=0.0
		m.target=METER_MIN
		m.phase="off"
		m.next_hold=INF
		m.next_jitter=INF
		m.next_sweep=INF
func finish_power_off() -> void:
	if mode==POWERING_OFF: set_mode(POWER_OFF)
func status() -> String:
	match mode:
		MATCH_ACTIVE: return "yellow"
		ROUND_LOST: return "red"
		LEVEL_COMPLETE: return "green"
	return ""
func status_opacity() -> float:
	if status().is_empty(): return 0.0
	return 0.5+0.5*cos(TAU*fposmod(time_ms-mode_since,STATUS_PERIOD)/STATUS_PERIOD)
static func lamp_at(ms: float) -> bool:
	if ms<0.0 or ms>=500.0: return true
	var on: bool=true
	for i in range(CUE_TIMES.size()):
		if ms<float(CUE_TIMES[i]): break
		on=CUE_ON[i]
	return on
func lamp_on() -> bool:
	return lamp_at(time_ms-episode_start) if episode_start>=0.0 else true
func tick(now_ms: float, accelerated: bool=false) -> void:
	if not is_finite(now_ms) or now_ms<time_ms: return
	var dt: float=(now_ms-time_ms)/1000.0
	time_ms=now_ms
	while next_episode<=time_ms:
		episode_start=next_episode
		serial+=1
		next_episode+=_range(20000.0,30000.0)
	if episode_start>=0.0 and time_ms>=episode_start+500.0: episode_start=-1.0
	if not powered(): return
	# Browser reference advances one adjacent segment per displayed frame.
	# Accelerated QA catches up scheduled steps without creating nodes or timers.
	while next_step<=time_ms:
		var at: float=next_step if accelerated else time_ms
		if level==target:
			var choice: int=floori(_random()*5.0)
			target=choice+1 if choice>=level else choice
		level+=1 if target>level else -1
		steps+=1
		next_step=at+(_range(800.0,3000.0) if level==target else _range(120.0,300.0))
		if not accelerated: break
	for m in meters:
		_tick_meter(m,dt)
func _tick_meter(m: Meter, dt: float) -> void:
	var spring: float=110.0
	var damping: float=18.0
	if time_ms<m.sweep_until:
		m.phase="startup"
		spring=190.0*0.78
		damping=16.0+8.0
		if time_ms>=m.next_sweep:
			var progress: float=clampf((time_ms-m.start)/maxf(1.0,m.sweep_until-m.start),0.0,1.0)
			var fade: float=1.0-progress
			var envelope: float=0.14+0.30*fade
			var nudge: float=(0.10+0.16*fade) if _random()<(0.28*fade+0.08) else 0.0
			var drift: float=_range(-0.06,0.06)*fade
			var kick: float=_range(-(envelope+nudge),envelope+nudge)
			m.target=clampf(m.base+drift+kick,-0.72,0.72)
			m.next_sweep=time_ms+_range(maxf(90.0,180.0*0.65),maxf(160.0,360.0*0.78))
	elif time_ms<m.end:
		m.phase="settling"
		m.target=m.base
	else:
		if m.phase!="idle":
			m.phase="idle"
			m.next_hold=time_ms+_range(2000.0,6000.0)
			m.next_jitter=time_ms+_range(120.0,300.0)
			m.jitter=0.0
		if time_ms>=m.next_hold:
			m.base=clampf(m.base+_range(-0.055,0.055),-0.44,0.44)
			m.next_hold=time_ms+_range(2000.0,6000.0)
		if time_ms>=m.next_jitter:
			m.jitter=_range(-JITTER_MAX,JITTER_MAX)
			m.next_jitter=time_ms+_range(120.0,300.0)
		m.target=m.base+m.jitter
	# Identical capped integration and 120Hz spring substeps as animation.js.
	var remaining: float=minf(dt,0.1)
	while remaining>0.00000001:
		var h: float=minf(remaining,1.0/120.0)
		m.velocity+=(spring*(m.target-m.angle)-damping*m.velocity)*h
		m.angle+=m.velocity*h
		var bounded: float=clampf(m.angle,METER_MIN,METER_MAX)
		if bounded!=m.angle: m.velocity=0.0
		m.angle=bounded
		remaining-=h
