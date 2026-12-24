extends Control
const NewUIAssets=preload("res://scripts/ui/new_ui_assets.gd")
# Original vector assets rendered inside the existing CRT. No gameplay effects.
const ART := {
	"WATCHER": preload("res://assets/narrative/figma_bosses/watcher.svg"),
	"LIAR": preload("res://assets/narrative/figma_bosses/liar.svg"),
	"LOOP": preload("res://assets/narrative/figma_bosses/loop.svg"),
	"ADMIN": preload("res://assets/narrative/figma_bosses/admin.svg"),
	"DOUBLE": preload("res://assets/narrative/figma_bosses/double.svg"),
	"MIMIC": preload("res://assets/narrative/figma_bosses/mimic.svg"),
	"NULL": preload("res://assets/narrative/figma_bosses/null.svg"),
	"INSTABILITY": preload("res://assets/narrative/figma_bosses/instability.svg"),
	"MAGNET": preload("res://assets/narrative/figma_bosses/magnet.svg"),
	"REWRITE": preload("res://assets/narrative/figma_bosses/rewrite.svg")
}
# Individual author-supplied SVGs are preserved byte-for-byte; the old art stays
# in assets/narrative/bosses for reference. Exact frame slots for campaign art
# from the approved Figma layer metadata, without stretching the SVG.
const CAMPAIGN_SLOTS := {
	"ADMIN": Rect2(1237,40,108.6700058,97.4395599),
	"LOOP": Rect2(1266,52,80.4550781,88.7699890),
	"LIAR": Rect2(1263,44,79.2147293,88),
	"WATCHER": Rect2(1239.0576172,51.0589600,91.9430389,91.9520340),
	"DOUBLE": Rect2(1236,44,108,98),
	"MIMIC": Rect2(1236,44,108,98),
	"NULL": Rect2(1236,44,108,98),
	"INSTABILITY": Rect2(1236,44,108,98),
	"MAGNET": Rect2(1236,44,108,98)
}
const TINTS := {"WATCHER":Color("b6edb1"),"LIAR":Color("b6edb1"),"LOOP":Color("b6edb1"),"ADMIN":Color("b6edb1"),"DOUBLE":Color("b6edb1"),"MIMIC":Color("b6edb1"),"NULL":Color("b6edb1"),"INSTABILITY":Color("b6edb1"),"MAGNET":Color("b6edb1"),"REWRITE":Color("b6edb1")}
var boss_id: String="WATCHER"
var reduced_motion: bool=false
var phase: float=0.0
var ascii_elapsed: float=0.0
var ascii_frames: Array[Texture2D]=[]
static func resolve(kind: String) -> String:
	if kind in ["LOOP","LOOP_B"]: return "LOOP"
	if kind=="ADMIN_LINK": return "ADMIN"
	return kind if ART.has(kind) else ""
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	ascii_frames=NewUIAssets.frames(boss_id)
	set_process(not reduced_motion)
	queue_redraw()
func _process(delta: float) -> void:
	phase=fposmod(phase+delta*0.16,1.0)
	ascii_elapsed=fposmod(ascii_elapsed+maxf(delta,0.0),NewUIAssets.FRAME_SECONDS*NewUIAssets.FRAME_COUNT)
	queue_redraw()
func _draw() -> void:
	if not ART.has(boss_id): return
	var tex: Texture2D=NewUIAssets.frame_at(ascii_frames,0.0 if reduced_motion else ascii_elapsed)
	if tex==null: tex=ART[boss_id]
	var native_size: Vector2=tex.get_size()
	var scale_factor: float=minf(size.x/native_size.x,size.y/native_size.y)
	var extent: Vector2=native_size*scale_factor
	var rect:=Rect2((size-extent)*0.5,extent)
	draw_texture_rect(tex,rect,false,Color("b6edb1"))
	if not reduced_motion and ascii_frames.is_empty():
		var tint: Color=TINTS[boss_id]
		tint.a=0.13
		var y: float=rect.position.y+rect.size.y*phase
		draw_line(Vector2(rect.position.x+3,y),Vector2(rect.end.x-3,y),tint,maxf(1.0,scale_factor*2.0))
