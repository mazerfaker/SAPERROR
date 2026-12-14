extends SceneTree
const UI=preload("res://scripts/ui/terminal_ui.gd")
const ActPlate=preload("res://scripts/ui/act_plate.gd")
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
	var ui:=UI.new()
	ui.size=Vector2(1426,962)
	root.add_child(ui)
	ui._start_profile(1,true)
	ui.reduced=true
	for locale in ["en","uk"]:
		TranslationServer.set_locale(locale)
		for act in range(4):
			ui.sector_number=[1,4,7,10][act]
			var before: Dictionary=ui.campaign.snapshot()
			ui._show("campaign_intro")
			var plate:=ui.page.find_child("ActIllustration",true,false) as ActPlate
			var dialogue:=ui.page.find_child("ActDialogue",true,false) as Label
			if act==0:
				check(not is_instance_valid(plate) and is_instance_valid(dialogue),"revised BOOT omits old art")
				check(ui.campaign.snapshot()==before,"BOOT view does not change story")
				if not is_instance_valid(dialogue): continue
				check(dialogue.text==TranslationServer.translate("CAM_ACT_0") and dialogue.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER,"centered localized BOOT narrative")
				check(dialogue.get_rect()==Rect2(124,381,1170,300),"exact BOOT dialogue geometry")
				var signal_text:=ui.page.find_child("BootSignal",true,false) as Label
				var records:=ui.page.find_child("BootRecords",true,false) as Label
				var start:=ui.page.find_child("BootStart",true,false) as Button
				var back:=ui.page.find_child("BootBack",true,false) as Button
				check(is_instance_valid(signal_text) and signal_text.get_rect()==Rect2(88,230,1258,48) and signal_text.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER,"BOOT signal slot")
				check(is_instance_valid(records) and records.get_rect()==Rect2(124,705,696,52),"BOOT live archive count slot")
				check(is_instance_valid(start) and start.get_rect()==Rect2(987,810,300,90),"BOOT start slot")
				check(is_instance_valid(back) and back.get_rect()==Rect2(124,825,250,60),"BOOT back slot")
				check(ui.header_title.get_theme_font("font").resource_path.ends_with("/DotGothic16-Regular.ttf"),"actual DotGothic16 title source")
				check(dialogue.get_theme_font("font").resource_path.ends_with("/PublicPixel.ttf"),"actual Public Pixel body source")
				if is_instance_valid(start) and is_instance_valid(back):
					check(start.get_theme_font("font")==dialogue.get_theme_font("font") and back.get_theme_font("font")==dialogue.get_theme_font("font"),"same Public Pixel button font")
				await process_frame
				continue
			if act==3:
				check(not is_instance_valid(plate) and is_instance_valid(dialogue),"revised ADMIN has centered narrative")
				if is_instance_valid(dialogue): check(dialogue.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER and dialogue.text==TranslationServer.translate("CAM_ACT_3"),"ADMIN live localized story")
				check(ui.campaign.snapshot()==before,"ADMIN view does not change story")
				await process_frame
				continue
			check(is_instance_valid(plate) and is_instance_valid(dialogue),"intro nodes "+locale+" "+str(act))
			if not is_instance_valid(plate) or not is_instance_valid(dialogue): continue
			check(plate.act_index==act and plate.ART[act].get_size()==Vector2(480,380),"imported plate")
			check(not plate.is_processing() and plate.mouse_filter==Control.MOUSE_FILTER_IGNORE,"static accessible art")
			check(dialogue.text==TranslationServer.translate("CAM_ACT_%d" % act) and not dialogue.text.begins_with("CAM_ACT_"),"localized live text")
			check(dialogue.position.x+dialogue.size.x<=plate.position.x and plate.position.y+plate.size.y<810,"separate art and controls")
			check(ui.campaign.snapshot()==before,"view does not change story")
			await process_frame
	ui.queue_free()
	var animated:=ActPlate.new()
	animated.size=Vector2(470,372)
	root.add_child(animated)
	check(animated.is_processing(),"optional fade enabled")
	animated._process(1.0)
	check(animated.reveal==1.0 and not animated.is_processing(),"fade ends without recurring animation")
	animated.queue_free()
	print("ACT_ART_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
