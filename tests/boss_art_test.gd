extends SceneTree
const BossEmblem = preload("res://scripts/ui/boss_emblem.gd")
const ChallengeUI = preload("res://scripts/ui/anomaly_challenge_ui.gd")
const Challenge = preload("res://scripts/board/anomaly_challenge.gd")
var checks: int=0
var failures: int=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var expected: Dictionary={
		"ADMIN":[Vector2(74,67),"152770a850558032112089f405d215aaf1b4178c7f4e6921bdcde7d88b9b313b"],
		"DOUBLE":[Vector2(90,75),"c01e5d1e795f5bda99ba5a524e7114aecf9701a7fca50ce0b25bc16acba44599"],
		"INSTABILITY":[Vector2(87,76),"10f613fbe5952101f603d0b77786cca6aa65ef437ff868262a77effe7959015c"],
		"LIAR":[Vector2(70,78),"010b9853df904ed08c52859ac57fcea98a3e28e621066b5392ac056262596588"],
		"LOOP":[Vector2(81,89),"b877c630e10d7a34cee3c4414e2dcbdbdf9dffbddc0d76ec2cfcdc3ee275f07f"],
		"MAGNET":[Vector2(50,56),"a9b4c9f181c65f78a3a511eaefbd001d04ae8dd6a8f0257cd27cdf55cf34ce90"],
		"MIMIC":[Vector2(71,52),"aadc0e78b34778686bc7a5f3c69731d5b06b6819d638f6920a74a4a4edb42f22"],
		"NULL":[Vector2(55,55),"481766b60ad471947ec6cd74ceb0eda1e1b57827461e2dfa92663c1b0bd4d0ee"],
		"REWRITE":[Vector2(82,79),"83be7616238323181ffa1e7b6c514e48d9ad2a007594d280fa87f4bdf4224b3f"],
		"WATCHER":[Vector2(93,93),"f6274b97d7a8de0d803ce0c3300485e957c404202e15aaffcd4199fe709e021f"]
	}
	check(BossEmblem.ART.size()==expected.size(),"all ten supplied icons bound")
	for id in BossEmblem.ART:
		var art: Texture2D=BossEmblem.ART[id]
		var path: String="res://assets/narrative/figma_bosses/"+id.to_lower()+".svg"
		check(FileAccess.get_sha256(path)==expected[id][1],"exact original archive SHA-256 "+id)
		check(art!=null and art.resource_path==path and art.get_size()==expected[id][0],"real imported SVG and original proportions "+id)
		if art!=null:
			var pixels: Image=art.get_image()
			check(pixels!=null and not pixels.is_empty() and pixels.detect_alpha()!=Image.ALPHA_NONE,"transparent imported icon "+id)
		var emblem:=BossEmblem.new()
		emblem.boss_id=id
		emblem.reduced_motion=true
		emblem.size=Vector2(196,154)
		root.add_child(emblem)
		check(not emblem.is_processing() and emblem.mouse_filter==Control.MOUSE_FILTER_IGNORE,"static accessible art "+id)
		emblem.queue_free()
	for kind in Challenge.KINDS+Challenge.EXTRA_KINDS:
		var view:=ChallengeUI.new()
		view.kind=kind
		view.reduced_motion=true
		if kind in ["ADMIN_LINK","DOUBLE"]: view.boss_identity="ADMIN"
		view.size=Vector2(1266,710)
		root.add_child(view)
		check(view.model.valid and view.tiles.size()==25,"unchanged board "+kind)
		var show_art: bool=kind not in ["LIAR","MIMIC","DOUBLE","NULL","INSTABILITY"]
		check(is_instance_valid(view.emblem)==show_art,"lab emblem "+kind)
		if is_instance_valid(view.emblem):
			check(view.emblem.position.x>=1060 and view.emblem.position.y+view.emblem.size.y<=164,"header only "+kind)
			check(view.emblem.mouse_filter==Control.MOUSE_FILTER_IGNORE,"no input interception "+kind)
		view.restart()
		check(is_instance_valid(view.emblem)==show_art and view.tiles.size()==25,"retry preserves layout "+kind)
		view.queue_free()
		var host:=Control.new()
		host.size=Vector2(110,88)
		root.add_child(host)
		var embedded:=ChallengeUI.new()
		embedded.kind=kind
		embedded.reduced_motion=true
		embedded.emblem_host=host
		embedded.size=Vector2(1266,710)
		root.add_child(embedded)
		check((host.get_child_count()==1 and embedded.emblem.get_parent()==host) if show_art else host.get_child_count()==0,"external header "+kind)
		embedded.restart()
		check((host.get_child_count()==1 and embedded.emblem.size==Vector2(110,88)) if show_art else host.get_child_count()==0,"aspect and retry "+kind)
		embedded.queue_free()
		host.queue_free()
	print("BOSS_ART_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
