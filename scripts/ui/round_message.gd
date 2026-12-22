extends RefCounted
const Access=preload("res://scripts/ui/accessibility.gd")

static func show_on(host: Control, message: String, pulse: bool) -> void:
	var shade:=ColorRect.new()
	shade.name="RoundMessage"
	shade.color=Color(0.018,0.065,0.038,0.91)
	shade.position=-host.global_position
	shade.size=host.get_viewport_rect().size
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.z_index=12
	host.add_child(shade)
	var caption:=Label.new()
	caption.text=message
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.add_theme_color_override("font_color",Color("b6edb1"))
	caption.add_theme_font_size_override("font_size",Access.fit_font(caption.get_theme_font("font"),message,114,1.0,shade.size-Vector2(180,140),false))
	var tween:=shade.create_tween()
	if pulse:
		for i in range(3):
			tween.tween_property(caption,"modulate:a",0.28,0.38)
			tween.tween_property(caption,"modulate:a",1.0,0.38)
	else:
		tween.tween_interval(2.28)
	tween.tween_property(shade,"modulate:a",0.0,0.16)
	tween.tween_callback(shade.queue_free)
