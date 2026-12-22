extends Control
# Pixel strokes on a 16 x 16 grid. Each pair of hex digits is a point.
const GLYPHS:=[
	"8187 5325284b6dacdbebd6b4",
	"23c3d4dbcc3c2b23 466848 89b9",
	"33c3d4dc3c3324 2858769ab8d8",
	"42a2d5dd4d42 a2a5d5 8789 8b8c",
	"2629 545b 818e b4bb e6e9",
	"8234395c8ebbd9d482 8689 8b8c",
	"23d3d62623 363c4dbdcc c6cc 6999",
	"5372a2c3d4b5653453 343b5c9dbdcb d4db 385999b9d8",
	"183555a5c5e8cbab5b3a18 7696997976",
	"225282885b3822 4353 6373 4676 95d5dbad89 a7b7 aac9",
	"353246a3c4d6 d3d6a6 dbad6d4c39 3c3969",
	"32528288 82883832 66d6dd6d66",
	"2d2552a2d5ddba887a5c392d 5657 9697",
	"5362a2d5daae5d293553 3cc3",
	"2352b2d4dbbd4d2b23 286895abb8d8",
	"4256aab9b7a638 2454a9b8 2456aab9c8c6a494 46 3b6e8c596b3b",
	"56485a a6c8aa 937c",
	"22d2db2b22 8b8d 5dbd",
	"8234395c8ebbd9d482 577aa6",
	"727d5d3b392735536272 929daddbd9e7c5a392 5667 5979 b799",
	"2342537593b3d5d88e282523 286886aab8d8",
	"3562a2d5d94b4dadaac935 5665766756 96a5b6a796 7989",
	"2d223275b4d5d9754728",
	"22d2dd2d22 626d 929d 26d6 29d9",
	"6292 8384 4655a5c7cbad6d4b4646 878aab",
	"92873a7a6ecca78792",
	"2452738593b3d5d88e282524",
	"4272b2b78a5a4842 4252265848 b2d3d6b7 8a8d 5dbd",
	"22d2dd2d22 828d 28d8",
	"2b3a4b3c2b 4b9ba977573534a2 c1d2c3b2c1",
	"274595b5d7d9bb9b5527294b6b9555",
	"6292 7377242cccdcb8a693 58b8",
	"333c 535c 737c a3dc",
	"8186 5326295c9dcbda d7b4 22dd",
	"5654 565473a4b6b7 37d7dd3d37 898b",
	"323d7d 32b2b4 5b5975b3d5975b",
	"828d 843432 88c8c4 3234435232 b3c2d3c4b3",
	"24d4db2b24 4656 7686 a6b6 59a9",
	"26b6bb9d4d2b26 b7d7daba 4254 7284 a2b4",
	"295382b3d5db 496593b6bb 6d697789ab a9ad",
	"4572a2c4c698888a 8c8d",
	"56385a 38b8dadb9d4d",
	"286886aab8e8",
	"8235395c8dcbda 83b5 838889b9 53833335",
	"5282b4b9aadd7d4b353452 6878a5 44bb",
	"8234395c8ebbd9d482 858b 58b8",
	"3c638652a484b6973c 4c8d",
	"8234395c8ebbd9d482",
	"236886aab8d8 4845 bbb8",
	"185595c5e8cabbb5 185bdbe8 7689988776",
	"2352b2d4dbbd4d2b23 387696b8d8",
	"285887989a 265584b6c9 a5c7d4",
	"22b2bb2b22 4454 6484 4787 4989",
]
var index:=0
var ink:=Color("8fda9d")
func _draw() -> void:
	var unit:=maxf(1.0,floorf(minf(size.x,size.y)/16.0))
	var origin:=((size-Vector2.ONE*16*unit)/2).floor()
	draw_rect(Rect2(Vector2.ZERO,size),Color("091f18"))
	for stroke in GLYPHS[index].split(" "):
		var prev:=Vector2.ZERO
		for j in range(0,stroke.length()-1,2):
			var pt:=Vector2(stroke[j].hex_to_int(),stroke[j+1].hex_to_int())
			if j==0: prev=pt
			var steps:=maxi(1,ceili(prev.distance_to(pt)))
			for k in range(steps+1):
				draw_rect(Rect2(origin+prev.lerp(pt,float(k)/steps).round()*unit,Vector2.ONE*unit),ink)
			prev=pt
