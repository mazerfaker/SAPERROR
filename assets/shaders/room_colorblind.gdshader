shader_type canvas_item;
render_mode unshaded;

// Match the CRT accessibility palette, but only on original environment
// draw calls. Preserve source alpha, texture geometry and animated opacity.
void fragment() {
	vec4 source = COLOR;
	vec3 rgb = clamp(source.rgb,0.0,1.0);
	float green = max(rgb.g-max(rgb.r,rgb.b),0.0);
	float red = max(rgb.r-max(rgb.g*1.35,rgb.b),0.0);
	rgb += vec3(-0.20,-0.18,1.30)*green + vec3(0.0,0.80,0.0)*red;
	COLOR = vec4(clamp(rgb,0.0,1.0),source.a);
}
