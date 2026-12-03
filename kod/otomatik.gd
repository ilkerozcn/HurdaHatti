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
	var names := ["01_menu", "02_select", "03_spin", "04_pending", "05_prep", "06_battle", "07_battle2", "08_market", "09_event", "10_chip", "11_branch", "12_over", "13_codex", "14_select2", "15_modfull", "16_map", "17_wagon", "18_lord", "19_lord2", "20_codex_vagon", "21_help"]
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
			enter_node(map.cols[0][0])
			map_anim = 0.0
			tut_step = -1
			gold = 500
			spin()
			shot_wait = 30
		3:
			shot_wait = 60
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
			# emme modu açık, bir robot kilitli, raftan sahaya bir emme animasyonu yarı yolda
			absorb_mode = true
			var bench_r: Array = robots.filter(func(x): return x.loc == "bench")
			if bench_r.size() >= 2:
				bench_r[0].lock = true
				start_absorb(bench_r[1], big)
				absorbing[-1].dur = 9.0
				absorbing[-1].t = 3.8
			shot_wait = 40
		5:
			wave = 13
			preview = build_wave(13)
			start_wave()
			shot_wait = 60
		6:
			for r in robots:
				r.energy = 95.0
			steam = 70.0
			aiming = 1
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
		14:
			# modül yuvası dolu seçimi
			state = "prep"
			var tb := new_robot(2, 1)
			tb.mods = {0: 2, 3: 1}
			modal = "modfull"
			modal_data = {"b": tb, "m": 4, "conv": 2}
			shot_wait = 10
		15:
			# tren haritası (birkaç istasyon geçilmiş halde)
			modal = ""
			map = gen_map(1)
			region = 1
			sector = 1
			backdrop_tex = make_backdrop(1)
			cur_node = map.cols[2][0]
			for c in 3:
				map.nodes[map.cols[c][0]].done = true
			map_anim = 0.0
			state = "map"
			shot_wait = 10
		16:
			wagons = {"coal": true, "tesla": true}
			modal_data = ["cannon", "hylab", "spare"]
			modal = "wagon"
			shot_wait = 10
		17:
			# Döküm bölgesinin lordu: Erimiş Kral, vagonlu lokomotif
			modal = ""
			wagons = {"coal": true, "tesla": true, "cannon": true, "armor": true, "loot": true}
			stop_kind = "boss"
			begin_prep()
			start_wave()
			shot_wait = 50
		18:
			shot_wait = 260
		19:
			state = "codex"
			codex_tab = 1
			modal = ""
			shot_wait = 10
		20:
			codex_tab = 0
			state = "menu"
			modal = "help"
			shot_wait = 10
		_:
			get_tree().quit()
	shot_step += 1


# ================================================================ WAGONTEST
func wagon_test() -> void:
	# Her vagon tek başına takılır; tüm etki noktaları sırayla tetiklenir, kuralın çalıştığı sayılır.
	muted = true
	var ok := 0
	for v in VAGONS:
		var id: String = v.id
		new_run()
		take_wagon(id)
		wagon_stats = {}
		if id == "reserve":
			wagon_stats["reserve"] = 1 if bench_cap == 8 else 0
		# hazırlık + çevirme (press, casino)
		stop_kind = "battle"
		state = "prep"
		begin_prep()
		gold = 999
		spin()
		reel_t = [0.0, 0.0, 0.0]
		reel = "pending"
		# marka hattı + toplama (brandw, star)
		for c in 3:
			for r in 3:
				grid[c][r] = roster[0]
				grid_br[c][r] = 2
		eval_lines()
		collect()
		modal = ""
		# emme (shop) ve satış (furnace)
		var a := new_robot(1, 0)
		var b := new_robot(2, 0)
		a.slot = -1
		b.loc = "field"
		b.cell = Vector2i(3, 2)
		robots.append(a)
		robots.append(b)
		melt(a, b)
		modal = ""
		var sr := new_robot(3, 0)
		robots.append(sr)
		sell(sr)
		# hibrit laboratuvarı: hiç yabancı emmemiş robotta da hibrit adayı
		if id == "hylab":
			var hr := new_robot(0, 0)
			if hybrid_of(hr) >= 0:
				wagon_hit("hylab")
		# savaş (shield, cannon, tesla, loot, mech2, coal)
		robots = robots.filter(func(x): return x.loc == "field")
		for k in 3:
			var fr := new_robot([1, 3, 2][k], 3)
			fr.loc = "field"
			robots.append(fr)
			fr.cell = free_cell_for(fr)
		wave = 3
		preview = build_wave(wave)
		start_wave()
		for step in 300:
			if step == 30:
				steam = STEAM_MAX
				var ct = cluster_target(Vector2(800, 450), 3000.0)
				if ct != null:
					use_ability(0, ct.pos)
			sim(1.0 / 30.0)
			if state != "battle":
				break
		# kayıp (armor, spare)
		state = "battle"
		reactor_hp = 1.0 if id == "spare" else reactor_max
		wave_lost()
		var n := int(wagon_stats.get(id, 0))
		var passed := n > 0
		if passed:
			ok += 1
		print("%s  %-20s kural %d kez çalıştı" % ["GEÇTİ" if passed else "KALDI", v.name, n])
	print("WAGONTEST BİTTİ: %d/%d geçti" % [ok, VAGONS.size()])


# ================================================================ ABILITYTEST
func ability_test() -> void:
	# Her makinist yeteneği gerçek savaşta kullanılır, etkisi ölçülür.
	muted = true
	var names := ["blast", "rain", "repair"]
	var ok := 0
	for i in ABILITIES.size():
		new_run()
		stop_kind = "battle"
		state = "prep"
		robots.clear()
		wave = 9
		for k in 3:
			var r := new_robot([0, 1, 3][k], 2)
			r.loc = "field"
			robots.append(r)
			r.cell = free_cell_for(r)
		preview = build_wave(wave)
		start_wave()
		sim(1.0 / 30.0)
		for step in 150:
			sim(1.0 / 30.0)
		ab_stats = {}
		var ehp0 := 0.0
		for e in enemies:
			ehp0 += e.hp
		if names[i] == "repair":
			for r in robots:
				r.hp = r.s.hp * 0.3
		var c = cluster_target(Vector2(800, 450), 3000.0)
		var tp: Vector2 = c.pos if c != null else Vector2(1000, 450)
		var near := 0
		for e in enemies:
			if not e.dead and e.pos.distance_to(tp) < ABILITIES[i].r:
				near += 1
		steam = STEAM_MAX
		var s0 := steam
		use_ability(i, tp)
		var spent := s0 - steam
		var ehp_mid := 0.0
		for e in enemies:
			ehp_mid += e.hp
		for step in 100:
			sim(1.0 / 30.0)
		var res := ""
		var passed := false
		match names[i]:
			"blast":
				passed = int(ab_stats.get("blast_hit", 0)) > 0 and ehp_mid < ehp0
				res = "isabet %d düşman, anlık hasar %d" % [ab_stats.get("blast_hit", 0), ehp0 - ehp_mid]
			"rain":
				var z_ok := zones.size() >= 0
				passed = int(ab_stats.get("rain", 0)) == 1 and z_ok
				var ehp1 := 0.0
				for e in enemies:
					ehp1 += e.hp
				res = "alan içinde %d düşman, 3 sn'de toplam düşman canı %d → %d" % [near, ehp_mid, ehp1]
				passed = passed and (ehp1 < ehp_mid or near == 0)
			"repair":
				passed = int(ab_stats.get("repair_hp", 0)) > 0
				res = "onarılan can %d" % ab_stats.get("repair_hp", 0)
		if passed:
			ok += 1
		print("%s  %-16s harcanan buhar %d | %s" % ["GEÇTİ" if passed else "KALDI", ABILITIES[i].name, spent, res])
	print("ABILITYTEST BİTTİ: %d/%d geçti" % [ok, ABILITIES.size()])


# ================================================================ BRANDTEST
func brand_test() -> void:
	# Her marka × 2/4/6 robot: gerçek savaş, kuralların tetiklenme sayıları yazılır.
	muted = true
	var classes := [0, 2, 4, 1, 3, 5]
	for b in BRANDS.size():
		for k in 3:
			var n: int = BRAND_NEED[k]
			new_run()
			stop_kind = "battle"
			state = "prep"
			robots.clear()
			field_limit = 9
			wave = 6
			gold = 200
			brand_stats = {}
			for i in n:
				var r := new_robot(classes[i % classes.size()], 3)
				r.brand = b
				r.loc = "field"
				robots.append(r)
				r.cell = free_cell_for(r)
			update_brands()
			var probe: Dictionary = robots[0]
			var base_s := calc(probe)
			preview = build_wave(wave)
			start_wave()
			var e0: float = probe.energy
			var sh0: float = probe.shield
			var max_aura := 1.0
			var result := "?"
			for step in 2700:
				sim(1.0 / 30.0)
				upd_fx(1.0 / 30.0)
				for r in robots:
					max_aura = maxf(max_aura, float(r.get("dmg_aura", 1.0)))
				if state != "battle":
					break
			result = "kaybetti" if reactor_hp < reactor_max else "kazandı"
			print("%-15s %d robot (kademe %d) | %s | can %d atk %d hız %.2f krit %.2f kritH %.1f | başta enerji %d kalkan %d | aura %.2f | tetik %s" % [
				BRANDS[b][0], n, brand_lv(b), result, base_s.hp, base_s.atk, base_s.aspd, base_s.crit, base_s.critm, e0, sh0, max_aura, str(brand_stats)])
			modal = ""
	print("BRANDTEST BİTTİ")


# ================================================================ ABSORBTEST
func absorb_test() -> void:
	# Emme akışını senaryo senaryo dener; her satır GEÇTİ ya da KALDI yazar.
	muted = true
	var fails := 0
	var checks := []
	new_run()
	robots.clear()
	var a := new_robot(1, 0)
	a.slot = 0
	robots.append(a)
	var b := new_robot(2, 0)
	b.loc = "field"
	b.cell = Vector2i(1, 1)
	robots.append(b)
	# 1) mod kapalı: üstüne bırakmak yer değiştirir, kimse yok olmaz
	absorb_mode = false
	drop_on(a, b)
	checks.append(["mod kapalı → yer değiştirme", a.loc == "field" and b.loc == "bench" and robots.size() == 2])
	# 2) mod açık: animasyonlu emme
	absorb_mode = true
	drop_on(b, a)
	checks.append(["emme animasyonu başladı", absorbing.size() == 1 and not robots.has(b)])
	for i in 60:
		upd_absorb(1.0 / 30.0)
	checks.append(["animasyon bitince emildi (Sv arttı)", absorbing.is_empty() and lvl(a) > 1 and a.absorbed.has(2)])
	# 3) kilit: kilitli robot emilemez
	var c := new_robot(3, 0)
	c.slot = 1
	c.lock = true
	robots.append(c)
	drop_on(c, a)
	checks.append(["kilitli robot emilmedi", robots.has(c) and absorbing.is_empty()])
	# 4) raftakileri em: kilitliyi atlar
	for k in 3:
		var d := new_robot(4, 0)
		d.slot = 2 + k
		robots.append(d)
	absorb_all(a)
	var paused_on_promo := false
	for i in 400:
		if modal == "branch":
			# terfi ekranı açılınca sıra beklemeli; seçimden sonra devam etmeli
			paused_on_promo = absorbing.is_empty()
			pick_branch(0)
		upd_absorb(1.0 / 30.0)
	var bench_left: Array = robots.filter(func(x): return x.loc == "bench")
	checks.append(["raftakileri em: 3 robot emildi, kilitli kaldı", bench_left.size() == 1 and bench_left[0] == c])
	checks.append(["raftakileri em: terfi ekranında bekledi, seçimden sonra devam etti", paused_on_promo])
	# 5) modül yuvası dolu → seçim ekranı, değiştir
	modal = ""
	var f := new_robot(5, 0)
	f.loc = "field"
	f.cell = Vector2i(0, 0)
	f.mods = {0: 1}
	robots.append(f)
	var g := new_robot(6, 0)
	g.slot = 5
	robots.append(g)
	start_absorb(g, f)
	for i in 60:
		upd_absorb(1.0 / 30.0)
	checks.append(["yuva dolu → seçim ekranı açıldı", modal == "modfull"])
	mod_choose(0)
	checks.append(["modül değiştirildi (Kalkan modülü söküldü, Topçu modülü takıldı)", f.mods.has(6) and not f.mods.has(0) and modal != "modfull"])
	# 6) seviyeye çevirme
	var h := new_robot(7, 0)
	h.slot = 5
	robots.append(h)
	var xp0: int = f.xp
	start_absorb(h, f)
	for i in 60:
		upd_absorb(1.0 / 30.0)
	if modal == "modfull":
		mod_choose(-1)
	checks.append(["seviyeye çevirme: emme + çevirme puanı eklendi", f.xp == xp0 + melt_gain(h) + mod_conv_gain(h)])
	# 7) savaş başlarken bekleyen animasyon bitirilir
	modal = ""
	var j := new_robot(8, 0)
	j.slot = 5
	robots.append(j)
	start_absorb(j, f)
	finish_absorbs()
	checks.append(["savaş öncesi bekleyen emme tamamlandı", absorbing.is_empty() and not robots.has(j)])
	for ch in checks:
		print("%s  %s" % ["GEÇTİ" if ch[1] else "KALDI", ch[0]])
		if not ch[1]:
			fails += 1
	print("ABSORBTEST BİTTİ: %d/%d geçti" % [checks.size() - fails, checks.size()])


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
			stop_kind = "battle"
			state = "prep"
			robots.clear()
			wave = 9
			var r := new_robot(c, 2)
			r.branch = p[0]
			r.inf = p[1]
			r.star = p[2]
			r.xp = 6 if r.star == 3 else (2 if r.star == 2 else 0)
			r.loc = "field"
			r.cell = Vector2i(2, 1)
			robots.append(r)
			var tank := new_robot(0, 3)
			tank.loc = "field"
			tank.cell = Vector2i(3, 0)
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
	if state == "map":
		auto_pick_node()
		return
	if modal == "mine":
		mine_take(1 if bench_free() > 0 and gold > 120 else 0)
		return
	if modal == "rest":
		rest_take(0 if reactor_hp < reactor_max * 0.6 else 1)
		if applying != null:
			var best = null
			for f in robots:
				if f.loc == "field" and (best == null or f.rar > best.rar):
					best = f
			if best != null:
				apply_item(best)
			else:
				cancel_apply()
		return
	if modal == "market":
		modal = ""
		return
	if modal == "wagon":
		var pref := ["star", "shield", "tesla", "cannon", "hylab", "loot", "brandw", "coal", "mech2", "armor", "spare", "shop", "casino", "press", "reserve", "furnace"]
		var pick: String = modal_data[0]
		for p in pref:
			if modal_data.has(p):
				pick = p
				break
		take_wagon(pick)
		return
	if modal == "event":
		var opts: Array = modal_data.opts
		for o in opts:
			if gold >= event_cost(o[1]):
				do_event(o[1])
				return
		modal = ""
		return
	if state == "prep" and not node_is_battle(stop_kind):
		# savaş dışı durak: pazardaysa alışveriş, ordu düzeni, yola devam
		if stop_kind == "shop":
			for i in shop_offers.size():
				var it2 := item_def(shop_offers[i].id)
				if (it2.kind == "class" or it2.kind == "perm" or it2.kind == "now") and gold >= item_cost(it2) + 30:
					buy_item(i)
		auto_manage()
		leave_stop()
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
			if reel == "pending":
				if lines.is_empty() and kicks_left > 0:
					kick(rng.randi_range(0, 2))
					continue
				auto_manage()
				collect()
				continue
			if spin_block() == "" and gold >= spin_cost():
				spin()
				reel_t = [0.0, 0.0, 0.0]
				reel = "pending"
				eval_lines()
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
			auto_ability()
			sim(1.0 / 30.0)
			upd_fx(1.0 / 30.0)
			if state != "battle":
				return


func auto_ability() -> void:
	# bot makinist: robotlar yaralıysa tamir; kalabalığa yağmur ya da patlama
	var tot := 0.0
	var cur := 0.0
	for r in robots:
		if r.loc == "field" and r.alive:
			tot += r.s.hp
			cur += r.hp
	if tot > 0.0 and cur / tot < 0.5 and ab_ready(2):
		use_ability(2, Vector2.ZERO)
		return
	var c = cluster_target(Vector2(800, 450), 3000.0)
	if c == null:
		return
	var near := 0
	for e in enemies:
		if not e.dead and e.pos.distance_to(c.pos) < 100.0:
			near += 1
	if near >= 4 and ab_ready(1):
		use_ability(1, c.pos)
	elif near >= 2 and ab_ready(0) and steam >= ab_cost(1) + 10:
		use_ability(0, c.pos)


func auto_pick_node() -> void:
	var ch := map_choices()
	if ch.is_empty():
		get_tree().quit()
		return
	var best: int = ch[0]
	var bs := -1.0
	var hp := reactor_hp / reactor_max
	for id in ch:
		var k: String = map.nodes[id].kind
		var sc: float = {"battle": 2.0, "elite": 3.0 if hp > 0.7 else 0.5, "shop": 3.0 if gold >= 120 else 1.0,
			"rest": 4.0 if hp < 0.55 else 1.0, "mine": 2.0, "event": 2.0, "boss": 10.0}.get(k, 1.0) + rng.randf()
		if sc > bs:
			bs = sc
			best = id
	map_anim = 0.0
	enter_node(best)
	map_anim = 0.0


func map_test() -> void:
	# 500 harita: ulaşılabilirlik, garantiler, yol başına savaş sayısı
	var bad := 0
	var min_b := 99
	var max_b := 0
	var kinds := {}
	for i in 500:
		var m := gen_map(i % REGIONS)
		map = m
		var reach := {}
		var stack: Array = m.cols[0].duplicate()
		while not stack.is_empty():
			var id: int = stack.pop_back()
			if reach.has(id):
				continue
			reach[id] = true
			stack.append_array(m.nodes[id].next)
		var ok: bool = reach.size() == m.nodes.size()
		var shop := false
		for nd in m.nodes:
			kinds[nd.kind] = int(kinds.get(nd.kind, 0)) + 1
			if nd.kind == "shop":
				shop = true
			if nd.col == MAP_COLS - 1 and nd.kind != "rest":
				ok = false
			if nd.col == MAP_COLS and (nd.kind != "boss" or not nd.next.is_empty()):
				ok = false
			if nd.col < MAP_COLS and nd.next.is_empty():
				ok = false
			if nd.col == 0 and nd.kind != "battle":
				ok = false
		ok = ok and shop and m.cols[MAP_COLS].size() == 1
		var pb := region_battles_on_path()
		min_b = mini(min_b, pb)
		max_b = maxi(max_b, pb)
		if not ok:
			bad += 1
	print("MAPTEST: 500 harita | hatalı %d | en kısa yoldaki savaş (boss dahil) %d-%d | istasyon dağılımı %s" % [bad, min_b, max_b, str(kinds)])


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
