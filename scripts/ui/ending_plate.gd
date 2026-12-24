extends Control
const NewUIAssets=preload("res://scripts/ui/new_ui_assets.gd")
const DURATIONS := {"SHUTDOWN":0.65,"CONTAINMENT":0.50,"REWRITE":0.75}
var ending_id: String="SHUTDOWN"
var reduced_motion: bool=false
var progress: float=1.0
var ascii_elapsed: float=0.0
var ascii_frames: Array[Texture2D]=[]
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	ascii_frames=NewUIAssets.frames("ENDING_"+ending_id)
	progress=1.0 if reduced_motion else 0.0
	set_process(not reduced_motion and DURATIONS.has(ending_id))
	queue_redraw()
func _process(delta: float) -> void:
	progress=minf(1.0,progress+maxf(delta,0.0)/float(DURATIONS.get(ending_id,0.65)))
	ascii_elapsed=fposmod(ascii_elapsed+maxf(delta,0.0),NewUIAssets.FRAME_SECONDS*NewUIAssets.FRAME_COUNT)
	queue_redraw()
	if progress>=1.0 and ascii_frames.is_empty(): set_process(false)
func _draw() -> void:
	if not DURATIONS.has(ending_id): return
	var tex: Texture2D=NewUIAssets.frame_at(ascii_frames,0.0 if reduced_motion else ascii_elapsed)
	if tex==null: return
	var extent: Vector2=tex.get_size()
	extent*=minf(size.x/extent.x,size.y/extent.y)
	var rect:=Rect2((size-extent)*0.5,extent)
	draw_texture_rect(tex,rect,false,Color("729b79"))
