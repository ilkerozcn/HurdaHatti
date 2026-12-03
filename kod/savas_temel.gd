extends "res://kod/kosu.gd"
# =====================================================================
#  HURDA HATTI — SAVAŞ TEMELİ
#  Düşmanlar, hasar, mermiler, alanlar, taret/dron çağırma.
# =====================================================================

# ================================================================ BATTLE
func hp_mult(w: int) -> float:
	return 1.0 + 0.3 * (w - 1) + 0.036 * (w - 1) * (w - 1)


func deploy_army() -> void:
	# Arena: tüm düşman ordusu savaş başında sağ yarıya dizilir.
	var front: Array = []
	var back: Array = []
	var bosses: Array = []
	for en in queue:
		if EN[en.type].get("lord", false):
			bosses.append(en)
		elif float(EN[en.type].range) >= 100.0:
			back.append(en)
		else:
			front.append(en)
	queue.clear()
	place_group(front, ARMY_FRONT_X, 1.0)
	place_group(back, ARMY_BACK_X, -1.0)
	for i in bosses.size():
		place_one(bosses[i], Vector2(ARMY_BOSS_X, (POS_Y_MIN + POS_Y_MAX) * 0.5 + (i - (bosses.size() - 1) * 0.5) * 90.0))


func place_group(list: Array, x0: float, dir: float) -> void:
	# Sütun sütun dizer; her sütunda en fazla ARMY_ROWS düşman.
	var top: float = POS_Y_MIN + 14.0
	var h: float = POS_Y_MAX - POS_Y_MIN - 28.0
	var i := 0
	while i < list.size():
		var n := mini(ARMY_ROWS, list.size() - i)
		var col := int(i / ARMY_ROWS)
		var x: float = clampf(x0 + dir * col * ARMY_COL_GAP, ARMY_FRONT_X, FIELD.end.x - 30.0)
		for k in n:
			var y: float = top + h * (k + 0.5) / n
			place_one(list[i + k], Vector2(x + (12.0 if k % 2 == 1 else 0.0), y))
		i += n


func place_one(en: Dictionary, p: Vector2) -> void:
	spawn_enemy(en, p, false)
	fx.append({"k": "ring", "p": p, "r": 26.0, "t": 0.35, "t0": 0.35, "col": Color("#ff7a2a")})


func spawn_enemy(entry: Dictionary, at = null, jitter := true) -> void:
	var tp: String = entry.type
	var d: Dictionary = EN[tp]
	var boss: bool = EN[tp].get("lord", false)
	var dang := 1.0 + 0.15 * danger
	var hm: float = hp_mult(wave) * dang * float(next_wave_mod.get("hp", 1.0)) * ARMY_HP
	if sector == 1:
		hm *= 1.1
	var hp: float = d.hp * dang * float(LORD_HP[clampi(region, 0, LORD_HP.size() - 1)]) if boss else d.hp * hm
	var dmg: float = d.dmg * (1.0 + 0.11 * (wave - 1)) * (1.0 + 0.1 * danger) * (1.0 if boss else ARMY_DMG)
	var reward: int = d.reward
	var spd: float = d.spd * rng.randf_range(0.9, 1.1)
	if sector == 2:
		spd *= 0.85
	var armor := 0.35 if tp == "shield" else 0.0
	var affix := -1
	var shield := 0.0
	if entry.elite:
		hp *= 1.8
		dmg *= 1.3
		reward *= 3
		if wave >= 8:
			affix = rng.randi_range(0, AFFIX.size() - 1)
		match affix:
			0:
				spd *= 1.4
			1:
				armor += 0.2
			3:
				shield = hp * 0.5
	armor = minf(armor, 0.5)
	var pos := Vector2(FIELD.end.x - 30, rng.randf_range(POS_Y_MIN, POS_Y_MAX))
	if boss:
		pos.y = (POS_Y_MIN + POS_Y_MAX) * 0.5
	if at != null:
		pos = at
		if jitter:
			pos += Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20))
	else:
		fx.append({"k": "ring", "p": Vector2(FIELD.end.x - 8, pos.y), "r": 30.0, "t": 0.3, "t0": 0.3, "col": Color("#ff7a2a")})
	var e := {
		"type": tp, "pos": pos, "hp": hp, "maxhp": hp, "spd": spd, "dmg": dmg,
		"aspd": d.aspd, "range": d.range, "cd": 0.5, "armor": armor,
		"fly": tp == "flyer", "ranged": tp == "gunner" or tp == "queen", "bomb": tp == "bomber", "boss": boss,
		"elite": entry.elite, "slow": 0.0, "slow_t": 0.0, "flash": 0.0, "tgt": null, "reward": reward,
		"rad": d.rad * 1.4, "dead": false, "walk": rng.randf() * 10.0, "spawn_cd": 4.0,
		"affix": affix, "shield": shield, "age": 0.0, "heal_cd": 2.0, "atk_t": 0.0, "stun_t": 0.0, "taunt_t": 0.0, "taunt_by": null,
		"cloak": tp == "stalker", "reveal_t": 0.0, "aura_cd": 2.0, "trail_cd": 0.5, "charge_cd": 3.0, "charge_t": 0.0, "hit_list": [],
		"leap_cd": 3.0, "leap": null, "lift": 0.0, "phase": 1, "charge_dir": Vector2.LEFT,
	}
	enemies.append(e)
	var seen: Array = save_data.get("seen", [])
	if not seen.has(tp):
		seen.append(tp)
		save_data.seen = seen
	if boss:
		shake = 10.0
		aberr = 0.8
		sfx("boom")


func upd_vents(dt: float) -> void:
	for v in vents:
		v.t -= dt
		if v.t <= 0.0:
			v.t = rng.randf_range(8.0, 12.0)
			fx.append({"k": "ring", "p": v.p, "r": 70.0, "t": 0.45, "t0": 0.45, "col": Color("#ff6a1a")})
			for i in 22:
				add_chunk(v.p, Color("#ff8a2a") if i % 2 == 0 else Color("#ffd447"), 3.0)
			for r in robots:
				if r.loc == "field" and r.alive and r.pos.distance_to(v.p) < 62.0:
					hurt_robot(r, 15.0 + 5.0 * wave, null)
			for e in enemies:
				if not e.dead and not e.fly and e.pos.distance_to(v.p) < 62.0:
					deal(e, e.maxhp * 0.2, false, null)
			shake = maxf(shake, 6.0)
			sfx("boom")


func mine_boom(p: Vector2, dmg := -1.0, own = null) -> void:
	if dmg < 0.0:
		dmg = 35.0 + 12.0 * wave
	fx.append({"k": "ring", "p": p, "r": 65.0, "t": 0.35, "t0": 0.35, "col": Color("#ff5a3a")})
	for i in 14:
		add_chunk(p, Color("#ffd447") if i % 2 == 0 else Color("#5d5b6b"), 3.0)
	for e in enemies:
		if not e.dead and e.pos.distance_to(p) <= 65.0:
			deal(e, dmg, true, own)
	shake = maxf(shake, 5.0)
	sfx("boom")


func cluster_target(p: Vector2, maxd: float):
	var best = null
	var bn := -1
	for e in enemies:
		if e.dead or e.cloak or p.distance_to(e.pos) > maxd:
			continue
		var n := 0
		for o in enemies:
			if not o.dead and o.pos.distance_to(e.pos) < 70.0:
				n += 1
		if n > bn:
			bn = n
			best = e
	return best


func shell(r: Dictionary, target: Vector2, mult: float, aoe: float, burn: bool, delay: float, extra := {}) -> void:
	var sh := {"arc": true, "a": r.pos + Vector2(16, -24), "b": target, "pos": r.pos + Vector2(16, -24), "t": -delay, "dur": 0.8, "src": r, "mult": mult,
		"aoe": aoe, "burn": burn, "foe": false, "done": false, "col": Color("#ffb03a"), "spd": 0.0, "tgt": null}
	sh.merge(extra, true)
	shots.append(sh)


func upd_arc(s_: Dictionary, dt: float) -> void:
	s_.t += dt
	if s_.t < 0.0:
		return
	var k: float = minf(1.0, s_.t / s_.dur)
	s_.pos = s_.a.lerp(s_.b, k) + Vector2(0, -sin(k * PI) * 95.0)
	if k >= 1.0:
		s_.done = true
		var src: Dictionary = s_.src
		fx.append({"k": "ring", "p": s_.b, "r": s_.aoe, "t": 0.35, "t0": 0.35, "col": Color("#ffb03a")})
		for i in 8:
			add_chunk(s_.b, Color("#6a5040") if i % 2 == 0 else Color("#ffb03a"), 2.5)
		for e in enemies:
			if not e.dead and e.pos.distance_to(s_.b) <= s_.aoe + e.rad * 0.5:
				hit_enemy(e, src, s_.mult, false)  # boss bonusu artık hit_enemy içinde
		if s_.burn:
			zones.append({"p": s_.b, "r": s_.aoe, "t": 3.0, "t0": 3.0, "dps": src.s.atk * 0.45, "side": "enemy", "src": src, "col": Color("#ff7a1a")})
		if s_.has("napalm"):
			zones.append({"p": s_.b, "r": 110.0, "t": 6.0, "t0": 6.0, "dps": src.s.atk * 0.8 * s_.napalm, "side": "enemy", "src": src, "col": Color("#ff5a1a")})
		shake = maxf(shake, 2.5)
		sfx("boom")


func upd_zones(dt: float) -> void:
	for z in zones:
		z.t -= dt
		if z.side == "enemy":
			for e in enemies:
				if not e.dead and e.pos.distance_to(z.p) <= z.r:
					deal(e, z.dps * dt, false, z.src, true)
		else:
			for r in robots:
				if r.loc == "field" and r.alive and r.pos.distance_to(z.p) <= z.r:
					hurt_robot(r, z.dps * dt, null)
	zones = zones.filter(func(x): return x.t > 0.0)


func spawn_turret(r: Dictionary) -> void:
	var p: Vector2 = r.pos + Vector2(rng.randf_range(45, 95), rng.randf_range(-55, 55))
	p = clamp_ground(p)
	minions.append({"kind": "turret", "owner": r, "p": p, "life": 15.0, "cd": 0.6, "ang": 0.0, "boost_t": 0.0, "dead": false, "born": t, "temp": false, "big": false, "tgt": null, "phase": 0.0})
	add_ring(p, Color("#f0d24a"), 30.0)
	for i in 6:
		add_part(p, Color("#f0d24a"), 90.0)
	r.atk_t = 0.3
	sfx("stop")


func spawn_drone(r: Dictionary, temp: bool, life: float) -> void:
	minions.append({"kind": "drone", "owner": r, "p": r.pos + Vector2(rng.randf_range(-10, 10), -26), "cd": rng.randf() * 0.5, "tgt": null,
		"phase": rng.randf() * TAU, "temp": temp, "life": life, "dead": false, "big": r.cls == 8 and r.branch == 1 and not temp, "born": t, "ang": 0.0, "boost_t": 0.0})


func nearest_enemy(p: Vector2, maxd: float, except = null):
	var best = null
	var bd := maxd
	for e in enemies:
		if e.dead or e == except or e.cloak:
			continue
		var d := p.distance_to(e.pos)
		if d <= bd:
			bd = d
			best = e
	return best


func target_for(p: Vector2, rng_: float):
	# arena: menzildeki en yakın düşman
	var best = null
	var bd := 1e9
	for e in enemies:
		if e.dead or e.cloak:
			continue
		var d := p.distance_to(e.pos)
		if d <= rng_ + e.rad and d < bd:
			bd = d
			best = e
	return best


func hit_enemy(e: Dictionary, r: Dictionary, mult: float, proc: bool) -> void:
	if e.dead:
		return
	var s: Dictionary = r.s
	var dmg: float = s.atk * mult * float(r.get("dmg_aura", 1.0))
	var crit: bool = rng.randf() < s.crit
	if r.get("first_crit", false):
		# Kuzgun İşleri 6: ilk vuruş garanti kritik
		r.first_crit = false
		crit = true
		brand_hit("kuzgun_ilk_kritik")
	if crit:
		dmg *= s.critm
	if s.exec > 1.0 and e.hp < e.maxhp * 0.35:
		dmg *= s.exec
	if e.boss:
		dmg *= 1.0 + s.boss_bonus
	var ep: Vector2 = e.pos
	deal(e, dmg, crit, r)
	if proc and s.splash > 0.0:
		# hibrit "Biçen": vuruş çevreye sıçrar
		fx.append({"k": "ring", "p": ep, "r": 50.0, "t": 0.18, "t0": 0.18, "col": CLS[2].color})
		for o in enemies:
			if o != e and not o.dead and o.pos.distance_to(ep) <= 50.0:
				deal(o, dmg * s.splash, false, r, true)
	if s.slow > 0.0:
		e.slow = maxf(e.slow, s.slow)
		e.slow_t = 1.5
	if s.ls > 0.0 and r.alive:
		r.hp = minf(s.hp, r.hp + dmg * s.ls)
	if proc and s.zap > 0.0 and rng.randf() < s.zap:
		var o = nearest_enemy(e.pos, 140.0, e)
		if o != null:
			if r.brand == 1 and brand_lv(1) >= 2:
				brand_hit("volt_sok")
			if has_w("tesla"):
				wagon_hit("tesla")
			fx.append({"k": "bolt", "pts": PackedVector2Array([e.pos, o.pos]), "t": 0.14, "t0": 0.14, "col": C_GOLD})
			hit_enemy(o, r, 0.6, false)


func deal(e: Dictionary, dmg: float, crit: bool, r, quiet := false) -> void:
	if e.dead:
		return
	dmg *= (1.0 - e.armor) * overtime
	if r != null:
		r.dmg_total += dmg
	if e.shield > 0.0:
		var ab := minf(e.shield, dmg)
		e.shield -= ab
		dmg -= ab
	e.hp -= dmg
	e.reveal_t = 2.0
	if dmg >= 2.0:
		e.flash = 0.1
	if crit:
		add_text(e.pos + Vector2(rng.randf_range(-8, 8), -26), "%d!" % dmg, C_GOLD, 17)
		hitstop = maxf(hitstop, 0.02)
	elif dmg >= 1.0 and not quiet and rng.randf() < 0.55:
		add_text(e.pos + Vector2(rng.randf_range(-10, 10), -22), str(int(dmg)), C_TEXT, 12)
	if e.hp <= 0.0:
		kill(e, r)


func kill(e: Dictionary, r) -> void:
	e.dead = true
	kills += 1
	steam = minf(STEAM_MAX, steam + STEAM_KILL)
	var g: int = e.reward + chip_count("bounty")
	if r != null:
		g += r.s.loot
		if r.brand == 3 and brand_lv(3) >= 1:
			brand_hit("pas_hurda")
		if r.loot_t > 0.0:
			g *= 3
	if sector == 1:
		g = int(ceil(g * 1.25))
	if next_wave_mod.has("gold"):
		g *= 2
	if has_w("loot"):
		g = int(ceil(g * 1.5))
		wagon_hit("loot")
	gold += g
	for i in mini(g, 5):
		ui_fx.append({"k": "coin", "a": e.pos + shake_off + Vector2(rng.randf_range(-8, 8), -10), "b": Vector2(232, 23), "t": -i * 0.05, "dur": rng.randf_range(0.55, 0.8), "done": false})
	shatter(tex_enemy[e.type], e.pos, 2.0, 1.4 if e.boss else 1.0)
	var cols := [Color("#b25a2e"), Color("#713521"), Color("#5d5b6b"), Color("#e39150")]
	for i in (20 if e.boss else 5):
		add_chunk(e.pos, cols[i % 4], 5.0 if e.boss else 3.0)
	add_ring(e.pos, Color("#ff9a3c"), 90.0 if e.boss else 24.0)
	if e.type == "splitter":
		for i in 2:
			spawn_enemy({"type": "bug", "elite": false}, e.pos)
	if e.boss:
		shake = 16.0
		hitstop = 0.3
		flash_white = 0.5
		aberr = 1.2
		sfx("boom")
		show_banner("%s YIKILDI!" % EN[e.type].name.to_upper(), C_GOLD)
	elif e.elite:
		hitstop = maxf(hitstop, 0.06)
		shake = maxf(shake, 4.0)
		sfx("boom")
	else:
		sfx("hit")


func upd_enemy(e: Dictionary, dt: float, alive_r: Array) -> void:
	e.flash = maxf(0.0, e.flash - dt)
	e.atk_t = maxf(0.0, e.atk_t - dt)
	e.slow_t -= dt
	if e.slow_t <= 0.0:
		e.slow = 0.0
	e.cd -= dt
	e.age += dt
	if e.affix == 2:
		e.hp = minf(e.maxhp, e.hp + e.maxhp * 0.02 * dt)
	if e.type == "welder":
		e.heal_cd -= dt
		if e.heal_cd <= 0.0:
			e.heal_cd = 2.0
			for o in enemies:
				if not o.dead and o != e and o.pos.distance_to(e.pos) < 90.0 and o.hp < o.maxhp:
					o.hp = minf(o.maxhp, o.hp + o.maxhp * 0.1)
					fx.append({"k": "beam", "a": e.pos, "b": o.pos, "t": 0.25, "t0": 0.25, "col": Color("#ffb347")})
	match e.type:
		"stalker":
			e.reveal_t = maxf(0.0, e.reveal_t - dt)
			var near := false
			for r in alive_r:
				if r.pos.distance_to(e.pos) < 110.0:
					near = true
					break
			e.cloak = not near and e.reveal_t <= 0.0
		"bulwark":
			e.aura_cd -= dt
			if e.aura_cd <= 0.0:
				e.aura_cd = 5.0
				for o in enemies:
					if not o.dead and o.pos.distance_to(e.pos) < 110.0:
						o.shield = minf(o.maxhp * 0.5, o.shield + o.maxhp * 0.25)
				fx.append({"k": "ring", "p": e.pos, "r": 110.0, "t": 0.45, "t0": 0.45, "col": Color("#4a9ad0")})
		"hive":
			e.spawn_cd -= dt
			if e.spawn_cd <= 0.0:
				e.spawn_cd = 4.0
				for i in 2:
					spawn_enemy({"type": "bug", "elite": false}, e.pos)
				add_ring(e.pos, Color("#c46a35"), 40.0)
		"king":
			# Erimiş Kral: kalkan dururken sersemletilemez; 6 sn'de bir robotların altına lav
			if e.shield > 0.0:
				e.stun_t = 0.0
			e.spawn_cd -= dt
			if e.spawn_cd <= 0.0:
				e.spawn_cd = 6.0
				var tg: Array = alive_r.filter(func(x): return x.alive)
				tg.shuffle()
				for i in mini(3, tg.size()):
					zones.append({"p": tg[i].pos, "r": 42.0, "t": 4.0, "t0": 4.0, "dps": 10.0 + 2.2 * wave, "side": "robot", "src": null, "col": Color("#ff6a1a")})
					fx.append({"k": "ring", "p": tg[i].pos, "r": 46.0, "t": 0.4, "t0": 0.4, "col": Color("#ff8a1a")})
				sfx("boom")
		"magma":
			e.trail_cd -= dt
			if e.trail_cd <= 0.0:
				e.trail_cd = 0.7
				zones.append({"p": e.pos + Vector2(0, 10), "r": 24.0, "t": 3.5, "t0": 3.5, "dps": 6.0 + 1.5 * wave, "side": "robot", "src": null, "col": Color("#ff5a1a")})
	if e.boss and e.phase == 1 and e.hp < e.maxhp * 0.5:
		e.phase = 2
		e.spd *= 1.35
		e.aspd *= 1.3
		show_banner("%s ÖFKELENDİ!" % EN[e.type].name.to_upper(), C_RED)
		shake = 10.0
		aberr = 1.0
		sfx("boom")
		if e.type == "dev":
			for i in 3:
				spawn_enemy({"type": "walker", "elite": true}, e.pos)
		elif e.type == "king":
			# erimiş kalkan + magma yürüyenler
			e.shield = e.maxhp * 0.25
			for i in 2:
				spawn_enemy({"type": "magma", "elite": false}, e.pos)
			fx.append({"k": "ring", "p": e.pos, "r": 90.0, "t": 0.6, "t0": 0.6, "col": Color("#ff8a1a")})
		else:
			for i in 2:
				spawn_enemy({"type": "welder", "elite": false}, e.pos)
	if not e.fly and not mines.is_empty():
		for m in mines:
			if not m.used and m.p.distance_to(e.pos) < 16.0 + e.rad * 0.5:
				m.used = true
				mine_boom(m.p, m.get("dmg", -1.0), m.get("own", null))
	if e.stun_t > 0.0:
		e.stun_t -= dt
		return
	var spd: float = e.spd * (1.0 - e.slow)
	if e.type == "ram":
		e.charge_cd -= dt
		if e.charge_t > 0.0:
			e.charge_t -= dt
			var dirc: Vector2 = e.charge_dir
			e.pos += dirc * e.spd * 3.5 * dt
			e.pos.x = maxf(e.pos.x, FIELD.position.x + 20.0)
			e.walk += dt * 25.0
			if int(e.age * 20.0) % 2 == 0:
				add_part(e.pos + Vector2(14, 10), Color("#8a7a6a"), 40.0)
			for r in alive_r:
				if r.alive and not e.hit_list.has(r) and r.pos.distance_to(e.pos) < 28.0:
					e.hit_list.append(r)
					r.pos += (r.pos - e.pos).normalized() * 36.0 + Vector2(-10, 0)
					hurt_robot(r, e.dmg * 1.5, e)
					shake = maxf(shake, 4.0)
					sfx("hurt")
			if e.pos.x <= FIELD.position.x + 20.0:
				e.charge_t = 0.0
			return
		elif e.charge_cd <= 0.0 and e.tgt != null and e.tgt.alive and e.pos.distance_to(e.tgt.pos) > 110.0:
			e.charge_t = 1.1
			e.charge_cd = 6.0
			e.charge_dir = (e.tgt.pos - e.pos).normalized()
			e.hit_list = []
			add_text(e.pos + Vector2(0, -34), "HÜCUM!", C_RED, 13)
	if e.type == "leaper":
		if e.leap != null:
			var L: Dictionary = e.leap
			L.t += dt
			var k: float = minf(1.0, L.t / 0.6)
			e.pos = L.a.lerp(L.b, k)
			e.lift = -sin(k * PI) * 60.0
			if k >= 1.0:
				e.leap = null
				e.lift = 0.0
				for r in alive_r:
					if r.alive and r.pos.distance_to(e.pos) < 40.0:
						hurt_robot(r, e.dmg * 1.5, e)
				add_ring(e.pos, Color("#ff9a3c"), 40.0)
				shake = maxf(shake, 3.0)
			return
		e.leap_cd -= dt
		if e.leap_cd <= 0.0:
			e.leap_cd = 5.0
			var lb = null
			var ld := 340.0
			for r in alive_r:
				if r.alive and CLS[r.cls].kind == "ranged" and r.pos.distance_to(e.pos) < ld:
					ld = r.pos.distance_to(e.pos)
					lb = r
			if lb != null:
				e.leap = {"a": e.pos, "b": lb.pos + Vector2(24, 0), "t": 0.0}
				e.tgt = lb
				return
	if e.type == "queen":
		e.spawn_cd -= dt
		if e.spawn_cd <= 0.0:
			e.spawn_cd = 5.5 if e.phase == 1 else 3.5
			for i in 3:
				spawn_enemy({"type": "bug", "elite": false}, e.pos)
			add_ring(e.pos, Color("#c46a35"), 60.0)
	# arena: hedef her zaman en yakın canlı robot (çekme/taunt öncelikli)
	var tgt = null
	if e.taunt_t > 0.0:
		e.taunt_t -= dt
	if not e.fly and e.taunt_t > 0.0 and e.taunt_by != null and e.taunt_by.alive:
		tgt = e.taunt_by
	elif e.tgt != null and e.tgt.alive and e.tgt.pos.distance_to(e.pos) < 170.0:
		tgt = e.tgt
	else:
		var bd := 1e9
		for r in alive_r:
			if not r.alive:
				continue
			var d: float = r.pos.distance_to(e.pos)
			if not e.fly and r.s.taunt > 0.0 and d < r.s.taunt:
				d -= 1000.0
			if d < bd:
				bd = d
				tgt = r
	e.tgt = tgt
	if tgt == null:
		return
	var tpos: Vector2 = tgt.pos
	var trad := 14.0
	var dist: float = e.pos.distance_to(tpos)
	if dist > e.range + trad + e.rad * 0.5:
		e.pos += (tpos - e.pos).normalized() * spd * dt
		e.walk += dt * spd * 0.25
	elif e.cd <= 0.0:
		e.cd = 1.0 / e.aspd
		enemy_attack(e, tgt, tpos)


func enemy_attack(e: Dictionary, tgt, tpos: Vector2) -> void:
	e.atk_t = 0.22
	if e.bomb:
		e.dead = true
		boom(e.pos, 65.0, e.dmg)
		return
	if e.type == "dev" or e.type == "king":
		boom(tpos, 80.0 if e.phase == 1 else 125.0, e.dmg)
		shake = 7.0
		return
	if e.ranged:
		shots.append({"pos": e.pos + Vector2(-10, -6), "tgt": tgt, "src": e, "dmg": e.dmg, "spd": 330.0, "foe": true, "col": Color("#ff7a3c"), "done": false})
		return
	if tgt != null:
		hurt_robot(tgt, e.dmg, e)
		if e.type == "frost":
			tgt.frozen_t = 2.0


func boom(p: Vector2, radius: float, dmg: float) -> void:
	fx.append({"k": "ring", "p": p, "r": radius, "t": 0.35, "t0": 0.35, "col": Color("#ff9a3c")})
	for i in 16:
		add_part(p, Color("#ff9a3c") if i % 2 == 0 else Color("#ffd447"), 220.0)
	for r in robots:
		if r.loc == "field" and r.alive and r.pos.distance_to(p) <= radius + 12.0:
			hurt_robot(r, dmg, null)
	shake = maxf(shake, 5.0)
	sfx("boom")


func hurt_robot(r: Dictionary, dmg: float, src) -> void:
	if not r.alive or r.inv_t > 0.0:
		return
	if r.s.dodge > 0.0 and rng.randf() < r.s.dodge:
		add_text(r.pos + Vector2(0, -26), "kaçtı", C_DIM, 11)
		return
	dmg *= (1.0 - r.s.armor) * overtime
	if r.shield > 0.0:
		var ab := minf(r.shield, dmg)
		r.shield -= ab
		dmg -= ab
	r.hp -= dmg
	if dmg >= 2.0:
		r.flash = 0.08
	add_energy(r, dmg / r.s.hp * 90.0)
	var refl: float = r.s.reflect * (2.0 if r.refl_t > 0.0 else 1.0)
	if r.refl_t > 0.0 and refl <= 0.0:
		refl = 0.5
	if src != null and refl > 0.0 and not src.dead:
		deal(src, dmg * refl, false, r)
	if r.hp <= 0.0:
		if r.s.revive and not r.revived:
			r.revived = true
			r.hp = r.s.hp * 0.4
			add_text(r.pos + Vector2(0, -30), "YEDEK PİL!" if r.brand != 0 or brand_lv(0) < 3 else "DEMİR İRADE!", C_GREEN, 13)
			if r.brand == 0 and brand_lv(0) >= 3:
				brand_hit("demir_kalkis")
			add_ring(r.pos, C_GREEN, 40.0)
		else:
			r.alive = false
			wrecks.append({"cls": r.cls, "tex": rtex(r, 14), "p": r.pos, "rot": rng.randf_range(-0.5, 0.5)})
			shatter(rtex(r, 14), r.pos + Vector2(0, 8), 2.0, 0.8)
			hitstop = maxf(hitstop, 0.05)
			shake = maxf(shake, 5.0)
			for i in 12:
				add_part(r.pos, CLS[r.cls].color, 180.0)
			add_part(r.pos, C_TEXT, 100.0)
			sfx("boom")
			if brand_lv(4) >= 3:
				# Yeşil Çark 6: düşen dostun yakınındakiler onarılır
				for o in robots:
					if o != r and o.loc == "field" and o.alive and o.pos.distance_to(r.pos) <= 150.0:
						o.hp = minf(o.s.hp, o.hp + o.s.hp * 0.25)
						fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.3, "t0": 0.3, "col": BRANDS[4][1]})
						brand_hit("yesil_onarim")


func upd_shots(dt: float) -> void:
	for s in shots:
		if s.has("arc"):
			upd_arc(s, dt)
			continue
		var tp: Vector2
		if s.foe:
			if s.tgt == null or not s.tgt.alive:
				s.done = true
				continue
			tp = s.tgt.pos
		else:
			if s.tgt.dead:
				s.done = true
				continue
			tp = s.tgt.pos
		var dir: Vector2 = tp - s.pos
		var step: float = s.spd * dt
		if dir.length() <= step + 6.0:
			s.done = true
			if s.foe:
				hurt_robot(s.tgt, s.dmg, s.src)
			elif s.src == null:
				deal(s.tgt, s.dmg, false, null)
			else:
				hit_enemy(s.tgt, s.src, s.get("mult", 1.0), not s.has("mult"))
		else:
			s.pos += dir.normalized() * step
	shots = shots.filter(func(x): return not x.done)


func separate() -> void:
	var n := enemies.size()
	for i in n:
		var a = enemies[i]
		if a.dead:
			continue
		for j in range(i + 1, n):
			var b = enemies[j]
			if b.dead or a.fly != b.fly:
				continue
			var d: Vector2 = b.pos - a.pos
			var minr: float = (a.rad + b.rad) * 0.8
			var l := d.length()
			if l < minr and l > 0.01:
				var push := d / l * (minr - l) * 0.5
				var wa := 0.1 if a.boss else 1.0
				var wb := 0.1 if b.boss else 1.0
				a.pos -= push * wa
				b.pos += push * wb
	for e in enemies:
		e.pos.y = clampf(e.pos.y, POS_Y_MIN, POS_Y_MAX)
