extends "res://kod/pazar.gd"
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
	bench_cap = 8 if sector == 2 else 6
	spins_max = 6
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
	floor_tex = make_floor(213, 138, 7 + sector, SECTORS[sector].floor)
	backdrop_tex = make_backdrop(sector)
	vents.clear()
	if sector == 1:
		for vp in [Vector2(890, 400), Vector2(1060, 520), Vector2(1190, 420)]:
			vents.append({"p": vp, "t": rng.randf_range(4.0, 9.0)})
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
	begin_prep()
	state = "prep"
	show_banner("Kolu çevir, hatları tuttur, robotlarını sahaya diz!", C_GOLD)


func begin_prep() -> void:
	spins_used = 0
	spins_bonus = 0
	kicks_left = kicks_free
	press_left = chip_count("press")
	preview = build_wave(wave)
	shop_rerolls = 0
	shop_seen = false
	roll_shop()
	state = "prep"


func build_wave(w: int) -> Dictionary:
	var elite_w := w == 5 or w == 15
	var boss_w := w == 10 or w == 20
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
		list.insert(int(list.size() / 3.0), {"type": "dev" if w == 10 else "queen", "elite": false})
	var counts := {}
	for e in list:
		var key: String = e.type
		counts[key] = counts.get(key, 0) + 1
	return {"list": list, "elite": elite_w, "boss": boss_w, "counts": counts, "theme": theme.name}


func start_wave() -> void:
	if state != "prep" or modal != "":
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
			r.shield = 0.0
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
	if applying != null:
		cancel_apply()
	queue = preview.list.duplicate()  # sim'in ilk karesinde deploy_army() hepsini dizer
	wave_time = 0.0
	overtime = 1.0
	overtime_lv = 0
	turret_cd = 1.0
	state = "battle"
	sfx("wave")
	if preview.boss:
		show_banner("BOSS DALGASI!", C_RED)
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
	reactor_hp = minf(reactor_max, reactor_hp + reactor_max * 0.15)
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
		print("W%02d temiz | menzilli yürüdü %dpx | %ds | reaktör %d/%d | hurda %d | saha %d raf %d | toplam ATK %d | çip %s" % [wave, walk, wave_time, reactor_hp, reactor_max, gold, field_count(), bench_count(), power, str(chips.keys())])
	if wave >= MAX_WAVE:
		run_cores += 10
		end_run(true)
		return
	var msg := "DALGA TEMİZLENDİ  +%d hurda" % inc
	if interest > 0:
		msg += "  (+%d faiz)" % interest
	if pas_up != null:
		msg += "  ·  %s +1 Sv" % rname(pas_up)
	next_wave(msg, C_GREEN, "win")
	if pas_up != null and modal == "":
		check_star(pas_up)


func wave_lost() -> void:
	# Arena: tüm robotlar düştü. Kalan düşmanların gücü kadar reaktör hasarı.
	# tek bir kayıp en fazla reaktörün %45'ini götürür: bir kötü dalga koşuyu bitirmez
	var lost := 4.0 + 1.0 * wave
	for e in enemies:
		if not e.dead:
			lost += 20.0 if e.boss else float(EN[e.type].cost) * 1.5
	lost = round(minf(lost, reactor_max * 0.45))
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
		print("W%02d KAYIP | reaktör -%d → %d/%d | hurda %d" % [wave, lost, reactor_hp, reactor_max, gold])
	if reactor_hp <= 0.0:
		reactor_hp = 0.0
		end_run(false)
		return
	if wave >= MAX_WAVE:
		# son dalga: en fazla FINAL_TRIES kez denenir ve kayıp hurda vermez
		# (yoksa kaybedip reaktörü onararak sonsuza kadar denenebiliyordu)
		final_tries += 1
		if final_tries >= FINAL_TRIES:
			end_run(false)
			return
		begin_prep()
		show_banner("SON SAVAŞ KAYBEDİLDİ  Reaktör -%d  ·  Kalan deneme: %d" % [lost, FINAL_TRIES - final_tries], C_RED)
		sfx("lose")
		return
	var inc := int((25 + 4 * wave) * 0.5)
	gold += inc
	next_wave("SAVAŞ KAYBEDİLDİ  Reaktör -%d  ·  +%d hurda" % [lost, inc], C_RED, "lose")


func next_wave(msg: String, col: Color, snd: String) -> void:
	wave += 1
	if wave == 7 or wave == 14:
		field_limit += 1
		msg += "   Saha limiti +1!"
	begin_prep()
	show_banner(msg, col)
	sfx(snd)
	if (wave - 1) in event_waves:
		open_event()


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
