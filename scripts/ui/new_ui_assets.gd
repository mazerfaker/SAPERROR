extends RefCounted
# Optional imported author assets. Original ZIPs remain byte-identical.
const ROOT := "res://assets/ui/new_ui/generated/"
const FRAME_SECONDS: float = 0.14
const FRAME_COUNT: int = 6

static func texture(name: String) -> Texture2D:
	var path: String=ROOT+"controls/"+name+".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

static func face(name: String) -> Font:
	var path: String=ROOT+"fonts/"+name+".ttf"
	return load(path) as Font if ResourceLoader.exists(path) else null

static func frame_path(id: String,index: int) -> String:
	return ROOT+"frames/"+id+"/%02d.png" % index

static func has_animation(id: String) -> bool:
	for i in range(FRAME_COUNT):
		if not ResourceLoader.exists(frame_path(id,i)): return false
	return true

static func frames(id: String) -> Array[Texture2D]:
	var result: Array[Texture2D]=[]
	if not has_animation(id): return result
	for i in range(FRAME_COUNT):
		var frame:=load(frame_path(id,i)) as Texture2D
		if frame==null:
			result.clear()
			return result
		result.append(frame)
	return result

static func frame_at(sequence: Array[Texture2D],elapsed: float) -> Texture2D:
	if sequence.is_empty(): return null
	return sequence[posmod(floori(maxf(0.0,elapsed)/FRAME_SECONDS),sequence.size())]

static func flag(button: Button,tex: Texture2D,marked: bool) -> void:
	var desired: Texture2D=tex if marked else null
	if button.icon!=desired: button.icon=desired
	if desired!=null:
		button.text=""
		button.expand_icon=true
		button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width",maxi(12,roundi(minf(button.size.x,button.size.y)*0.55)))
