extends "res://kod/gorsel.gd"
# =====================================================================
#  HURDA HATTI — ROBOTLAR
#  Robot oluşturma, istatistik hesabı, emme, terfi (hibrit dahil), yerleştirme.
# =====================================================================

# ================================================================ ROBOTS
func new_robot(cls: int, rar: int) -> Dictionary:
	var r := {
		"id": next_id, "cls": cls, "rar": rar, "brand": rng.randi_range(0, BRANDS.size() - 1), "xp": 0, "star": 1, "branch": -1,
		"trait": rng.randi_range(0, TRAITS.size() - 1), "trait2": -1, "mods": {},
		"loc": "bench", "cell": Vector2i(-1, -1), "slot": -1,
		"pos": Vector2.ZERO, "hp": 1.0, "cd": 0.0, "alive": true, "shield": 0.0, "revived": false,
		"flash": 0.0, "tgt": null, "aura": 1.0, "lunge": 0.0, "s": {}, "born": t, "dmg_total": 0.0, "moving": false,
		"energy": 0.0, "skill_t": 0.0, "skill_act": "", "skill_tick": 0.0, "cast_t": 0.0, "od_t": 0.0, "od_amt": 0.0,
		"inv_t": 0.0, "loot_t": 0.0, "refl_t": 0.0, "evo_t": 0.0, "atk_t": 0.0, "aim": false, "jam": false, "frozen_t": 0.0, "build_cd": 1.5,
		"absorbed": {}, "inf": -1, "lock": false, "dmg_aura": 1.0, "first_crit": false, "walked": 0.0,
	}
	next_id += 1
	return r


func lvl(r: Dictionary) -> int:
	# emme seviyesi
	return mini(LV_MAX, 1 + int(r.xp))


func hybrid_of(r: Dictionary) -> int:
	# en çok emilen yabancı sınıf (yoksa -1); eşitlikte ilk emilen
	var best := -1
	var bv := 0
	for k in r.absorbed:
		if int(k) != r.cls and int(r.absorbed[k]) > bv:
			bv = int(r.absorbed[k])
			best = int(k)
	if best < 0 and has_w("hylab"):
		# Hibrit Laboratuvarı: hiç yabancı emmemiş robota da hibrit (sınıfa göre sabit)
		best = (int(r.cls) + 4) % CLS.size()
	return best


func hybrid_name(cls: int, inf: int, final: bool) -> String:
	return "%s %s%s" % [INFUSE[inf][0], CLS[cls].name, " Mk-II" if final else ""]


func rname(r: Dictionary) -> String:
	if r.branch < 0:
		return CLS[r.cls].name
	if r.branch == HYBRID:
		return hybrid_name(r.cls, r.inf, r.star >= 3)
	return BRANCH[r.cls][r.branch][1 if r.star >= 3 else 0]


func field_count() -> int:
	var n := 0
	for r in robots:
		if r.loc == "field":
			n += 1
	return n


func bench_count() -> int:
	var n := 0
	for r in robots:
		if r.loc == "bench":
			n += 1
	return n


func bench_free() -> int:
	return bench_cap - bench_count()


func robot_at_cell(c: Vector2i):
	for r in robots:
		if r.loc == "field" and r.cell == c:
			return r
	return null


func robot_at_slot(i: int):
	for r in robots:
		if r.loc == "bench" and r.slot == i:
			return r
	return null


func first_free_slot() -> int:
	for i in bench_cap:
		if robot_at_slot(i) == null:
			return i
	return -1


func cell_center(c: Vector2i) -> Vector2:
	return GRID_O + Vector2(c.x * CELL_W + CELL_W * 0.5, c.y * CELL_H + CELL_H * 0.5)


func cell_at(p: Vector2) -> Vector2i:
	var q := (p - GRID_O) / Vector2(CELL_W, CELL_H)
	if q.x < 0 or q.y < 0 or q.x >= GCOLS or q.y >= GROWS:
		return Vector2i(-1, -1)
	return Vector2i(int(q.x), int(q.y))


func slot_rect(i: int) -> Rect2:
	return Rect2(424 + i * 84, BENCH_Y, 76, 86)


func slot_at(p: Vector2) -> int:
	for i in bench_cap:
		if slot_rect(i).has_point(p):
			return i
	return -1


func free_cell_for(r: Dictionary) -> Vector2i:
	var cols := [3, 2, 1, 0]
	if CLS[r.cls].kind == "ranged":
		cols = [0, 1, 2, 3]
	for cx in cols:
		for cy in [1, 0, 2]:
			var c := Vector2i(cx, cy)
			if robot_at_cell(c) == null:
				return c
	return Vector2i(-1, -1)


func clamp_ground(p: Vector2) -> Vector2:
	# birim konumunu yer şeridinde tut
	return Vector2(clampf(p.x, FIELD.position.x + 30.0, FIELD.end.x - 30.0), clampf(p.y, POS_Y_MIN, POS_Y_MAX))


func robot_screen_pos(r: Dictionary) -> Vector2:
	if r.loc == "field":
		if state == "battle":
			return r.pos
		return cell_center(r.cell)
	return slot_rect(r.slot).get_center() + Vector2(0, -6)


func update_brands() -> void:
	brand_cnt = []
	brand_cnt.resize(BRANDS.size())
	brand_cnt.fill(0)
	for r in robots:
		if r.loc == "field":
			brand_cnt[r.brand] += 1


func brand_hit(k: String) -> void:
	brand_stats[k] = int(brand_stats.get(k, 0)) + 1


func brand_lv(b: int) -> int:
	# 0 = kapalı, 1/2/3 = 2/4/6 robot kademesi
	var n: int = brand_cnt[b]
	var lv := 0
	for k in BRAND_NEED.size():
		if n >= BRAND_NEED[k]:
			lv = k + 1
	return lv


func chip_count(id: String) -> int:
	return int(chips.get(id, 0))


func calc(r: Dictionary) -> Dictionary:
	var c: Dictionary = CLS[r.cls]
	var m: float = RAR[r.rar][2] * STAR_MULT[r.star] * (1.0 + LV_STEP * (lvl(r) - 1))
	var s := {
		"hp": c.hp * m, "atk": c.atk * m, "aspd": c.aspd, "range": c.range,
		"armor": 0.0, "crit": 0.05, "critm": 2.0, "ls": 0.0, "regen": 0.0,
		"dodge": 0.0, "reflect": 0.0, "cleave": 0.0, "exec": 1.0, "chain": 0,
		"slow": 0.0, "loot": 0, "taunt": 0.0, "heal": 0.0, "htargets": 1,
		"hshield": false, "aura": 0.0, "zap": 0.0, "revive": false, "vanguard": false,
		"leash": c.leash, "move": c.move,
		"aoe": 50.0 if r.cls == 6 else 0.0, "summon": 1.0, "turrets": 2, "drones": 2, "mine_mode": false,
		"mine_cd": 4.0, "burn": false, "boss_bonus": 0.0,
		"splash": 0.0, "builds": false, "summons": false, "energy_mult": 1.0, "first_crit": false,
	}
	if r.cls == 0:
		s.taunt = 110.0
	if r.cls == 3:
		s.chain = 2
	if r.cls == 5:
		s.heal = 15.0 * m
	var s3: bool = r.star >= 3
	var key: int = r.cls * 10 + r.branch
	if r.branch >= 0:
		match key:
			0:
				s.hp *= (1.6 if s3 else 1.35)
				s.armor += (0.3 if s3 else 0.2)
				s.taunt = (185.0 if s3 else 150.0)
			1:
				s.reflect = (0.6 if s3 else 0.35)
				s.atk *= 1.3
			10:
				s.crit += (0.4 if s3 else 0.25)
				s.critm = (3.0 if s3 else 2.5)
				s.range += 60.0
			11:
				s.aspd *= (2.2 if s3 else 1.7)
			20:
				s.cleave = (1.0 if s3 else 0.7)
			21:
				s.exec = (3.0 if s3 else 2.0)
				s.atk *= 1.15
			30:
				s.chain += (4 if s3 else 2)
			31:
				s.slow = (0.55 if s3 else 0.4)
				s.atk *= 1.15
			40:
				s.dodge = (0.45 if s3 else 0.3)
				s.aspd *= 1.2
			41:
				s.loot += (4 if s3 else 2)
				s.atk *= 1.25
			50:
				s.heal *= (1.6 if s3 else 1.3)
				s.hshield = true
				s.htargets = (3 if s3 else 2)
			51:
				s.aura = (0.35 if s3 else 0.2)
			60:
				s.aoe *= (1.5 if s3 else 1.25)
				s.burn = true
			61:
				s.atk *= (2.6 if s3 else 1.8)
				s.boss_bonus = 0.5
			70:
				s.turrets = (4 if s3 else 3)
				s.summon *= (1.8 if s3 else 1.4)
			71:
				s.mine_mode = true
				s.mine_cd = (3.0 if s3 else 4.0)
			80:
				s.drones = (6 if s3 else 4)
				s.summon *= 0.8
			81:
				s.drones = 1
				s.summon *= (5.0 if s3 else 3.0)
				s.crit += 0.2
	if r.branch == HYBRID and r.inf >= 0:
		match r.inf:
			0:
				s.armor += (0.3 if s3 else 0.2)
				s.hp *= (1.4 if s3 else 1.25)
				s.taunt = maxf(s.taunt, 110.0)
			1:
				s.crit += (0.3 if s3 else 0.2)
				s.critm += 0.5
			2:
				s.splash = (0.7 if s3 else 0.4)
			3:
				s.zap = maxf(s.zap, 0.45 if s3 else 0.3)
			4:
				s.aspd *= (1.4 if s3 else 1.25)
				s.dodge += (0.2 if s3 else 0.1)
			5:
				s.ls += (0.25 if s3 else 0.15)
				s.regen += (0.015 if s3 else 0.01)
			6:
				s.atk *= (1.35 if s3 else 1.2)
				s.boss_bonus += 0.4
			7:
				s.builds = true
				s.turrets = (2 if s3 else 1)
				s.summon *= (1.3 if s3 else 1.0)
			8:
				s.summons = true
				s.drones = (2 if s3 else 1)
				s.summon *= (0.9 if s3 else 0.7)
	for tr in [r.trait, r.trait2]:
		match tr:
			0:
				s.hp *= 1.2
			1:
				s.aspd *= 1.15
			2:
				s.atk *= 1.2
			3:
				s.range *= 1.2
				s.leash += 30.0
			4:
				s.ls += 0.12
			5:
				s.loot += 1
			6:
				s.armor += 0.12
			7:
				s.crit += 0.15
			8:
				s.atk *= 1.35
				s.hp *= 0.85
			9:
				s.revive = true
			10:
				s.slow = maxf(s.slow, 0.2)
			11:
				s.vanguard = true
	for k in r.mods:
		var lv: int = r.mods[k]
		match int(k):
			0:
				s.hp *= 1.0 + 0.12 * lv
			1:
				s.range *= 1.0 + 0.08 * lv
				s.crit += 0.03 * lv
			2:
				s.atk *= 1.0 + 0.10 * lv
			3:
				s.zap = 0.08 * lv
			4:
				s.aspd *= 1.0 + 0.09 * lv
			5:
				s.regen += 0.008 * lv
			6:
				s.aoe *= 1.0 + 0.08 * lv
				s.atk *= 1.0 + 0.08 * lv
			7:
				s.summon *= 1.0 + 0.12 * lv
			8:
				s.range *= 1.0 + 0.1 * lv
				s.summon *= 1.0 + 0.05 * lv
	if r.loc == "field":
		var bl := brand_lv(r.brand)
		match r.brand:
			0:  # Demir Yumruk
				if bl >= 1:
					s.hp *= 1.2
				if bl >= 3:
					s.revive = true
			1:  # Volt Atölyesi
				if bl >= 1:
					s.aspd *= 1.15
				if bl >= 2:
					s.zap = maxf(s.zap, 0.2)
				if bl >= 3:
					s.energy_mult = 1.4
			2:  # Kuzgun İşleri
				if bl >= 1:
					s.crit += 0.12
				if bl >= 2:
					s.critm += 0.6
				if bl >= 3:
					s.exec = maxf(s.exec, 2.0)
					s.first_crit = true
			3:  # Pas Kardeşleri
				if bl >= 1:
					s.loot += 1
			4:  # Yeşil Çark
				if bl >= 1:
					s.regen += 0.01
	s.atk *= 1.0 + 0.12 * chip_count("edge")
	s.aspd *= 1.0 + 0.12 * chip_count("overclock")
	if chips.has("repair"):
		s.regen += 0.015
	var cb: int = class_buff[r.cls]
	if cb > 0:
		match r.cls:
			0:
				s.hp *= 1.0 + 0.3 * cb
			1, 2:
				s.atk *= 1.0 + 0.25 * cb
			3:
				s.chain += cb
				s.atk *= 1.0 + 0.1 * cb
			4:
				s.aspd *= 1.0 + 0.25 * cb
			5:
				s.heal *= 1.0 + 0.3 * cb
			6:
				s.atk *= 1.0 + 0.25 * cb
			7, 8:
				s.summon *= 1.0 + 0.3 * cb
	s.crit += 0.06 * int(items_owned.get("scope", 0))
	s.aspd *= 1.0 + 0.07 * int(items_owned.get("cooler", 0))
	s.atk *= 1.0 + 0.1 * int(items_owned.get("surge", 0))
	if has_w("tesla"):
		s.zap = maxf(s.zap, 0.15)
	if has_w("hylab") and r.branch == HYBRID:
		s.hp *= 1.2
		s.atk *= 1.2
	s.armor = minf(s.armor, 0.75)
	return s


func roll_rarity() -> int:
	var L: float = luck + (wave - 1) * 0.12 + chip_count("luck") * 1.0
	if has_w("star"):
		L += 2.5
		wagon_hit("star")
	var w := [maxf(10.0, 62.0 - 7.0 * L), 26.0 + 2.5 * L, 9.0 + 3.0 * L, 2.6 + 1.2 * L, 0.4 + 0.3 * L]
	var total := 0.0
	for x in w:
		total += x
	var roll := rng.randf() * total
	for i in w.size():
		roll -= w[i]
		if roll <= 0.0:
			return i
	return 0


func melt_gain(a: Dictionary) -> int:
	if has_w("shop"):
		wagon_hit("shop")
	return 1 + a.rar + int(a.xp / 2) + (1 if chips.has("melt") else 0) + (1 if has_w("shop") else 0)


func melt_preview(a: Dictionary, b: Dictionary) -> String:
	var g := melt_gain(a)
	var nl := mini(LV_MAX, 1 + int(b.xp) + g)
	var s := "EM: %s → %s\nSv.%d → Sv.%d" % [rname(a), rname(b), lvl(b), nl]
	if lvl(b) >= LV_MAX:
		s = "EM: %s → %s\nSv.%d (en yüksek)" % [rname(a), rname(b), LV_MAX]
	var m: int = a.cls
	if b.mods.has(m):
		if b.mods[m] < 5:
			s += ", %s %s" % [MODS[m][0], roman(b.mods[m] + 1)]
		else:
			s += " (%s zaten V)" % MODS[m][0]
	elif b.mods.size() < b.rar + 1:
		s += ", yeni modül: %s I" % MODS[m][0]
	else:
		s += "\n(modül yuvası dolu: değiştir ya da +%d Sv'ye çevir)" % mod_conv_gain(a)
	if b.star == 1 and nl >= PROMO1_LV:
		s += "\nTERFİ! Yol seçeceksin."
		if a.cls != b.cls or hybrid_of(b) >= 0:
			var ab: Dictionary = b.absorbed.duplicate()
			ab[a.cls] = int(ab.get(a.cls, 0)) + g
			var hy := hybrid_of({"cls": b.cls, "absorbed": ab})
			if hy >= 0:
				s += " Hibrit: %s" % hybrid_name(b.cls, hy, false)
	elif b.star == 2 and b.branch >= 0 and nl >= PROMO2_LV:
		s += "\nSON FORMA YÜKSELİR!"
	return s


func mod_conv_gain(a: Dictionary) -> int:
	# yuva doluyken modülü seviyeye çevirmenin değeri
	return 1 + int(a.rar)


func melt(a: Dictionary, b: Dictionary, auto_conv := true) -> void:
	# anında emme (bot, testler ve animasyon sonu bunu kullanır)
	robots.erase(a)
	melt_apply(a, b, auto_conv)


func melt_apply(a: Dictionary, b: Dictionary, auto_conv: bool) -> void:
	var g := melt_gain(a)
	b.xp += g
	b.absorbed[a.cls] = int(b.absorbed.get(a.cls, 0)) + g
	var m: int = a.cls
	var need_choice := false
	if b.mods.has(m):
		b.mods[m] = mini(5, b.mods[m] + 1)
	elif b.mods.size() < b.rar + 1:
		b.mods[m] = 1
	elif auto_conv:
		b.xp += mod_conv_gain(a)
	else:
		need_choice = true
	if selected == a:
		selected = b
	selected = b
	var p := robot_screen_pos(b)
	add_ring(p, CLS[a.cls].color, 46.0)
	for i in 16:
		add_part(p, CLS[a.cls].color if i % 3 != 0 else C_GOLD, 160.0)
	b.evo_t = maxf(b.evo_t, 0.35)
	add_text(p + Vector2(0, -34), "Sv.%d" % lvl(b), C_GOLD, 18)
	sfx("melt")
	if tut_step == 4:
		tut_step = 5
	if need_choice:
		# modül yuvası dolu: oyuncu seçecek (değiştir ya da seviyeye çevir)
		modal = "modfull"
		modal_data = {"b": b, "m": m, "conv": mod_conv_gain(a)}
		return
	check_star(b)


func mod_choose(rep_key: int) -> void:
	# rep_key >= 0: o modülü çıkar, yenisini koy; -1: seviyeye çevir
	var d = modal_data
	modal = ""
	modal_data = null
	if d == null:
		return
	var b: Dictionary = d.b
	if rep_key >= 0 and b.mods.has(rep_key):
		b.mods.erase(rep_key)
		b.mods[d.m] = 1
		show_banner("%s takıldı (%s söküldü)" % [MODS[d.m][0], MODS[rep_key][0]], C_BLUE)
	else:
		b.xp += int(d.conv)
		show_banner("Modül seviyeye çevrildi: +%d Sv" % int(d.conv), C_GOLD)
	sfx("coin")
	check_star(b)


# ---------------------------------------------------------------- EMME MODU & ANİMASYON
func absorb_mode_on() -> bool:
	# raf dolunca mod kendiliğinden açılır
	return absorb_mode or bench_free() <= 0


func start_absorb(a: Dictionary, b: Dictionary) -> void:
	if a.get("lock", false):
		show_banner("Kilitli robot emilemez.", C_RED)
		sfx("bad")
		return
	var p0 := robot_screen_pos(a)
	robots.erase(a)
	if selected == a:
		selected = b
	absorbing.append({"a": a, "b": b, "t": 0.0, "dur": ABSORB_TIME, "p0": p0})
	sfx("lever")


func upd_absorb(delta: float) -> void:
	if absorbing.is_empty():
		if not absorb_queue.is_empty() and modal == "":
			var nx = absorb_queue.pop_front()
			if robots.has(nx.a) and robots.has(nx.b):
				start_absorb(nx.a, nx.b)
				absorbing[-1].dur = ABSORB_TIME * 0.6
				absorbing[-1]["auto"] = true
		return
	for an in absorbing:
		an.t += delta
		if int(an.t * 40.0) % 2 == 0:
			var k: float = clampf(an.t / an.dur, 0.0, 1.0)
			var pos: Vector2 = absorb_pos(an, k)
			add_part(pos, CLS[an.a.cls].color, 40.0)
	var done: Array = absorbing.filter(func(x): return x.t >= x.dur)
	absorbing = absorbing.filter(func(x): return x.t < x.dur)
	for an in done:
		melt_apply(an.a, an.b, an.get("auto", false))


func absorb_pos(an: Dictionary, k: float) -> Vector2:
	# hedefe sarmal çizerek akan yol
	var p1 := robot_screen_pos(an.b)
	var e := k * k * (3.0 - 2.0 * k)
	var side: Vector2 = (p1 - an.p0).orthogonal().normalized() * 60.0 * sin(k * PI) * (1.0 - k)
	return an.p0.lerp(p1, e) + side + Vector2(0, -50.0 * sin(k * PI))


func finish_absorbs() -> void:
	# bekleyen animasyonları anında bitir (savaş başlarken, yeni sürüklemede)
	var all := absorbing.duplicate()
	absorbing.clear()
	for an in all:
		melt_apply(an.a, an.b, true)
	absorb_queue.clear()


func absorb_all(b: Dictionary) -> void:
	# raftaki kilitsiz robotlar sırayla hedefe emilir
	absorb_queue.clear()
	for r in robots:
		if r != b and r.loc == "bench" and not r.get("lock", false):
			absorb_queue.append({"a": r, "b": b})
	if absorb_queue.is_empty():
		show_banner("Rafta emilecek kilitsiz robot yok.", C_DIM)


func swap_robots(a: Dictionary, b: Dictionary) -> void:
	# emme modu kapalıyken üstüne bırakmak = yer değiştirmek
	var la: String = a.loc
	var ca: Vector2i = a.cell
	var sa: int = a.slot
	a.loc = b.loc
	a.cell = b.cell
	a.slot = b.slot
	b.loc = la
	b.cell = ca
	b.slot = sa
	sfx("click")


func check_star(b: Dictionary) -> void:
	if b.star == 1 and lvl(b) >= PROMO1_LV:
		b.star = 2
		sfx("level")
		modal = "branch"
		modal_data = b
		return
	if b.star == 2 and b.branch >= 0 and lvl(b) >= PROMO2_LV:
		b.star = 3
		evolve_fx(b)
		if b.trait2 < 0:
			var tr := rng.randi_range(0, TRAITS.size() - 1)
			while tr == b.trait:
				tr = rng.randi_range(0, TRAITS.size() - 1)
			b.trait2 = tr
		sfx("level")
		show_banner("SON FORM: %s!  Yeni özellik: %s" % [rname(b), TRAITS[b.trait2][0]], C_GOLD)
		add_ring(robot_screen_pos(b), C_GOLD, 60.0)


func evolve_fx(b: Dictionary) -> void:
	b.evo_t = 1.2
	var p := robot_screen_pos(b)
	fx.append({"k": "pillar", "p": p + Vector2(0, 24), "t": 1.2, "t0": 1.2, "col": C_GOLD})
	add_ring(p, C_GOLD, 70.0)
	for i in 30:
		add_part(p, C_GOLD if i % 2 == 0 else CLS[b.cls].color.lightened(0.4), 220.0)
	flash_white = maxf(flash_white, 0.3)
	sfx("level")


func pick_branch(i: int) -> void:
	var b = modal_data
	modal = ""
	modal_data = null
	if b == null:
		return
	if i == HYBRID:
		b.inf = hybrid_of(b)
		if b.inf < 0:
			i = 0
	b.branch = i
	evolve_fx(b)
	show_banner("TERFİ: %s → %s  ·  Yetenek: %s" % [CLS[b.cls].name, rname(b), SKILLS[skill_of(b)][0]], C_GOLD)
	check_star(b)


func sell_value(r: Dictionary) -> int:
	return (5 + r.rar * 6 + r.xp * 3) * (2 if has_w("furnace") else 1)


func sell(r: Dictionary) -> void:
	var v := sell_value(r)
	gold += v
	if has_w("furnace"):
		wagon_hit("furnace")
	robots.erase(r)
	if selected == r:
		selected = null
	add_text(BIN.get_center() + Vector2(0, -30), "+%d hurda" % v, C_GOLD, 16)
	for i in 10:
		add_part(BIN.get_center(), Color("#c46a35"), 120.0)
	sfx("coin")


func deploy(r: Dictionary, c: Vector2i) -> bool:
	if r.loc != "field" and field_count() >= field_limit:
		show_banner("Saha dolu (%d/%d). Önce bir robotu rafa al ya da başka robota emdir." % [field_count(), field_limit], C_RED)
		sfx("bad")
		return false
	r.loc = "field"
	r.cell = c
	r.slot = -1
	sfx("click")
	return true


func to_bench(r: Dictionary, i: int) -> void:
	r.loc = "bench"
	r.slot = i
	r.cell = Vector2i(-1, -1)
	sfx("click")


func drop(r: Dictionary, p: Vector2) -> void:
	var c := cell_at(p)
	if c.x >= 0:
		var o = robot_at_cell(c)
		if o == r:
			return
		if o != null:
			drop_on(r, o)
			return
		deploy(r, c)
		return
	var si := slot_at(p)
	if si >= 0:
		var o2 = robot_at_slot(si)
		if o2 == r:
			return
		if o2 != null:
			drop_on(r, o2)
			return
		to_bench(r, si)
		return
	if BIN.has_point(p):
		if r.get("lock", false):
			show_banner("Kilitli robot satılamaz. Önce kilidi aç.", C_RED)
			sfx("bad")
			return
		sell(r)


func drop_on(r: Dictionary, o: Dictionary) -> void:
	if absorb_mode_on():
		start_absorb(r, o)
	else:
		swap_robots(r, o)


# ================================================================ YETENEKLER
func skill_of(r: Dictionary) -> String:
	# hibrit: sınıfın temel yeteneği (gücü terfi kademesiyle artar)
	if r.branch < 0 or r.branch == HYBRID:
		return SKILL_MAP[r.cls][0]
	return SKILL_MAP[r.cls][r.branch + 1]


func add_energy(r: Dictionary, x: float) -> void:
	if r.jam:
		return
	r.energy = minf(100.0, r.energy + x * float(r.s.get("energy_mult", 1.0)))


# ================================================================ INPUT
func robot_under(p: Vector2):
	if state == "battle":
		for r in robots:
			if r.loc == "field" and r.alive and r.pos.distance_to(p) < 24.0:
				return r
		return null
	var c := cell_at(p)
	if c.x >= 0:
		return robot_at_cell(c)
	var si := slot_at(p)
	if si >= 0:
		return robot_at_slot(si)
	return null


# ================================================================ DRAW
func class_unlocked(i: int) -> bool:
	return i < 6 or up("cls%d" % i) > 0
