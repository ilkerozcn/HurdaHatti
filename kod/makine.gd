extends "res://kod/robotlar.gd"
# =====================================================================
#  HURDA HATTI — MAKİNE
#  Hurda Zarları: atış, kilitleme, yeniden atış, toplama, çipler.
#  İç isimler eskiden kaldı: spins_* = atış, kicks_* = bedava yeniden atış.
# =====================================================================

# ================================================================ HURDA ZARLARI
func dice_count() -> int:
	return 6 + up("dice6")


func spin_cost() -> int:
	var base: int = SPIN_COSTS[mini(spins_used, SPIN_COSTS.size() - 1)] + 3 * (wave - 1)
	if chips.has("cheap"):
		base = int(round(base * 0.75))
	return base


func spins_total() -> int:
	return spins_max + 2 * chip_count("spins") + spins_bonus


func spin_block() -> String:
	if state != "prep":
		return "Savaş sürerken zar atılmaz."
	if spins_used >= spins_total():
		return "Bu dalganın atış hakları bitti."
	if bench_free() <= 0:
		return "Raf dolu. Robot yerleştir, emdir ya da sat."
	if gold < spin_cost():
		return "Yeterli hurdan yok."
	return ""


func roll_face() -> int:
	if chips.has("joker") and rng.randf() < 0.07:
		return JOKER
	var hc := hot_chance + 0.05 * chip_count("hot")
	if rng.randf() < hc:
		return dice_hot
	return roster[rng.randi_range(0, 5)]


func die_home(i: int) -> Vector2:
	# tepside iki sıra: üstte 3, altta kalanlar (2 ya da 3)
	var n := dice_count()
	var top := 3
	var row := 0 if i < top else 1
	var k := i if row == 0 else i - top
	var cnt := top if row == 0 else n - top
	var gap := DIE + 14.0
	var x0: float = TRAY.get_center().x - (cnt - 1) * gap * 0.5
	return Vector2(x0 + k * gap, TRAY.position.y + 50.0 + row * (DIE + 14.0))


func die_rect(i: int) -> Rect2:
	var c := die_home(i)
	return Rect2(c - Vector2(DIE, DIE) * 0.5, Vector2(DIE, DIE))


func die_at(p: Vector2) -> int:
	for i in dice_count():
		if die_rect(i).has_point(p):
			return i
	return -1


func reset_dice() -> void:
	var n := dice_count()
	dice.resize(n)
	dice_lock.resize(n)
	dice_t.resize(n)
	dice_land.resize(n)
	dice_vis.resize(n)
	for i in n:
		dice[i] = roster[i % roster.size()]
		dice_lock[i] = false
		dice_t[i] = 0.0
		dice_land[i] = 9.0
		dice_vis[i] = dice[i]
	dice_state = "idle"
	dice_last = []


func start_roll(all: bool) -> void:
	# kilitsiz (ya da hepsi) zarlara yuvarlanma süresi ver; yüzler şimdiden belirlenir
	var k := 0
	for i in dice_count():
		if all:
			dice_lock[i] = false
		if dice_lock[i]:
			continue
		dice[i] = roll_face()
		dice_t[i] = 0.42 + k * 0.11
		dice_vis[i] = roster[rng.randi_range(0, 5)]
		k += 1
	if k > 0:
		dice_state = "rolling"
		sfx("dice")


func spin() -> void:
	# AT: yeni atış
	if dice_state != "idle" or spin_block() != "":
		return
	var cost := spin_cost()
	gold -= cost
	last_cost = cost
	spins_used += 1
	total_spins += 1
	dice_hot = roster[rng.randi_range(0, 5)]
	joker_cls = roster[rng.randi_range(0, 5)]
	dice_lucky = rng.randf() < 0.04 * up("charm")
	kicks_left = kicks_free
	dice_paid = 0
	dice_last = []
	start_roll(true)
	if tut_step == 0:
		tut_step = 1


func dice_reroll_cost() -> int:
	# 0 = bedava (atış başına hak ya da yedek), -1 = artık atılamaz
	if kicks_left > 0 or spare_rerolls > 0:
		return 0
	if dice_paid >= DICE_PAID_MAX:
		return -1
	return KICK_COST


func reroll_block() -> String:
	if dice_state != "pending" or state != "prep":
		return "Önce zar at."
	var locked := 0
	for i in dice_count():
		if dice_lock[i]:
			locked += 1
	if locked >= dice_count():
		return "Tüm zarlar kilitli."
	var c := dice_reroll_cost()
	if c < 0:
		return "Bu atışta yeniden atış kalmadı."
	if gold < c:
		return "Yeterli hurdan yok."
	return ""


func kick(_c := -1) -> void:
	# YENİDEN AT: kilitsiz zarları tekrar yuvarlar
	if reroll_block() != "":
		sfx("bad")
		return
	var c := dice_reroll_cost()
	if kicks_left > 0:
		kicks_left -= 1
	elif spare_rerolls > 0:
		spare_rerolls -= 1
	else:
		gold -= c
		dice_paid += 1
	start_roll(false)


func toggle_lock(i: int) -> void:
	if dice_state != "pending" or i < 0 or i >= dice_count():
		return
	dice_lock[i] = not dice_lock[i]
	sfx("click")


func quick_stop() -> void:
	if dice_state != "rolling":
		return
	for i in dice_count():
		if dice_t[i] > 0.0:
			dice_t[i] = minf(dice_t[i], 0.03 + i * 0.03)


func upd_reels(delta: float) -> void:
	# zar animasyonu (isim eski: oyun döngüsü bunu çağırıyor)
	dice_result_fx = maxf(0.0, dice_result_fx - delta)
	for i in dice_count():
		dice_land[i] += delta
	if dice_state != "rolling":
		return
	dice_flick -= delta
	var flick := dice_flick <= 0.0
	if flick:
		dice_flick = 0.06
	var done := true
	for i in dice_count():
		if dice_t[i] > 0.0:
			dice_t[i] -= delta
			if flick:
				dice_vis[i] = roster[rng.randi_range(0, 5)]
			if dice_t[i] <= 0.0:
				dice_t[i] = 0.0
				dice_land[i] = 0.0
				dice_vis[i] = dice[i]
				sfx("stop")
				shake = maxf(shake, 1.2)
			else:
				done = false
	if done:
		dice_state = "pending"
		if not dice_groups().is_empty():
			sfx("coin")


func dice_groups() -> Array:
	# Aynı sınıftan 3+ zar → grup. Jokerler en kalabalık gruba eklenir.
	# Dönüş: [{cls, n, idx: [zar indeksleri], full: bool}] (en kalabalık önce)
	var by := {}
	var jokers: Array = []
	for i in dice_count():
		if dice[i] == JOKER:
			jokers.append(i)
		else:
			if not by.has(dice[i]):
				by[dice[i]] = []
			by[dice[i]].append(i)
	var groups: Array = []
	for k in by:
		groups.append({"cls": int(k), "idx": by[k].duplicate()})
	if groups.is_empty() and not jokers.is_empty():
		groups.append({"cls": joker_cls, "idx": []})
	groups.sort_custom(func(a, b): return a.idx.size() > b.idx.size())
	if not groups.is_empty():
		groups[0].idx.append_array(jokers)
	var out: Array = []
	var pair := false
	for g in groups:
		if g.idx.size() >= 3:
			out.append({"cls": g.cls, "n": g.idx.size(), "idx": g.idx, "full": false})
		elif g.idx.size() == 2:
			pair = true
	if out.size() == 1 and pair and out[0].n == 3:
		out[0].full = true
	return out


func dice_label(g: Dictionary) -> String:
	var nm: String = ["", "", "", "ÜÇLÜ", "DÖRTLÜ", "HURDA FIRTINASI", "ALTILI"][mini(g.n, 6)]
	if g.full:
		nm = "FULL EV"
	return nm


func sym_count(sym: int) -> int:
	var n := 0
	for i in dice_count():
		if dice[i] == sym:
			n += 1
	return n


func press(i: int) -> void:
	# Zar Presi: o yüzü gösteren tüm zarlar bedava yeniden atılır
	if dice_state != "pending" or press_left <= 0 or i < 0 or i >= dice_count():
		return
	var sym: int = dice[i]
	press_left -= 1
	var keep: Array = dice_lock.duplicate()
	var hit: Array = []
	for j in dice_count():
		hit.append(dice[j] == sym)
		dice_lock[j] = not hit[j]       # sadece o yüzdekiler yuvarlansın
	start_roll(false)
	for j in dice_count():
		dice_lock[j] = false if hit[j] else keep[j]
	shake = 4.0
	sfx("boom")


func collect() -> void:
	if dice_state != "pending":
		return
	var groups := dice_groups()
	var free := bench_free()
	var got := 0
	var best := 0
	for g in groups:
		if got >= free:
			break
		var rar: int = roll_rarity() + int(g.n) - 3
		if g.full and chips.has("diag"):
			rar += 1
		if dice_lucky:
			rar += 1
		rar = mini(4, rar)
		var r := new_robot(g.cls, rar)
		r.slot = first_free_slot()
		robots.append(r)
		best = maxi(best, rar)
		var a := Vector2.ZERO
		for i in g.idx:
			a += die_home(i)
		a /= float(g.idx.size())
		r.born = t + 0.5 + got * 0.12
		ui_fx.append({"k": "fly", "cls": g.cls, "rar": rar, "a": a, "b": slot_rect(r.slot).get_center() + Vector2(0, -8), "t": -got * 0.12, "dur": 0.5, "done": false})
		got += 1
		if g.n >= 5:
			flash_white = 0.4
			shake = 8.0
			show_banner("%s!  %s %s" % [dice_label(g), RAR[rar][0].to_upper(), CLS[g.cls].name.to_upper()], C_GOLD)
	dice_last = []
	for g in groups:
		dice_last.append_array(g.idx)
	if groups.is_empty():
		var ref := int(last_cost * 0.3)
		gold += ref
		add_text(TRAY.get_center() + Vector2(0, 10), "Üçlü yok: +%d iade" % ref, C_DIM, 16)
	else:
		sfx("win")
		dice_result_fx = 0.8
		if best >= 3:
			sfx("level")
			flash_white = maxf(flash_white, 0.35)
			show_banner("%s robot çıktı!" % RAR[best][0].to_upper(), RAR[best][1])
		if got < groups.size():
			show_banner("Raf doldu, %d robot kayboldu." % (groups.size() - got), C_RED)
	for i in dice_count():
		dice_lock[i] = false
	dice_state = "idle"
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
