extends RefCounted
# Exact uniform transform and CRT rectangle from approved V2.5 config.json.
const LEGACY_CANVAS := Vector2(1672,941)
const CANVAS := Vector2(1920,1080)
const SCENE_SCALE: float=1.1483253588516746
const SCENE_OFFSET := Vector2(0,-0.2870813397129268)
const ART_SCALE := Vector2.ONE*SCENE_SCALE
const LEGACY_SCREEN := Rect2(472,115,713,484)
const SCREEN := Rect2(542.0095693779904,131.77033492822966,818.755980861244,555.7894736842105)
const RASTER := Vector2i(1426,962)
## Figma UA / game (63:6871): only the internal raster layout changes.
const GAME_GRID_AREA := Vector2(786,786)
const GAME_GRID_CENTER := Vector2(908,481)
const GAME_CELL_GAP := 4
# 21 vertices fitted to the alpha contour of the supplied Layer-33 CRT PNG.
# Coordinates local to its native 713x484 rectangle; no artwork altered.
const CONTOUR := [Vector2(690,34),Vector2(705,127),Vector2(712,265),Vector2(705,440),Vector2(698,461),Vector2(689,470),Vector2(678,474),Vector2(443,483),Vector2(141,482),Vector2(44,478),Vector2(19,463),Vector2(7,395),Vector2(1,257),Vector2(4,133),Vector2(12,59),Vector2(24,29),Vector2(34,18),Vector2(45,13),Vector2(362,0),Vector2(650,14),Vector2(672,18)]
static func mask_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	for point in CONTOUR: points.append(point/LEGACY_SCREEN.size)
	return points
static func fit(window: Vector2) -> Rect2:
	var factor: float = minf(window.x / CANVAS.x, window.y / CANVAS.y)
	return Rect2((window - CANVAS * factor) * 0.5, CANVAS * factor)
const FIXED_BULGE: float = 0.04 # exactly 25% of crt.1 maximum 0.16
static func warp(uv: Vector2) -> Vector2:
	var p: Vector2 = uv*2.0-Vector2.ONE
	return (p*(1.0+FIXED_BULGE*p.dot(p))/(1.0+2.0*FIXED_BULGE)+Vector2.ONE)*0.5
static func to_raster(local: Vector2) -> Vector2:
	return warp(local / SCREEN.size)*Vector2(RASTER)
static func grid_metrics(area: Vector2, columns: int, rows: int, gap: float) -> Vector2:
	if columns <= 0 or rows <= 0: return Vector2.ZERO
	var side: float = floorf(maxf(0.0, minf((area.x-gap*(columns-1))/columns,(area.y-gap*(rows-1))/rows)))
	return Vector2(side,side)
