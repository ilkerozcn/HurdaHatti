extends "res://kod/savas_temel.gd"
# =====================================================================
#  HURDA HATTI — YETENEKLER
#  Robot yetenekleri (enerji dolunca kullanılır).
# =====================================================================

# ================================================================ YETENEKLER
func skill_pow(r: Dictionary) -> float:
	return [1.0, 1.35, 1.8][tier_of(r)]


func alive_field() -> Array:
	return robots.filter(func(o): return o.loc == "field" and o.alive)


func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)


func rand_enemy(p: Vector2, maxd: float):
	var pool: Array = enemies.filter(func(e): return not e.dead and not e.cloak and e.pos.distance_to(p) <= maxd)
	if pool.is_empty():
		return null
	return pool[rng.randi_range(0, pool.size() - 1)]


func sky_bolt(p: Vector2) -> void:
	fx.append({"k": "bolt", "pts": PackedVector2Array([p + Vector2(rng.randf_range(-30, 30), -260), p + Vector2(rng.randf_range(-15, 15), -120), p]), "t": 0.22, "t0": 0.22, "col": Color("#d7b8ff")})


func cast_skill(r: Dictionary) -> bool:
	var id := skill_of(r)
	var p := skill_pow(r)
	var s: Dictionary = r.s
	var home := cell_center(r.cell)
	var col: Color = CLS[r.cls].color.lightened(0.35)
	match id:
		"wall", "rampart":
			if nearest_enemy(r.pos, 230.0) == null:
				return false
			r.shield = minf(s.hp, r.shield + s.hp * (0.3 if id == "wall" else 0.5) * p)
			var rad := 170.0 * (1.0 + 0.15 * (p - 1.0))
			for e in enemies:
				if not e.dead and not e.fly and e.pos.distance_to(r.pos) < rad:
					e.taunt_by = r
					e.taunt_t = 3.0
			if id == "rampart":
				for o in alive_field():
					if o != r and o.pos.distance_to(r.pos) < 140.0:
						o.shield = minf(o.s.hp, o.shield + o.s.hp * 0.2 * p)
						fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.3, "t0": 0.3, "col": C_BLUE})
			fx.append({"k": "ring", "p": r.pos, "r": rad, "t": 0.5, "t0": 0.5, "col": C_BLUE})
		"spikes":
			if nearest_enemy(r.pos, 95.0) == null:
				return false
			var rad2 := 85.0 * (1.0 + 0.2 * (p - 1.0))
			for e in enemies:
				if not e.dead and e.pos.distance_to(r.pos) <= rad2:
					deal(e, s.hp * 0.25 * p, false, r)
					e.slow = maxf(e.slow, 0.3)
					e.slow_t = 2.0
			r.refl_t = 4.0
			fx.append({"k": "ring", "p": r.pos, "r": rad2, "t": 0.4, "t0": 0.4, "col": C_TEXT})
			for i in 16:
				add_chunk(r.pos, Color("#e4e9f2"), 2.0)
		"pierce":
			var tg = target_for(r.pos, s.range + 80.0)
			if tg == null:
				return false
			var a: Vector2 = r.pos + Vector2(18, -6)
			var dir: Vector2 = (tg.pos - a).normalized()
			var b: Vector2 = a + dir * 800.0
			for e in enemies:
				if not e.dead and seg_dist(e.pos, a, b) < 20.0 + e.rad:
					hit_enemy(e, r, 3.0 * p, false)
			fx.append({"k": "laser", "a": a, "b": b, "t": 0.35, "t0": 0.35, "col": Color("#ffd447"), "w": 8.0})
		"snipe":
			var best = null
			for e in enemies:
				if not e.dead and (best == null or e.hp > best.hp):
					best = e
			if best == null:
				return false
			var a2: Vector2 = r.pos + Vector2(18, -6)
			fx.append({"k": "laser", "a": a2, "b": best.pos, "t": 0.45, "t0": 0.45, "col": C_RED, "w": 4.0})
			deal(best, s.atk * 6.0 * p * s.critm * (1.0 + (1.0 if tier_of(r) == 2 and best.hp < best.maxhp * 0.3 else 0.0)), true, r)
			add_ring(best.pos, C_RED, 40.0)
		"barrage":
			if target_for(r.pos, s.range + 40.0) == null:
				return false
			r.skill_act = id
			r.skill_t = 1.5 if tier_of(r) < 2 else 2.6
			r.skill_tick = 0.0
		"spin", "cyclone":
			if nearest_enemy(r.pos, 120.0) == null:
				return false
			r.skill_act = id
			r.skill_t = (2.0 if id == "spin" else 2.8) * (1.0 + 0.25 * (p - 1.0))
			r.skill_tick = 0.0
		"execute":
			var weak = null
			for e in enemies:
				if not e.dead and home.distance_to(e.pos) < 340.0 and (weak == null or e.hp / e.maxhp < weak.hp / weak.maxhp):
					weak = e
			if weak == null:
				return false
			fx.append({"k": "laser", "a": r.pos, "b": weak.pos, "t": 0.2, "t0": 0.2, "col": C_RED, "w": 6.0})
			r.pos = weak.pos + Vector2(-18, 0)
			hit_enemy(weak, r, 5.0 * p, false)
			add_ring(weak.pos, C_RED, 50.0)
			shake = maxf(shake, 4.0)
			if weak.dead:
				r.cast_t = 0.4
				r.energy = 70.0
				add_text(r.pos + Vector2(0, -50), "İNFAZ!", C_RED, 16)
				sfx("skill")
				return false
		"strike":
			var best2 = null
			var bn := -1
			for e in enemies:
				if e.dead or r.pos.distance_to(e.pos) > s.range + 140.0:
					continue
				var n := 0
				for o in enemies:
					if not o.dead and o.pos.distance_to(e.pos) < 70.0:
						n += 1
				if n > bn:
					bn = n
					best2 = e
			if best2 == null:
				return false
			var c2: Vector2 = best2.pos
			sky_bolt(c2)
			for e in enemies:
				if not e.dead and e.pos.distance_to(c2) <= 70.0:
					hit_enemy(e, r, 2.5 * p, false)
					e.stun_t = maxf(e.stun_t, 1.0)
			fx.append({"k": "ring", "p": c2, "r": 70.0, "t": 0.4, "t0": 0.4, "col": Color("#d7b8ff")})
			shake = maxf(shake, 5.0)
		"storm":
			if target_for(r.pos, s.range + 120.0) == null:
				return false
			r.skill_act = id
			r.skill_t = 4.0 if tier_of(r) < 2 else 5.5
			r.skill_tick = 0.0
		"emp":
			var rad3 := 180.0 * (1.0 + 0.2 * (p - 1.0))
			if nearest_enemy(r.pos, rad3) == null:
				return false
			for e in enemies:
				if not e.dead and e.pos.distance_to(r.pos) <= rad3:
					e.stun_t = maxf(e.stun_t, minf(3.5, 2.0 * p))
					hit_enemy(e, r, 1.0 * p, false)
			fx.append({"k": "ring", "p": r.pos, "r": rad3, "t": 0.6, "t0": 0.6, "col": Color("#7fe8ff")})
			aberr = maxf(aberr, 0.5)
		"charge", "plunder":
			var far = null
			var fd := -1.0
			for e in enemies:
				if e.dead:
					continue
				var dh := home.distance_to(e.pos)
				if dh < s.leash + 60.0 and dh > fd:
					fd = dh
					far = e
			if far == null:
				return false
			var a3: Vector2 = r.pos
			var b3: Vector2 = far.pos
			for e in enemies:
				if not e.dead and seg_dist(e.pos, a3, b3) < 30.0:
					hit_enemy(e, r, 2.0 * p, false)
			fx.append({"k": "laser", "a": a3, "b": b3, "t": 0.3, "t0": 0.3, "col": col, "w": 10.0})
			r.pos = b3 - (b3 - a3).normalized() * 20.0
			if id == "plunder":
				r.loot_t = 5.0 if tier_of(r) < 2 else 7.0
		"shadow":
			if nearest_enemy(r.pos, s.leash) == null:
				return false
			r.skill_act = id
			r.skill_t = 0.9 if tier_of(r) < 2 else 1.5
			r.inv_t = r.skill_t + 0.2
			r.skill_tick = 0.0
		"wave":
			var need_heal := reactor_hp < reactor_max
			for o in alive_field():
				if o.hp < o.s.hp * 0.85:
					need_heal = true
			if not need_heal:
				return false
			for o in alive_field():
				if o.pos.distance_to(r.pos) <= 240.0:
					o.hp = minf(o.s.hp, o.hp + s.heal * 1.5 * p)
					fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.35, "t0": 0.35, "col": C_GREEN})
			reactor_hp = minf(reactor_max, reactor_hp + 5.0 * p)
			fx.append({"k": "ring", "p": r.pos, "r": 240.0, "t": 0.6, "t0": 0.6, "col": C_GREEN})
		"dome":
			if enemies.is_empty():
				return false
			for o in alive_field():
				o.shield = minf(o.s.hp, o.shield + o.s.hp * 0.25 * p)
				fx.append({"k": "ring", "p": o.pos, "r": 30.0, "t": 0.5, "t0": 0.5, "col": Color("#7fe8ff")})
		"overdrive":
			if enemies.is_empty():
				return false
			for o in alive_field():
				o.od_t = 4.0 if tier_of(r) < 2 else 6.0
				o.od_amt = minf(0.9, 0.5 * p)
				fx.append({"k": "beam", "a": r.pos, "b": o.pos, "t": 0.3, "t0": 0.3, "col": C_GOLD})
		"bombard":
			var c5 = cluster_target(r.pos, s.range + 80.0)
			if c5 == null:
				return false
			for i in 5:
				shell(r, c5.pos + Vector2(rng.randf_range(-45, 45), rng.randf_range(-35, 35)), 1.2 * p, s.aoe, s.burn, i * 0.12)
		"napalm":
			var c6 = cluster_target(r.pos, s.range + 80.0)
			if c6 == null:
				return false
			shell(r, c6.pos, 1.5 * p, 90.0, false, 0.0, {"napalm": p})
		"demolish":
			var bh = null
			for e in enemies:
				if not e.dead and (bh == null or e.hp > bh.hp):
					bh = e
			if bh == null:
				return false
			shell(r, bh.pos + Vector2(-bh.spd, 0), 8.0 * p, 45.0, false, 0.0, {"dur": 1.0})
		"quickbuild":
			if enemies.is_empty():
				return false
			spawn_turret(r)
			for m in minions:
				if m.kind == "turret" and m.owner == r:
					m.life = 15.0
		"towerboost":
			if enemies.is_empty():
				return false
			var any := false
			for m in minions:
				if m.kind == "turret" and m.owner == r:
					m.boost_t = 6.0 * (1.0 + 0.3 * (p - 1.0))
					any = true
			if not any:
				spawn_turret(r)
		"minefield":
			if enemies.is_empty():
				return false
			for i in 6:
				var mp := Vector2(rng.randf_range(820, 1180), rng.randf_range(FIELD.position.y + 40, FIELD.end.y - 40))
				mines.append({"p": mp, "used": false, "dmg": s.atk * 3.0 * s.summon * p, "own": r})
				fx.append({"k": "laser", "a": r.pos, "b": mp, "t": 0.25, "t0": 0.25, "col": C_GOLD, "w": 2.0})
		"swarm", "hivemind":
			if enemies.is_empty():
				return false
			for i in (4 if id == "swarm" else 8):
				spawn_drone(r, true, 6.0 * (1.0 + 0.25 * (p - 1.0)))
		"dive":
			var bd2 = null
			for e in enemies:
				if not e.dead and (bd2 == null or e.hp > bd2.hp):
					bd2 = e
			if bd2 == null:
				return false
			var from: Vector2 = r.pos + Vector2(0, -30)
			for m in minions:
				if m.owner == r and m.big:
					from = m.p
					m.p = bd2.pos + Vector2(0, -14)
			fx.append({"k": "laser", "a": from, "b": bd2.pos, "t": 0.3, "t0": 0.3, "col": C_RED, "w": 6.0})
			deal(bd2, s.atk * s.summon * 6.0 * p * s.critm, true, r)
			add_ring(bd2.pos, C_RED, 50.0)
	r.cast_t = 0.45
	add_text(r.pos + Vector2(0, -54), SKILLS[id][0].to_upper() + "!", col, 16)
	sfx("skill")
	return true


func upd_skill(r: Dictionary, dt: float) -> bool:
	if r.skill_t <= 0.0:
		return false
	r.skill_t -= dt
	r.skill_tick -= dt
	var s: Dictionary = r.s
	var p := skill_pow(r)
	match r.skill_act:
		"barrage":
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.07
				var e = rand_enemy(r.pos, s.range + 40.0)
				if e != null:
					shots.append({"pos": r.pos + Vector2(20, -6), "tgt": e, "src": r, "dmg": 0.0, "spd": 700.0, "foe": false, "col": C_GOLD, "done": false, "mult": 0.8 * p})
					r.lunge = 0.06
					sfx("shot")
		"spin", "cyclone":
			r.cast_t = 0.1
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.25
				var rad := (60.0 if r.skill_act == "spin" else 80.0) * (1.0 + 0.2 * (p - 1.0))
				fx.append({"k": "ring", "p": r.pos, "r": rad, "t": 0.22, "t0": 0.22, "col": CLS[r.cls].color})
				for e in enemies:
					if not e.dead and e.pos.distance_to(r.pos) <= rad:
						hit_enemy(e, r, (0.6 if r.skill_act == "spin" else 0.7) * p, false)
						if r.skill_act == "cyclone" and not e.boss:
							e.pos += (r.pos - e.pos).normalized() * 12.0
				sfx("hit")
		"storm":
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.35
				var e2 = rand_enemy(r.pos, s.range + 140.0)
				if e2 != null:
					sky_bolt(e2.pos)
					for o in enemies:
						if not o.dead and o.pos.distance_to(e2.pos) <= 42.0:
							hit_enemy(o, r, 1.5 * p, false)
					sfx("zap")
		"shadow":
			r.cast_t = 0.1
			if r.skill_tick <= 0.0:
				r.skill_tick = 0.15
				var e3 = rand_enemy(cell_center(r.cell), s.leash + 60.0)
				if e3 != null:
					for i in 5:
						add_part(r.pos, Color("#9a5af0"), 80.0)
					r.pos = e3.pos + Vector2(-16, rng.randf_range(-6, 6))
					hit_enemy(e3, r, 1.5 * p, false)
					sfx("hit")
			return true
	return false
