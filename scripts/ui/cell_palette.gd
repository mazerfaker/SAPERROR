extends RefCounted
# Optional scene-authored base cell colors. Marked/anomaly states and logical
# symbols keep their own rules, and unchanged colors return the native defaults.
const Layout=preload("res://scripts/ui/scene_layout.gd")
const CellScene=preload("res://scenes/ui/cell_states.tscn")
static var _palette: Dictionary={}
static var _loaded: bool=false
static func _load() -> void:
	if _loaded: return
	_loaded=true
	var state: SceneState=CellScene.get_state()
	for i in range(state.get_node_count()):
		var props: Dictionary=Layout._properties(state,i)
		if not props.has("metadata/cell_mode"): continue
		var mode: String=str(props["metadata/cell_mode"])
		var cell: int=int(props["metadata/cell_state"])
		var style: StyleBoxFlat=props.get("theme_override_styles/normal") as StyleBoxFlat
		var result: Dictionary={}
		if style!=null:
			var base_fill: Color=props["metadata/base_fill"]
			var base_edge: Color=props["metadata/base_edge"]
			if not style.bg_color.is_equal_approx(base_fill): result["fill"]=style.bg_color
			if not style.border_color.is_equal_approx(base_edge): result["edge"]=style.border_color
			if style.border_width_left!=2: result["width"]=maxi(0,style.border_width_left)
		var base_ink: Color=props["metadata/base_ink"]
		var ink: Color=props.get("theme_override_colors/font_color",base_ink)
		if not ink.is_equal_approx(base_ink): result["ink"]=ink
		if not _palette.has(mode): _palette[mode]={}
		_palette[mode][cell]=result
static func overrides(mode: String,cell: int) -> Dictionary:
	_load()
	var entries: Dictionary=_palette.get(mode,{})
	return entries.get(cell,{})
