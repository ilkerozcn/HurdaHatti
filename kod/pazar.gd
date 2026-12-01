extends "res://kod/makine.gd"
# =====================================================================
#  HURDA HATTI — PAZAR
#  Dalga arası pazar ve rastgele olaylar.
# =====================================================================

# ================================================================ PAZAR & OLAYLAR
func item_def(id: String) -> Dictionary:
	for it in ITEMS:
		if it.id == id:
			return it
	return {}


func item_cost(it: Dictionary) -> int:
	return int(round(it.cost * (1.0 + 0.06 * (wave - 1))))


func roll_shop() -> void:
	shop_offers.clear()
	var pool := ITEMS.duplicate()
	pool.shuffle()
	for it in pool:
		if shop_offers.size() >= 4:
			break
		if it.kind == "class" and not roster.has(it.cls):
			continue
		shop_offers.append({"id": it.id, "sold": false})


func reroll_cost() -> int:
	return 5 + 3 * shop_rerolls


func reroll_shop() -> void:
	if gold < reroll_cost():
		sfx("bad")
		return
	gold -= reroll_cost()
	shop_rerolls += 1
	roll_shop()
	sfx("coin")


func buy_item(i: int) -> void:
	var o: Dictionary = shop_offers[i]
	if o.sold:
		return
	var it := item_def(o.id)
	var c := item_cost(it)
	if gold < c:
		sfx("bad")
		return
	match it.kind:
		"robot":
			if robots.is_empty():
				return
			applying = {"id": it.id, "cost": c, "name": it.name}
			modal = ""
			show_banner("%s: bir robota tıkla  (sağ tık / Esc: iptal)" % it.name, C_BLUE)
		"class":
			class_buff[it.cls] += 1
			show_banner("%s takıldı!" % it.name, C_BLUE)
		"now":
			match it.id:
				"repair":
					reactor_hp = minf(reactor_max, reactor_hp + 40.0)
				"token":
					spins_bonus += 2
				"boots":
					kicks_left += 2
		"perm":
			items_owned[it.id] = int(items_owned.get(it.id, 0)) + 1
			if it.id == "plating":
				reactor_max += 30.0
				reactor_hp += 30.0
	gold -= c
	o.sold = true
	sfx("coin")


func apply_item(r: Dictionary) -> void:
	var id: String = applying.id
	match id:
		"polish":
			if r.rar >= 4:
				show_banner("Bu robot zaten Plazma!", C_RED)
				sfx("bad")
				return
			r.rar += 1
		"train":
			r.xp += 2
		"rewire":
			var tr := rng.randi_range(0, TRAITS.size() - 1)
			while tr == r.trait or tr == r.trait2:
				tr = rng.randi_range(0, TRAITS.size() - 1)
			r.trait = tr
			show_banner("Yeni özellik: %s" % TRAITS[tr][0], C_BLUE)
		"rebrand":
			r.brand = (r.brand + 1) % BRANDS.size()
	applying = null
	selected = r
	var p := robot_screen_pos(r)
	add_ring(p, C_BLUE, 50.0)
	for i in 14:
		add_part(p, C_BLUE, 160.0)
	sfx("level")
	check_star(r)


func cancel_apply() -> void:
	if applying == null:
		return
	gold += applying.cost
	applying = null
	show_banner("İptal edildi, hurda iade edildi.", C_DIM)


func open_event() -> void:
	modal_data = EVENTS[rng.randi_range(0, EVENTS.size() - 1)]
	modal = "event"
	sfx("level")


func event_cost(act: String) -> int:
	match act:
		"trader_buy":
			return 50
		"black_chip":
			return 70
	return 0


func do_event(act: String) -> void:
	var c := event_cost(act)
	if gold < c:
		sfx("bad")
		return
	gold -= c
	modal = ""
	modal_data = null
	match act:
		"trader_buy":
			give_robot(roster[rng.randi_range(0, 5)], 3)
		"chest_open":
			if rng.randf() < 0.65:
				gold += 90
				show_banner("Sandıktan 90 hurda çıktı!", C_GOLD)
				sfx("win")
			else:
				reactor_hp = maxf(1.0, reactor_hp - 25.0)
				show_banner("Sandık patladı! Reaktör -25", C_RED)
				shake = 10.0
				aberr = 1.0
				sfx("boom")
		"rain_gold":
			gold += 60
			sfx("coin")
		"rain_spin":
			spins_bonus += 3
		"stray_take":
			give_robot(roster[rng.randi_range(0, 5)], 2)
		"stray_scrap":
			gold += 40
			sfx("coin")
		"surge_take":
			items_owned["surge"] = int(items_owned.get("surge", 0)) + 1
			reactor_max = maxf(40.0, reactor_max - 25.0)
			reactor_hp = minf(reactor_hp, reactor_max)
			show_banner("Robotlar güç doldu: ATK +%10", C_GOLD)
		"eng_xp":
			var best = null
			var bp := -1.0
			for r in robots:
				var pw: float = calc(r).atk
				if pw > bp:
					bp = pw
					best = r
			if best != null:
				best.xp += 3
				selected = best
				show_banner("%s +3 emme seviyesi kazandı!" % rname(best), C_GOLD)
				check_star(best)
		"eng_heal":
			reactor_hp = reactor_max
			sfx("heal")
		"black_chip":
			open_chip(false)
		"storm_in":
			next_wave_mod = {"hp": 1.25, "gold": true}
			show_banner("Fırtına yaklaşıyor... ödüller x2!", Color("#ff9a3c"))


func sector_unlocked(i: int) -> bool:
	match i:
		1:
			return int(save_data.best) >= 10
		2:
			return int(save_data.wins) >= 1
	return true
