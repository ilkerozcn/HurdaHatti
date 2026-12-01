extends "res://kod/girdi.gd"
# =====================================================================
#  HURDA HATTI — OTOMATİK TEST
#  --autotest botu ve --shots ekran görüntüsü sürücüsü.
# =====================================================================

# ================================================================ MUSIC
func shot_driver() -> void:
	shot_wait -= 1
	if shot_wait > 0:
		return
	var names := ["01_menu", "02_select", "03_spin", "04_pending", "05_prep", "06_battle", "07_battle2", "08_market", "09_event", "10_chip", "11_branch", "12_over", "13_codex", "14_select2"]
	if shot_step > 0 and shot_step <= names.size():
		get_viewport().get_texture().get_image().save_png(shot_dir + "/" + names[shot_step - 1] + ".png")
	match shot_step:
		0:
			shot_wait = 30
		1:
			state = "select"
			shot_wait = 10
		2:
			sector = 1
			sel_roster = [0, 2, 5, 6, 7, 8]
			new_run()
			tut_step = -1
			gold = 500
			spin()
			shot_wait = 30
		3:
			# zarlar dursun; görüntü için bir üçlü + kilitli zar göster
			finish_roll()
			dice[0] = roster[3]
			dice[1] = roster[3]
			dice[3] = roster[3]
			dice[2] = roster[1]
			dice[4] = roster[5]
			dice_lock[0] = true
			dice_lock[1] = true
			dice_lucky = true
			shot_wait = 30
		4:
			collect()
			modal = ""
			var demo := [[6, 2], [7, 1], [8, 3], [2, 0], [5, 4], [0, 2]]
			for d in demo:
				var r := new_robot(d[0], d[1])
				r.born = -10.0
				r.slot = first_free_slot()
				if r.slot < 0:
					break
				robots.append(r)
			for r in robots.duplicate():
				if r.loc == "bench" and field_count() < field_limit:
					deploy(r, free_cell_for(r))
			for r in robots:
				r.born = -10.0
			var big = robots[0]
			big.xp = 4
			big.star = 2
			big.branch = HYBRID
			big.inf = 3
			big.absorbed = {3: 3, big.cls: 1}
			big.mods = {2: 2, 4: 1}
			selected = big
			var k := 0
			for r in robots:
				if r != big and r.loc == "field":
					r.star = 3 if k % 3 != 1 else 2
					r.xp = 6 if r.star == 3 else 3
					if k % 3 == 2:
						r.branch = HYBRID
						r.inf = (r.cls + 4) % 9
					else:
						r.branch = k % 2
					k += 1
			items_owned["mines"] = 1
			shot_wait = 40
		5:
			wave = 13
			preview = build_wave(13)
			start_wave()
			shot_wait = 60
		6:
			for r in robots:
				r.energy = 95.0
			shot_wait = 420
		7:
			modal = "market"
			shot_wait = 10
		8:
			modal = "event"
			modal_data = EVENTS[0]
			shot_wait = 10
		9:
			modal = ""
			open_chip()
			shot_wait = 10
		10:
			modal = "branch"
			modal_data = robots[1]
			robots[1].absorbed = {(robots[1].cls + 3) % 9: 2}
			shot_wait = 10
		11:
			modal = ""
			end_run(false)
			shot_wait = 10
		12:
			state = "codex"
			shot_wait = 10
		13:
			state = "select"
			shot_wait = 10
		_:
			get_tree().quit()
	shot_step += 1


# ================================================================ SKILLTEST
func skill_test() -> void:
	# Her sınıf × her terfi yolu (temel, 2 dal, 8 hibrit) × kademe: 9. dalgaya karşı 8 sn savaş,
	# yetenek 2 sn'de bir zorla tetiklenir. Hata olursa Godot konsola SCRIPT ERROR basar.
	muted = true
	var paths: Array = [[-1, -1, 1]]
	for br in [0, 1]:
		for st in [2, 3]:
			paths.append([br, -1, st])
	for inf in CLS.size():
		for st in [2, 3]:
			paths.append([HYBRID, inf, st])
	var n := 0
	var casts := 0
	for c in CLS.size():
		for p in paths:
			if p[0] == HYBRID and p[1] == c:
				continue
			new_run()
			robots.clear()
			wave = 9
			var r := new_robot(c, 2)
			r.branch = p[0]
			r.inf = p[1]
			r.star = p[2]
			r.xp = 6 if r.star == 3 else (2 if r.star == 2 else 0)
			r.loc = "field"
			r.cell = Vector2i(2, 3)
			robots.append(r)
			var tank := new_robot(0, 3)
			tank.loc = "field"
			tank.cell = Vector2i(3, 2)
			robots.append(tank)
			preview = build_wave(wave)
			start_wave()
			var cast_here := 0
			for step in 240:
				if step % 60 == 30 and r.alive:
					r.energy = 100.0
					r.skill_t = 0.0
				var before: float = r.energy
				sim(1.0 / 30.0)
				upd_fx(1.0 / 30.0)
				if before >= 100.0 and r.energy < 100.0:
					cast_here += 1
				if state != "battle":
					break
			casts += cast_here
			n += 1
			print("OK %-28s yetenek=%-10s kullanım=%d" % [rname(r), skill_of(r), cast_here])
	print("SKILLTEST BİTTİ: %d kombinasyon, %d yetenek kullanımı" % [n, casts])


# ================================================================ DICETEST
func dice_test() -> void:
	# Zar olasılıkları: botun stratejisiyle (en kalabalık yüzü kilitle, bedava hakla yeniden at)
	muted = true
	new_run()
	var cfgs := [
		["temel (6 zar, 2 bedava yeniden atış)", {}],
		["Usta Atış x2 (4 bedava)", {"kick": 2}],
		["Yüklü Zar Atölye x3", {"hot": 3}],
		["Joker çipi", {"joker": 1}],
		["Yedinci Zar", {"dice6": 1}],
	]
	var saved_up: Dictionary = save_data.up.duplicate()
	for cf in cfgs:
		var o: Dictionary = cf[1]
		save_data.up = {"kick": o.get("kick", 0), "hot": o.get("hot", 0), "dice6": o.get("dice6", 0)}
		chips = {}
		if o.has("joker"):
			chips["joker"] = 1
		kicks_free = 2 + up("kick")
		hot_chance = DICE_HOT_BASE + 0.04 * up("hot")
		reset_dice()
		var N := 10000
		var throws_with_robot := 0
		var robots_n := 0
		var by_n := {3: 0, 4: 0, 5: 0, 6: 0}
		var full := 0
		for k in N:
			dice_hot = roster[rng.randi_range(0, 5)]
			joker_cls = roster[rng.randi_range(0, 5)]
			kicks_left = kicks_free
			start_roll(true)
			finish_roll()
			while dice_groups().size() < auto_want() and kicks_left > 0:
				auto_lock_best()
				kicks_left -= 1
				start_roll(false)
				finish_roll()
			var gs := dice_groups()
			if not gs.is_empty():
				throws_with_robot += 1
			for g in gs:
				robots_n += 1
				by_n[mini(6, g.n)] += 1
				if g.full:
					full += 1
			for i in dice_count():
				dice_lock[i] = false
			dice_state = "idle"
		print("%-32s robotlu atış %%%.1f | robot/atış %.2f | 3'lü %d 4'lü %d 5'li %d 6'lı %d | full %d" % [
			cf[0], 100.0 * throws_with_robot / N, float(robots_n) / N, by_n[3], by_n[4], by_n[5], by_n[6], full])
	save_data.up = saved_up
	print("DICETEST BİTTİ")


# ================================================================ AUTOTEST
func auto_step() -> void:
	if state == "over" or state == "menu":
		get_tree().quit()
		return
	if modal == "chip":
		var pref := ["edge", "overclock", "field", "turret", "hot", "spins", "joker", "reactor", "luck"]
		var pick = modal_data[0]
		for p in pref:
			if modal_data.has(p):
				pick = p
				break
		take_chip(pick)
		return
	if modal == "branch":
		var opts: Array = [0, 1]
		if hybrid_of(modal_data) >= 0:
			opts.append(HYBRID)
		pick_branch(opts[rng.randi_range(0, opts.size() - 1)])
		return
	if modal == "event":
		var opts: Array = modal_data.opts
		for o in opts:
			if gold >= event_cost(o[1]):
				do_event(o[1])
				return
		modal = ""
		return
	if state == "prep":
		for i in shop_offers.size():
			var it := item_def(shop_offers[i].id)
			if (it.kind == "class" or it.kind == "perm") and gold >= item_cost(it) + 40:
				buy_item(i)
		var guard := 0
		while guard < 30:
			guard += 1
			if modal != "":
				return
			if dice_state == "pending":
				# üçlü yoksa en kalabalık yüzü kilitle, bedava hakla yeniden at
				if dice_groups().size() < auto_want() and dice_reroll_cost() == 0:
					auto_lock_best()
					kick()
					finish_roll()
					continue
				auto_manage()
				collect()
				continue
			if spin_block() == "" and gold >= spin_cost():
				spin()
				finish_roll()
				continue
			break
		auto_manage()
		start_wave()
		return
	if state == "battle":
		if wave_time > 400.0:
			var tl: Array = []
			for e in enemies:
				tl.append("%s@%d,%d tgt=%s" % [e.type, e.pos.x, e.pos.y, e.tgt != null])
			print("TAKILDI W%d: %s | robotlar: %s" % [wave, str(tl), str(robots.filter(func(r): return r.loc == "field" and r.alive).map(func(r): return CLS[r.cls].name))])
			get_tree().quit()
			return
		for i in 900:
			sim(1.0 / 30.0)
			upd_fx(1.0 / 30.0)
			if state != "battle":
				return


func auto_want() -> int:
	# 6+ zarda iki ayrı üçlü hedeflenebilir
	return 2 if dice_count() >= 6 else 1


func finish_roll() -> void:
	# animasyonu beklemeden zarları durdur (bot ve testler için)
	for i in dice_count():
		dice_t[i] = 0.0
		dice_vis[i] = dice[i]
	if dice_state == "rolling":
		dice_state = "pending"


func auto_lock_best() -> void:
	var cnt := {}
	for i in dice_count():
		if dice[i] != JOKER:
			cnt[dice[i]] = int(cnt.get(dice[i], 0)) + 1
	# en kalabalık yüz (6+ zarda: sayısı 2+ olan en kalabalık iki yüz) kilitlenir
	var faces: Array = cnt.keys()
	faces.sort_custom(func(a, b): return cnt[a] > cnt[b])
	var keep: Array = []
	if not faces.is_empty():
		keep.append(faces[0])
	if dice_count() >= 6 and faces.size() >= 2 and cnt[faces[1]] >= 2:
		keep.append(faces[1])
	for i in dice_count():
		dice_lock[i] = keep.has(dice[i]) or dice[i] == JOKER


func auto_manage() -> void:
	var bench: Array = robots.filter(func(r): return r.loc == "bench")
	bench.sort_custom(func(a, b): return a.rar > b.rar)
	for r in bench:
		if field_count() < field_limit:
			var c := free_cell_for(r)
			if c.x >= 0:
				deploy(r, c)
	bench = robots.filter(func(r): return r.loc == "bench")
	for r in bench:
		if modal != "":
			return
		var best = null
		for f in robots:
			if f.loc == "field" and (best == null or f.rar > best.rar or (f.rar == best.rar and f.xp > best.xp)):
				best = f
		if best != null:
			melt(r, best)
