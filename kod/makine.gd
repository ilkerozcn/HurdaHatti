extends "res://kod/robotlar.gd"
# =====================================================================
#  HURDA HATTI — MAKİNE
#  Slot makinesi: çevirme, hatlar, tekme, toplama, çipler.
# =====================================================================

# ================================================================ SLOT MACHINE
func spin_cost() -> int:
	var base: int = SPIN_COSTS[mini(spins_used, SPIN_COSTS.size() - 1)] + 3 * (wave - 1)
	if chips.has("cheap"):
		base = int(round(base * 0.75))
	return base


func spins_total() -> int:
	return spins_max + 2 * chip_count("spins") + spins_bonus


func spin_block() -> String:
	if state != "prep":
		return "Savaş sürerken makine kilitli."
	if spins_used >= spins_total():
		return "Bu dalganın çevirme hakları bitti."
	if bench_free() <= 0:
		return "Raf dolu. Robot yerleştir, emdir ya da sat."
	if gold < spin_cost():
		return "Yeterli hurdan yok."
	return ""


func roll_symbol(hot: int) -> int:
	if chips.has("joker") and rng.randf() < 0.07:
		return JOKER
	var hc := hot_chance + 0.05 * chip_count("hot")
	if hot >= 0 and rng.randf() < hc:
		return hot
	return roster[rng.randi_range(0, 5)]


func spin() -> void:
	if reel == "pending" or reel == "spinning" or spin_block() != "":
		return
	var cost := spin_cost()
	gold -= cost
	last_cost = cost
	spins_used += 1
	total_spins += 1
	var hot: int = roster[rng.randi_range(0, 5)]
	joker_cls = roster[rng.randi_range(0, 5)]
	spin_seed = rng.randi_range(0, 99999)
	for c in 3:
		for r in 3:
			grid[c][r] = roll_symbol(hot)
	lines.clear()
	reel = "spinning"
	reel_t = [0.5, 0.75, 1.0]
	reel_stop = [9.0, 9.0, 9.0]
	var pairs := 0
	for L in LINES:
		if L[0].x == 0 and L[1].x == 1:
			var a: int = grid[0][L[0].y]
			var b: int = grid[1][L[1].y]
			if a == b or a == JOKER or b == JOKER:
				pairs += 1
	tension = pairs >= 2
	if tension:
		reel_t[2] += 0.5
	lever = 1.0
	sfx("lever")
	if tut_step == 0:
		tut_step = 1


func quick_stop() -> void:
	if reel != "spinning":
		return
	for c in 3:
		if reel_t[c] > 0.0:
			reel_t[c] = minf(reel_t[c], 0.04 + c * 0.07)


func strip_sym(c: int, i: int) -> int:
	return roster[int(absf(sin(float(i) * 12.9898 + c * 78.233 + spin_seed * 0.0173)) * 43758.5453) % 6]


func cell_in_lines(c: int, r: int) -> bool:
	for L in lines:
		for p in LINES[L.i]:
			if p.x == c and p.y == r:
				return true
	return false


func upd_reels(delta: float) -> void:
	for c in 3:
		reel_kick[c] = maxf(0.0, reel_kick[c] - delta)
		reel_stop[c] += delta
	if reel != "spinning":
		return
	var done := true
	for c in 3:
		if reel_t[c] > 0.0:
			reel_t[c] -= delta
			reel_pos[c] += delta * 16.0
			if reel_t[c] <= 0.0:
				reel_stop[c] = 0.0
				sfx("stop")
				shake = maxf(shake, 1.5)
			else:
				done = false
	tick_t -= delta
	if tick_t <= 0.0 and not done:
		var tense: bool = tension and reel_t[0] <= 0.0 and reel_t[1] <= 0.0
		tick_t = 0.035 if tense else 0.06
		sfx("tick")
	if done:
		reel = "pending"
		eval_lines()
		line_reveal = 0.0
		if lines.size() > 0:
			sfx("coin")
			if lines.size() >= 2:
				flash_white = 0.18


func eval_lines() -> void:
	lines.clear()
	for i in LINES.size():
		var cls := -1
		var ok := true
		for p in LINES[i]:
			var s: int = grid[p.x][p.y]
			if s == JOKER:
				continue
			if cls == -1:
				cls = s
			elif cls != s:
				ok = false
				break
		if ok:
			if cls == -1:
				cls = joker_cls
			lines.append({"i": i, "cls": cls, "diag": i >= 6})


func kick(c: int) -> void:
	if reel != "pending" or state != "prep":
		return
	if kicks_left > 0:
		kicks_left -= 1
	elif gold >= KICK_COST:
		gold -= KICK_COST
	else:
		sfx("bad")
		return
	grid[c][2] = grid[c][1]
	grid[c][1] = grid[c][0]
	grid[c][0] = roll_symbol(-1)
	reel_kick[c] = 0.16
	eval_lines()
	sfx("stop")
	if lines.size() > 0:
		sfx("coin")


func sym_count(sym: int) -> int:
	var n := 0
	for c in 3:
		for r in 3:
			if grid[c][r] == sym:
				n += 1
	return n


func press(sym: int) -> void:
	if reel != "pending" or press_left <= 0 or sym_count(sym) < 2:
		return
	press_left -= 1
	for c in 3:
		for r in 3:
			if grid[c][r] == sym:
				grid[c][r] = roll_symbol(-1)
		reel_kick[c] = 0.16
	eval_lines()
	shake = 4.0
	sfx("boom")


func collect() -> void:
	if reel != "pending":
		return
	var free := bench_free()
	var got := 0
	var best := 0
	for L in lines:
		if got >= free:
			break
		var rar := roll_rarity()
		if L.diag and chips.has("diag"):
			rar = mini(4, rar + 1)
		var r := new_robot(L.cls, rar)
		r.slot = first_free_slot()
		robots.append(r)
		best = maxi(best, rar)
		var a := Vector2.ZERO
		for p in LINES[L.i]:
			a += REEL_O + Vector2(p.x * RCELL + RCELL * 0.5, p.y * RCELL + RCELL * 0.5)
		a /= 3.0
		r.born = t + 0.5 + got * 0.12
		ui_fx.append({"k": "fly", "cls": L.cls, "rar": rar, "a": a, "b": slot_rect(r.slot).get_center() + Vector2(0, -8), "t": -got * 0.12, "dur": 0.5, "done": false})
		got += 1
	if lines.is_empty():
		var ref := int(last_cost * 0.3)
		gold += ref
		add_text(REEL_O + Vector2(144, 150), "Hat yok: +%d iade" % ref, C_DIM, 16)
	else:
		sfx("win")
		if best >= 3:
			sfx("level")
			flash_white = 0.35
			show_banner("%s robot çıktı!" % RAR[best][0].to_upper(), RAR[best][1])
		if got < lines.size():
			show_banner("Raf doldu, %d robot kayboldu." % (lines.size() - got), C_RED)
	flash_lines = lines.duplicate()
	line_flash = 0.7
	lines.clear()
	reel = "idle"
	if tut_step == 1:
		tut_step = 2
	if total_spins >= next_chip_at:
		open_chip()


func give_robot(cls: int, rar: int) -> void:
	var sl := first_free_slot()
	if sl < 0:
		gold += 30
		show_banner("Raf dolu! Robot 30 hurdaya satıldı.", C_RED)
		return
	var r := new_robot(cls, rar)
	r.slot = sl
	r.born = t + 0.5
	robots.append(r)
	ui_fx.append({"k": "fly", "cls": cls, "rar": rar, "a": Vector2(640, 300), "b": slot_rect(sl).get_center() + Vector2(0, -8), "t": 0.0, "dur": 0.5, "done": false})
	show_banner("%s %s orduna katıldı!" % [RAR[rar][0], CLS[cls].name], RAR[rar][1])


func open_chip(advance := true) -> void:
	var pool: Array = []
	for ch in CHIPS:
		if chip_count(ch.id) < ch.max:
			pool.append(ch.id)
	pool.shuffle()
	if advance:
		next_chip_at += chip_gap
		chip_gap += 1
	if pool.is_empty():
		return
	modal_data = pool.slice(0, 3 + up("chip"))
	modal = "chip"
	sfx("level")


func chip_def(id: String) -> Dictionary:
	for ch in CHIPS:
		if ch.id == id:
			return ch
	return {}


func take_chip(id: String) -> void:
	chips[id] = chip_count(id) + 1
	match id:
		"reactor":
			reactor_max += 40.0
			reactor_hp = reactor_max
		"field":
			field_limit += 1
		"bench":
			bench_cap += 2
		"kick":
			kicks_free += 1
			kicks_left += 1
		"press":
			press_left += 1
	modal = ""
	modal_data = null
	show_banner("Çip takıldı: %s" % chip_def(id).name, C_BLUE)
	sfx("coin")


# ================================================================ INPUT
func reel_cell_at(p: Vector2) -> Vector2i:
	var q := (p - REEL_O) / RCELL
	if q.x < 0 or q.y < 0 or q.x >= 3 or q.y >= 3:
		return Vector2i(-1, -1)
	return Vector2i(int(q.x), int(q.y))
