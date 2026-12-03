extends "res://kod/harita.gd"
# =====================================================================
#  HURDA HATTI — KOŞU
#  Koşu akışı: yeni koşu, hazırlık, dalga kurma/başlatma/bitirme.
# =====================================================================

# ================================================================ RUN FLOW
func new_run() -> void:
	robots.clear()
	absorbing.clear()
	absorb_queue.clear()
	enemies.clear()
	shots.clear()
	fx.clear()
	texts.clear()
	chips = {}
	next_id = 1
	wave = 1
	final_tries = 0
	kills = 0
	run_cores = 0
	won = false
	total_spins = 0
	next_chip_at = 4
	chip_gap = 6
	reactor_max = 100.0 + 25.0 * up("reactor")
	reactor_hp = reactor_max
	gold = 60 + 25 * up("start")
	kicks_free = 1 + up("kick")
	luck = float(up("luck"))
	hot_chance = 0.40 + 0.04 * up("hot")
	field_limit = 5 + up("field")
	bench_cap = 6
	spins_max = 6
	boss_tries = 0
	wrecks.clear()
	mines.clear()
	ui_fx.clear()
	class_buff = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	roster = sel_roster.duplicate()
	if not autotest and shot_dir == "":
		var fallback := [0, 1, 2, 3, 4, 5]
		for i in roster.size():
			if not class_unlocked(roster[i]):
				for fb in fallback:
					if not roster.has(fb):
						roster[i] = fb
						break
	if roster.size() != 6:
		roster = [0, 1, 2, 3, 4, 5]
	minions.clear()
	zones.clear()
	items_owned = {}
	applying = null
	next_wave_mod = {}
	hitstop = 0.0
	wagons = {}
	spare_used = false
	enter_region(0)
	shown_gold = 0.0
	tut_step = -1 if save_data.get("tut_done", false) or autotest else 0
	fade = 1.0
	if up("joker") > 0:
		chips["joker"] = 1
	for c in 3:
		for r in 3:
			grid[c][r] = roster[rng.randi_range(0, 5)]
			grid_br[c][r] = rng.randi_range(0, BRANDS.size() - 1)
	reel = "idle"
	lines.clear()
	selected = null
	speed = 1
	modal = ""
	var first_cls := 1
	if not roster.has(1):
		for ci in roster:
			if CLS[ci].kind == "ranged" and ci != 5:
				first_cls = ci
				break
	var first := new_robot(first_cls, 0)
	first.loc = "field"
	first.cell = Vector2i(0, 1)
	robots.append(first)
	state = "map"
	show_banner("Hurda Hattı yola çıkıyor! İlk istasyonu seç.", C_GOLD)


func enter_region(r: int) -> void:
	# yeni bölge: sektör, manzara, harita; 2. ve 3. bölgede saha limiti +1
	region = r
	sector = r
	map = gen_map(r)
	cur_node = -1
	boss_tries = 0
	map_anim = 0.0
	floor_tex = make_floor(213, 138, 7 + sector, SECTORS[sector].floor)
	backdrop_tex = make_backdrop(sector)
	vents.clear()
	if sector == 1:
		for vp in [Vector2(890, 400), Vector2(1060, 520), Vector2(1190, 420)]:
			vents.append({"p": vp, "t": rng.randf_range(4.0, 9.0)})
	if sector == 2:
		bench_cap = maxi(bench_cap, 8)
	if r > 0:
		field_limit += 1


func enter_node(id: int) -> void:
	# haritada bir istasyona gir
	if state != "map" or not map_choices().has(id):
		return
	var nd: Dictionary = map.nodes[id]
	map_from = Vector2(map.nodes[cur_node].x, map.nodes[cur_node].y) if cur_node >= 0 else Vector2(MAP_X0 - 90.0, MAP_YC)
	map_anim = 0.7
	cur_node = id
	stop_kind = nd.kind
	sfx("click")
	begin_prep()
	match stop_kind:
		"shop":
			roll_shop()
			modal = "market"
			shop_seen = true
		"event":
			open_event()
		"mine":
			modal = "mine"
		"rest":
			modal = "rest"
		"boss":
			show_banner("HURDA LORDU YAKLAŞIYOR!", C_RED)
		"elite":
			show_banner("ELİT DURAK: zorlu düşmanlar, büyük ödül.", Color("#ff9a3c"))


func open_wagon_choice() -> void:
	# 3 vagondan birini seç (elit/boss zaferi, maden)
	var pool: Array = []
	for v in VAGONS:
		if not has_w(v.id):
			pool.append(v.id)
	pool.shuffle()
	if pool.is_empty():
		return
	modal_data = pool.slice(0, 3)
	modal = "wagon"
	sfx("level")


func wagon_def(id: String) -> Dictionary:
	for v in VAGONS:
		if v.id == id:
			return v
	return {}


func take_wagon(id: String) -> void:
	wagons[id] = true
	if id == "reserve":
		bench_cap += 2
		wagon_hit("reserve")
	modal = ""
	modal_data = null
	show_banner("Trene yeni vagon takıldı: %s" % wagon_def(id).name, wagon_def(id).col)
	sfx("coin")


func leave_stop() -> void:
	# savaş dışı istasyondan haritaya dön
	if cur_node >= 0:
		map.nodes[cur_node].done = true
	modal = ""
	applying = null
	state = "map"
	sfx("click")


func mine_take(opt: int) -> void:
	modal = ""
	if opt == 0:
		var g := 40 + 6 * wave
		gold += g
		show_banner("Madenden +%d hurda çıktı!" % g, C_GOLD)
		sfx("coin")
	elif opt == 2:
		# vagon enkazı: %40 vagon, yoksa biraz hurda
		if rng.randf() < 0.4:
			open_wagon_choice()
		else:
			gold += 20
			show_banner("Enkazdan sadece hurda çıktı: +20", C_DIM)
			sfx("coin")
	else:
		give_robot(roster[rng.randi_range(0, 5)], mini(4, roll_rarity() + 1))


func rest_take(opt: int) -> void:
	modal = ""
	if opt == 0:
		var h := reactor_max * 0.35
		reactor_hp = minf(reactor_max, reactor_hp + h)
		show_banner("Lokomotif onarıldı: +%d" % h, C_GREEN)
		sfx("heal")
	elif not robots.is_empty():
		applying = {"id": "train", "cost": 0, "name": "Usta işi: +2 Sv"}
		show_banner("Geliştirilecek robota tıkla  (sağ tık / Esc: iptal)", C_BLUE)


func begin_prep() -> void:
	spins_used = 0
	spins_bonus = 0
	kicks_left = kicks_free + (2 if has_w("press") and node_is_battle(stop_kind) else 0)
	if has_w("press") and node_is_battle(stop_kind):
		wagon_hit("press")
	press_left = chip_count("press")
	if node_is_battle(stop_kind):
		preview = build_wave(wave, stop_kind)
	else:
		preview = {"list": [], "elite": false, "boss": false, "counts": {}, "theme": ""}
	shop_rerolls = 0
	shop_seen = false
	state = "prep"


func build_wave(w: int, kind := "battle") -> Dictionary:
	var elite_w := kind == "elite"
	var boss_w := kind == "boss"
	var budget := (6.0 + w * 5.2) * ARMY_BUDGET
	if w == 1:
		budget *= 0.8
	if elite_w:
		budget *= 1.3
	if boss_w:
		budget *= 0.6
	var theme: Dictionary = THEMES[0]
	if w >= 3 and rng.randf() < 0.65:
		var opts: Array = THEMES.filter(func(th): return th.minw <= w and th.name != "Karışık")
		if not opts.is_empty():
			theme = opts[rng.randi_range(0, opts.size() - 1)]
	var pool: Array = []
	var weights: Array = []
	var total := 0.0
	for k in EN:
		var d: Dictionary = EN[k]
		if d.minw > w:
			continue
		if d.has("sector") and int(d.sector) != sector:
			continue
		var tw: Dictionary = theme.w
		var wt: float = d.w * (float(tw.get(k, 0.35)) if not tw.is_empty() else 1.0)
		if wt <= 0.0:
			continue
		pool.append(k)
		weights.append(wt)
		total += wt
	var list: Array = []
	while budget > 0.0:
		var roll := rng.randf() * total
		var pick: String = pool[0]
		for i in pool.size():
			roll -= weights[i]
			if roll <= 0.0:
				pick = pool[i]
				break
		var el := (elite_w and rng.randf() < 0.35) or (w > 8 and rng.randf() < 0.06)
		list.append({"type": pick, "elite": el})
		budget -= EN[pick].cost
	list.shuffle()
	if boss_w:
		list.insert(int(list.size() / 3.0), {"type": LORDS[clampi(region, 0, LORDS.size() - 1)], "elite": false})
	var counts := {}
	for e in list:
		var key: String = e.type
		counts[key] = counts.get(key, 0) + 1
	return {"list": list, "elite": elite_w, "boss": boss_w, "counts": counts, "theme": theme.name}


func start_wave() -> void:
	if state != "prep" or modal != "" or not node_is_battle(stop_kind):
		return
	if field_count() == 0:
		show_banner("Sahada en az bir robot olmalı!", C_RED)
		sfx("bad")
		return
	if reel == "spinning":
		for c in 3:
			reel_t[c] = 0.0
		reel = "pending"
		eval_lines()
	if reel == "pending":
		collect()
		if modal != "":
			return
	drag = null
	dragging = false
	finish_absorbs()
	update_brands()
	for r in robots:
		if r.loc == "field":
			r.s = calc(r)
			r.pos = cell_center(r.cell)
			r.hp = r.s.hp
			r.cd = rng.randf() * 0.4
			r.alive = true
			r.shield = r.s.hp * 0.2 if has_w("shield") else 0.0
			if has_w("shield"):
				wagon_hit("shield")
			r.revived = false
			r.flash = 0.0
			r.tgt = null
			r.aura = 1.0
			r.lunge = 0.0
			r.energy = 20.0
			r.dmg_aura = 1.0
			r.walked = 0.0
			r.first_crit = bool(r.s.get("first_crit", false))
			if r.brand == 1 and brand_lv(1) >= 3:
				r.energy = 50.0
			if r.brand == 0 and brand_lv(0) >= 2:
				r.shield = r.s.hp * 0.15
				brand_hit("demir_kalkan")
			r.atk_t = 0.0
			r.aim = false
			r.jam = false
			r.frozen_t = 0.0
			r.build_cd = 1.5
			r.skill_t = 0.0
			r.skill_act = ""
			r.cast_t = 0.0
			r.od_t = 0.0
			r.inv_t = 0.0
			r.loot_t = 0.0
			r.refl_t = 0.0
	enemies.clear()
	shots.clear()
	wrecks.clear()
	mines.clear()
	minions.clear()
	zones.clear()
	for i in 3 * int(items_owned.get("mines", 0)):
		# iki ordunun arasındaki boş şeride (düşmanların altına değil)
		mines.append({"p": Vector2(rng.randf_range(880, 935), rng.randf_range(POS_Y_MIN, POS_Y_MAX)), "used": false})
	wave_intro = 1.8
	if tut_step == 3:
		tut_step = 4
	elif tut_step == 5:
		# son ipucu (Makinist) savaş başlayınca kapanır
		tut_step = -1
		save_data.tut_done = true
		write_save()
	if applying != null:
		cancel_apply()
	queue = preview.list.duplicate()  # sim'in ilk karesinde deploy_army() hepsini dizer
	wave_time = 0.0
	cannon_cd = 3.0
	steam = 25.0 * up("kazan")
	aiming = -1
	overtime = 1.0
	overtime_lv = 0
	turret_cd = 1.0
	state = "battle"
	sfx("wave")
	if preview.boss:
		var lt: String = LORDS[clampi(region, 0, LORDS.size() - 1)]
		show_banner("%s: \"%s\"" % [tr_up(EN[lt].name), LORD_QUOTES[lt]], C_RED)
	elif preview.elite:
		show_banner("BASKIN DALGASI! Elit düşmanlar geliyor", C_RED)


func wave_cleared() -> void:
	var inc := 25 + 4 * wave
	var interest := 0
	if chips.has("interest"):
		interest = mini(25, int(gold * 0.15))
	if brand_lv(3) >= 2:
		# Pas Kardeşleri 4: hurda faizi
		interest += mini(20, int(gold * 0.10))
		brand_hit("pas_faiz")
	gold += inc + interest
	var pas_up = null
	if brand_lv(3) >= 3:
		# Pas Kardeşleri 6: rastgele bir üyesi +1 Sv
		var pas: Array = robots.filter(func(x): return x.loc == "field" and x.brand == 3)
		if not pas.is_empty():
			pas_up = pas[rng.randi_range(0, pas.size() - 1)]
			pas_up.xp += 1
			brand_hit("pas_seviye")
	reactor_hp = minf(reactor_max, reactor_hp + reactor_max * 0.10)
	next_wave_mod = {}
	wrecks.clear()
	minions.clear()
	zones.clear()
	run_cores += 1
	if preview.elite:
		run_cores += 3
	if preview.boss:
		run_cores += 6
	shots.clear()
	if autotest:
		var power := 0.0
		for r in robots:
			if r.loc == "field":
				power += calc(r).atk
		var walk := 0.0
		for r in robots:
			if r.loc == "field" and CLS[r.cls].kind == "ranged":
				walk += float(r.get("walked", 0.0))
		print("W%02d temiz | menzilli yürüdü %dpx | %ds | lokomotif %d/%d | hurda %d | saha %d raf %d | toplam ATK %d | çip %s" % [wave, walk, wave_time, reactor_hp, reactor_max, gold, field_count(), bench_count(), power, str(chips.keys())])
	if stop_kind == "boss":
		run_cores += 4
		if region >= REGIONS - 1:
			run_cores += 10
			end_run(true)
			return
		wave += 2
		enter_region(region + 1)
		state = "map"
		show_banner("HURDA LORDU YIKILDI!  Yeni bölge: %s  ·  Saha limiti +1" % REGION_NAMES[region], C_GOLD)
		sfx("win")
		open_wagon_choice()
		return
	if stop_kind == "elite":
		var bonus := 30 + 3 * wave
		gold += bonus
		inc += bonus
	var msg := "DURAK TEMİZLENDİ  +%d hurda" % inc
	if interest > 0:
		msg += "  (+%d faiz)" % interest
	if pas_up != null:
		msg += "  ·  %s +1 Sv" % rname(pas_up)
	var was_elite := stop_kind == "elite"
	to_map(msg, C_GREEN, "win")
	if pas_up != null and modal == "":
		check_star(pas_up)
	if was_elite and modal == "":
		open_wagon_choice()


func wave_lost() -> void:
	# Arena: tüm robotlar düştü. Kalan düşmanların gücü kadar lokomotif hasarı.
	# tek bir kayıp en fazla lokomotifin %50'sini götürür: bir kötü dalga koşuyu bitirmez
	var lost := 6.0 + 1.5 * wave
	for e in enemies:
		if not e.dead:
			lost += 30.0 if e.boss else float(EN[e.type].cost) * 1.5
	lost = round(minf(lost, reactor_max * 0.5))
	if has_w("armor"):
		lost = round(lost * 0.5)
		wagon_hit("armor")
	reactor_hp -= lost
	reactor_flash = 0.4
	shake = maxf(shake, 8.0)
	aberr = maxf(aberr, 0.8)
	add_text(REACTOR + Vector2(0, -50), "-%d" % lost, C_RED, 20)
	enemies.clear()
	shots.clear()
	wrecks.clear()
	minions.clear()
	zones.clear()
	queue.clear()
	if autotest:
		print("W%02d KAYIP | lokomotif -%d → %d/%d | hurda %d" % [wave, lost, reactor_hp, reactor_max, gold])
	if reactor_hp <= 0.0 and has_w("spare") and not spare_used:
		# Yedek Lokomotif: bir kez kurtar
		spare_used = true
		reactor_hp = reactor_max * 0.5
		wagon_hit("spare")
		show_banner("YEDEK LOKOMOTİF DEVREDE!  Lokomotif %50 canla kurtuldu.", C_GREEN)
	if reactor_hp <= 0.0:
		reactor_hp = 0.0
		end_run(false)
		return
	if stop_kind == "boss":
		# Hurda Lordu: en fazla FINAL_TRIES kez denenir, kayıp hurda vermez
		boss_tries += 1
		if boss_tries >= FINAL_TRIES:
			end_run(false)
			return
		begin_prep()
		show_banner("LORD AYAKTA!  Lokomotif -%d  ·  Kalan deneme: %d" % [lost, FINAL_TRIES - boss_tries], C_RED)
		sfx("lose")
		return
	var inc := int((25 + 4 * wave) * 0.5)
	gold += inc
	to_map("SAVAŞ KAYBEDİLDİ  Lokomotif -%d  ·  +%d hurda" % [lost, inc], C_RED, "lose")


func to_map(msg: String, col: Color, snd: String) -> void:
	# savaş bitti: istasyon tamamlandı, haritaya dön
	wave += 2 if stop_kind == "elite" else 1
	if cur_node >= 0:
		map.nodes[cur_node].done = true
	state = "map"
	show_banner(msg, col)
	sfx(snd)


func end_run(victory: bool) -> void:
	won = victory
	state = "over"
	run_cores = int(round(run_cores * (1.0 + 0.2 * danger)))
	if victory and danger >= int(save_data.get("danger_max", 0)) and danger < 5:
		save_data.danger_max = danger + 1
	if tut_step >= 0:
		save_data.tut_done = true
	modal = ""
	gained_cores = run_cores
	save_data.cores = int(save_data.cores) + run_cores
	save_data.runs = int(save_data.runs) + 1
	if victory:
		save_data.wins = int(save_data.wins) + 1
	save_data.best = maxi(int(save_data.best), wave)
	write_save()
	sfx("win" if victory else "lose")
	if autotest:
		print("  saha: %s | düşman: %s" % [str(robots.filter(func(r): return r.loc == "field").map(func(r): return "%s hp%d alive%s pos%s" % [CLS[r.cls].name, r.hp, r.alive, r.pos])), str(enemies.map(func(e): return "%s@%d,%d" % [e.type, e.pos.x, e.pos.y]))])
		print("KOŞU BİTTİ: %s | dalga %d | öldürme %d | çekirdek %d" % ["ZAFER" if victory else "YENİLGİ", wave, kills, run_cores])
		get_tree().quit()
