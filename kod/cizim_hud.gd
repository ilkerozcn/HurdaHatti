extends "res://kod/cizim_saha.gd"
# =====================================================================
#  HURDA HATTI — ÇİZİM: ARAYÜZ
#  Üst bar, zar paneli, bilgi paneli, rehber, ipuçları.
# =====================================================================

# ================================================================ DRAW
func draw_ui_fx() -> void:
	for f in ui_fx:
		if f.t < 0.0:
			continue
		var k := clampf(f.t / f.dur, 0.0, 1.0)
		if f.k == "fly":
			var e := k * k * (3.0 - 2.0 * k)
			var a: Vector2 = f.a
			var b: Vector2 = f.b
			var mid := (a + b) * 0.5 + Vector2(0, -150)
			var pos := a.lerp(mid, e).lerp(mid.lerp(b, e), e)
			var col: Color = RAR[f.rar][1]
			for i in 4:
				var e2 := maxf(0.0, e - i * 0.05)
				var p2 := a.lerp(mid, e2).lerp(mid.lerp(b, e2), e2)
				draw_circle(p2, 6.0 - i, Color(col, 0.5 - i * 0.1))
			ellipse(pos + Vector2(0, 2), 24, 24, Color(col, 0.25))
			spr_feet(tex_robot[f.cls], pos + Vector2(0, 24 * lerpf(1.5, 1.0, e)), Vector2.ONE * lerpf(3.0, 2.0, e), (1.0 - e) * 0.6)
		elif f.k == "coin":
			var e3 := k * k
			var a3: Vector2 = f.a
			var b3: Vector2 = f.b
			var mid3 := a3.lerp(b3, 0.3) + Vector2(0, -110)
			var pos3 := a3.lerp(mid3, e3).lerp(mid3.lerp(b3, e3), e3)
			coin(pos3, 5.0)


func draw_wave_intro() -> void:
	if wave_intro <= 0.0 or state != "battle":
		return
	var k := 1.8 - wave_intro
	var x := 0.0
	var a := 1.0
	if k < 0.3:
		var e := 1.0 - pow(1.0 - k / 0.3, 3.0)
		x = lerpf(-700.0, 0.0, e)
		a = e
	elif k > 1.4:
		var e2 := (k - 1.4) / 0.4
		x = lerpf(0.0, 700.0, e2 * e2)
		a = 1.0 - e2
	var band := Rect2(FIELD.position.x, 270, FIELD.size.x, 96)
	draw_rect(band, Color(0, 0, 0, 0.55 * a))
	draw_rect(Rect2(band.position.x, band.position.y, band.size.x, 3), Color(C_GOLD, 0.8 * a))
	draw_rect(Rect2(band.position.x, band.end.y - 3, band.size.x, 3), Color(C_GOLD, 0.8 * a))
	var title := "DALGA %d" % wave
	var col := C_GOLD
	var sub := "%d düşman geliyor" % preview.list.size()
	if preview.boss:
		col = C_RED
		sub = "BOSS: " + EN["dev" if wave == 10 else "queen"].name
	elif preview.elite:
		col = Color("#ff9a3c")
		sub = "BASKIN! Elit düşmanlar"
	if next_wave_mod.has("gold"):
		sub += "  ·  PAS FIRTINASI"
	txt(Vector2(band.position.x + x, band.position.y + 58), title, 52, Color(col, a), 1, band.size.x, 6)
	txt(Vector2(band.position.x - x * 0.6, band.position.y + 84), sub, 18, Color(C_TEXT, a), 1, band.size.x, 3)


func draw_tutorial() -> void:
	if tut_step < 0 or state != "prep" or applying != null:
		return
	var target := Rect2()
	var msg := ""
	match tut_step:
		0:
			target = DICE_BTN
			msg = "Zarları at! Aynı sınıftan 3 zar gelirse o sınıftan robot çıkar. 4'lü ve 5'li daha nadir robot verir."
		1:
			if dice_state == "rolling":
				return
			if dice_state == "pending" and not dice_groups().is_empty():
				target = DICE_BTN
				msg = "Üçlü tuttu! TOPLA'ya bas, robot rafa gelsin."
			elif dice_state == "pending":
				target = TRAY
				msg = "Üçlü yok. Tutmak istediğin zarlara tıklayıp KİLİTLE, sonra YENİDEN AT. Olmazsa TOPLA."
			else:
				tut_step = 2
				return
		2:
			if field_count() >= 2:
				tut_step = 3
				return
			if bench_count() == 0:
				target = DICE_BTN
				msg = "Bir daha at ve bir robot daha kazan."
			else:
				target = Rect2(424, BENCH_Y, 84 * bench_cap - 8, 86)
				msg = "Robotu raftan sahadaki YERLEŞİM ALANI'na sürükle. (Sağ tık da olur.)"
		3:
			target = Rect2(1180, 8, 92, 30)
			msg = "Hazırsın! SAVAŞ'a bas. Düşman ordusu arenaya iner, robotlar kendi kendine savaşır."
		4:
			if wave < 2:
				return
			target = Rect2(GRID_O, Vector2(GCOLS * CELL, GROWS * CELL))
			msg = "EMME: Bir robotu sürükleyip başka bir robotun üstüne bırak. Alttaki onu emer, seviye atlar. Sv.3'te terfi!"
		5:
			target = Rect2(1076, 622, 90, 78)
			msg = "PAZAR her dalga yenilenir. Fazla hurdanı eşyalara harca!"
	if msg == "":
		return
	var pulse := 0.5 + 0.5 * sin(t * 6.0)
	draw_rect(target.grow(4 + pulse * 3), Color(C_GOLD, 0.5 + 0.4 * pulse), false, 3.0)
	var w := 330.0
	var hgt := font_body.get_multiline_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, w - 24, 14).y + 52
	var bx := clampf(target.get_center().x - w * 0.5, 10.0, 1270.0 - w)
	var by := target.position.y - hgt - 26
	var above := true
	if by < 50:
		by = target.end.y + 26
		above = false
	var box := Rect2(bx, by, w, hgt)
	panel(box, Color("#202a44"), C_GOLD)
	var ay := box.end.y + 4 + pulse * 6 if above else box.position.y - 4 - pulse * 6
	var ax := clampf(target.get_center().x, box.position.x + 20, box.end.x - 20)
	if above:
		draw_colored_polygon(PackedVector2Array([Vector2(ax - 10, ay - 6), Vector2(ax + 10, ay - 6), Vector2(ax, ay + 8)]), C_GOLD)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(ax - 10, ay + 6), Vector2(ax + 10, ay + 6), Vector2(ax, ay - 8)]), C_GOLD)
	txt(box.position + Vector2(12, 20), "İPUCU %d/6" % (tut_step + 1), 12, C_GOLD)
	wraptext(box.position + Vector2(12, 38), msg, w - 24, 14, C_TEXT)
	button("tut_off", Rect2(box.end.x - 88, box.position.y + 6, 80, 20), "Kapat", true, Color("#3a4360"), 11, "Rehberi tamamen kapat")


func draw_tip(s: String) -> void:
	var w := 300.0
	var sz := font_body.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, 13)
	var real_w := minf(w, sz.x) + 20.0
	var box := Rect2(mouse + Vector2(18, 14), Vector2(real_w, sz.y + 16))
	if box.end.x > 1272:
		box.position.x = mouse.x - box.size.x - 12
	if box.end.y > 712:
		box.position.y = mouse.y - box.size.y - 10
	panel(box, Color("#10131e"), C_GOLD.darkened(0.3))
	draw_multiline_string(font_body, box.position + Vector2(10, 22), s, HORIZONTAL_ALIGNMENT_LEFT, w, 13, -1, C_TEXT)


func draw_top() -> void:
	draw_rect(Rect2(0, 0, 1280, 46), Color("#141827"))
	draw_rect(Rect2(0, 46, 1280, 2), C_EDGE)
	var wt := "DALGA %d / %d" % [wave, MAX_WAVE]
	txt(Vector2(16, 30), wt, 20, C_TEXT, 0, -1, 3)
	var tag := ""
	var tagc := C_TEXT
	if preview.get("boss", false):
		tag = "BOSS"
		tagc = C_RED
	elif preview.get("elite", false):
		tag = "BASKIN"
		tagc = Color("#ff9a3c")
	if tag != "":
		var tx := 16 + font_body.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 10
		draw_rect(Rect2(tx, 12, 62, 22), tagc.darkened(0.5))
		txt(Vector2(tx, 29), tag, 14, tagc, 1, 62)
	# hurda
	var gp := gold_pulse / 0.2
	coin(Vector2(232, 23), 9 + gp * 2)
	txt(Vector2(248, 31 + gp * 2), str(int(shown_gold)), int(22 + gp * 5), C_GOLD.lightened(gp * 0.4), 0, -1, 3)
	add_tip(Rect2(220, 6, 110, 34), "Hurda: zar atmak ve yeniden atmak için harcanır. Düşman öldürünce ve dalga bitince kazanılır.")
	# reactor
	var rb := Rect2(340, 14, 230, 18)
	draw_rect(rb, Color("#2a1016"))
	var hpw := rb.size.x * clampf(reactor_hp / reactor_max, 0.0, 1.0)
	draw_rect(Rect2(rb.position, Vector2(hpw, rb.size.y)), C_RED if reactor_flash <= 0.0 else C_TEXT)
	draw_rect(Rect2(rb.position, Vector2(hpw, 4)), Color("#ff9da0"))
	draw_rect(rb, Color("#000000"), false, 2.0)
	txt(Vector2(rb.position.x, rb.position.y + 14), "REAKTÖR %d / %d" % [ceili(reactor_hp), reactor_max], 13, C_TEXT, 1, rb.size.x, 3)
	add_tip(rb, "Reaktörün canı. Sıfırlanırsa koşu biter. Her dalga sonunda %15 onarılır.")
	# saha / raf
	txt(Vector2(588, 30), "Saha %d/%d" % [field_count(), field_limit], 15, C_TEXT if field_count() < field_limit else C_GOLD, 0, -1, 2)
	add_tip(Rect2(584, 8, 90, 30), "Sahaya koyabileceğin en fazla robot sayısı. 7. ve 14. dalgada +1 artar.")
	txt(Vector2(684, 30), "Raf %d/%d" % [bench_count(), bench_cap], 15, C_TEXT if bench_free() > 0 else C_RED, 0, -1, 2)
	add_tip(Rect2(680, 8, 84, 30), "Yeni robotlar rafa gelir. Raf doluyken zar atılamaz.")
	# çip ilerlemesi
	var cb := Rect2(778, 16, 120, 14)
	var prev_at := next_chip_at - chip_gap + 1
	var prog := clampf(float(total_spins - prev_at) / float(next_chip_at - prev_at), 0.0, 1.0)
	draw_rect(cb, Color("#16233a"))
	draw_rect(Rect2(cb.position, Vector2(cb.size.x * prog, cb.size.y)), C_BLUE)
	draw_rect(cb, Color.BLACK, false, 2.0)
	txt(Vector2(cb.position.x, 13), "SONRAKİ ÇİP: %d atış" % maxi(0, next_chip_at - total_spins), 10, C_DIM, 1, cb.size.x)
	add_tip(cb.grow(6), "Belirli sayıda atıştan sonra 3 çipten birini seçersin. Çipler zarların ve ordunun kurallarını değiştirir.")
	var cx := 908.0
	for id in chips:
		var cr := Rect2(cx, 12, 22, 22)
		draw_rect(cr, Color("#1d3354"))
		draw_rect(cr, C_BLUE, false, 2.0)
		txt(Vector2(cx, 29), chip_def(id).name.substr(0, 1), 13, C_TEXT, 1, 22)
		if chips[id] > 1:
			txt(Vector2(cx + 14, 40), str(chips[id]), 10, C_GOLD)
		add_tip(cr, "%s (%d)\n%s" % [chip_def(id).name, chips[id], chip_def(id).desc])
		cx += 25
		if cx > 1060:
			break
	button("speed", Rect2(1078, 8, 52, 30), "%dx" % speed, true, Color("#3a4360"), 15, "Savaş hızı (F)")
	button("pause", Rect2(1136, 8, 36, 30), "II", true, Color("#3a4360"), 15, "Duraklat (Esc)")
	if state == "prep":
		button("start", Rect2(1180, 8, 92, 30), "SAVAŞ!", field_count() > 0 and modal == "", Color("#d0482f"), 16, "Dalgayı başlat (Enter)")
	else:
		var left := queue.size() + enemies.size()
		txt(Vector2(1180, 30), "Kalan %d" % left, 15, C_RED, 0, -1, 2)

# ---------------------------------------------------------------- ZAR PANELİ
func draw_slot() -> void:
	var bodyc := Color("#2a2034")
	var body := Rect2(10, 56, 400, 432)
	panel(body, bodyc, Color("#6b4a3a"))
	# başlık
	var head := Rect2(30, 64, 360, 30)
	draw_rect(head, Color("#1a1320"))
	draw_rect(head, Color("#6b4a3a"), false, 2.0)
	for i in 2:
		var on := int(t * (8.0 if dice_state == "rolling" else 1.5)) % 2 == i
		draw_circle(Vector2(44 + i * 332, 79), 5, C_GOLD if on else Color("#5a4418"))
	txt(Vector2(30, 86), "HURDA ZARLARI", 18, C_GOLD, 1, 360, 3)
	# tepsi
	draw_rect(TRAY.grow(6), Color("#3a2a1a"))
	draw_rect(TRAY, Color("#13261f"))
	for i in 12:
		draw_rect(Rect2(TRAY.position.x, TRAY.position.y + i * TRAY.size.y / 12.0, TRAY.size.x, 2), Color(1, 1, 1, 0.015))
	for i in 6:
		var al := 0.32 - i * 0.05
		draw_rect(Rect2(TRAY.position.x, TRAY.position.y + i * 3, TRAY.size.x, 3), Color(0, 0, 0, al))
	draw_rect(TRAY, Color("#c09030"), false, 3.0)
	draw_rect(TRAY.grow(6), Color("#1a120a"), false, 2.0)
	var groups: Array = dice_groups() if dice_state == "pending" else []
	var in_group := {}
	for g in groups:
		for i in g.idx:
			in_group[i] = g.cls
	for i in dice_count():
		draw_die(i, in_group)
	# sonuç satırı
	var ry := TRAY.end.y + 30.0
	if dice_state == "pending":
		if groups.is_empty():
			txt(Vector2(30, ry), "Üçlü yok", 18, C_DIM, 1, 360, 2)
		else:
			var parts: Array = []
			for g in groups:
				parts.append("%s · %s" % [dice_label(g), CLS[g.cls].name])
			var col: Color = CLS[groups[0].cls].color.lightened(0.35)
			txt(Vector2(30, ry), "  +  ".join(parts), 18, col, 1, 360, 3)
	elif dice_state == "rolling":
		txt(Vector2(30, ry), "Zarlar yuvarlanıyor...", 16, C_DIM, 1, 360, 2)
	else:
		txt(Vector2(30, ry), "3 aynı = robot   4 = +1 nadirlik   5 = +2", 13, C_DIM, 1, 360, 2)
	if dice_lucky and dice_state != "idle":
		txt(Vector2(30, ry + 20), "ŞANSLI ATIŞ! Robot +1 nadirlik", 13, C_GOLD.lightened(0.2 + 0.2 * sin(t * 8.0)), 1, 360, 2)
	elif dice_state == "pending":
		var info := "Tutmak istediğin zarlara tıkla: KİLİTLE"
		if press_left > 0:
			info += "  ·  Sağ tık: PRES (%d)" % press_left
		txt(Vector2(30, ry + 20), info, 12, C_DIM, 1, 360)
	# yeniden at
	var rb_can := reroll_block() == ""
	var rc := dice_reroll_cost()
	var free_n: int = kicks_left + spare_rerolls
	var rlab := "YENİDEN AT"
	if dice_state == "pending":
		if rc == 0:
			rlab = "YENİDEN AT  ·  bedava ×%d" % free_n
		elif rc > 0:
			rlab = "YENİDEN AT  ·  %d hurda" % rc
		else:
			rlab = "YENİDEN ATIŞ KALMADI"
	button("dice_reroll", REROLL_BTN, rlab, rb_can and modal == "", Color("#8a5a2a"), 14,
		"Kilitli olmayan zarları tekrar at. (R)\nHer atışta %d bedava; sonra %d hurda (en fazla %d)." % [kicks_free, KICK_COST, DICE_PAID_MAX])
	# ana düğme
	if dice_state == "pending":
		var n := groups.size()
		var lab2 := "TOPLA: %d robot" % n if n > 0 else "TOPLA (üçlü yok, %%30 iade)"
		if n > bench_free():
			lab2 = "TOPLA (%d sığar, raf dolu!)" % bench_free()
		button("spin", DICE_BTN, lab2, modal == "", Color("#2f9e5a") if n > 0 else Color("#5a6078"), 17, "Çıkan robotları rafa al. (Boşluk)")
	elif dice_state == "rolling":
		button("spin", DICE_BTN, "DURDUR", modal == "", Color("#8a4a2a"), 17, "Zarları hemen durdur. (Boşluk)")
	else:
		var blk := spin_block()
		var lab3 := "AT  ·  %d hurda  ·  %d/%d" % [spin_cost(), spins_total() - spins_used, spins_total()]
		if spins_used >= spins_total():
			lab3 = "HAK BİTTİ"
		button("spin", DICE_BTN, lab3, blk == "" and modal == "", Color("#d0482f"), 18,
			(blk if blk != "" else "Zarları at. (Boşluk)\nAynı sınıftan 3 zar = o sınıftan robot. 4'lü +1, 5'li +2 nadirlik."))


func draw_die(i: int, in_group: Dictionary) -> void:
	var home := die_home(i)
	var rolling: bool = dice_state == "rolling" and dice_t[i] > 0.0
	var face: int = dice_vis[i] if rolling else dice[i]
	var off := Vector2.ZERO
	var rot := 0.0
	var sc := Vector2.ONE
	if rolling:
		var tt: float = dice_t[i]
		off = Vector2(sin(tt * 23.0 + i) * 7.0, -absf(sin(tt * 17.0)) * 22.0 * minf(1.0, tt * 2.5))
		rot = tt * 11.0 + i
	else:
		var dl: float = dice_land[i]
		if dl < 0.5:
			var k := exp(-dl * 9.0)
			sc = Vector2(1.0 + 0.14 * k, 1.0 - 0.14 * k)
	var locked: bool = dice_lock[i] and dice_state == "pending"
	if locked:
		off.y -= 6.0
	var hover := dice_state == "pending" and die_rect(i).has_point(mouse) and modal == ""
	var dim := dice_state == "pending" and not in_group.is_empty() and not in_group.has(i) and not locked
	# gölge
	ellipse(home + Vector2(0, DIE * 0.5 + 4), DIE * 0.42, 6, Color(0, 0, 0, 0.45))
	draw_set_transform(home + off, rot, sc)
	var h := DIE * 0.5
	var r := Rect2(-h, -h, DIE, DIE)
	var base: Color = Color("#5a3a8a") if face == JOKER else CLS[face].color
	draw_rect(r.grow(2), Color("#120e18"))
	draw_rect(r, base.darkened(0.45))
	draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.55)), base.darkened(0.25))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), base.lightened(0.3))
	draw_rect(Rect2(r.position, Vector2(4, r.size.y)), base.lightened(0.12))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 4), Vector2(r.size.x, 4)), base.darkened(0.65))
	var inset := r.grow(-7)
	draw_rect(inset, Color(0, 0, 0, 0.28))
	for c in [Vector2(-h + 5, -h + 5), Vector2(h - 7, -h + 5), Vector2(-h + 5, h - 7), Vector2(h - 7, h - 7)]:
		draw_rect(Rect2(c, Vector2(2, 2)), base.lightened(0.45))
	if face == JOKER:
		var js := (DIE - 24.0) / tex_joker.get_width()
		draw_texture_rect(tex_joker, Rect2(-tex_joker.get_size() * js * 0.5, tex_joker.get_size() * js), false)
	else:
		var tex: Texture2D = tex_robot[face]
		var ts := (DIE - 14.0) / maxf(tex.get_width(), tex.get_height())
		var tsz := tex.get_size() * ts
		draw_texture_rect(tex, Rect2(Vector2(-tsz.x * 0.5, h - 8 - tsz.y), tsz), false, Color(1, 1, 1, 0.75) if rolling else Color.WHITE)
	if dim:
		draw_rect(r.grow(2), Color(0, 0, 0, 0.5))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var rr := Rect2(home + off - Vector2(h, h), Vector2(DIE, DIE))
	if in_group.has(i):
		var gc: Color = CLS[in_group[i]].color.lightened(0.4)
		draw_rect(rr.grow(4 + 2 * sin(t * 9.0)), Color(gc, 0.85), false, 3.0)
	if locked:
		draw_rect(rr.grow(3), C_GOLD, false, 3.0)
		var lp := rr.position + Vector2(DIE - 14, -8)
		draw_rect(Rect2(lp, Vector2(18, 14)), Color("#1a1320"))
		draw_rect(Rect2(lp + Vector2(2, 5), Vector2(14, 8)), C_GOLD)
		draw_arc(lp + Vector2(9, 5), 4.5, PI, TAU, 8, C_GOLD, 2.0)
	elif hover:
		draw_rect(rr.grow(3), Color(1, 1, 1, 0.6), false, 2.0)
	if dice_lucky and dice_state != "idle":
		draw_rect(rr.grow(6), Color(C_GOLD, 0.25 + 0.15 * sin(t * 6.0 + i)), false, 2.0)
	if hover:
		var keyn := i + 1
		tip = "%s zarı — tıkla: %s (kısayol %d)" % ["Joker" if face == JOKER else CLS[face].name, "kilidi aç" if dice_lock[i] else "KİLİTLE", keyn]
		if press_left > 0:
			tip += "\nSağ tık: PRES — bu yüzü gösteren tüm zarları bedava yeniden at."


func draw_symbol(sym: int, r: Rect2, blur: bool, k := 1.0) -> void:
	if k != 1.0:
		var c := r.get_center()
		r = Rect2(c - r.size * k * 0.5, r.size * k)
	var bg: Color = Color("#3a2a5a") if sym == JOKER else CLS[sym].color.darkened(0.6)
	draw_rect(r, bg.darkened(0.2))
	draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), bg)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), bg.lightened(0.25))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(r.size.x, 3)), bg.darkened(0.45))
	draw_rect(r, bg.darkened(0.55), false, 2.0)
	var center := r.get_center()
	ellipse(center + Vector2(0, 30 * k), 22 * k, 5 * k, Color(0, 0, 0, 0.35))
	if blur:
		var tex: Texture2D = tex_joker if sym == JOKER else tex_robot[sym]
		var sz := tex.get_size() * 3.0
		draw_texture_rect(tex, Rect2(center - Vector2(sz.x * 0.5, sz.y * 0.85), Vector2(sz.x, sz.y * 1.5)), false, Color(1, 1, 1, 0.55))
		for i in 3:
			draw_rect(Rect2(r.position.x + 10 + i * 30, r.position.y, 2, r.size.y), Color(1, 1, 1, 0.05))
	elif sym == JOKER:
		spr(tex_joker, center, 5.0 * k)
	else:
		spr(tex_robot[sym], center + Vector2(0, -12), 3.0 * k)


# ---------------------------------------------------------------- INFO PANEL
func draw_info() -> void:
	var box := Rect2(10, 496, 400, 216)
	panel(box, C_PANEL, C_EDGE)
	var r = null
	if dragging and drag != null:
		r = drag
	else:
		r = robot_under(mouse)
		if r == null:
			r = selected
	if r != null and not robots.has(r):
		r = null
		selected = null
	if r == null:
		txt(Vector2(24, 520), "NASIL OYNANIR", 15, C_GOLD, 0, -1, 2)
		var help := "• Zarları at. Aynı sınıftan 3 zar gelirse o sınıftan robot çıkar (4'lü, 5'li daha nadir).\n• Tutmak istediğin zarları kilitle, kalanları YENİDEN AT.\n• Robotu rafından sahaya sürükle. Sağ tık = hızlı yerleştir.\n• Bir robotu diğerinin üstüne bırak = EM: seviye atlar, Sv.3'te terfi eder.\n• Robotlar savaşta enerji toplar ve YETENEK kullanır."
		wraptext(Vector2(24, 542), help, 372, 13, C_TEXT)
		return
	var s: Dictionary = calc(r) if state != "battle" or r.loc != "field" else r.s
	var c: Dictionary = CLS[r.cls]
	var pbox := Rect2(20, 506, 80, 80)
	draw_rect(pbox, c.color.darkened(0.65))
	draw_rect(Rect2(pbox.position, Vector2(80, 40)), c.color.darkened(0.55))
	draw_rect(pbox, rar_color(r.rar), false, 2.0)
	spr_feet(rtex(r, int(t * 5.0) % 4), Vector2(60, 584), Vector2(2, 2))
	lvl_badge(Vector2(60, 512), r)
	txt(Vector2(110, 524), rname(r), 18, C_TEXT, 0, -1, 2)
	var nm_w := font_body.get_string_size(rname(r), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	txt(Vector2(118 + nm_w, 524), "(%s)" % c.name if r.branch >= 0 and r.branch != HYBRID else "", 12, C_DIM)
	txt(Vector2(110, 542), RAR[r.rar][0], 13, rar_color(r.rar), 0, -1, 2)
	txt(Vector2(170, 542), BRANDS[r.brand][0], 13, BRANDS[r.brand][1], 0, -1, 2)
	txt(Vector2(300, 542), "Satış: %d" % sell_value(r), 12, C_DIM)
	var st := "CAN %d   ATK %d   HIZ %.2f/sn   MENZİL %d" % [s.hp, s.atk, s.aspd, s.range]
	if r.cls == 5:
		st = "CAN %d   ONARIM %d   HIZ %.2f/sn   MENZİL %d" % [s.hp, s.heal, s.aspd, s.range]
	txt(Vector2(110, 560), st, 12, C_TEXT)
	var need := "Emme Sv.%d/%d" % [lvl(r), LV_MAX]
	if r.star == 1:
		need += " · Terfi: Sv.%d" % PROMO1_LV
	elif r.star == 2:
		need += " · Son form: Sv.%d" % PROMO2_LV
	else:
		need += " · son form"
	txt(Vector2(110, 578), need, 12, C_GOLD)
	if r.dmg_total > 0.0:
		txt(Vector2(300, 578), "Hasar: %d" % r.dmg_total, 12, Color("#ff9a3c"))
	var y := 604.0
	var sk := skill_of(r)
	var sk_s := "YETENEK · %s%s: %s" % [SKILLS[sk][0], (" (güçlü)" if tier_of(r) == 1 else (" (en güçlü)" if tier_of(r) == 2 else "")), SKILLS[sk][1]]
	y += wraptext(Vector2(22, y), sk_s, 380, 12, Color("#7fe8ff"), 2) + 2
	var tr_s := "Özellik: %s (%s)" % [TRAITS[r.trait][0], TRAITS[r.trait][1]]
	if r.trait2 >= 0:
		tr_s += " + %s" % TRAITS[r.trait2][0]
	y += wraptext(Vector2(22, y), tr_s, 380, 12, Color("#c9d3ea"), 1) + 2
	var ms := "Modüller (%d/%d): " % [r.mods.size(), r.rar + 1]
	if r.mods.is_empty():
		ms += "yok"
	else:
		var parts: Array = []
		for k in r.mods:
			parts.append("%s %s" % [MODS[k][0], roman(r.mods[k])])
		ms += ", ".join(parts)
	y += wraptext(Vector2(22, y), ms, 380, 12, Color("#9fd0ff"), 1) + 2
	var d: String = c.desc
	var dcol := C_DIM
	if r.branch == HYBRID:
		d = "AŞI: " + INFUSE[r.inf][2 if r.star >= 3 else 1]
		dcol = CLS[r.inf].color.lightened(0.3)
	elif r.branch >= 0:
		d = BRANCH[r.cls][r.branch][2]
	elif hybrid_of(r) >= 0:
		# terfi öncesi: ne emdiğin hangi hibriti açacağını belirler
		var parts2: Array = []
		for k in r.absorbed:
			if int(k) != r.cls:
				parts2.append("%s×%d" % [CLS[int(k)].name, r.absorbed[k]])
		d = "Emilenler: %s → hibrit adayı: %s" % [", ".join(parts2), hybrid_name(r.cls, hybrid_of(r), false)]
		dcol = CLS[hybrid_of(r)].color.lightened(0.3)
	wraptext(Vector2(22, y), d, 380, 12, dcol, 2)
