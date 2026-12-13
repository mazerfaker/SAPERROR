extends SceneTree
const Economy = preload("res://scripts/run/economy.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var e := Economy.new()
	e.reset(1)
	check(e.credits==30 and e.stock==2,"standard start")
	check(e.reward(1,54,0)==24 and e.credits==54,"clean reward")
	check(e.reward(1,54,0)==0 and e.credits==54,"no duplicate reward")
	e.begin_sector(2)
	check(e.offers().size()==3,"three offers")
	var first: String = e.offers()[0]
	var before: int = e.credits
	check(e.buy(first) and e.credits==before-e.price(first),"module bought")
	check(not e.buy(first),"no duplicates")
	var snapshot: Dictionary = e.snapshot()
	var restored := Economy.new()
	restored.restore(snapshot,2,false)
	check(restored.snapshot()==snapshot,"economy roundtrip")
	e.credits = 500
	e.owned.assign(["XRAY","CHAIN","CAPACITOR"])
	e.stock = 0
	check(not e.buy("CHRONOMANCER"),"module limit")
	e.observe(10,true)
	check(e.stock==2,"combined xray and chain")
	var state: Dictionary = e.move_state()
	e.observe(10,true)
	check(e.stock==4,"second awards")
	e.observe(20,true)
	check(e.stock==4,"sector caps")
	e.restore_move(state)
	check(e.stock==2 and e.xray_awards==1 and e.chain_awards==1,"rewind counters")
	e.observe(10,true)
	check(e.stock==4,"rewind replay no extra stock")
	e.add_stock(100)
	check(e.stock==6 and not e.buy_charge(),"capacity")
	e.begin_sector(3)
	check(e.xray_awards==0 and e.chain_awards==0,"sector counters reset")
	check(e.reward(3,54,1)==18,"damaged reward")
	e.owned.clear()
	e.stock = 0
	before = e.credits
	check(e.buy_charge() and e.stock==1 and e.credits==before-12,"charge purchase")
	before = e.credits
	check(e.reroll() and e.credits==before-8 and e.reroll_price()==12,"reroll")
	var simple:=Economy.new()
	simple.reset(0)
	simple.streamlined=true
	simple.credits=500
	simple.begin_sector(2)
	check(simple.slot_limit()==3 and simple.offers().size()==2,"simple shop slots and offers")
	for sector in range(2,11):
		simple.begin_sector(sector)
		for id in simple.offers(): check(Economy.SIMPLE_MODULES.has(id),"simple offer pool")
	check(not simple.buy_charge() and not simple.buy_shield() and not simple.reroll(),"no optional resource management")
	simple.owned.assign(["ASSISTANT","CHRONOMANCER","SECOND_LIFE"])
	var replacement: String=simple.offers()[0]
	var locked_snapshot: Dictionary=simple.snapshot()
	check(not simple.buy(replacement) and simple.shop_locked() and simple.snapshot()==locked_snapshot,"three permanent slots")
	var scene: PackedScene = load("res://scenes/game/gameplay.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	var ui = game.ui
	ui._start_profile(1)
	ui._reveal(0)
	check(ui.economy.credits==30 and ui.economy.stock==2,"UI start")
	if ui.board!=null and not ui.board.finished():
		ui._begin_protocol()
		ui._process(4.0)
		check(ui.pending_sector and ui.economy.credits==54,"shared K30 reward")
		ui._process(2.0)
		check(ui.sector_number==2 and ui._shop_available(),"K30 next sector shop available")
		ui._show("shop")
		check(ui.screen=="shop","shop UI")
		var id: String = ui.economy.offers()[0]
		ui._buy_module(id)
		check(ui.economy.owned.has(id),"UI purchase")
		ui.economy.owned.assign(["XRAY","CHAIN","CAPACITOR"])
		ui.economy.credits=500
		ui._show("shop")
		var blocked_id: String=ui.economy.offers()[0]
		var blocked:=ui.page.find_child("ModuleOffer_"+blocked_id,true,false) as Button
		check(is_instance_valid(blocked) and blocked.disabled,"full shop visually disabled")
		ui._buy_module(blocked_id)
		check(ui.screen=="shop" and ui.economy.owned.size()==3 and ui.economy.credits==500,"no replacement screen or expense")
		ui._show("game")
		ui._reveal(0)
		check(not ui._shop_available(),"shop blocked during sector")
	else: check(false,"nonvacuous active field")
	game.queue_free()
	var draft:=Economy.new()
	draft.reset(1)
	draft.choice_mode=true
	draft.begin_sector(2)
	draft.prepare_rewards(1702,true)
	check(draft.reward_choices.size()==3 and draft.credits==0,"three free rewards")
	var picked: String=draft.reward_choices[0]
	var alternative: String=draft.reward_choices[1]
	check(draft.select_reward(picked) and draft.select_reward(alternative) and draft.pending_reward==alternative and draft.chosen_reward.is_empty() and draft.owned.is_empty(),"editable selection without benefits")
	var provisional:=Economy.new()
	provisional.reset(1)
	provisional.restore(draft.snapshot(),2,false)
	check(provisional.pending_reward==alternative and provisional.chosen_reward.is_empty() and provisional.owned.is_empty(),"pending selection roundtrip")
	check(provisional.select_reward(picked) and provisional.claim_reward(picked) and provisional.pending_reward.is_empty() and not provisional.select_reward(alternative) and not provisional.claim_reward(alternative),"confirmation locks exactly one reward")
	check(draft.select_reward(picked) and draft.claim_reward(picked) and not draft.claim_reward(alternative),"only one confirmed selection")
	check(not draft.buy("ASSISTANT") and not draft.buy_charge() and not draft.reroll() and not draft.buy_shield(),"no purchases in draft mode")
	var saved_draft: Dictionary=draft.snapshot()
	var resumed_draft:=Economy.new()
	resumed_draft.reset(1)
	resumed_draft.restore(saved_draft,2,false)
	check(resumed_draft.choice_mode and resumed_draft.chosen_reward==picked and resumed_draft.reward_choices==draft.reward_choices and not resumed_draft.claim_reward(draft.reward_choices[1]),"selection persists without duplication")
	check(resumed_draft.reward(2,54,0)==0 and resumed_draft.credits==0,"no credit reward")
	resumed_draft.begin_sector(3)
	resumed_draft.prepare_rewards(1703,false)
	check(resumed_draft.chosen_reward.is_empty() and resumed_draft.owned.is_empty() and resumed_draft.reward_choices.size()==3 and not resumed_draft.reward_choices.has("REPAIR"),"next sector expires boost and grants new choice")
	print("ECONOMY_QA checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
