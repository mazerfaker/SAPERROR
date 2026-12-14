extends RefCounted
# Read authored scene offsets from PackedScene state, not instantiated preview
# nodes. Font minimum sizes in the editor must not change serialized geometry.
const ROOT := "res://scenes/ui/layouts/"
static var _cache: Dictionary={}
static var _rect_cache: Dictionary={}
static func _properties(state: SceneState,index: int) -> Dictionary:
	var props: Dictionary={}
	for i in range(state.get_node_property_count(index)):
		props[str(state.get_node_property_name(index,i))]=state.get_node_property_value(index,i)
	return props
static func _raw_rect(props: Dictionary) -> Rect2:
	var left: float=float(props.get("offset_left",0.0))
	var top: float=float(props.get("offset_top",0.0))
	return Rect2(left,top,float(props.get("offset_right",0.0))-left,float(props.get("offset_bottom",0.0))-top)
static func authored_rect(scene: PackedScene,node_name: String,fallback: Rect2) -> Rect2:
	var path: String=scene.resource_path
	if not _rect_cache.has(path):
		var rects: Dictionary={}
		var state: SceneState=scene.get_state()
		for i in range(state.get_node_count()):
			rects[str(state.get_node_name(i))]=_raw_rect(_properties(state,i))
		_rect_cache[path]=rects
	var saved: Dictionary=_rect_cache[path]
	return saved.get(node_name,fallback)
static func _entries(group: String) -> Dictionary:
	if _cache.has(group): return _cache[group]
	var result: Dictionary={}
	var path: String=ROOT+group+".tscn"
	if ResourceLoader.exists(path):
		var scene:=load(path) as PackedScene
		if scene!=null:
			var state: SceneState=scene.get_state()
			for i in range(state.get_node_count()):
				var props: Dictionary=_properties(state,i)
				if not props.has("metadata/layout_slot"): continue
				var slot: String=str(props["metadata/layout_slot"])
				var base: Rect2=props["metadata/base_rect"]
				var actual: Rect2=_raw_rect(props)
				var base_font: int=int(props.get("metadata/base_font",0))
				var font_delta: int=int(props.get("theme_override_font_sizes/font_size",base_font))-base_font
				var base_ink: Color=props.get("metadata/base_ink",Color.WHITE)
				var options: Dictionary={}
				var font: Font=props.get("theme_override_fonts/font") as Font
				if font!=null: options["font"]=font
				for property in ["horizontal_alignment","vertical_alignment"]:
					if props.has(property): options["property/"+property]=props[property]
				if props.has("theme_override_constants/line_spacing"): options["constant/line_spacing"]=props["theme_override_constants/line_spacing"]
				if props.has("theme_override_colors/font_color"):
					var selected: Color=props["theme_override_colors/font_color"]
					if not selected.is_equal_approx(base_ink): options["ink"]=selected
				for key in props:
					var field: String=str(key)
					if field.begins_with("theme_override_styles/"): options["style/"+field.get_slice("/",1)]=props[key]
					elif field.begins_with("theme_override_colors/") and state.get_node_type(i)==&"Button":
						options["color/"+field.get_slice("/",1)]=props[key]
				if state.get_node_type(i)==&"ColorRect" and props.has("color"):
					var selected: Color=props["color"]
					if not selected.is_equal_approx(Color("729b79")): options["rect_color"]=selected
				var item: Dictionary={"base":base,"actual":actual,"font_delta":font_delta,"options":options}
				if not result.has(slot): result[slot]=[]
				result[slot].append(item)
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
	if actual==base: return fallback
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
	if not entry.is_empty(): control.set_meta("layout_font_delta",int(entry.get("font_delta",0)))
	if options.has("font"): control.add_theme_font_override("font",options["font"])
	if control is ColorRect and options.has("rect_color"): (control as ColorRect).color=options["rect_color"]
	for key: String in options:
		if key.begins_with("style/"): control.add_theme_stylebox_override(key.get_slice("/",1),options[key])
		elif key.begins_with("color/"): control.add_theme_color_override(key.get_slice("/",1),options[key])
		elif key.begins_with("constant/"): control.add_theme_constant_override(key.get_slice("/",1),int(options[key]))
		elif key.begins_with("property/"): control.set(key.get_slice("/",1),options[key])

static func point(control: Control,base: int) -> int:
	return maxi(12,base+int(control.get_meta("layout_font_delta",0)))
