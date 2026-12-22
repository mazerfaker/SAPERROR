extends RefCounted
const Icon=preload("res://scripts/ui/operator_icon.gd")
const Board=preload("res://scripts/board/state.gd")
const BOSSES:=["WATCHER","LIAR","LOOP","DOUBLE","MIMIC","NULL","INSTABILITY","MAGNET","REWRITE","ADMIN"]
const GROUPS:=[0,8,18,28,33,37,40]
var earned: Array[int]=[]
var queue: Array[int]=[]
var flags:=0
var safe:=0
var best_sector:=0
var idle:=0.0
var toast: Panel
var remaining:=0.0
var category:=0
var start:=0
var seen: Dictionary={}
var clean:=true
var helped:=false
var hurt:=false
var dirty:=false
func restore(cfg: ConfigFile):
	earned.clear()
	queue.clear()
	var ids=cfg.get_value("stats","badges",[])
	if ids is Array:
		for i in range(40):
			if ids.has(i): earned.append(i)
	flags=clampi(int(cfg.get_value("stats","right_flags",0)),0,100)
	safe=clampi(int(cfg.get_value("stats","safe_cells",0)),0,1000)
	best_sector=clampi(int(cfg.get_value("stats","endless_peak",0)),0,25)
	clean=bool(cfg.get_value("run","clean",false))
	helped=bool(cfg.get_value("run","helped",false))
	hurt=bool(cfg.get_value("run","hurt",false))
	var saved=cfg.get_value("run","seen_cells",{})
	if saved is Dictionary: seen=saved
func save(cfg: ConfigFile):
	cfg.set_value("stats","badges",earned.duplicate())
	cfg.set_value("stats","right_flags",flags)
	cfg.set_value("stats","safe_cells",safe)
	cfg.set_value("stats","endless_peak",best_sector)
	cfg.set_value("run","clean",clean)
	cfg.set_value("run","helped",helped)
	cfg.set_value("run","hurt",hurt)
	cfg.set_value("run","seen_cells",seen.duplicate())
	dirty=false
func award(id: int):
	if id in earned: return
	earned.append(id)
	queue.append(id)
	dirty=true
func boss_count() -> int:
	var count:=0
	for i in range(8,18):
		if earned.has(i): count+=1
	return count
func boss(id: String):
	if id in BOSSES: award(8+BOSSES.find(id))
	if boss_count()==10: award(27)
func sync(ui):
	if ui.ending_gallery.has("REWRITE"): boss("REWRITE")
	if ui.tutorial_done>=9: award(1)
	if ui.losses>0: award(21)
	if ui.collection.archives.size()==3: award(7)
	if ui.collection.trials.size()==8: award(31)
	for id in ui.collection.trials: boss(id)
	for id in ui.ending_gallery:
		award(33+["SHUTDOWN","CONTAINMENT","REWRITE"].find(id))
		award(6)
		for act in range(2,6): award(act)
		boss("ADMIN")
	if ui.ending_gallery.size()==3: award(36)
	if earned.has(7) and earned.has(31) and earned.has(36): award(32)
	if ui._endless():
		best_sector=maxi(best_sector,mini(ui.sector_number,25))
		if best_sector>=25: award(30)
func track(b: Board,prefix: String,story: bool):
	if b==null: return
	if b.hits>0 and story: clean=false
	if b.hp<=0: award(21)
	for i in range(b.cells.size()):
		var key:=prefix+str(i)
		if seen.has(key): continue
		if b.cells[i]==Board.Cell.OPEN:
			safe=mini(1000,safe+1)
		elif b.cells[i]==Board.Cell.FLAG and b._mask[i]==1:
			flags=mini(100,flags+1)
		else: continue
		seen[key]=true
	if safe>=1000: award(23)
	if flags>=100: award(22)
func tick(ui,delta: float):
	idle+=delta
	if idle>=300.0: award(38)
	if dirty: ui._save_session()
	if is_instance_valid(toast):
		remaining-=delta
		if remaining<=0: toast.queue_free()
		return
	if queue.is_empty() or ui.screen in ["warning","startup_language","name_prompt","boss_intro","admin_intro","campaign_archive"] or is_instance_valid(ui.outcome_banner): return
	var id: int=queue.pop_front()
	toast=Panel.new()
	toast.name="AchievementUnlocked"
	toast.mouse_filter=Control.MOUSE_FILTER_IGNORE
	toast.add_theme_stylebox_override("panel",ui._style(Color("071c14"),ui.DIM))
	toast.z_index=90
	ui._place(toast,Rect2(788,24,588,128),ui)
	icon(ui,toast,id,Rect2(14,16,96,96),true)
	ui._label(ui.tr("ACH_NEW"),Rect2(128,10,450,30),toast,17,ui.DIM)
	ui._label(ui.tr("BADGE_"+str(id)).to_upper(),Rect2(128,43,450,46),toast,26,ui.GREEN)
	ui._label("PROTOCOL_%03d // COMPLETE" % (id+1),Rect2(128,93,450,25),toast,16,ui.DIM)
	remaining=2.8
static func icon(ui,host: Control,id: int,rect: Rect2,on: bool) -> Icon:
	var art:=Icon.new()
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	art.index=id
	art.ink=Color("496354") if not on else Color("edc27b") if id in range(18,28) or id in [34,46] else Color("ef7769") if id in [33,37,39] else Color("8fda9d")
	ui._place(art,rect,host)
	return art
func progress(ui,id: int) -> String:
	if earned.has(id): return "100%"
	match id:
		1: return str(ui.tutorial_done)+"/9"
		7: return str(ui.collection.archives.size())+"/3"
		22: return str(flags)+"/100"
		23: return str(safe)+"/1000"
		27: return str(boss_count())+"/10"
		30: return str(best_sector)+"/25"
		31: return str(ui.collection.trials.size())+"/8"
		32: return str(ui.collection.archives.size()+ui.collection.trials.size()+ui.ending_gallery.size())+"/14"
		36: return str(ui.ending_gallery.size())+"/3"
	return "—"
func select(ui,group: int,offset: int):
	category=group
	start=offset
	ui._show("achievements")
func build(ui):
	var parent: Control=ui.page
	for i in range(6):
		var tab: Button=ui._button("%02d  %s" % [i+1,ui.tr("ACH_"+str(i))],Rect2(78,196+i*99,332,77),parent,select.bind(ui,i,0),23)
		if category==i:
			tab.add_theme_stylebox_override("normal",ui._style(Color("234739"),ui.GREEN))
	var first: int=GROUPS[category]+start
	var end: int=GROUPS[category+1]
	for id in range(first,mini(end,first+5)):
		var y:=181+(id-first)*126
		var on:=earned.has(id)
		var hidden:=id>=33 and not on
		var row: Panel=ui._panel(Rect2(444,y,899,116))
		icon(ui,row,40 if hidden else id,Rect2(10,10,96,96),on)
		ui._label(ui.tr("ACH_HIDDEN" if hidden else "BADGE_"+str(id)),Rect2(126,12,593,40),row,26,ui.GREEN if on else ui.DIM)
		ui._label(progress(ui,id),Rect2(726,12,158,38),row,21,ui.AMBER if on else ui.DIM).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		if not hidden: ui._label(ui.tr("GOAL_"+str(id)),Rect2(126,55,752,55),row,21,ui.GREEN if on else ui.DIM)
	ui._figma_nav(ui.tr("VIS_BACK"),Rect2(78,840,254,60),ui._show.bind("settings"))
	if start>0: ui._button("<",Rect2(450,840,126,60),parent,select.bind(ui,category,start-5))
	if first+5<end: ui._button(">",Rect2(1214,840,126,60),parent,select.bind(ui,category,start+5))
	ui._center("%d / 40" % earned.size(),836,67,28,ui.GREEN)
