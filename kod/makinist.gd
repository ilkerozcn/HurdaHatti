extends "res://kod/yetenekler.gd"
# =====================================================================
#  HURDA HATTI — MAKİNİST
#  Oyuncunun savaştaki aktif yetenekleri: buhar, hedefleme, etkiler.
# =====================================================================

# ================================================================ MAKİNİST
func ab_cost(i: int) -> int:
	var c: float = ABILITIES[i].cost
	c *= 1.0 - 0.15 * up("usta_mak")
	if has_w("mech2"):
		c *= 0.75
	return int(round(c))


func ab_ready(i: int) -> bool:
	return state == "battle" and steam >= ab_cost(i)


func upd_steam(dt: float) -> void:
	var rate := STEAM_RATE * (1.5 if has_w("coal") else 1.0)
	steam = minf(STEAM_MAX, steam + rate * dt)


func ab_press(i: int) -> void:
	# düğme ya da 1-2-3: hedefli yetenekte nişan modunu açar, hedefsizde hemen uygular
	if not ab_ready(i):
		sfx("bad")
		return
	if ABILITIES[i].target:
		aiming = -1 if aiming == i else i
		sfx("click")
	else:
		use_ability(i, Vector2.ZERO)


func use_ability(i: int, p: Vector2) -> void:
	if not ab_ready(i):
		aiming = -1
		return
	steam -= ab_cost(i)
	aiming = -1
	if has_w("mech2"):
		wagon_hit("mech2")
	if has_w("coal"):
		wagon_hit("coal")
	var id: String = ABILITIES[i].id
	ab_stats[id] = int(ab_stats.get(id, 0)) + 1
	match id:
		"blast":
			# buhar patlaması: alan hasarı + geri itme
			var rad: float = ABILITIES[i].r
			var dmg := 30.0 + 11.0 * wave
			fx.append({"k": "ring", "p": p, "r": rad, "t": 0.45, "t0": 0.45, "col": Color("#e8f4ff")})
			for k in 18:
				add_part(p, Color("#dfe8f2") if k % 2 == 0 else Color("#9aa8bc"), 260.0)
			for e in enemies:
				if not e.dead and e.pos.distance_to(p) <= rad + e.rad * 0.5:
					deal(e, dmg, false, null)
					ab_stats["blast_hit"] = int(ab_stats.get("blast_hit", 0)) + 1
					if not e.boss:
						e.pos += (e.pos - p).normalized() * 46.0
						e.stun_t = maxf(e.stun_t, 0.5)
			shake = maxf(shake, 7.0)
			hitstop = maxf(hitstop, 0.05)
			sfx("boom")
		"rain":
			# hurda yağmuru: 3 sn alan hasarı
			var rad2: float = ABILITIES[i].r
			zones.append({"p": p, "r": rad2, "t": 3.0, "t0": 3.0, "dps": 14.0 + 6.0 * wave, "side": "enemy", "src": null, "col": Color("#c08a5a"), "rain": true})
			for k in 14:
				add_chunk(p + Vector2(rng.randf_range(-rad2, rad2), rng.randf_range(-rad2 * 0.4, rad2 * 0.4)), Color("#7a5a40") if k % 2 == 0 else Color("#a9b3cc"), 4.0)
			shake = maxf(shake, 4.0)
			sfx("boom")
		"repair":
			# acil tamir: tüm robotlara can + kalkan
			for r in robots:
				if r.loc == "field" and r.alive:
					var h: float = r.s.hp * 0.25
					r.hp = minf(r.s.hp, r.hp + h)
					r.shield = minf(r.s.hp * 0.5, r.shield + r.s.hp * 0.1)
					ab_stats["repair_hp"] = int(ab_stats.get("repair_hp", 0)) + int(h)
					add_ring(r.pos, C_GREEN, 36.0)
					add_text(r.pos + Vector2(0, -30), "+%d" % h, C_GREEN, 13)
			flash_white = maxf(flash_white, 0.15)
			sfx("heal")
