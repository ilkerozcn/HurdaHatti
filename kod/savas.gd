extends "res://kod/makinist.gd"
# =====================================================================
#  HURDA HATTI — SAVAŞ
#  Savaş simülasyonu ve robot yapay zekâsı.
# =====================================================================

# ================================================================ BATTLE
func sim(dt: float) -> void:
	wave_time += dt
	upd_steam(dt)
	if not queue.is_empty():
		deploy_army()
	if wave_time > OVERTIME_AT:
		var lv := int((wave_time - OVERTIME_AT) / 10.0) + 1
		if lv != overtime_lv:
			overtime_lv = lv
			overtime = pow(1.5, lv)
			show_banner("AŞIRI ISINMA!  Tüm hasar ×%.1f" % overtime, C_RED)
			sfx("bad")
	var alive_r: Array = []
	for r in robots:
		if r.loc == "field" and r.alive:
			r.aura = 1.0
			alive_r.append(r)
	for r in alive_r:
		if r.s.aura > 0.0:
			for o in alive_r:
				if o.pos.distance_to(r.pos) <= r.s.range:
					o.aura = maxf(o.aura, 1.0 + r.s.aura)
	for r in alive_r:
		r.jam = false
		r.dmg_aura = 1.0
	if brand_lv(4) >= 2:
		# Yeşil Çark 4: 120 px içindeki dostlara +%10 hasar
		for r in alive_r:
			if r.brand == 4:
				for o in alive_r:
					if o.pos.distance_to(r.pos) <= 120.0:
						o.dmg_aura = 1.1
	for e in enemies:
		if e.type == "jammer" and not e.dead:
			for r in alive_r:
				if r.pos.distance_to(e.pos) < 100.0:
					r.jam = true
	for r in alive_r:
		if r.alive:
			upd_robot(r, dt)
	upd_minions(dt)
	upd_zones(dt)
	for e in enemies:
		if not e.dead:
			upd_enemy(e, dt, alive_r)
	separate()
	# yandan arena: herkes yer şeridinde kalsın; robotlar iç içe girmesin
	for i in alive_r.size():
		var a: Dictionary = alive_r[i]
		for j in range(i + 1, alive_r.size()):
			var b: Dictionary = alive_r[j]
			var dv: Vector2 = b.pos - a.pos
			var l := dv.length()
			if l < 34.0 and l > 0.01:
				var push := dv / l * (34.0 - l) * 0.5
				a.pos -= push
				b.pos += push
	for r in alive_r:
		r.pos = clamp_ground(r.pos)
	upd_shots(dt)
	if sector == 1:
		upd_vents(dt)
	if has_w("cannon"):
		# Top Vagonu: tren 3 sn'de bir en kalabalık gruba top atar
		cannon_cd -= dt
		if cannon_cd <= 0.0:
			cannon_cd = 3.0
			var ct = cluster_target(REACTOR, 3000.0)
			if ct != null:
				var cp: Vector2 = ct.pos
				fx.append({"k": "ring", "p": cp, "r": 70.0, "t": 0.4, "t0": 0.4, "col": Color("#ff9a3c")})
				fx.append({"k": "laser", "a": REACTOR + Vector2(20, -30), "b": cp, "t": 0.15, "t0": 0.15, "col": Color("#ffd447"), "w": 3.0})
				for e in enemies:
					if not e.dead and e.pos.distance_to(cp) <= 70.0:
						deal(e, 20.0 + 8.0 * wave, false, null)
				shake = maxf(shake, 3.0)
				sfx("boom")
				wagon_hit("cannon")
	if chips.has("turret"):
		turret_cd -= dt
		if turret_cd <= 0.0:
			turret_cd = 1.0
			var best := 0.0
			for r in alive_r:
				best = maxf(best, r.s.atk)
			var e = nearest_enemy(REACTOR, 2000.0)
			if e != null and best > 0.0:
				shots.append({"pos": REACTOR + Vector2(0, -20), "tgt": e, "src": null, "dmg": best * 0.6, "spd": 520.0, "foe": false, "col": C_BLUE, "done": false})
	enemies = enemies.filter(func(x): return not x.dead)
	if enemies.is_empty():
		wave_cleared()
		return
	var any_alive := false
	for r in robots:
		if r.loc == "field" and r.alive:
			any_alive = true
			break
	if not any_alive:
		wave_lost()


func lob(r: Dictionary, e: Dictionary) -> void:
	shell(r, e.pos + Vector2(-e.spd * 0.6, 0), 1.0, r.s.aoe, r.s.burn, 0.0)
	r.lunge = 0.1
	r.atk_t = 0.3
	add_energy(r, 16.0)
	sfx("shot")


func upd_builder(r: Dictionary, dt: float) -> void:
	r.build_cd -= dt
	if r.build_cd > 0.0 or (enemies.is_empty() and queue.is_empty()):
		return
	var s: Dictionary = r.s
	if s.mine_mode:
		r.build_cd = s.mine_cd
		var p := Vector2(rng.randf_range(860, 1180), clampf(r.pos.y + rng.randf_range(-120, 120), POS_Y_MIN, POS_Y_MAX))
		mines.append({"p": p, "used": false, "dmg": s.atk * 3.0 * s.summon, "own": r})
		fx.append({"k": "laser", "a": r.pos, "b": p, "t": 0.2, "t0": 0.2, "col": C_GOLD, "w": 2.0})
		r.atk_t = 0.3
		return
	var have := 0
	for m in minions:
		if m.kind == "turret" and m.owner == r:
			have += 1
	if have >= s.turrets:
		r.build_cd = 1.0
		return
	r.build_cd = 6.0
	spawn_turret(r)


func upd_summoner(r: Dictionary) -> void:
	var have := 0
	for m in minions:
		if m.kind == "drone" and m.owner == r and not m.temp:
			have += 1
	while have < r.s.drones:
		spawn_drone(r, false, 0.0)
		have += 1


func upd_minions(dt: float) -> void:
	for m in minions:
		var o: Dictionary = m.owner
		if not o.alive or o.loc != "field":
			m.dead = true
			continue
		if m.kind == "turret":
			m.life -= dt
			m.boost_t = maxf(0.0, m.boost_t - dt)
			if m.life <= 0.0:
				m.dead = true
				add_ring(m.p, Color("#8a8a8a"), 20.0)
				continue
			m.cd -= dt
			var e = target_for(m.p, 220.0)
			if e != null:
				m.ang = (e.pos - m.p).angle()
				if m.cd <= 0.0:
					m.cd = 0.55 if m.boost_t <= 0.0 else 0.25
					shots.append({"pos": m.p + Vector2(cos(m.ang), sin(m.ang)) * 12.0 + Vector2(0, -8), "tgt": e, "src": o, "dmg": 0.0, "spd": 620.0, "foe": false, "col": Color("#ffe27a"), "done": false, "mult": 0.9 * o.s.summon})
					add_energy(o, 3.0)
		else:
			if m.temp:
				m.life -= dt
				if m.life <= 0.0:
					m.dead = true
					continue
			m.cd -= dt
			var tg = m.tgt
			var drange: float = maxf(o.s.range, 220.0)  # yakın dövüşçü hibritlerin dronları da uzağa uçabilsin
			if tg == null or tg.dead or tg.cloak or tg.pos.distance_to(o.pos) > drange + 60.0:
				tg = nearest_enemy(o.pos, drange)
				m.tgt = tg
			var dest: Vector2
			if tg != null:
				dest = tg.pos + Vector2(0, -14)
			else:
				dest = o.pos + Vector2(cos(t * 2.0 + m.phase), sin(t * 2.0 + m.phase) * 0.5) * 30.0 + Vector2(0, -30)
			var dv: Vector2 = dest - m.p
			var sp := 200.0 if m.big else 270.0
			if dv.length() > 3.0:
				m.p += dv.normalized() * minf(dv.length(), sp * dt)
				m.ang = dv.x
			if tg != null and m.p.distance_to(tg.pos + Vector2(0, -14)) < 18.0 and m.cd <= 0.0:
				m.cd = 1.0 / o.s.aspd
				hit_enemy(tg, o, o.s.summon * (0.7 if m.temp else 1.0), false)
				add_energy(o, 10.0 if m.big else 4.0)
				add_part(tg.pos, Color("#ff6fb0"), 80.0)
	minions = minions.filter(func(x): return not x.dead)


func upd_robot(r: Dictionary, dt: float) -> void:
	var s: Dictionary = r.s
	if s.regen > 0.0:
		r.hp = minf(s.hp, r.hp + s.hp * s.regen * dt)
	r.flash = maxf(0.0, r.flash - dt)
	r.lunge = maxf(0.0, r.lunge - dt)
	r.cast_t = maxf(0.0, r.cast_t - dt)
	r.atk_t = maxf(0.0, r.atk_t - dt)
	r.aim = false
	r.od_t = maxf(0.0, r.od_t - dt)
	r.inv_t = maxf(0.0, r.inv_t - dt)
	r.loot_t = maxf(0.0, r.loot_t - dt)
	r.refl_t = maxf(0.0, r.refl_t - dt)
	if upd_skill(r, dt):
		return
	if r.energy >= 100.0 and r.skill_t <= 0.0:
		if cast_skill(r):
			r.energy = 0.0
			return
	var aspd: float = s.aspd * r.aura
	if r.od_t > 0.0:
		aspd *= 1.0 + r.od_amt
	if r.jam:
		aspd *= 0.7
	if r.frozen_t > 0.0:
		r.frozen_t -= dt
		aspd *= 0.5
	if s.vanguard and wave_time < 6.0:
		aspd *= 1.6
	r.cd -= dt
	var home := cell_center(r.cell)
	var mvf := 0.85 if sector == 2 else 1.0
	r.moving = false
	if CLS[r.cls].kind == "ranged":
		ranged_move(r, dt, mvf)
	# taret kurma / dron yönetme: Mühendis, Dron Ustası ve bu aşıları alan hibritler
	if r.cls == 7 or s.builds:
		upd_builder(r, dt)
	if r.cls == 8 or s.summons:
		upd_summoner(r)
		if r.cls == 8:
			return
	if r.cls == 5:
		if r.cd <= 0.0:
			var hurt: Array = []
			for o in robots:
				if o.loc == "field" and o.alive and o.hp < o.s.hp - 1.0 and o.pos.distance_to(r.pos) <= s.range:
					hurt.append(o)
			if hurt.size() > 0:
				hurt.sort_custom(func(a, b): return a.hp / a.s.hp < b.hp / b.s.hp)
				for i in mini(s.htargets, hurt.size()):
					var o = hurt[i]
					var missing: float = o.s.hp - o.hp
					var amt: float = s.heal
					o.hp = minf(o.s.hp, o.hp + amt)
					if s.hshield and amt > missing:
						o.shield = minf(o.s.hp * 0.5, o.shield + (amt - missing) * 0.6)
					fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.25, "t0": 0.25, "col": C_GREEN})
					add_text(o.pos + Vector2(0, -24), "+%d" % amt, C_GREEN, 12)
				sfx("heal")
				r.lunge = 0.2
				r.atk_t = 0.3
				add_energy(r, 20.0)
				r.cd = 1.0 / aspd
			else:
				var e = target_for(r.pos, s.range)
				if e != null:
					fire(r, e)
					r.cd = 1.0 / aspd
		return
	if CLS[r.cls].kind == "ranged":
		if r.cd < 0.16 and r.cd > 0.0:
			r.aim = target_for(r.pos, s.range) != null
		if r.cd <= 0.0:
			var e = target_for(r.pos, s.range)
			if e != null:
				if r.cls == 3:
					tesla(r, e)
				elif r.cls == 6:
					lob(r, e)
				else:
					fire(r, e)
				r.cd = 1.0 / aspd
		return
	# yakın dövüş (arena: bütün sahada avlanır)
	var leash := 3000.0
	var tgt = r.tgt
	if tgt == null or tgt.dead or tgt.pos.distance_to(home) > leash + 50.0:
		tgt = null
		var bd: float = leash
		for e in enemies:
			if e.dead or e.cloak:
				continue
			var dh := home.distance_to(e.pos)
			if dh <= leash:
				var d: float = r.pos.distance_to(e.pos)
				if d < bd:
					bd = d
					tgt = e
		r.tgt = tgt
	if tgt != null:
		var d2: float = r.pos.distance_to(tgt.pos)
		var reach: float = s.range + tgt.rad
		r.aim = d2 <= reach + 6.0 and r.cd < 0.16
		if d2 > reach:
			r.pos += (tgt.pos - r.pos).normalized() * s.move * mvf * dt
			r.moving = true
		elif r.cd <= 0.0:
			r.cd = 1.0 / aspd
			r.lunge = 0.12
			r.atk_t = 0.3
			add_energy(r, 12.0)
			fx.append({"k": "smear", "p": r.pos + Vector2(10, -8), "t": 0.14, "t0": 0.14, "col": CLS[r.cls].color.lightened(0.5)})
			hit_enemy(tgt, r, 1.0, true)
			if not tgt.boss and not tgt.dead:
				tgt.pos += (tgt.pos - r.pos).normalized() * 7.0
			sfx("hit")
			if s.cleave > 0.0:
				fx.append({"k": "ring", "p": tgt.pos, "r": 55.0, "t": 0.2, "t0": 0.2, "col": CLS[r.cls].color})
				for o in enemies:
					if o != tgt and not o.dead and o.pos.distance_to(tgt.pos) <= 55.0:
						hit_enemy(o, r, s.cleave, false)
	else:
		var to_home: Vector2 = home - r.pos
		if to_home.length() > 3.0:
			r.pos += to_home.normalized() * minf(to_home.length(), s.move * mvf * dt)
			r.moving = true


func ranged_move(r: Dictionary, dt: float, mvf: float) -> void:
	# Arena: menzilli robot menziline kadar ilerler; yakın dövüşçü yaklaşınca geri çekilir.
	var s: Dictionary = r.s
	var spd: float = s.move * mvf
	if spd <= 0.0:
		return
	var step := Vector2.ZERO
	# 1) yakın dövüşçü tehdidi: geri çekil
	var threat = null
	var td := KITE_DIST
	for e in enemies:
		if e.dead or e.fly or e.ranged:
			continue
		var d: float = r.pos.distance_to(e.pos)
		if d < td:
			td = d
			threat = e
	if threat != null and r.pos.x > FIELD.position.x + 40.0:
		var away: Vector2 = (r.pos - threat.pos).normalized()
		step = (away + Vector2(-0.6, 0)).normalized() * spd * dt
	else:
		# 2) Tamirci: menzil dışındaki en yaralı dosta git
		var goal = null
		var want: float = s.range * 0.9
		if r.cls == 5:
			var worst := 1.0
			for o in robots:
				if o != r and o.loc == "field" and o.alive and o.hp / o.s.hp < worst and o.hp < o.s.hp - 1.0:
					worst = o.hp / o.s.hp
					goal = o.pos
		# 3) en yakın düşmanın menziline kadar ilerle
		if goal == null:
			var e2 = nearest_enemy(r.pos, 5000.0)
			if e2 != null:
				goal = e2.pos
		if goal != null:
			var dist: float = r.pos.distance_to(goal)
			if dist > want:
				step = (goal - r.pos).normalized() * minf(dist - want, spd * dt)
	if step != Vector2.ZERO:
		r.pos += step
		r.pos = clamp_ground(r.pos)
		r.walked = float(r.get("walked", 0.0)) + step.length()
		r.moving = true


func fire(r: Dictionary, e: Dictionary) -> void:
	var col: Color = CLS[r.cls].color.lightened(0.3)
	shots.append({"pos": r.pos + Vector2(22, -6), "tgt": e, "src": r, "dmg": 0.0, "spd": 560.0, "foe": false, "col": col, "done": false})
	r.lunge = 0.1
	r.atk_t = 0.3
	add_energy(r, 12.0)
	sfx("shot")


func tesla(r: Dictionary, e: Dictionary) -> void:
	var pts := PackedVector2Array([r.pos + Vector2(14, -16)])
	var hit_list: Array = [e]
	var cur = e
	pts.append(cur.pos)
	for i in r.s.chain:
		var best = null
		var bd := 125.0
		for o in enemies:
			if o.dead or hit_list.has(o):
				continue
			var d: float = cur.pos.distance_to(o.pos)
			if d < bd:
				bd = d
				best = o
		if best == null:
			break
		hit_list.append(best)
		pts.append(best.pos)
		cur = best
	for i in hit_list.size():
		hit_enemy(hit_list[i], r, pow(0.85, i), i == 0)
	fx.append({"k": "bolt", "pts": pts, "t": 0.18, "t0": 0.18, "col": Color("#d7b8ff")})
	r.lunge = 0.18
	r.atk_t = 0.3
	add_energy(r, 14.0)
	sfx("zap")
