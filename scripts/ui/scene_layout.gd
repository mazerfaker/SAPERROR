extends RefCounted
# Editable layout scenes are authoritative for designer changes. The baseline
# metadata lets different difficulty, locale and encounter variants retain
# their native offsets and dimensions. No preview control enters the live tree.
const ROOT := "res://scenes/ui/layouts/"
static var _cache: Dictionary={}
static func _collect(node: Node, entries: Dictionary) -> void:
	if node is Control and node.has_meta("layout_slot"):
		var control:=node as Control
		var slot: String=str(node.get_meta("layout_slot"))
		var base: Rect2=node.get_meta("base_rect")
		var actual:=Rect2(control.offset_left,control.offset_top,control.offset_right-control.offset_left,control.offset_bottom-control.offset_top)
		var font: int=int(node.get_meta("base_font",0))
		var ink: Color=node.get_meta("base_ink",Color.WHITE)
		var options: Dictionary={}
		if control.has_theme_font_override("font"): options["font"]=control.get_theme_font("font")
		if control.has_theme_font_size_override("font_size"): font=control.get_theme_font_size("font_size")-font
		else: font=0
		if control.has_theme_color_override("font_color"):
			var selected: Color=control.get_theme_color("font_color")
			if not selected.is_equal_approx(ink): options["ink"]=selected
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
			if control is Button and control.has_theme_color_override(state): options["color/"+state]=control.get_theme_color(state)
		for state in ["normal","hover","pressed","disabled","focus","panel","slider","grabber_area","grabber_area_highlight"]:
			if control.has_theme_stylebox_override(state): options["style/"+state]=control.get_theme_stylebox(state)
		var item: Dictionary={"base":base,"actual":actual,"font_delta":font,"options":options}
		if not entries.has(slot): entries[slot]=[]
		entries[slot].append(item)
	for child in node.get_children(): _collect(child,entries)
static func _entries(group: String) -> Dictionary:
	if _cache.has(group): return _cache[group]
	var result: Dictionary={}
	var path: String=ROOT+group+".tscn"
	if ResourceLoader.exists(path):
		var scene:=load(path) as PackedScene
		if scene!=null:
			var root: Node=scene.instantiate()
			_collect(root,result)
			root.free()
	_cache[group]=result
	return result
static func _entry(id: String,fallback: Rect2) -> Dictionary:
	if id.is_empty() or not id.contains("/"): return {}
	var group: String=id.get_slice("/",0)
	var slot: String=id.get_slice("/",1)
	var choices: Array=_entries(group).get(slot,[])
	var best: Dictionary={}
	var distance: float=INF
	for item: Dictionary in choices:
		var base: Rect2=item["base"]
		var score: float=base.position.distance_squared_to(fallback.position)+base.size.distance_squared_to(fallback.size)
		if score<distance:
			distance=score
			best=item
	return best
static func rect(id: String,fallback: Rect2) -> Rect2:
	var entry: Dictionary=_entry(id,fallback)
	if entry.is_empty(): return fallback
	var base: Rect2=entry["base"]
	var actual: Rect2=entry["actual"]
	return Rect2(fallback.position+actual.position-base.position,(fallback.size+actual.size-base.size).max(Vector2.ZERO))
static func font_size(id: String,fallback: Rect2,point: int) -> int:
	var entry: Dictionary=_entry(id,fallback)
	return maxi(12,point+int(entry.get("font_delta",0)))
static func ink(id: String,fallback: Rect2,color: Color) -> Color:
	var entry: Dictionary=_entry(id,fallback)
	var options: Dictionary=entry.get("options",{})
	return options.get("ink",color)
static func decorate(control: Control,id: String,fallback: Rect2) -> void:
	var entry: Dictionary=_entry(id,fallback)
	var options: Dictionary=entry.get("options",{})
	if options.has("font"): control.add_theme_font_override("font",options["font"])
	for key: String in options:
		if key.begins_with("style/"): control.add_theme_stylebox_override(key.get_slice("/",1),options[key])
		elif key.begins_with("color/"): control.add_theme_color_override(key.get_slice("/",1),options[key])
