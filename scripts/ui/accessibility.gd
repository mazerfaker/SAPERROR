extends RefCounted
static func physical(event: InputEventKey) -> int:
	return event.physical_keycode if event.physical_keycode!=0 else event.keycode
# Keep keyboard and mouse focus functional without drawing a selection frame.
static func focus_style(_contrast: bool) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0,0,0,0)
	style.border_color=Color(0,0,0,0)
	style.set_border_width_all(0)
	return style
static func quiet_button(button: Button) -> void:
	if button.text.strip_edges().trim_prefix("← ").to_lower() in ["назад","back"]:
		button.text=button.text.strip_edges().trim_prefix("← ")
		button.tooltip_text=button.text
		for state in ["normal","hover","pressed","disabled"]:
			var fill:=StyleBoxFlat.new()
			fill.bg_color=Color("26563f") if state=="normal" else Color("397854") if state=="hover" else Color("163527")
			button.add_theme_stylebox_override(state,fill)
	button.add_theme_stylebox_override("focus",focus_style(false))
	button.add_theme_color_override("font_focus_color",button.get_theme_color("font_color"))
	button.add_theme_color_override("icon_focus_color",button.get_theme_color("icon_normal_color"))
static func quiet_buttons(node: Node) -> void:
	if node is Button:
		quiet_button(node as Button)
	for child in node.get_children():
		quiet_buttons(child)
static func readable(color: Color, contrast: bool) -> Color:
	return color.lightened(0.55) if contrast else color
static func focus_first(node: Node) -> bool:
	if node is Button and node.is_visible_in_tree() and not node.disabled and node.focus_mode!=Control.FOCUS_NONE:
		node.grab_focus()
		return true
	for child in node.get_children():
		if focus_first(child): return true
	return false
static func focus_tiles(tiles: Array[Button]) -> bool:
	for tile in tiles:
		if is_instance_valid(tile) and not tile.disabled and tile.is_visible_in_tree():
			tile.grab_focus()
			return true
	return false
static func grid_key(event: InputEvent, tiles: Array[Button], index: int, columns: int) -> bool:
	if not event is InputEventKey or not event.pressed or event.alt_pressed or event.ctrl_pressed or event.meta_pressed: return false
	var key: int=physical(event)
	if key not in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]: return false
	if columns<=0 or index<0 or index>=tiles.size(): return false
	var step: int=1 if key==KEY_RIGHT else (-1 if key==KEY_LEFT else (columns if key==KEY_DOWN else -columns))
	var target: int=index+step
	while target>=0 and target<tiles.size():
		if absi(step)==1 and target/columns!=index/columns: break
		if is_instance_valid(tiles[target]) and not tiles[target].disabled and tiles[target].is_visible_in_tree():
			tiles[target].grab_focus()
			break
		target+=step
	tiles[index].accept_event()
	return true

# Fit requested text inside existing fixed CRT bounds. Larger text is capped
# where it would overflow; never move the approved room or board geometry.
static func fit_font(font: Font,value: String,base: int,scale: float,extent: Vector2,wrapped: bool) -> int:
	var requested: int=maxi(12,roundi(base*scale))
	if font==null or value.is_empty(): return requested
	var width: float=maxf(1.0,extent.x)
	var height: float=maxf(1.0,extent.y)
	for point in range(requested,11,-1):
		var measured: Vector2=font.get_multiline_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,width,point) if wrapped else font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,point)
		if measured.x<=width+1.0 and measured.y<=height+1.0: return point
	return 12

# Alternative palette for color vision deficiencies. State glyphs and luminance
# carry the meaning as well as color. Never inspect hidden mine locations.
const CVD_FILL = [Color("354553"),Color("101b25"),Color("163d60"),Color("594215")]
const CVD_INK = [Color("e1e9ed"),Color("eaf5ff"),Color("b8e4ff"),Color("fff0b0")]
const CVD_EDGE = [Color("a3b6c4"),Color("657e90"),Color("76c9ff"),Color("ffd76a")]
static func cvd_cell(state: int,contrast: bool=false) -> Dictionary:
	var index: int=clampi(state,0,3)
	return {"fill":CVD_FILL[index].darkened(0.32) if contrast else CVD_FILL[index],"ink":readable(CVD_INK[index],contrast),"edge":readable(CVD_EDGE[index],contrast),"width":3 if index>=2 else 2}
