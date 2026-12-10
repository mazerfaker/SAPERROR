extends Control
## A small pixel-art CRT glyph; no font or emoji dependency.
const PIXELS := ["011000110","111101111","111111111","011111110","001111100","000111000","000010000"]
var current: int=0
var maximum: int=0
var contrast: bool=false
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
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
		for y in range(7):
			for x in range(9):
				if PIXELS[y][x]!="1": continue
				var boundary: bool=y==0 or y==6 or x==0 or x==8
				if not boundary: boundary=PIXELS[y-1][x]=="0" or PIXELS[y+1][x]=="0" or PIXELS[y][x-1]=="0" or PIXELS[y][x+1]=="0"
				if i>=current and not boundary: continue
				var color:=Color("b6edb1") if i<current else Color("53775d")
				if contrast: color=Color.WHITE if i<current else Color("a0a0a0")
				draw_rect(Rect2(origin+Vector2((i*11+x)*pixel,y*pixel),Vector2.ONE*pixel),color)
