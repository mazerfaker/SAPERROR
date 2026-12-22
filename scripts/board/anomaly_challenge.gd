extends RefCounted
# Authored challenge state, independent of campaign HP, economy and saves.
const Board = preload("res://scripts/board/state.gd")
const Validator = preload("res://scripts/solver/validator.gd")
const Rules = preload("res://scripts/board/rules.gd")
const Tools = preload("res://scripts/board/onboarding_tools.gd")
const Protocol = preload("res://scripts/ui/protocol_k30.gd")
const SIZE := 5
const FIRST := 12
const MASK_A := [0,1,14,21]
const MASK_B := [0,2,10,19]
const KINDS := ["LOOP","DOUBLE","WATCHER","LIAR","MIMIC","NULL","INSTABILITY","MAGNET"]

const NULL_ZONE := [0,1,2,3,4,9,14,19,20,21,22,23,24]
const MAGNET_SWAP := Vector2i(1,2)
const MAGNET_MASK := [0,2,14,21]
const EXTRA_KINDS := ["LOOP_B","ADMIN_LINK","REWRITE"]
var kind: String = "LOOP"
var starting_hp: int=3
var boards: Array[Board] = []
var certificates: Array[Dictionary] = []
var active_layer: int = 0
var actions: int = 0
var valid: bool = false
var loop_done: bool = false
var loop_zone: Array[int] = [0,1,2,3,4,5,6,7,8,9]
var checkpoint: PackedInt32Array
var notice: String = ""
var watcher_groups: Array[PackedInt32Array] = []
var watcher_log: Dictionary = {}
var watcher_closed: bool = false
var journal_open: bool = false
var magnet_committed: bool = false
var magnet_pairs: Array[PackedInt32Array]=[]
var magnet_mask: PackedByteArray
var instability_triggered: bool = false
var scan_used: bool = false
var scan_cell: int = -1
var reworked: bool=false
var rework_phase: int=0
var corruption: Dictionary={}
var corruption_until: int=0
var reopened: Dictionary={}
var initial_open: PackedInt32Array
var boost: String=""
var shield_used: bool=false
var stabilized: bool=false
var manual_block:=false
var extra_heart:=false
var undo_state: Dictionary={}
func capture_move() -> Dictionary:
	var state: Dictionary={}
	for key in ["actions","loop_done","notice","watcher_closed","instability_triggered","scan_cell","rework_phase","corruption_until","next_lie","shield_used","manual_block","extra_heart"]:
		state[key]=get(key)
	for key in ["corruption","reopened","mimic_hits"]:
		state[key]=get(key).duplicate()
	var b:=board()
	state["field"]=[active_layer,b.cells.duplicate(),b.hp,b.hits,b.opened,b.rule,liar_rng.state]
	return state
func undo_move() -> void:
	if undo_state.is_empty(): return
	var f: Array=undo_state["field"]
	active_layer=f[0]
	var b:=board()
	b.cells=f[1]
	b.hp=f[2]
	b.hits=f[3]
	b.opened=f[4]
	b.rule=f[5]
	liar_rng.state=f[6]
	undo_state.erase("field")
	for key in undo_state: set(key,undo_state[key])
	undo_state.clear()
func block_effect() -> bool:
	if done() or manual_block: return false
	undo_state.clear()
	if not corruption.is_empty(): corruption.clear()
	elif kind=="MIMIC":
		if mimic_decoys.is_empty() and mimic_hits.is_empty(): return false
		mimic_decoys.clear()
		mimic_hits.clear()
	elif kind=="NULL":
		if stabilized: return false
		stabilized=true
	elif kind=="MAGNET":
		if magnet_committed: return false
		magnet_committed=true
	elif kind=="DOUBLE" or kind=="REWRITE":
		if extra_heart: return false
		extra_heart=true
	elif kind=="INSTABILITY":
		if instability_triggered and board().rule==Rules.Rule.CLASSIC: return false
		instability_triggered=true
		board().rule=Rules.Rule.CLASSIC
	elif kind=="WATCHER" and not reworked:
		if stabilized: return false
		watcher_closed=false
		stabilized=true
	elif kind=="LOOP" and loop_done: return false
	else: manual_block=true
	return true
var hints_remaining: int=0
var liar_rng := RandomNumberGenerator.new()
var next_lie: int = 1
var hardcore: bool = false
var mimic_hits: Array[int] = []
var mimic_decoys: Array[int] = []

func _reset_lies(seed_value: int) -> void:
	corruption.clear()
	liar_rng.seed=hash("LIAR:%d" % seed_value)
	next_lie=liar_rng.randi_range(1,4)

func _distort_pair() -> void:
	next_lie=actions+liar_rng.randi_range(1,4)
	var b:=board()
	var exposed: Array[int]=[]
	var covered: Array[int]=[]
	for i in range(b.cells.size()):
		if b.cells[i]==Board.Cell.OPEN: exposed.append(i)
		elif hardcore and b.cells[i]==Board.Cell.CLOSED and b._mask[i]==0: covered.append(i)
	var previous:=corruption.keys()
	corruption.clear()
	# Replace the previous pair. Hidden distortions become visible on reveal.
	for j in range(2):
		var pool: Array[int]=covered if j==1 and not covered.is_empty() else exposed
		if pool.is_empty(): break
		var choices:=pool.filter(func(i): return not previous.has(i))
		if choices.is_empty(): choices=pool
		var pick: int=choices[liar_rng.randi_range(0,choices.size()-1)]
		pool.erase(pick)
		corruption[pick]="LIAR"
	notice="RC7_LIAR_EVENT"

func _is_magnet_cell(index: int) -> bool:
	for pair in magnet_pairs:
		if pair.has(index): return true
	return false
func _build_magnet_pairs(seed_value: int) -> bool:
	var current: Board=board()
	var candidates: Array[Vector2i]=[]
	for index in range(current.cells.size()):
		if current.cells[index]!=Board.Cell.CLOSED: continue
		if index%SIZE<SIZE-1 and current.cells[index+1]==Board.Cell.CLOSED: candidates.append(Vector2i(index,index+1))
		if index/SIZE<SIZE-1 and current.cells[index+SIZE]==Board.Cell.CLOSED: candidates.append(Vector2i(index,index+SIZE))
	if candidates.size()<2: return false
	var rng:=RandomNumberGenerator.new()
	if seed_value<0: rng.randomize()
	else: rng.seed=seed_value
	for attempt in range(256):
		var pool: Array[Vector2i]=candidates.duplicate()
		for i in range(pool.size()-1,0,-1):
			var j: int=rng.randi_range(0,i)
			var swap: Vector2i=pool[i]
			pool[i]=pool[j]
			pool[j]=swap
		var target: int=rng.randi_range(2,6)
		var chosen: Array[PackedInt32Array]=[]
		var used: Dictionary={}
		for candidate in pool:
			if used.has(candidate.x) or used.has(candidate.y): continue
			chosen.append(PackedInt32Array([candidate.x,candidate.y]))
			used[candidate.x]=true
			used[candidate.y]=true
			if chosen.size()>=target: break
		if chosen.size()!=target: continue
		var alternate_mask: PackedByteArray=current._mask.duplicate()
		var changed: bool=false
		for pair in chosen:
			var mine_a: int=alternate_mask[pair[0]]
			var mine_b: int=alternate_mask[pair[1]]
			alternate_mask[pair[0]]=mine_b
			alternate_mask[pair[1]]=mine_a
			if mine_a!=mine_b: changed=true
		if not changed: continue
		var alternate:=Board.new(SIZE,SIZE,alternate_mask,starting_hp)
		alternate.reveal(FIRST)
		if alternate.finished(): continue
		var proof: Dictionary=Validator.certify(SIZE,SIZE,alternate_mask,FIRST,[Rules.Rule.CLASSIC])
		if proof.is_empty(): continue
		magnet_pairs=chosen
		magnet_mask=alternate_mask
		certificates.append(proof)
		return true
	# Keep a certified fallback so an unlucky seed never makes the trial unavailable.
	var fallback_mask: PackedByteArray=current._mask.duplicate()
	var fallback_proof: Dictionary={}
	magnet_pairs.clear()
	var fallback_used: Dictionary={}
	# Pick an actual certified mine/safe swap; additional pairs must be disjoint.
	for candidate in candidates:
		if fallback_mask[candidate.x]==fallback_mask[candidate.y]: continue
		var trial_mask: PackedByteArray=fallback_mask.duplicate()
		trial_mask[candidate.x]=fallback_mask[candidate.y]
		trial_mask[candidate.y]=fallback_mask[candidate.x]
		var proof: Dictionary=Validator.certify(SIZE,SIZE,trial_mask,FIRST,[Rules.Rule.CLASSIC])
		if proof.is_empty(): continue
		var alternate:=Board.new(SIZE,SIZE,trial_mask,starting_hp)
		alternate.reveal(FIRST)
		if alternate.finished(): continue
		fallback_mask=trial_mask
		fallback_proof=proof
		magnet_pairs.append(PackedInt32Array([candidate.x,candidate.y]))
		fallback_used[candidate.x]=true
		fallback_used[candidate.y]=true
		break
	if fallback_proof.is_empty(): return false
	var fallback_pool: Array[Vector2i]=candidates.duplicate()
	for i in range(fallback_pool.size()-1,0,-1):
		var j: int=rng.randi_range(0,i)
		var swap: Vector2i=fallback_pool[i]
		fallback_pool[i]=fallback_pool[j]
		fallback_pool[j]=swap
	for candidate in fallback_pool:
		if fallback_used.has(candidate.x) or fallback_used.has(candidate.y): continue
		if fallback_mask[candidate.x]!=fallback_mask[candidate.y]: continue
		magnet_pairs.append(PackedInt32Array([candidate.x,candidate.y]))
		fallback_used[candidate.x]=true
		fallback_used[candidate.y]=true
		if magnet_pairs.size()>=6: break
	if magnet_pairs.size()<2: return false
	magnet_mask=fallback_mask
	certificates.append(fallback_proof)
	return true
func make_mask(mines: Array) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(SIZE*SIZE)
	for i in mines: mask[int(i)]=1
	return mask
func add_board(mines: Array) -> bool:
	var mask: PackedByteArray = make_mask(mines)
	var proof: Dictionary = Validator.certify(SIZE,SIZE,mask,FIRST,[Rules.Rule.CLASSIC])
	if proof.is_empty(): return false
	var b := Board.new(SIZE,SIZE,mask,starting_hp)
	b.reveal(FIRST)
	boards.append(b)
	certificates.append(proof)
	return not b.finished()
# Once CROSS is permanent, the initial open area must support a CROSS-only solve.
func _cross_solvable(mask: PackedByteArray) -> bool:
	var probe:=Board.new(SIZE,SIZE,mask,1)
	probe.reveal(FIRST)
	probe.rule=Rules.Rule.CROSS
	for step in range(SIZE*SIZE):
		if probe.won(): return true
		var proof:=Tools.safe_hint(probe.observation([Rules.Rule.CROSS]))
		if proof.is_empty(): return false
		probe.reveal(proof["cell"])
	return false

func _seeded_mask(seed_value: int, salt: int, excluded: Array, fallback: Array) -> Array:
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash("%d:%d:%s" % [seed_value,salt,kind])
	var safe: Array[int]=Rules.neighbors(SIZE,SIZE,FIRST,Rules.Rule.CLASSIC)
	safe.append(FIRST)
	var allowed: Array[int]=[]
	for i in range(SIZE*SIZE):
		if not safe.has(i): allowed.append(i)
	for attempt in range(256):
		var pool: Array[int]=allowed.duplicate()
		var mines: Array=[]
		for j in range(4):
			var k: int=rng.randi_range(j,pool.size()-1)
			var swap: int=pool[j]
			pool[j]=pool[k]
			pool[k]=swap
			mines.append(pool[j])
		mines.sort()
		if mines==excluded: continue
		var mask: PackedByteArray=make_mask(mines)
		var candidate:=Board.new(SIZE,SIZE,mask,starting_hp)
		candidate.reveal(FIRST)
		if candidate.finished(): continue
		if kind=="WATCHER" and candidate.opened<6: continue
		if kind=="INSTABILITY" and not _cross_solvable(mask): continue
		if kind=="MAGNET" and candidate.opened>15: continue
		if Validator.certify(SIZE,SIZE,mask,FIRST,[Rules.Rule.CLASSIC]).is_empty(): continue
		return mines
	return fallback.duplicate()

func start(next_kind: String, integrity: int=3, seed_value: int=-1, excluded: Array=[]) -> bool:
	manual_block=false
	extra_heart=false
	stabilized=false
	undo_state.clear()
	reworked=false
	mimic_hits.clear()
	mimic_decoys.clear()
	_reset_lies(seed_value)
	kind = next_kind
	starting_hp=clampi(integrity,1,5)
	boards.clear()
	certificates.clear()
	active_layer=0
	actions=0
	loop_done=false
	notice=""
	watcher_groups.clear()
	watcher_log.clear()
	watcher_closed=false
	journal_open=false
	magnet_committed=false
	magnet_pairs.clear()
	magnet_mask.clear()
	instability_triggered=false
	scan_used=false
	scan_cell=-1
	valid=false
	loop_zone.assign([15,16,17,18,19,20,21,22,23,24] if kind=="LOOP_B" else [0,1,2,3,4,5,6,7,8,9])
	if kind not in KINDS and kind not in EXTRA_KINDS: return false
	var selected_mask: Array=MASK_B if kind in ["LOOP_B","REWRITE"] else MASK_A
	if seed_value>=0 and kind in KINDS+["LOOP_B","REWRITE"]:
		selected_mask=_seeded_mask(seed_value,0,excluded,selected_mask)
	if kind=="DOUBLE":
		var second_mask: Array=MASK_B
		if seed_value>=0:
			second_mask=_seeded_mask(seed_value,1,selected_mask,MASK_B)
		if not add_board(selected_mask) or not add_board(second_mask): return false
	else:
		if not add_board(selected_mask): return false
	if kind=="ADMIN_LINK": board().configure_portal(0,24)
	if kind=="MAGNET":
		if not _build_magnet_pairs(seed_value): return false
	checkpoint=board().cells.duplicate()
	if kind=="WATCHER":
		var open_ids: Array[int] = []
		for i in range(board().cells.size()):
			if board().cells[i]==Board.Cell.OPEN: open_ids.append(i)
		if open_ids.size()<6: return false
		for group in range(3):
			var pair := PackedInt32Array([open_ids[group*2],open_ids[group*2+1]])
			watcher_groups.append(pair)
			for index in pair: watcher_log[index]=board().clue(index,0)
	if kind=="MIMIC":
		for i in range(board().cells.size()):
			if board().cells[i]==Board.Cell.OPEN and board().clue(i,0)>0:
				mimic_decoys.append(i)
				if mimic_decoys.size()==2: break
	valid=true
	return true
# New story encounters are certified CLASSIC boards, not authored sensor puzzles.
func start_reworked(next_kind: String, integrity: int, profile: int, seed_value: int, reward_id: String) -> bool:
	manual_block=false
	extra_heart=false
	stabilized=false
	undo_state.clear()
	reworked=true
	hardcore=profile==3
	_reset_lies(seed_value)
	kind=next_kind
	starting_hp=clampi(integrity,1,5)
	boards.clear()
	certificates.clear()
	active_layer=0
	actions=0
	valid=false
	notice=""
	rework_phase=0
	corruption.clear()
	corruption_until=0
	reopened.clear()
	loop_done=false
	boost=reward_id
	shield_used=false
	stabilized=false
	hints_remaining=2 if boost=="ASSISTANT" else 0
	scan_cell=-1
	if kind not in ["WATCHER","LIAR","LOOP","ADMIN"]: return false
	var side: int=12 if kind=="ADMIN" else 8
	var density: int=int(([18,22,26,28] if kind=="ADMIN" else [8,10,12,14])[clampi(profile,0,3)])
	var first: int=side*(side/2)+side/2
	var safe: Array[int]=Rules.neighbors(side,side,first,Rules.Rule.CLASSIC)
	safe.append(first)
	var allowed: Array[int]=[]
	for i in range(side*side):
		if not safe.has(i): allowed.append(i)
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash("%s:%d:%d" % [kind,seed_value,profile])
	var rules: Array[int]=[Rules.Rule.CLASSIC]
	for attempt in range(64):
		var pool: Array[int]=allowed.duplicate()
		var mask:=PackedByteArray()
		mask.resize(side*side)
		for j in range(density):
			var k: int=rng.randi_range(j,pool.size()-1)
			var swap: int=pool[j]
			pool[j]=pool[k]
			pool[k]=swap
			mask[pool[j]]=1
		var candidate:=Board.new(side,side,mask,starting_hp)
		candidate.reveal(first)
		if candidate.finished() or candidate.opened>(side*side-density)*(0.30 if kind=="ADMIN" else 0.55): continue
		var proof: Dictionary=Validator.certify(side,side,mask,first,rules)
		if proof.is_empty(): continue
		boards.append(candidate)
		certificates.append(proof)
		initial_open=candidate.cells.duplicate()
		valid=true
		return true
	# Bounded certified fallback: edge bands with an isolated interior mine.
	for offset in range(side):
		var mask:=PackedByteArray()
		mask.resize(side*side)
		var count: int=0
		for step in range(side*side):
			var i: int=posmod(step+offset,side*side)
			if safe.has(i) or i==0 or count>=density-1: continue
			mask[i]=1
			count+=1
		var last: int=side*(side-2)+side-2
		if safe.has(last) or mask[last]!=0 or count!=density-1: continue
		mask[last]=1
		var candidate:=Board.new(side,side,mask,starting_hp)
		candidate.reveal(first)
		if candidate.finished(): continue
		var proof: Dictionary=Validator.certify(side,side,mask,first,rules)
		if proof.is_empty(): continue
		boards.append(candidate)
		certificates.append(proof)
		initial_open=candidate.cells.duplicate()
		valid=true
		return true
	return false
func effect_kind() -> String:
	return ["WATCHER","LIAR","LOOP"][rework_phase] if kind=="ADMIN" else kind
func restore_signal() -> bool:
	if not reworked or corruption.is_empty() or done(): return false
	corruption.clear()
	notice="RC7_SIGNAL_RESTORED"
	return true
func reward_hint() -> bool:
	if not reworked or not valid or done() or hints_remaining<=0: return false
	var proof: Dictionary=Tools.safe_hint(board().observation([Rules.Rule.CLASSIC]))
	if proof.is_empty(): return false
	scan_cell=int(proof["cell"])
	hints_remaining-=1
	notice="CH_SCAN_FOUND"
	return true
func display_clue(index: int) -> String:
	var number: int=board().clue(index,board().rule)
	if corruption.get(index,"")=="LIAR" or (kind=="MIMIC" and index in mimic_decoys and not done()):
		return str((number+1)%(board().neighbors(index,board().rule).size()+1))
	return str(number)
func _rework_act(index: int, flag: bool, chord: bool) -> bool:
	var b: Board=board()
	if chord and corruption.has(index): return false
	var before: PackedInt32Array=b.cells.duplicate()
	var before_hits: int=b.hits
	if flag: b.flag(index)
	elif chord: b.chord(index)
	else: b.reveal(index)
	if before==b.cells: return false
	if b.hits>before_hits and boost=="SECOND_LIFE" and not shield_used:
		shield_used=true
		b.hp+=1
		notice="RC7_SHIELD_USED"
	else: notice=""
	if flag: return true
	actions+=1
	scan_cell=-1
	for cell in reopened.keys():
		if b.cells[cell]==Board.Cell.OPEN: reopened.erase(cell)
	if b.finished():
		corruption.clear()
		return true
	if kind!="LIAR" and actions>=corruption_until: corruption.clear()
	if kind=="ADMIN":
		var fraction: float=float(b.opened)/maxi(1,b.cells.size()-b.mine_total)
		var next_phase: int=mini(rework_phase+1,mini(2,floori(fraction*3.0)))
		if next_phase>rework_phase:
			rework_phase=next_phase
			corruption.clear()
			notice="RC7_PHASE_CHANGED"
	var effect: String=effect_kind()
	if kind=="LIAR":
		if actions<next_lie: return true
	elif actions%4!=0 or (effect=="LOOP" and loop_done): return true
	if manual_block or (boost=="STABILIZER" and not stabilized):
		manual_block=false
		stabilized=true
		if kind=="LIAR": next_lie=actions+liar_rng.randi_range(1,4)
		notice="RC7_STABILIZED"
		return true
	if kind=="LIAR":
		_distort_pair()
	elif effect=="LOOP":
		for i in range(b.cells.size()-1,-1,-1):
			if reopened.size()>=2: break
			if b.cells[i]==Board.Cell.OPEN and initial_open[i]!=Board.Cell.OPEN:
				b.cells[i]=Board.Cell.CLOSED
				b.opened-=1
				reopened[i]=true
		loop_done=not reopened.is_empty()
		if loop_done: notice="RC7_LOOP_EVENT"
	else:
		corruption.clear()
		# Only already visible clues are affected; the true board and mine map never change.
		for offset in range(b.cells.size()):
			var i: int=posmod(offset+actions*7,b.cells.size())
			if b.cells[i]==Board.Cell.OPEN and b.clue(i,b.rule)>0:
				corruption[i]=effect
				if corruption.size()>=3: break
		corruption_until=actions+2
		if not corruption.is_empty(): notice="RC7_"+effect+"_EVENT"
	return true
func board() -> Board:
	return boards[active_layer]
func won() -> bool:
	if not valid: return false
	for b in boards:
		if not b.won(): return false
	return true
func lost() -> bool:
	if not valid: return false
	for b in boards:
		if b.hp<=0: return true
	return false
func done() -> bool:
	return won() or lost()
func act(index: int, flag: bool = false, chord: bool = false) -> bool:
	if not valid or done() or not extra_heart: return _act(index,flag,chord)
	var b:=board()
	var hits:=b.hits
	b.hp+=1
	var changed:=_act(index,flag,chord)
	if b.hits>hits: extra_heart=false
	else: b.hp-=1
	return changed
func _act(index: int, flag: bool = false, chord: bool = false) -> bool:
	if not valid or done() or board().finished() or index<0 or index>=board().cells.size(): return false
	if reworked: return _rework_act(index,flag,chord)
	if kind=="MAGNET" and not magnet_committed: return false
	var b: Board = board()
	var before: PackedInt32Array = b.cells.duplicate()
	if flag: b.flag(index)
	elif kind=="MIMIC":
		# A chord can expose multiple mines. Delay all damage until the round ends.
		var hp_before:=b.hp
		var hits_before:=b.hits
		b.hp+=b.mine_total
		if chord: b.chord(index)
		else: b.reveal(index)
		for i in range(b.cells.size()):
			if before[i]==Board.Cell.CLOSED and b.cells[i]==Board.Cell.NEUTRALIZED:
				mimic_hits.append(i)
		b.hp=hp_before
		b.hits=hits_before
		if b.won() and not mimic_hits.is_empty():
			b.hp=0
			b.hits=mimic_hits.size()
	elif chord: b.chord(index)
	else: b.reveal(index)
	if b.cells==before: return false
	if kind!="LIAR" or not flag: actions += 1
	notice=""
	scan_cell=-1
	if kind=="LIAR" and not flag and not b.finished() and actions>=next_lie:
		if manual_block:
			manual_block=false
			next_lie=actions+liar_rng.randi_range(1,4)
		else: _distort_pair()
	if kind=="INSTABILITY" and not instability_triggered and actions>=3 and not b.finished():
		instability_triggered=true
		b.rule=Rules.Rule.CROSS
		notice="CH_INST_SWITCH"
	if kind in ["LOOP","LOOP_B"] and not loop_done and b.hp>0 and (actions>=3 or b.won()):
		if manual_block:
			manual_block=false
			loop_done=true
		else: apply_loop()
	if kind=="WATCHER" and not stabilized and not watcher_closed and actions>=5:
		watcher_closed=true
		notice="CH_WATCHER_CLOSED"
	return true
# Secret K-30 override satisfies authored gates without changing normal moves.
func protocol_complete() -> bool:
	if not valid or lost(): return false
	if kind=="MAGNET" and not magnet_committed and not commit_magnet(): return false
	if kind=="MIMIC": mimic_hits.clear()
	if reworked: corruption.clear()
	if kind in ["LOOP","LOOP_B"]: loop_done=true
	var override:=Protocol.new()
	for b in boards:
		if b.won(): continue
		if not override.prepare(b): return false
		override.advance(b,b.cells.size())
		if not b.won(): return false
	notice=""
	scan_cell=-1
	return won()
func apply_loop() -> void:
	var b: Board = board()
	# Rewind the marked local region only once. Neutralized mines and health are never refunded.
	for i in loop_zone:
		if b.cells[i]==Board.Cell.NEUTRALIZED: continue
		if b.cells[i]==Board.Cell.OPEN and checkpoint[i]!=Board.Cell.OPEN: b.opened-=1
		if b.cells[i]!=Board.Cell.OPEN and checkpoint[i]==Board.Cell.OPEN: b.opened+=1
		b.cells[i]=checkpoint[i]
	loop_done=true
	notice="CH_LOOP_RESET"
func switch_layer() -> void:
	if not valid or done(): return
	if kind=="DOUBLE": active_layer=1-active_layer
	elif kind=="ADMIN_LINK": board().portal_enabled=not board().portal_enabled
	elif kind=="MAGNET": commit_magnet()
func commit_magnet() -> bool:
	# Explicit one-shot exchange before any action. Both endpoint cells are closed.
	if not valid or kind!="MAGNET" or magnet_committed or actions!=0: return false
	var b: Board=board()
	if magnet_pairs.size()<2 or magnet_pairs.size()>6: return false
	for pair in magnet_pairs:
		if pair.size()!=2 or b.cells[pair[0]]!=Board.Cell.CLOSED or b.cells[pair[1]]!=Board.Cell.CLOSED: return false
	if magnet_mask.size()!=SIZE*SIZE: return false
	var alternate := Board.new(SIZE,SIZE,magnet_mask,b.hp)
	alternate.reveal(FIRST)
	if alternate.finished() or alternate.mine_total!=b.mine_total: return false
	boards[0]=alternate
	checkpoint=alternate.cells.duplicate()
	magnet_committed=true
	notice="CH_MAGNET_COMMITTED"
	return true
func optional_scan() -> bool:
	if not valid or kind!="NULL" or done() or scan_used: return false
	var proof: Dictionary=Tools.safe_hint(board().observation([Rules.Rule.CLASSIC]))
	if proof.is_empty():
		notice="CH_SCAN_NONE"
		return false
	var index: int=int(proof["cell"])
	if index in NULL_ZONE and not stabilized:
		notice="CH_NULL_BLOCKED"
		return false
	scan_used=true
	scan_cell=index
	notice="CH_SCAN_FOUND"
	return true
func toggle_journal() -> void:
	if kind=="WATCHER": journal_open=not journal_open
func marker(index: int) -> String:
	if reworked: return str(corruption.get(index,""))
	if kind=="MIMIC" and not done() and (index in mimic_decoys or index in mimic_hits): return "MIMIC"
	if kind=="NULL" and not stabilized and index in NULL_ZONE: return "NULL"
	if kind=="MAGNET" and _is_magnet_cell(index): return "MAGNET"
	if index==scan_cell: return "SCAN"
	if kind=="WATCHER":
		for g in range(watcher_groups.size()):
			if watcher_groups[g].has(index): return "WATCHER G%d" % (g+1)
	if kind=="ADMIN_LINK" and index in [0,24]: return "PORTAL"
	return "LOOP" if kind in ["LOOP","LOOP_B"] and not loop_done and index in loop_zone else ""
func hidden(index: int) -> bool:
	if reworked: return corruption.get(index,"")=="WATCHER"
	return kind=="WATCHER" and watcher_closed and watcher_log.has(index)
# Visible labels refer to public evidence, not hidden mine data.
func badge(index: int) -> String:
	if reworked:
		if index==scan_cell: return "✓"
		if corruption.has(index) and board().cells[index]==Board.Cell.OPEN: return "!"
		if reopened.has(index): return "↺"
		return ""
	if kind=="ADMIN_LINK" and index in [0,24]: return "⚑"
	if kind=="MAGNET" and _is_magnet_cell(index): return "M"
	if kind=="WATCHER":
		for g in range(watcher_groups.size()):
			for j in range(watcher_groups[g].size()):
				if watcher_groups[g][j]==index: return "ABCDEF".substr(g*2+j,1)
	if kind=="LIAR" and corruption.has(index) and board().cells[index]==Board.Cell.OPEN: return "!"
	if index==scan_cell: return "✓"
	if not marker(index).is_empty():
		if kind=="NULL": return "N"
		if kind=="MIMIC": return "~"
		if kind in ["LOOP","LOOP_B"]: return "L"
	return ""
func cell_description(index: int) -> String:
	if reworked:
		if corruption.has(index): return tr("RC7_SIGNAL_HELP")
		if reopened.has(index): return tr("RC7_LOOP_SAFE")
		if index==scan_cell: return tr("CH_SCAN_FOUND")
		return ""
	var tag: String=badge(index)
	if kind=="ADMIN_LINK" and tag=="⚑": return tr("PORTAL_EXPLAIN_ON" if board().portal_enabled else "PORTAL_EXPLAIN_OFF")
	if kind=="MAGNET" and tag=="M": return tr("CH_MAGNET_COMMITTED" if magnet_committed else "CH_MAGNET_WARNING")
	if kind=="WATCHER" and not tag.is_empty():
		return tr("CH_WATCHER_SAVED") % [tag,watcher_log[index]] if journal_open else tr("CH_WATCHER_MARK") % tag
	if kind=="LIAR" and tag=="!": return tr("LIAR_STATUS")
	if index==scan_cell: return tr("CH_SCAN_FOUND")
	if not tag.is_empty():
		if kind=="NULL": return tr("CH_NULL_STATUS")
		if kind=="MIMIC": return tr("CH_MIMIC_STATUS")
		if kind in ["LOOP","LOOP_B"]: return tr("CH_LOOP_COUNT")+" "+str(maxi(0,3-actions))
	return ""
func details() -> String:
	if reworked:
		if kind=="LIAR": return tr("LIAR_HARD" if hardcore else "LIAR_STATUS")
		var prefix: String=tr("RC7_PHASE") % [rework_phase+1,effect_kind()]+"\n" if kind=="ADMIN" else ""
		return prefix+tr("RC7_BOSS_"+effect_kind())
	if kind=="MIMIC": return tr("MIMIC_LOST" if lost() else "CH_MIMIC_STATUS")
	if kind=="NULL": return tr("CH_NULL_STATUS")+"\n"+(tr("CH_SCAN_HIGHLIGHT") if scan_cell>=0 else tr("CH_SCAN_SPENT" if scan_used else "CH_SCAN_READY"))
	if kind=="INSTABILITY": return tr("CH_RULE_CLASSIC" if board().rule==Rules.Rule.CLASSIC else "CH_RULE_CROSS")+"\n"+(tr("CH_INST_SWITCH") if instability_triggered else tr("CH_INST_COUNT")+" "+str(maxi(0,3-actions)))
	if kind=="MAGNET": return tr("CH_MAGNET_COMMITTED" if magnet_committed else "CH_MAGNET_WARNING")
	if kind=="LIAR": return tr("LIAR_HARD" if hardcore else "LIAR_STATUS")
	if kind=="WATCHER":
		var status: String = tr("CH_WATCHER_CLOSED") if watcher_closed else tr("CH_WATCHER_COUNT")+" "+str(maxi(0,5-actions))
		if not journal_open: return status+"\n"+tr("CH_WATCHER_MARKS")
		var lines := PackedStringArray([status,tr("CH_WATCHER_VALUES")])
		for g in range(watcher_groups.size()):
			var pair := PackedStringArray()
			for index in watcher_groups[g]:
				pair.append("%s: %d" % [badge(index),watcher_log[index]])
			lines.append("   ".join(pair))
		return "\n".join(lines)
	if kind=="DOUBLE":
		var lines := PackedStringArray([tr("CH_FIELD_NUMBER") % (active_layer+1)])
		lines.append(tr("CH_FIELDS_PROGRESS") % [boards[0].opened,boards[0].cells.size()-boards[0].mine_total,boards[1].opened,boards[1].cells.size()-boards[1].mine_total])
		return "\n".join(lines)
	if kind=="ADMIN_LINK": return tr("PORTAL_EXPLAIN_ON" if board().portal_enabled else "PORTAL_EXPLAIN_OFF")
	if kind in ["LOOP","LOOP_B"]:
		return tr("CH_LOOP_DONE") if loop_done else tr("CH_LOOP_COUNT")+" "+str(maxi(0,3-actions))
	if kind=="REWRITE": return tr("CH_REWRITE_GOAL")
	return ""
