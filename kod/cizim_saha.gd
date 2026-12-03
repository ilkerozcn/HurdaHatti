extends "res://kod/savas.gd"
# =====================================================================
#  HURDA HATTI — ÇİZİM: SAHA
#  Saha, robotlar, düşmanlar, raf ve ışık katmanı.
# =====================================================================

# ================================================================ GLOW (additive ışık katmanı)
func _draw_glow() -> void:
	if modal != "" or not (state == "prep" or state == "battle"):
		return
	var o := shake_off
	var pulse := 0.5 + 0.5 * sin(t * 3.0)
	var low := reactor_hp / reactor_max < 0.35
	if low:
		gl(REACTOR + o, 90.0, Color(1.0, 0.15, 0.1, 0.25 + 0.2 * sin(t * 8.0)))
	else:
		gl(REACTOR + o, 70.0 + pulse * 10.0, Color(0.2, 0.6, 1.0, 0.28))
	gl(REACTOR + o, 26.0, Color(0.6, 0.95, 1.0, 0.5))
	if reactor_flash > 0.0:
		gl(REACTOR + o, 100.0, Color(1.0, 0.3, 0.2, 0.7))
	for s_ in shots:
		gl(s_.pos + o, 18.0, Color(s_.col, 0.6))
	for f in fx:
		var a: float = f.t / f.t0
		match f.k:
			"ring":
				gl(f.p + o, f.r * 1.7, Color(f.col, 0.55 * a))
			"bolt":
				for pt in f.pts:
					gl(pt + o, 40.0, Color(0.7, 0.5, 1.0, 0.7 * a))
			"beam":
				gl((f.a + f.b) * 0.5 + o, 44.0, Color(f.col, 0.35 * a))
			"laser":
				for k in 6:
					gl(f.a.lerp(f.b, k / 5.0) + o, 30.0, Color(f.col, 0.4 * a))
			"pillar":
				glow_node.draw_rect(Rect2(f.p.x - 18 * a, f.p.y - 260, 36 * a, 260), Color(f.col, 0.3 * a))
				gl(f.p, 70.0, Color(f.col, 0.7 * a))
	for r in robots:
		if r.loc != "field" or t < r.born or (state == "battle" and not r.alive):
			continue
		var rp := robot_screen_pos(r) + o
		if r.rar >= 3:
			gl(rp + Vector2(0, 18), 38.0, Color(rar_color(r.rar), 0.3 + 0.1 * pulse))
		if r.branch == HYBRID:
			gl(rp + Vector2(0, -6), 34.0 if r.star < 3 else 46.0, Color(CLS[r.inf].color, 0.3 + 0.12 * pulse))
		if r.cls == 3:
			gl(rp + Vector2(15, -18), 16.0 + (10.0 if r.lunge > 0.0 and state == "battle" else 0.0), Color(0.5, 0.9, 1.0, 0.55))
		if state == "battle" and (r.cast_t > 0.0 or r.skill_t > 0.0):
			gl(rp, 50.0, Color(CLS[r.cls].color.lightened(0.3), 0.45))
		if r.evo_t > 0.0:
			gl(rp, 80.0 * r.evo_t, Color(1.0, 0.85, 0.4, 0.8 * r.evo_t))
		if state == "battle" and r.lunge > 0.0 and r.cls == 1:
			gl(rp + Vector2(26, -2), 26.0, Color(1.0, 0.8, 0.3, 0.9))
	for e in enemies:
		if e.elite:
			gl(e.pos + o, 44.0, Color(1.0, 0.75, 0.2, 0.25))
		if e.boss:
			gl(e.pos + o + Vector2(-10, -30), 70.0, Color(1.0, 0.2, 0.1, 0.3))
	for z in zones:
		gl(z.p + o, z.r * 1.3, Color(z.col, 0.3 * clampf(z.t / z.t0, 0.0, 1.0)))
	for m in minions:
		if m.kind == "drone":
			gl(m.p + o, 16.0, Color(1.0, 0.4, 0.7, 0.45))
		elif m.boost_t > 0.0:
			gl(m.p + o, 26.0, Color(1.0, 0.85, 0.3, 0.5))
	for m in mines:
		if not m.used and fmod(t * 3.0 + m.p.x, 1.0) < 0.5:
			gl(m.p + o, 14.0, Color(1.0, 0.1, 0.1, 0.7))
	if sector == 1:
		for v in vents:
			var w := 0.35 + 0.15 * sin(t * 2.0 + v.p.x)
			if state == "battle" and v.t < 1.4:
				w = 0.6 + 0.4 * sin(t * 22.0)
			gl(v.p + o, 60.0, Color(1.0, 0.4, 0.1, w))
	if reel == "pending":
		for L in lines:
			for p in LINES[L.i]:
				gl(REEL_O + Vector2(p.x * RCELL + RCELL * 0.5, p.y * RCELL + RCELL * 0.5), 64.0, Color(CLS[L.cls].color, 0.25))
	gl(Vector2(392, 152 + 128 * lever), 22.0, Color(1.0, 0.3, 0.3, 0.45))


# ================================================================ DRAW
# ---------------------------------------------------------------- FIELD
func draw_field() -> void:
	cur_off = shake_off
	draw_set_transform(cur_off)
	if backdrop_tex == null:
		backdrop_tex = make_backdrop(sector)
	draw_texture_rect(backdrop_tex, FIELD, false)
	# kayan bulutlar (gökyüzünde)
	var cloud_c := Color(1, 1, 1, 0.10) if sector != 1 else Color(0.2, 0.08, 0.06, 0.25)
	for i in 4:
		var cx0 := FIELD.position.x + fmod(i * 260.0 + t * (6.0 + i * 2.0), FIELD.size.x + 200.0) - 100.0
		var cy0 := FIELD.position.y + 30.0 + i * 34.0
		for k in 3:
			ellipse(Vector2(cx0 + k * 26.0, cy0 - (8.0 if k == 1 else 0.0)), 30.0, 10.0, cloud_c)
	# arka kenardaki dekor
	for pr in PROPS:
		var ptex: Texture2D = tex_props[pr[0]]
		spr_feet(ptex, Vector2(pr[1], pr[2]), Vector2(2.4, 2.4), 0.0, Color(0.72, 0.72, 0.78) if sector != 2 else Color(0.75, 0.85, 1.0))
	var foot := Vector2(0, ROBOT_FOOT)
	if sector == 1:
		for v in vents:
			var vp: Vector2 = v.p + foot
			ellipse(vp, 34, 10, Color("#1a0a06"))
			ellipse(vp, 27, 7, Color("#5a1a08"))
			var hot := 0.5 + 0.3 * sin(t * 3.0 + v.p.x)
			if state == "battle" and v.t < 1.4:
				hot = 0.7 + 0.3 * sin(t * 25.0)
			ellipse(vp, 18, 4.5, Color(1.0, 0.45, 0.1, hot))
			ellipse(vp + Vector2(-3, -1), 8, 2, Color(1.0, 0.85, 0.3, hot))
	# yerleşim karoları (ayak hizasında, yere yatık)
	var prep := state == "prep"
	if prep:
		for cx in GCOLS:
			for cy in GROWS:
				var fc := cell_center(Vector2i(cx, cy)) + foot
				ellipse(fc, CELL_W * 0.44, 12, Color(0.6, 0.8, 1.0, 0.07))
				ellipse(fc, CELL_W * 0.44, 12, Color(0.6, 0.8, 1.0, 0.22), false, 1.0)
		var gr := Rect2(GRID_O, Vector2(GCOLS * CELL_W, GROWS * CELL_H))
		txt(Vector2(gr.position.x, GROUND_Y + 12), "YERLEŞİM ALANI", 11, Color(0.6, 0.8, 1.0, 0.75), 1, gr.size.x, 2)
		if dragging and drag != null:
			var c := cell_at(mouse)
			if c.x >= 0:
				var o = robot_at_cell(c)
				var fc2 := cell_center(c) + foot
				var ok: bool = o != null or drag.loc == "field" or field_count() < field_limit
				var hc := C_GOLD if o != null and o != drag else (C_GREEN if ok else C_RED)
				ellipse(fc2, CELL_W * 0.46, 13, Color(hc, 0.25))
				ellipse(fc2, CELL_W * 0.46, 13, hc, false, 2.0)
		elif applying != null:
			var ar = robot_under(mouse)
			if ar != null and ar.loc == "field":
				ellipse(cell_center(ar.cell) + foot, CELL_W * 0.46, 13, C_BLUE, false, 3.0)
	# mayınlar & enkaz & alanlar (yer üstünde)
	for m in mines:
		if not m.used:
			var mp: Vector2 = m.p + foot
			ellipse(mp, 10, 4, Color("#2a2a33"))
			ellipse(mp + Vector2(0, -1), 7, 3, Color("#4a4a55"))
			draw_rect(Rect2(mp - Vector2(1.5, 5), Vector2(3, 3)), C_RED if fmod(t * 3.0 + m.p.x, 1.0) < 0.5 else Color("#5a1a1a"))
	for w in wrecks:
		spr_feet(w.tex, w.p + foot, Vector2(UNIT_SC, UNIT_SC * 0.6), w.rot, Color(0.22, 0.22, 0.28, 0.85))
	for z in zones:
		var za: float = clampf(z.t / z.t0, 0.0, 1.0)
		var zp: Vector2 = z.p + foot * 0.7
		ellipse(zp, z.r, z.r * 0.35, Color(z.col, 0.2 * za + 0.06 * sin(t * 12.0 + z.p.x)))
		ellipse(zp, z.r * 0.6, z.r * 0.2, Color(z.col.lightened(0.3), 0.25 * za))
		if z.side == "robot":
			# düşman alanı (lav vb.): robotlara zarar verdiğini belli eden parlak kenar
			ellipse(zp, z.r, z.r * 0.35, Color(z.col.lightened(0.2), 0.55 * za + 0.2 * sin(t * 9.0 + z.p.y)), false, 2.0)
		if z.get("rain", false):
			# hurda yağmuru: gökten düşen parçalar
			for k in 10:
				var fx_: float = z.p.x + sin(k * 12.9 + z.p.x) * z.r * 0.9
				var fy := fmod(t * 420.0 + k * 53.0, 180.0)
				var pp := Vector2(fx_, zp.y - 180.0 + fy)
				draw_rect(Rect2(pp, Vector2(4, 6)), Color("#7a5a40") if k % 2 == 0 else Color("#a9b3cc"))
	for m in minions:
		if m.kind == "turret":
			ellipse(m.p + Vector2(0, 8), 14, 4, Color(0, 0, 0, 0.4))
			spr_feet(tex_props["turret"], m.p + Vector2(0, 8), Vector2(2, 2))
			var bp: Vector2 = m.p + Vector2(0, -6)
			var be: Vector2 = bp + Vector2(cos(m.ang), sin(m.ang)) * 13.0
			draw_line(bp, be, Color("#16121f"), 6.0)
			draw_line(bp, be, Color("#a9b3cc") if m.boost_t <= 0.0 else C_GOLD, 3.0)
			var lf: float = clampf(m.life / 15.0, 0.0, 1.0)
			draw_rect(Rect2(m.p + Vector2(-12, 12), Vector2(24 * lf, 2)), Color("#f0d24a"))
	draw_reactor()
	draw_aim()
	# menzil göstergesi
	var hov = robot_under(mouse) if not dragging else drag
	if hov != null and hov.loc == "field" and t >= hov.born:
		var hs: Dictionary = calc(hov) if state != "battle" else hov.s
		var hp_ := robot_screen_pos(hov) if not dragging else mouse
		var rr: float = hs.range if CLS[hov.cls].kind == "ranged" else hs.leash
		ellipse(hp_ + Vector2(0, ROBOT_FOOT), rr, rr * 0.4, Color(CLS[hov.cls].color, 0.07))
		ellipse(hp_ + Vector2(0, ROBOT_FOOT), rr, rr * 0.4, Color(CLS[hov.cls].color, 0.5), false, 1.5)
	# varlıklar (y sırası)
	var drawables: Array = []
	for r in robots:
		if r.loc == "field" and (state != "battle" or r.alive) and not (dragging and r == drag):
			drawables.append([robot_screen_pos(r).y + ROBOT_FOOT, 0, r])
	for e in enemies:
		drawables.append([e.pos.y + tex_enemy[e.type].get_height() * UNIT_SC * 0.5, 1, e])
	drawables.sort_custom(func(a, b): return a[0] < b[0])
	for d in drawables:
		if d[1] == 0:
			draw_robot(d[2], robot_screen_pos(d[2]), UNIT_SC, 1.0, state == "battle")
		else:
			draw_enemy(d[2])
	for s_ in shots:
		var col: Color = s_.col
		if s_.has("arc"):
			if s_.t < 0.0:
				continue
			var kk: float = clampf(s_.t / s_.dur, 0.0, 1.0)
			var gpos: Vector2 = s_.a.lerp(s_.b, kk)
			ellipse(s_.b + Vector2(0, 6), s_.aoe * 0.6, s_.aoe * 0.22, Color(1, 0.5, 0.2, 0.25 * kk), false, 1.5)
			ellipse(gpos + Vector2(0, 8), 5, 2, Color(0, 0, 0, 0.35))
			draw_circle(s_.pos, 5, Color("#2a2a30"))
			draw_circle(s_.pos + Vector2(-1, -1), 2, col)
			continue
		if s_.foe:
			draw_circle(s_.pos, 5, Color(0, 0, 0, 0.5))
			draw_circle(s_.pos, 4, col)
			draw_circle(s_.pos, 2, Color(1, 1, 0.7))
		else:
			var tp: Vector2 = s_.tgt.pos if not s_.tgt.dead else s_.pos
			var dir: Vector2 = (tp - s_.pos).normalized()
			draw_line(s_.pos - dir * 16, s_.pos, Color(col, 0.35), 4)
			draw_line(s_.pos - dir * 8, s_.pos, col, 3)
			draw_line(s_.pos - dir * 3, s_.pos, Color.WHITE, 2)
	for m in minions:
		if m.kind == "drone":
			var dt_: Texture2D = tex_props["drone_big" if m.big else "drone"]
			var bob := sin(t * 10.0 + m.phase) * 2.0
			ellipse(m.p + Vector2(0, 30), 7, 2, Color(0, 0, 0, 0.3))
			spr(dt_, m.p + Vector2(0, bob), 2.0, Color(1, 1, 1, 0.7 if m.temp else 1.0))
	for f in fx:
		var a: float = f.t / f.t0
		match f.k:
			"part":
				draw_rect(Rect2(f.p - Vector2(f.sz, f.sz) * 0.5, Vector2(f.sz, f.sz)), Color(f.col, minf(1.0, a * 1.5)))
			"chunk":
				var al := minf(1.0, f.t * 3.0)
				draw_rect(Rect2(f.p - Vector2(f.sz, f.sz) * 0.5, Vector2(f.sz, f.sz)), Color(f.col, al))
				draw_rect(Rect2(f.p - Vector2(f.sz, f.sz) * 0.5, Vector2(f.sz, 1)), Color(f.col.lightened(0.35), al))
			"smoke":
				draw_circle(f.p, f.sz * (2.2 - a), Color(0.28, 0.28, 0.32, a * 0.4))
			"ring":
				var rad: float = f.r * (1.0 - a * 0.7)
				ellipse(f.p, rad, rad * 0.7, Color(f.col, a), false, 3.0)
				ellipse(f.p, rad * 0.8, rad * 0.56, Color(1, 1, 1, a * 0.4), false, 1.0)
			"bolt":
				var pts: PackedVector2Array = f.pts
				for i in range(pts.size() - 1):
					var j := PackedVector2Array([pts[i]])
					for k in range(1, 5):
						var q: Vector2 = pts[i].lerp(pts[i + 1], float(k) / 5.0)
						j.append(q + Vector2(rng.randf_range(-7, 7), rng.randf_range(-7, 7)))
					j.append(pts[i + 1])
					draw_polyline(j, Color(f.col, a * 0.5), 6.0)
					draw_polyline(j, Color(1, 1, 1, a), 2.0)
			"beam":
				draw_line(f.a, f.b, Color(f.col, a * 0.5), 6.0)
				draw_line(f.a, f.b, Color(1, 1, 1, a * 0.8), 2.0)
			"pillar":
				draw_rect(Rect2(f.p.x - 10 * a, f.p.y - 240, 20 * a, 240), Color(f.col, 0.3 * a))
			"shard":
				draw_set_transform(f.p + cur_off, f.rot, Vector2(f.sc, f.sc))
				var rg: Rect2 = f.reg
				draw_texture_rect_region(f.tex, Rect2(-rg.size * 0.5, rg.size), rg, Color(1, 1, 1, minf(1.0, f.t * 2.5)))
				draw_set_transform(cur_off)
			"smear":
				var pts := PackedVector2Array()
				for k in 9:
					var ang := deg_to_rad(-75.0 + k * 15.0)
					pts.append(f.p + Vector2(cos(ang), sin(ang)) * 22.0)
				draw_polyline(pts, Color(f.col, a * 0.5), 7.0)
				draw_polyline(pts, Color(1, 1, 1, a), 2.5)
			"laser":
				draw_line(f.a, f.b, Color(f.col, 0.45 * a), f.w * 2.0)
				draw_line(f.a, f.b, Color(f.col, a), f.w)
				draw_line(f.a, f.b, Color(1, 1, 1, a), maxf(1.0, f.w * 0.35))
	for x in texts:
		var age: float = 0.9 - x.t
		var kk := 1.0 + maxf(0.0, 0.15 - age) / 0.15 * 0.8
		txt(x.p - Vector2(60, 0), x.s, int(x.fs * kk), Color(x.col, minf(1.0, x.t * 2.0)), 1, 120.0, 3)
	cur_off = Vector2.ZERO
	draw_set_transform(Vector2.ZERO)
	for d2 in dust:
		if sector == 2:
			draw_rect(Rect2(d2.p, Vector2(d2.s + 1, d2.s + 1)), Color(0.9, 0.95, 1.0, 0.55))
		else:
			draw_rect(Rect2(d2.p, Vector2(d2.s, d2.s)), Color(1, 0.9, 0.7, 0.07))
	if sector == 2:
		for i in 10:
			draw_rect(Rect2(FIELD.position.x, FIELD.position.y + i * 3, FIELD.size.x, 3), Color(0.7, 0.85, 1.0, 0.09 - i * 0.009))
	draw_rect(FIELD, C_EDGE, false, 2.0)
	if state == "prep":
		update_brands()
	var by := FIELD.position.y + 10
	for i in BRANDS.size():
		var n: int = brand_cnt[i]
		var lv := brand_lv(i)
		var br := Rect2(FIELD.position.x + 8, by + i * 22, 168, 19)
		var on := lv > 0
		draw_rect(br, Color(BRANDS[i][1], 0.28 if on else 0.08))
		draw_rect(Rect2(br.position, Vector2(4, br.size.y)), BRANDS[i][1])
		brand_emblem(br.position + Vector2(12, 9), i, 1.0)
		txt(br.position + Vector2(22, 14), "%s %d" % [BRANDS[i][0], n], 12, C_TEXT if on else C_DIM)
		for k in 3:
			var need: int = BRAND_NEED[k]
			draw_rect(Rect2(br.end.x - 36 + k * 11, br.position.y + 5, 8, 8), BRANDS[i][1] if n >= need else Color(1, 1, 1, 0.15))
		add_tip(br, brand_tip(i))
	draw_wagon_row(Vector2(FIELD.position.x + 8, by + BRANDS.size() * 22 + 2))
	if state == "prep":
		if node_is_battle(stop_kind):
			draw_preview()


func draw_reactor() -> void:
	# LOKOMOTİF: ufuktaki raylarda duran hurda treni; kazan çekirdeği eski reaktör
	var low := reactor_hp / reactor_max < 0.35
	var ry := GROUND_Y - 2.0
	var ink := Color("#16121f")
	# raylar ve traversler
	var sx := FIELD.position.x
	while sx < FIELD.end.x:
		draw_rect(Rect2(sx, ry - 1, 12, 5), Color("#3a2a22"))
		sx += 22.0
	draw_line(Vector2(FIELD.position.x, ry), Vector2(FIELD.end.x, ry), Color("#6a6f7c"), 2.0)
	draw_line(Vector2(FIELD.position.x, ry - 1), Vector2(FIELD.end.x, ry - 1), Color("#b8bfcc", 0.6), 1.0)
	# vagonlar (lokomotifin arkasında, en fazla 3 tane görünür)
	var ws: Array = []
	for v in VAGONS:
		if has_w(v.id):
			ws.append(v)
	for i in mini(3, ws.size()):
		var x1 := LOCO_X - 6.0 - i * 58.0
		draw_car(Rect2(x1 - 52.0, ry - 46.0, 52.0, 34.0), ws[i])
		draw_line(Vector2(x1, ry - 16), Vector2(x1 + 6, ry - 16), ink, 3.0)
	if ws.size() > 3:
		var bp := Vector2(LOCO_X - 6.0 - 3 * 58.0 + 26.0, ry - 58.0)
		draw_circle(bp, 11, ink)
		draw_circle(bp, 9, C_GOLD)
		txt(bp + Vector2(-11, 4), "+%d" % (ws.size() - 3), 11, ink, 1, 22)
	# tekerlekler + biyel kolu
	var wy := ry - 9.0
	var spin := t * 1.5 if state == "battle" else 0.0
	for wx in [632.0, 658.0, 704.0, 730.0]:
		draw_circle(Vector2(wx, wy), 9, ink)
		draw_circle(Vector2(wx, wy), 7, Color("#5a5f6c"))
		for k in 3:
			var a := spin + k * PI / 3.0
			draw_line(Vector2(wx, wy) - Vector2(cos(a), sin(a)) * 6.0, Vector2(wx, wy) + Vector2(cos(a), sin(a)) * 6.0, ink, 1.5)
		draw_circle(Vector2(wx, wy), 2, C_GOLD)
	var rod := Vector2(cos(spin), sin(spin)) * 4.0
	draw_line(Vector2(704, wy) + rod, Vector2(730, wy) + rod, Color("#a9b3cc"), 3.0)
	# şasi
	draw_rect(Rect2(LOCO_X - 2, ry - 30, 164, 14), ink)
	draw_rect(Rect2(LOCO_X, ry - 28, 160, 10), Color("#2e2832"))
	draw_rect(Rect2(LOCO_X, ry - 24, 160, 2), Color("#b0402a"))
	# kabin (arkada)
	draw_rect(Rect2(LOCO_X - 2, 212, 50, 60), ink)
	draw_rect(Rect2(LOCO_X, 214, 46, 56), Color("#6a3e2a"))
	draw_rect(Rect2(LOCO_X, 214, 46, 5), Color("#8e5a3a"))
	draw_rect(Rect2(LOCO_X - 7, 206, 60, 9), ink)
	draw_rect(Rect2(LOCO_X - 5, 207, 56, 6), Color("#3a2e36"))
	var win_c := Color("#ffd27a") if not low else Color(1.0, 0.35, 0.25, 0.7 + 0.3 * sin(t * 10.0))
	draw_rect(Rect2(LOCO_X + 9, 224, 26, 18), ink)
	draw_rect(Rect2(LOCO_X + 11, 226, 22, 14), win_c)
	# kazan gövdesi
	draw_rect(Rect2(654, 234, 108, 40), ink)
	draw_rect(Rect2(656, 236, 104, 36), Color("#4a5262"))
	draw_rect(Rect2(656, 236, 104, 6), Color("#6e7a8e"))
	draw_rect(Rect2(656, 264, 104, 8), Color("#353b48"))
	for bx in [672.0, 716.0, 742.0]:
		draw_rect(Rect2(bx, 236, 4, 36), Color("#2a2f3a"))
	draw_circle(Vector2(762, 254), 20, ink)
	draw_circle(Vector2(762, 254), 18, Color("#2a2f3a"))
	draw_circle(Vector2(762, 254), 9, Color("#3a404e"))
	# baca, far, tampon
	draw_rect(Rect2(734, 204, 18, 34), ink)
	draw_rect(Rect2(736, 206, 14, 32), Color("#3a3440"))
	draw_rect(Rect2(730, 198, 26, 9), ink)
	draw_rect(Rect2(732, 199, 22, 6), Color("#5a5262"))
	draw_circle(Vector2(774, 238), 6, ink)
	draw_circle(Vector2(774, 238), 4, Color("#fff2b0") if fmod(t, 2.0) > 0.15 else Color("#a08a40"))
	draw_colored_polygon(PackedVector2Array([Vector2(770, ry - 28), Vector2(794, ry - 2), Vector2(770, ry - 2)]), ink)
	draw_colored_polygon(PackedVector2Array([Vector2(771, ry - 24), Vector2(789, ry - 4), Vector2(771, ry - 4)]), Color("#b0402a"))
	# kazan çekirdeği (eski reaktör) + koruyucu halkalar
	for i in 2:
		var a := t * (1.1 + i * 0.5) * (1.0 if i % 2 == 0 else -1.0) + i
		var col := Color(0.4, 0.85, 1.0, 0.5 - i * 0.15) if not low else Color(1.0, 0.35, 0.3, 0.6 - i * 0.15)
		for k in 3:
			var a0 := a + k * TAU / 3.0
			draw_arc(REACTOR, 22.0 + i * 5.0, a0, a0 + 0.75, 8, col, 2.0)
	spr(tex_reactor, REACTOR, 2.0, Color(3, 3, 3) if reactor_flash > 0.0 else Color.WHITE)
	if reactor_flash > 0.0:
		spr(tex_reactor, REACTOR, 2.0, Color(1, 0.4, 0.4, 0.6))
	# can çubuğu (lokomotifin üstünde)
	var fr := clampf(reactor_hp / reactor_max, 0.0, 1.0)
	var hb := Rect2(LOCO_X, 186, 150, 7)
	draw_rect(hb.grow(1.0), ink)
	draw_rect(hb, Color("#3a1a1a"))
	draw_rect(Rect2(hb.position, Vector2(hb.size.x * fr, hb.size.y)), C_GREEN if fr > 0.35 else C_RED)
	txt(Vector2(hb.position.x, hb.position.y - 3), "LOKOMOTİF %d/%d" % [reactor_hp, reactor_max], 11, C_TEXT, 0, -1, 2)
	add_tip(Rect2(LOCO_X - 8, 180, 190, 120), "LOKOMOTİF %d/%d\nSenin canın. Savaş kaybedilirse kalan düşmanlar kadar hasar alır. Sıfırlanırsa koşu biter." % [reactor_hp, reactor_max])


func draw_car(rc: Rect2, v: Dictionary) -> void:
	# arenadaki vagon: rengi vagonun rengi, üstüne gelince kuralı
	var ink := Color("#16121f")
	var col: Color = v.col
	draw_rect(rc.grow(2.0), ink)
	draw_rect(rc, col.darkened(0.25))
	draw_rect(Rect2(rc.position, Vector2(rc.size.x, 6)), col.lightened(0.25))
	draw_rect(Rect2(rc.position + Vector2(6, 11), Vector2(rc.size.x - 12, 12)), col.darkened(0.5))
	for wx in [0.25, 0.75]:
		var c := Vector2(rc.position.x + rc.size.x * wx, rc.end.y + 6)
		draw_circle(c, 7, ink)
		draw_circle(c, 5, Color("#5a5f6c"))
		draw_circle(c, 1.5, C_GOLD)
	add_tip(rc, "%s\n%s" % [v.name, v.desc])


func draw_preview() -> void:
	var counts: Dictionary = preview.get("counts", {})
	var seen: Array = save_data.get("seen", [])
	var bx := FIELD.end.x - 214
	var box := Rect2(bx, FIELD.position.y + 10, 202, 50 + counts.size() * 32)
	draw_rect(box, Color(0.04, 0.05, 0.08, 0.82))
	draw_rect(box, Color("#6b2a1a"), false, 2.0)
	txt(box.position + Vector2(10, 19), "GELEN DÜŞMANLAR", 12, Color("#ff9a3c"))
	var th: String = preview.get("theme", "Karışık")
	if th != "Karışık":
		txt(box.position + Vector2(10, 37), "Tema: " + th, 13, C_GOLD, 0, -1, 2)
	else:
		txt(box.position + Vector2(10, 37), "Karışık dalga", 12, C_DIM)
	var y := box.position.y + 66
	for k in counts:
		var tex: Texture2D = tex_enemy[k]
		var sc := 1.0 if tex.get_width() < 30 else 0.6
		spr(tex, Vector2(bx + 24, y - 6), sc)
		txt(Vector2(bx + 48, y), "%d × %s" % [counts[k], EN[k].name], 13, C_TEXT)
		if not seen.has(k):
			var nb := Rect2(box.end.x - 42, y - 13, 36, 15)
			draw_rect(nb, C_RED)
			txt(nb.position + Vector2(0, 12), "YENİ", 10, C_TEXT, 1, nb.size.x)
		add_tip(Rect2(bx, y - 20, 202, 30), "%s\n%s" % [EN[k].name, EN[k].desc])
		y += 32


func robot_frame(r: Dictionary, battle: bool) -> int:
	var idle := int(t * 5.0 + r.id * 0.7) % 4
	if not battle:
		return idle
	if r.cast_t > 0.0 or r.skill_t > 0.0:
		return 12 + int(t * 12.0) % 2
	if r.flash > 0.0:
		return 14
	if r.atk_t > 0.0:
		var k: float = 0.3 - r.atk_t
		return 9 if k < 0.08 else (10 if k < 0.17 else 11)
	if r.aim:
		return 8
	if r.moving:
		return 4 + int(t * 11.0 + r.id) % 4
	return idle


func brand_tip(i: int) -> String:
	var n: int = brand_cnt[i]
	var lv := brand_lv(i)
	var s := "%s — %s\nSahada aynı markadan robot sayısına göre:" % [BRANDS[i][0], BRANDS[i][2]]
	for k in 3:
		var mark := "✓" if lv > k else "·"
		s += "\n%s %d robot: %s" % [mark, BRAND_NEED[k], BRANDS[i][3][k]]
	if lv < 3:
		s += "\nSonraki kademe için %d robot daha." % (BRAND_NEED[lv] - n)
	return s


func brand_emblem(c: Vector2, i: int, alpha := 1.0) -> void:
	# küçük kalkan biçimli marka arması (her markanın kendi simgesi)
	var col: Color = BRANDS[i][1]
	var pts := PackedVector2Array([c + Vector2(-5, -6), c + Vector2(5, -6), c + Vector2(5, 1), c + Vector2(0, 6), c + Vector2(-5, 1)])
	draw_colored_polygon(pts, Color(0.06, 0.06, 0.09, alpha))
	var inner := PackedVector2Array([c + Vector2(-4, -5), c + Vector2(4, -5), c + Vector2(4, 0.5), c + Vector2(0, 4.5), c + Vector2(-4, 0.5)])
	draw_colored_polygon(inner, Color(col, alpha))
	var ic := Color(0.06, 0.06, 0.09, alpha)
	match i:
		0:  # yumruk
			draw_rect(Rect2(c + Vector2(-2, -3), Vector2(4, 4)), ic)
		1:  # şimşek
			draw_polyline(PackedVector2Array([c + Vector2(1, -4), c + Vector2(-1, -1), c + Vector2(1, 0), c + Vector2(-1, 3)]), ic, 1.0)
		2:  # kuzgun gözü
			draw_rect(Rect2(c + Vector2(-3, -2), Vector2(6, 2)), ic)
			draw_rect(Rect2(c + Vector2(0, -2), Vector2(1, 2)), Color(1, 1, 1, alpha))
		3:  # dişli
			draw_circle(c + Vector2(0, -1), 2.2, ic)
		4:  # yaprak/çark
			draw_line(c + Vector2(-2, 2), c + Vector2(2, -3), ic, 1.0)
			draw_line(c + Vector2(-2, -3), c + Vector2(2, 2), ic, 1.0)


func draw_wagon_icon(p: Vector2, id: String, sc := 1.0) -> void:
	# küçük vagon: gövde markanın rengi, tekerlekler
	var col: Color = Color("#8a6a4a")
	for v in VAGONS:
		if v.id == id:
			col = v.col
	var w := 22.0 * sc
	var h := 12.0 * sc
	draw_rect(Rect2(p - Vector2(w * 0.5, h), Vector2(w, h)), Color("#16121f"))
	draw_rect(Rect2(p - Vector2(w * 0.5 - sc, h - sc), Vector2(w - 2 * sc, h - 2 * sc)), col.darkened(0.15))
	draw_rect(Rect2(p - Vector2(w * 0.5 - sc, h - sc), Vector2(w - 2 * sc, 3 * sc)), col.lightened(0.3))
	for wx in [-0.28, 0.28]:
		draw_circle(p + Vector2(w * wx, sc), 3.0 * sc, Color("#16121f"))
		draw_circle(p + Vector2(w * wx, sc), 1.2 * sc, Color("#a9b3cc"))


func draw_wagon_row(p: Vector2) -> void:
	# takılı vagonlar sırayla; üstüne gelince kuralı
	var x := p.x
	for v in VAGONS:
		if has_w(v.id):
			draw_wagon_icon(Vector2(x + 13, p.y + 14), v.id, 1.0)
			add_tip(Rect2(x, p.y, 26, 18), "%s\n%s" % [v.name, v.desc])
			x += 28


func draw_ability_bar(area: Rect2) -> void:
	# savaşta raf yerine makinist paneli: buhar göstergesi + 3 yetenek
	var mr := Rect2(area.position.x + 12, area.position.y + 14, 290, 24)
	txt(Vector2(mr.position.x, mr.position.y - 2), "MAKİNİST · BUHAR", 12, Color("#cfe6ff"), 0, -1, 2)
	draw_rect(Rect2(mr.position + Vector2(0, 6), mr.size), Color("#0e1a26"))
	var k := clampf(steam / STEAM_MAX, 0.0, 1.0)
	draw_rect(Rect2(mr.position + Vector2(0, 6), Vector2(mr.size.x * k, mr.size.y)), Color("#7fc4ff").lerp(Color.WHITE, 0.2 + 0.2 * sin(t * 6.0)))
	for i in ABILITIES.size():
		var cx := mr.position.x + mr.size.x * float(ab_cost(i)) / STEAM_MAX
		draw_rect(Rect2(cx - 1, mr.position.y + 6, 2, mr.size.y), Color(ABILITIES[i].col, 0.9))
	draw_rect(Rect2(mr.position + Vector2(0, 6), mr.size), Color.BLACK, false, 2.0)
	txt(Vector2(mr.position.x, mr.position.y + 25), "%d / %d" % [steam, STEAM_MAX], 13, C_TEXT, 1, mr.size.x, 2)
	txt(Vector2(mr.position.x, mr.end.y + 34), "Zamanla ve öldürdükçe dolar · kısayol 1-2-3", 11, C_DIM)
	for i in ABILITIES.size():
		var ab: Dictionary = ABILITIES[i]
		var br := Rect2(area.position.x + 320 + i * 176, area.position.y + 8, 168, 86)
		var ready := ab_ready(i)
		var on := aiming == i
		var hov := br.has_point(mouse) and modal == ""
		var bg: Color = ab.col.darkened(0.55 if ready else 0.8)
		draw_rect(br, bg)
		draw_rect(Rect2(br.position, Vector2(br.size.x, 4)), ab.col if ready else ab.col.darkened(0.5))
		draw_rect(br, C_GOLD if on else (ab.col.lightened(0.2) if hov and ready else Color.BLACK), false, 3.0 if on else 2.0)
		if ready and not on:
			draw_rect(br.grow(2 + sin(t * 6.0 + i)), Color(ab.col, 0.35), false, 2.0)
		txt(Vector2(br.position.x + 8, br.position.y + 24), "%d" % (i + 1), 16, C_DIM, 0, -1, 2)
		txt(Vector2(br.position.x, br.position.y + 36), ab.name, 15, C_TEXT if ready else C_DIM, 1, br.size.x, 2)
		txt(Vector2(br.position.x, br.position.y + 58), "%d buhar" % ab_cost(i), 13, Color("#cfe6ff") if ready else C_DIM, 1, br.size.x)
		txt(Vector2(br.position.x, br.position.y + 76), ("HEDEF SEÇ" if on else ("Tıkla" if ready else "")), 11, C_GOLD if on else C_DIM, 1, br.size.x)
		hits.append({"r": br, "id": "ab:%d" % i, "en": modal == ""})
		if hov:
			tip = "%s (%d buhar, kısayol %d)\n%s" % [ab.name, ab_cost(i), i + 1, ab.desc]


func draw_aim() -> void:
	# nişan: farenin altında yere yatık hedef halkası
	if aiming < 0 or state != "battle":
		return
	var ab: Dictionary = ABILITIES[aiming]
	draw_rect(FIELD, Color(0.3, 0.6, 1.0, 0.06))
	if FIELD.has_point(mouse):
		var rr: float = ab.r
		var p := mouse + Vector2(0, ROBOT_FOOT * 0.7)
		ellipse(p, rr, rr * 0.4, Color(ab.col, 0.18))
		ellipse(p, rr, rr * 0.4, Color(ab.col, 0.9), false, 2.0)
		draw_line(mouse + Vector2(-10, 0), mouse + Vector2(10, 0), ab.col, 2.0)
		draw_line(mouse + Vector2(0, -10), mouse + Vector2(0, 10), ab.col, 2.0)
	txt(Vector2(FIELD.position.x, FIELD.position.y + 30), "%s: hedefi seç  ·  sağ tık / Esc: iptal" % ab.name, 16, C_GOLD, 1, FIELD.size.x, 3)


func draw_lock_icon(p: Vector2, alpha := 1.0) -> void:
	draw_rect(Rect2(p + Vector2(-1, -1), Vector2(14, 12)), Color(0.05, 0.05, 0.08, 0.9 * alpha))
	draw_rect(Rect2(p + Vector2(1, 4), Vector2(10, 7)), Color(C_GOLD, alpha))
	draw_arc(p + Vector2(6, 4), 3.5, PI, TAU, 8, Color(C_GOLD, alpha), 2.0)
	draw_rect(Rect2(p + Vector2(5, 6), Vector2(2, 3)), Color(0.2, 0.15, 0.05, alpha))


func draw_absorbs() -> void:
	# emilen robot sarmal çizerek hedefe akar, küçülür, sınıf renginde iz bırakır
	for an in absorbing:
		var k: float = clampf(an.t / an.dur, 0.0, 1.0)
		var col: Color = CLS[an.a.cls].color
		for i in 6:
			var kk := maxf(0.0, k - i * 0.04)
			draw_circle(absorb_pos(an, kk), 7.0 - i, Color(col.lightened(0.3), 0.55 - i * 0.08))
		var pos := absorb_pos(an, k)
		var sc := lerpf(2.0, 0.4, k * k)
		spr_feet(rtex(an.a, 14 if k > 0.5 else 0), pos + Vector2(0, 12 * sc), Vector2(sc, sc), k * TAU * 1.5, Color(1, 1, 1, 1.0 - k * 0.5))
		var tp := robot_screen_pos(an.b)
		draw_arc(tp, 26.0 + 8.0 * sin(k * PI), 0, TAU, 24, Color(col, 0.4 + 0.4 * k), 3.0)


func draw_absorb_bar() -> void:
	# hazırlıkta saha altında: EMME MODU, KİLİT, RAFTAKİLERİ EM
	if state != "prep":
		return
	var on := absorb_mode_on()
	var auto := on and not absorb_mode
	var mr := Rect2(426, 580, 178, 24)
	var lab := "EMME MODU: %s (E)" % ("AÇIK" if on else "KAPALI")
	if auto:
		lab = "EMME MODU: AÇIK (raf dolu)"
	button("absorb_mode", mr, lab, modal == "", Color("#b8862a") if on else Color("#3a4360"), 12,
		"Açıkken bir robotu diğerinin üstüne bırakmak onu EMDİRİR (alttaki güçlenir).\nKapalıyken sadece yer değiştirirler. Raf dolunca kendiliğinden açılır. (E)")
	if on:
		draw_rect(mr.grow(2 + sin(t * 6.0)), Color(C_GOLD, 0.5), false, 2.0)
	if selected != null and robots.has(selected):
		var lk: bool = selected.get("lock", false)
		button("lock", Rect2(610, 580, 96, 24), "KİLİDİ AÇ" if lk else "KİLİTLE", modal == "", Color("#5a4a2a") if lk else Color("#3a4360"), 12,
			"Kilitli robot emilemez ve satılamaz.")
		var n := 0
		for r in robots:
			if r != selected and r.loc == "bench" and not r.get("lock", false):
				n += 1
		button("absorb_all", Rect2(712, 580, 170, 24), "RAFTAKİLERİ EM (%d)" % n, n > 0 and modal == "" and absorbing.is_empty(), Color("#7a3a8a"), 12,
			"Seçili robot raftaki tüm kilitsiz robotları sırayla emer.\nModül yuvası dolarsa yeni modüller seviyeye çevrilir.")


func lvl_badge(p: Vector2, r: Dictionary, alpha := 1.0) -> void:
	# emme seviyesi rozeti; terfi edenler altın, hibritler aşı renginde kenarlı
	var lv := lvl(r)
	if lv <= 1 and r.star <= 1:
		return
	var s := "Sv.%d" % lv
	var w := 30.0 if lv < 10 else 36.0
	var rr := Rect2(p - Vector2(w * 0.5, 7), Vector2(w, 13))
	var edge := C_EDGE
	var col := C_TEXT
	if r.star >= 2:
		edge = C_GOLD
		col = C_GOLD
	if r.branch == HYBRID:
		edge = CLS[r.inf].color
	draw_rect(rr, Color(0.05, 0.06, 0.09, 0.85 * alpha))
	draw_rect(rr, Color(edge, alpha), false, 2.0 if r.star >= 3 else 1.0)
	txt(Vector2(rr.position.x, rr.end.y - 2), s, 11, Color(col, alpha), 1, w)


func draw_robot(r: Dictionary, p: Vector2, sc: float, alpha: float, battle: bool) -> void:
	var age: float = t - r.born
	if age < 0.0:
		return
	var fr := robot_frame(r, battle)
	var tex := rtex(r, fr)
	var pop := 1.0
	if age < 0.25:
		pop = 0.4 + 0.6 * (age / 0.25) + sin(age / 0.25 * PI) * 0.35
	if r.evo_t > 0.0:
		pop *= 1.0 + sin(r.evo_t / 1.2 * PI) * 0.35
	var br := sin(t * 3.0 + r.id) * 0.012
	var sx := sc * (1.0 - br * 0.5) * pop
	var sy := sc * (1.0 + br) * pop
	var rot := 0.0
	if battle:
		if r.flash > 0.0:
			sx *= 0.9
			sy *= 1.08
		if r.moving:
			rot = sin(t * 16.0 + r.id) * 0.03
		if r.skill_act in ["spin", "cyclone"] and r.skill_t > 0.0:
			rot = t * 25.0
	var k := sc / 2.0
	var feet := p + Vector2(0, 12.0 * sc)
	var a2 := alpha * (0.45 if battle and r.inv_t > 0.0 else 1.0)
	var tint := Color(0.65, 0.85, 1.35, a2) if battle and r.frozen_t > 0.0 else Color(1, 1, 1, a2)
	ellipse(feet + Vector2(0, -2), 17 * k, 5 * k, Color(0, 0, 0, 0.4 * alpha))
	ellipse(feet + Vector2(0, -2), 19 * k, 6 * k, Color(rar_color(r.rar), 0.85 * alpha), false, 2.0)
	if r.branch == HYBRID:
		# hibrit: emilen sınıfın renginde nabız gibi atan aşı halkası
		var hc: Color = CLS[r.inf].color
		ellipse(feet + Vector2(0, -2), 22 * k, 8 * k, Color(hc, (0.55 + 0.3 * sin(t * 4.0)) * alpha), false, 2.0 if r.star < 3 else 3.0)
	if selected == r:
		ellipse(feet + Vector2(0, -2), 23 * k, 8 * k, Color(1, 1, 1, 0.6 + 0.3 * sin(t * 6.0)), false, 2.0)
	if rot != 0.0 and r.skill_t > 0.0:
		spr_feet(tex, feet + Vector2(0, -15.0 * sc) + Vector2(0, 15.0 * sc).rotated(rot), Vector2(sx, sy), rot, tint)
	else:
		spr_feet(tex, feet, Vector2(sx, sy), rot, tint)
	if battle and r.jam:
		for i in 3:
			if fmod(t * 9.0 + i, 1.0) < 0.5:
				draw_rect(Rect2(p + Vector2(-10 + i * 8, -26.0 * sc), Vector2(3, 3)), C_RED)
	if (r.flash > 0.0 and battle) or r.evo_t > 0.0:
		var wa := 0.85 if r.evo_t <= 0.0 else clampf(sin(r.evo_t / 1.2 * PI) * 1.2, 0.0, 1.0)
		spr_feet(rtex_w(r, 14 if r.evo_t <= 0.0 else 0), feet, Vector2(sx, sy), rot, Color(1, 1, 1, wa))
	brand_emblem(p + Vector2(-11, 8) * sc, r.brand, alpha)
	lvl_badge(p + Vector2(0, (-28.0 if battle else (-18.0 if r.star < 3 else -20.0)) * sc), r, alpha)
	if r.get("lock", false) and not battle:
		draw_lock_icon(p + Vector2(8, 4) * sc, alpha)
	if battle:
		var hpw := 16.0 * sc
		var frac: float = clampf(r.hp / r.s.hp, 0.0, 1.0)
		var hb := Rect2(p + Vector2(-hpw * 0.5, -23.0 * sc), Vector2(hpw, 4))
		draw_rect(Rect2(hb.position - Vector2(1, 1), Vector2(hpw + 2, 9)), Color.BLACK)
		draw_rect(Rect2(hb.position, Vector2(hpw * frac, 4)), C_GREEN if frac > 0.35 else C_RED)
		draw_rect(Rect2(hb.position, Vector2(hpw * frac, 1)), Color(1, 1, 1, 0.4))
		var en: float = clampf(r.energy / 100.0, 0.0, 1.0)
		var ec := Color("#5fd8ff") if en < 1.0 else Color(1, 1, 1).lerp(Color("#5fd8ff"), 0.5 + 0.5 * sin(t * 12.0))
		draw_rect(Rect2(hb.position + Vector2(0, 5), Vector2(hpw * en, 2)), ec)
		if r.shield > 0.0:
			draw_rect(Rect2(hb.position + Vector2(0, -3), Vector2(hpw * clampf(r.shield / r.s.hp, 0, 1), 2)), C_BLUE)


func draw_enemy(e: Dictionary) -> void:
	var tex: Texture2D = tex_enemy[e.type]
	if not e.fly and not e.boss and e.stun_t <= 0.0 and e.atk_t <= 0.0 and int(e.walk * 0.9) % 2 == 1:
		tex = tex_enemy_walk[e.type]
	var p: Vector2 = e.pos
	if e.atk_t > 0.0:
		var ak: float = sin((0.22 - e.atk_t) / 0.22 * PI)
		p += Vector2(-7.0 * ak, -2.0 * ak)
	var h := tex.get_height() * UNIT_SC
	var lift := 0.0
	if e.fly:
		lift = -48.0 + sin(t * 6.0 + e.walk) * 4.0
	lift += e.lift
	if e.type == "jammer":
		ellipse(p + Vector2(0, 10), 100, 40, Color(1, 0.2, 0.2, 0.06 + 0.04 * sin(t * 6.0)))
		ellipse(p + Vector2(0, 10), 100, 40, Color(1, 0.3, 0.3, 0.25), false, 1.0)
	var feet := p + Vector2(0, h * 0.5)
	ellipse(feet + Vector2(0, -2), tex.get_width() * UNIT_SC * 0.4, 9.0 if e.boss else 5.0, Color(0, 0, 0, 0.4))
	if e.elite:
		ellipse(feet + Vector2(0, -2), tex.get_width() * UNIT_SC * 0.48, 8.0, Color(1.0, 0.8, 0.2, 0.5 + 0.3 * sin(t * 6.0)), false, 2.0)
	var sc := Vector2(UNIT_SC, UNIT_SC)
	var rot := 0.0
	if not e.fly:
		rot = sin(e.walk * 1.3) * (0.04 if e.boss else 0.05)
	if e.atk_t > 0.0:
		rot = -0.15 * sin((0.22 - e.atk_t) / 0.22 * PI)
	if e.flash > 0.0:
		sc *= Vector2(1.18, 0.86)
	var appear := clampf(e.age / 0.35, 0.0, 1.0)
	sc *= 0.5 + 0.5 * appear
	var mod := Color(1, 1, 1, appear)
	if e.slow > 0.0:
		mod = Color(0.65, 0.85, 1.3, appear)
	if e.boss and e.phase == 2:
		mod = Color(1.0, 0.55 + 0.15 * sin(t * 8.0), 0.55, appear)
	if e.cloak:
		mod.a = 0.14 + 0.06 * sin(t * 9.0 + e.walk)
	spr_feet(tex, feet + Vector2(0, lift), sc, rot, mod)
	if e.flash > 0.0:
		spr_feet(tex_enemy_w[e.type], feet + Vector2(0, lift), sc, rot, Color(1, 1, 1, 0.85))
	var top := feet.y - h - 8 + lift
	if e.stun_t > 0.0:
		for i in 3:
			var ang := t * 6.0 + i * TAU / 3.0
			draw_rect(Rect2(Vector2(p.x + cos(ang) * 12.0 - 2, top - 8 + sin(ang) * 4.0), Vector2(4, 4)), C_GOLD)
	if (e.hp < e.maxhp or e.boss or e.elite) and not e.cloak:
		var w := 110.0 if e.boss else 40.0
		var hb := Rect2(p.x - w * 0.5, top, w, 7 if e.boss else 4)
		draw_rect(hb.grow(1), Color.BLACK)
		draw_rect(Rect2(hb.position, Vector2(w * clampf(e.hp / e.maxhp, 0, 1), hb.size.y)), C_GOLD if e.elite else Color("#ff9a3c"))
		if e.shield > 0.0:
			draw_rect(Rect2(hb.position + Vector2(0, -3), Vector2(w * clampf(e.shield / e.maxhp, 0, 1), 2)), C_BLUE)
		if e.boss:
			txt(Vector2(p.x - 80, top - 5), EN[e.type].name, 13, C_RED, 1, 160, 3)
		elif e.elite and e.affix >= 0:
			txt(Vector2(p.x - 50, top - 4), AFFIX[e.affix][0], 10, C_GOLD, 1, 100, 2)


# ---------------------------------------------------------------- BENCH
func draw_bench() -> void:
	var area := Rect2(418, 610, 856, 102)
	panel(area, Color("#171a26"), C_EDGE)
	if state == "battle":
		draw_ability_bar(area)
		return
	for i in 8:
		var r := slot_rect(i)
		if i >= bench_cap:
			draw_rect(r, Color(1, 1, 1, 0.02))
			draw_rect(r, Color(1, 1, 1, 0.05), false, 1.0)
			continue
		var hl := dragging and r.has_point(mouse)
		draw_rect(r, Color("#232838") if not hl else Color("#2f3850"))
		draw_rect(r, Color("#3c4562") if not hl else C_GOLD, false, 2.0)
		txt(r.position + Vector2(5, 14), str(i + 1), 10, C_DIM)
	for rb in robots:
		if rb.loc == "bench" and not (dragging and rb == drag):
			draw_robot(rb, robot_screen_pos(rb) + Vector2(0, -2), 2.0, 1.0, false)
			var sr := slot_rect(rb.slot)
			txt(Vector2(sr.position.x, sr.end.y - 6), CLS[rb.cls].name, 11, rar_color(rb.rar), 1, sr.size.x, 2)
	if state == "prep" and stop_kind == "shop":
		var unsold := 0
		for o in shop_offers:
			if not o.sold:
				unsold += 1
		button("market", Rect2(1076, 622, 90, 78), "PAZAR", modal == "" and applying == null, Color("#2f7a5a"), 17, "Eşya al: sınıf güçlendirmeleri, robot geliştirmeleri, lokomotif onarımı... Her pazar istasyonunda yeni teklifler.")
		if not shop_seen and unsold > 0:
			var bx := Rect2(1136, 616, 36, 16)
			draw_rect(bx, C_RED)
			txt(bx.position + Vector2(0, 12), "YENİ", 10, C_TEXT, 1, 36)
	else:
		txt(Vector2(1082, 650), "RAF", 14, C_DIM)
		txt(Vector2(1082, 670), "%d/%d" % [bench_count(), bench_cap], 12, C_DIM)
	var hb := dragging and BIN.has_point(mouse)
	draw_rect(BIN, Color("#3a1a1a") if not hb else Color("#6a2a2a"))
	draw_rect(BIN, Color("#8a3a3a") if not hb else C_RED, false, 2.0)
	# çöp kutusu çizimi
	var bc := BIN.get_center() + Vector2(0, -8)
	draw_rect(Rect2(bc - Vector2(16, 12), Vector2(32, 30)), Color("#6b7394"))
	draw_rect(Rect2(bc - Vector2(20, 18), Vector2(40, 6)), Color("#a9b3cc"))
	for k in 3:
		draw_rect(Rect2(bc + Vector2(-10 + k * 8, -8), Vector2(3, 22)), Color("#3b3f5c"))
	txt(Vector2(BIN.position.x, BIN.end.y - 8), "SAT", 13, C_TEXT, 1, BIN.size.x, 2)
	add_tip(BIN, "Robotu buraya sürükleyerek hurdaya sat.")
