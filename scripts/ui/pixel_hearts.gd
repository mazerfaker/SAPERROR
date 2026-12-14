extends Control
const NewUIAssets=preload("res://scripts/ui/new_ui_assets.gd")
## A small pixel-art CRT glyph; no font or emoji dependency.
const PIXELS := ["011000110","111101111","111111111","011111110","001111100","000111000","000010000"]
var current: int=0
var maximum: int=0
var contrast: bool=false
var heart_full: Texture2D
var heart_empty: Texture2D
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	heart_full=NewUIAssets.texture("heart_full")
	heart_empty=NewUIAssets.texture("heart_empty")
	resized.connect(queue_redraw)
func set_health(hp: int,limit: int,high_contrast: bool=false) -> void:
	limit=maxi(0,limit)
	hp=clampi(hp,0,limit)
	if hp==current and limit==maximum and high_contrast==contrast: return
	current=hp
	maximum=limit
	contrast=high_contrast
	queue_redraw()
func _draw() -> void:
	if maximum<=0: return
	var pixel: float=maxf(1.0,floorf(minf(size.x/(maximum*11.0-2.0),size.y/7.0)))
	var total: float=(maximum*11.0-2.0)*pixel
	var origin:=Vector2(floorf((size.x-total)*0.5),floorf((size.y-7.0*pixel)*0.5))
	for i in range(maximum):
		if not contrast and heart_full!=null and heart_empty!=null:
			var tex: Texture2D=heart_full if i<current else heart_empty
			var extent: Vector2=tex.get_size()
			extent*=minf(9.0*pixel/extent.x,7.0*pixel/extent.y)
			var pos:=origin+Vector2(i*11.0*pixel,0)+(Vector2(9,7)*pixel-extent)*0.5
			draw_texture_rect(tex,Rect2(pos,extent),false)
			continue
		for y in range(7):
			for x in range(9):
				if PIXELS[y][x]!="1": continue
				var boundary: bool=y==0 or y==6 or x==0 or x==8
				if not boundary: boundary=PIXELS[y-1][x]=="0" or PIXELS[y+1][x]=="0" or PIXELS[y][x-1]=="0" or PIXELS[y][x+1]=="0"
				if i>=current and not boundary: continue
				var color:=Color("b6edb1") if i<current else Color("53775d")
				if contrast: color=Color.WHITE if i<current else Color("a0a0a0")
				draw_rect(Rect2(origin+Vector2((i*11+x)*pixel,y*pixel),Vector2.ONE*pixel),color)
