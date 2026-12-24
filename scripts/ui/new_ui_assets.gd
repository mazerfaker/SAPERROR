extends RefCounted
# Optional imported author assets. Original ZIPs remain byte-identical.
const ROOT := "res://assets/ui/new_ui/generated/"
const FRAME_SECONDS: float = 0.14
const FRAME_COUNT: int = 6

static func texture(name: String) -> Texture2D:
	if name=="flag": return preload("res://assets/ui/new_ui/generated/controls/flag.svg")
	if name=="gallery_arrow": return preload("res://assets/ui/new_ui/generated/controls/gallery_arrow.svg")
	var path: String=ROOT+"controls/"+name+".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

static func face(name: String) -> Font:
	var path: String=ROOT+"fonts/"+name+".ttf"
	return load(path) as Font if ResourceLoader.exists(path) else null

static func frame_path(id: String,index: int) -> String:
	if id=="ENDING_SHUTDOWN": return "res://assets/narrative/shutdown_ascii/%02d.png" % index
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
		button.add_theme_color_override("icon_normal_color",Color("b6edb1"))
		button.add_theme_color_override("icon_hover_color",Color("b6edb1"))
		button.add_theme_color_override("icon_pressed_color",Color("b6edb1"))
		button.add_theme_color_override("icon_disabled_color",Color("729b79"))
		button.text=""
		button.expand_icon=true
		button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width",maxi(12,roundi(minf(button.size.x,button.size.y)*0.55)))

# The original artist SVG is archived unchanged. The display copy only crops
# its transparent 54x54 canvas to the 13x13 occupied pixel bounds.
static func mine_texture() -> Texture2D:
	return preload("res://assets/ui/mine.svg")

static func cell_icon(button: Button,flag_tex: Texture2D,mine_tex: Texture2D,show_flag: bool,show_mine: bool) -> void:
	if show_mine and mine_tex!=null:
		flag(button,mine_tex,true)
	else:
		flag(button,flag_tex,show_flag)

static func review_mine(parent: Control,extent: Vector2) -> void:
	var icon:=TextureRect.new()
	icon.name="MineIcon"
	icon.texture=mine_texture()
	icon.modulate=Color("b6edb1")
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left=extent.x*0.225
	icon.offset_right=-extent.x*0.225
	icon.offset_top=extent.y*0.225
	icon.offset_bottom=-extent.y*0.225
