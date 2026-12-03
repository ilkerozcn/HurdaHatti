extends "res://kod/cizim_saha.gd"
# =====================================================================
#  HURDA HATTI — ÇİZİM: ARAYÜZ
#  Üst bar, slot paneli, bilgi paneli, rehber, ipuçları.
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
		sub = "HURDA LORDU: " + EN[LORDS[clampi(region, 0, LORDS.size() - 1)]].name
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
			target = Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
			msg = "Kolu çevir! Bir hatta (yatay, dikey ya da çapraz) aynı 3 sembol gelirse o sınıftan robot çıkar."
		1:
			if reel == "spinning":
				return
			if reel == "pending" and lines.size() > 0:
				target = Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
				msg = "Hat tuttu! TOPLA'ya bas, robot rafa gelsin."
			elif reel == "pending":
				target = Rect2(REEL_O.x, 410, RCELL * 3, 28)
				msg = "Hat yok. TEKME ile bir sütunu aşağı kaydırıp hattı tamamlamayı dene. Olmazsa TOPLA."
			else:
				tut_step = 2
				return
		2:
			if field_count() >= 2:
				tut_step = 3
				return
			if bench_count() == 0:
				target = Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
				msg = "Bir daha çevir ve bir robot daha kazan."
			else:
				target = Rect2(424, BENCH_Y, 84 * bench_cap - 8, 86)
				msg = "Robotu raftan sahadaki YERLEŞİM ALANI'na sürükle. (Sağ tık da olur.)"
		3:
			target = Rect2(1180, 8, 92, 30)
			msg = "Hazırsın! SAVAŞ'a bas. Düşman ordusu arenaya iner, robotlar kendi kendine savaşır."
		4:
			if wave < 2:
				return
			target = Rect2(GRID_O, Vector2(GCOLS * CELL_W, GROWS * CELL_H))
			msg = "EMME: E tuşuyla (ya da sahanın altındaki düğmeyle) EMME MODU'nu aç, sonra bir robotu başka bir robotun üstüne bırak. Alttaki onu emer, seviye atlar. Sv.3'te terfi!"
		5:
			target = Rect2(1180, 8, 92, 30)
			msg = "Savaşta alttaki MAKİNİST düğmeleriyle (1-2-3) buhar harcayıp yetenek kullan. Savaştan sonra haritada PAZAR, ELİT ya da TAMİR istasyonunu seçebilirsin."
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
	var wt := "BÖLGE %d/%d · " % [region + 1, REGIONS]
	txt(Vector2(16, 30), wt, 20, C_TEXT, 0, -1, 3)
	# istasyon türü kendi renginde (LORD kırmızı, ELİT turuncu...)
	var kx := 16 + font_body.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	var ki: Array = NODE_INFO[stop_kind]
	var kc: Color = ki[2] if stop_kind != "battle" else C_TEXT
	txt(Vector2(kx, 30), ki[0], 20, kc.lightened(0.15), 0, -1, 3)
	# hurda
	var gp := gold_pulse / 0.2
	coin(Vector2(232, 23), 9 + gp * 2)
	txt(Vector2(248, 31 + gp * 2), str(int(shown_gold)), int(22 + gp * 5), C_GOLD.lightened(gp * 0.4), 0, -1, 3)
	add_tip(Rect2(220, 6, 110, 34), "Hurda: makineyi çevirmek ve tekme atmak için harcanır. Düşman öldürünce ve dalga bitince kazanılır.")
	# reactor
	var rb := Rect2(340, 14, 230, 18)
	draw_rect(rb, Color("#2a1016"))
	var hpw := rb.size.x * clampf(reactor_hp / reactor_max, 0.0, 1.0)
	draw_rect(Rect2(rb.position, Vector2(hpw, rb.size.y)), C_RED if reactor_flash <= 0.0 else C_TEXT)
	draw_rect(Rect2(rb.position, Vector2(hpw, 4)), Color("#ff9da0"))
	draw_rect(rb, Color("#000000"), false, 2.0)
	txt(Vector2(rb.position.x, rb.position.y + 14), "LOKOMOTİF %d / %d" % [ceili(reactor_hp), reactor_max], 13, C_TEXT, 1, rb.size.x, 3)
	add_tip(rb, "Lokomotifin canı. Sıfırlanırsa koşu biter. Her kazanılan savaşta %10 onarılır.")
	# saha / raf
	txt(Vector2(588, 30), "Saha %d/%d" % [field_count(), field_limit], 15, C_TEXT if field_count() < field_limit else C_GOLD, 0, -1, 2)
	add_tip(Rect2(584, 8, 90, 30), "Sahaya koyabileceğin en fazla robot sayısı. 7. ve 14. dalgada +1 artar.")
	txt(Vector2(684, 30), "Raf %d/%d" % [bench_count(), bench_cap], 15, C_TEXT if bench_free() > 0 else C_RED, 0, -1, 2)
	add_tip(Rect2(680, 8, 84, 30), "Yeni robotlar rafa gelir. Raf doluyken makine çevrilemez.")
	# çip ilerlemesi
	var cb := Rect2(778, 16, 120, 14)
	var prev_at := next_chip_at - chip_gap + 1
	var prog := clampf(float(total_spins - prev_at) / float(next_chip_at - prev_at), 0.0, 1.0)
	draw_rect(cb, Color("#16233a"))
	draw_rect(Rect2(cb.position, Vector2(cb.size.x * prog, cb.size.y)), C_BLUE)
	draw_rect(cb, Color.BLACK, false, 2.0)
	txt(Vector2(cb.position.x, 13), "SONRAKİ ÇİP: %d çevirme" % maxi(0, next_chip_at - total_spins), 10, C_DIM, 1, cb.size.x)
	add_tip(cb.grow(6), "Belirli sayıda çevirmeden sonra 3 çipten birini seçersin. Çipler makinenin ve ordunun kurallarını değiştirir.")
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
		if node_is_battle(stop_kind):
			button("start", Rect2(1180, 8, 92, 30), "SAVAŞ!", field_count() > 0 and modal == "", Color("#d0482f"), 16, "Savaşı başlat (Enter)")
		else:
			button("start", Rect2(1160, 8, 112, 30), "YOLA DEVAM", modal == "" and applying == null, Color("#2f7a5a"), 14, "Haritaya dön, sonraki istasyonu seç (Enter)")
	else:
		var left := queue.size() + enemies.size()
		txt(Vector2(1180, 30), "Kalan %d" % left, 15, C_RED, 0, -1, 2)

# ---------------------------------------------------------------- SLOT PANEL
func slot_bulbs(body: Rect2) -> void:
	# kabinin etrafında ampul şeridi: boşta yavaş, dönerken hızlı kovalamaca, kazançta flaş
	var pts: Array = []
	var step := 22.0
	var x := body.position.x + 8.0
	while x < body.end.x - 6.0:
		pts.append(Vector2(x, body.position.y + 4))
		x += step
	var y := body.position.y + 4.0 + step
	while y < body.end.y - 6.0:
		pts.append(Vector2(body.end.x - 4, y))
		y += step
	x = body.end.x - 8.0
	while x > body.position.x + 6.0:
		pts.append(Vector2(x, body.end.y - 4))
		x -= step
	y = body.end.y - 4.0 - step
	while y > body.position.y + 6.0:
		pts.append(Vector2(body.position.x + 4, y))
		y -= step
	var win := reel == "pending" and lines.size() > 0
	var bl_col := C_GOLD
	for L in lines:
		if L.bline:
			bl_col = BRANDS[L.br][1]
	for i in pts.size():
		var on := false
		var col := C_GOLD
		if reel == "spinning":
			on = (i + int(t * 18.0)) % 3 == 0
		elif win:
			on = int(t * 8.0) % 2 == i % 2
			col = bl_col if i % 2 == 0 else C_GOLD
		else:
			on = (i + int(t * 4.0)) % 5 == 0
		if on:
			draw_circle(pts[i], 7.0, Color(col, 0.18))
			draw_circle(pts[i], 3.6, col)
			draw_circle(pts[i] + Vector2(-1, -1), 1.3, Color(1, 1, 1, 0.8))
		else:
			draw_circle(pts[i], 3.2, Color("#4a3a1a"))


func draw_slot() -> void:
	var bodyc := Color("#2a2034")
	var body := Rect2(10, 56, 400, 432)
	panel(body, bodyc, Color("#6b4a3a"))
	# metal iç kabin ve perçinler
	draw_rect(body.grow(-12), Color("#241b2e"))
	for rp in [Vector2(22, 68), Vector2(398, 68), Vector2(22, 476), Vector2(398, 476)]:
		draw_circle(rp, 3.0, Color("#8a6a4a"))
		draw_circle(rp + Vector2(-0.8, -0.8), 1.2, Color("#d8b888"))
	slot_bulbs(body)
	var win := Rect2(REEL_O - Vector2(10, 10), Vector2(RCELL * 3 + 20, RCELL * 3 + 20))
	draw_rect(win.grow(4), Color("#3a2a1a"))
	draw_rect(win, Color("#08070c"))
	var tense: bool = reel == "spinning" and tension and reel_t[0] <= 0.0 and reel_t[1] <= 0.0 and reel_t[2] > 0.0
	for c in 3:
		var colx: float = REEL_O.x + c * RCELL
		var jit := 0.0
		if tense and c == 2:
			jit = sin(t * 70.0) * 1.5
		draw_rect(Rect2(colx + 1, win.position.y, RCELL - 2, win.size.y), Color("#15131d"))
		var spinning: bool = reel == "spinning" and reel_t[c] > 0.0
		if spinning:
			var pos: float = reel_pos[c]
			var base := int(floor(pos))
			for i in range(base - 3, base + 2):
				var yy := pos - i
				if yy < -1.0 or yy > 3.0:
					continue
				var cell := Rect2(REEL_O + Vector2(c * RCELL + 4 + jit, yy * RCELL + 4), Vector2(RCELL - 8, RCELL - 8))
				draw_symbol(strip_sym(c, i), cell, true, 1.0, strip_br(c, i))
			# hız çizgileri
			for k in 4:
				var ly := fmod(t * 900.0 + k * 77.0 + c * 31.0, win.size.y)
				draw_rect(Rect2(colx + 8 + k * 22, win.position.y + ly, 2, 26), Color(1, 1, 1, 0.07))
		else:
			var off := 0.0
			var st: float = reel_stop[c]
			if st < 0.7:
				off = RCELL * 0.2 * sin(st * 22.0) * exp(-st * 8.0)
			if reel_kick[c] > 0.0:
				off = -RCELL * (reel_kick[c] / 0.16)
			for r in range(-1 if reel_kick[c] > 0.0 else 0, 3):
				var sym: int = grid[c][r] if r >= 0 else strip_sym(c, 77)
				var br: int = grid_br[c][r] if r >= 0 else strip_br(c, 77)
				var cell2 := Rect2(REEL_O + Vector2(c * RCELL + 4, r * RCELL + 4 + off), Vector2(RCELL - 8, RCELL - 8))
				var won_cell := r >= 0 and reel == "pending" and cell_in_lines(c, r)
				var k := 1.0 + ((0.06 + 0.05 * sin(t * 10.0)) if won_cell else 0.0)
				draw_symbol(sym, cell2, false, k, br)
				if reel == "pending" and lines.size() > 0 and not won_cell and r >= 0:
					draw_rect(cell2, Color(0, 0, 0, 0.45))
		if tense and c == 2:
			var pc := C_RED.lerp(C_GOLD, 0.5 + 0.5 * sin(t * 20.0))
			draw_rect(Rect2(colx + 1, win.position.y, RCELL - 2, win.size.y), Color(pc, 0.9), false, 3.0)
	# taşan sembolleri gizleyen kapaklar
	draw_rect(Rect2(win.position.x - 6, win.position.y - RCELL - 6, win.size.x + 12, RCELL + 2), Color("#241b2e"))
	draw_rect(Rect2(win.position.x - 6, win.end.y + 4, win.size.x + 12, RCELL), Color("#241b2e"))
	for i in 6:
		var al := 0.45 - i * 0.07
		draw_rect(Rect2(win.position.x, win.position.y + i * 4, win.size.x, 4), Color(0, 0, 0, al))
		draw_rect(Rect2(win.position.x, win.end.y - (i + 1) * 4, win.size.x, 4), Color(0, 0, 0, al))
	draw_colored_polygon(PackedVector2Array([win.position + Vector2(70, 0), win.position + Vector2(110, 0), win.position + Vector2(50, win.size.y), win.position + Vector2(10, win.size.y)]), Color(1, 1, 1, 0.035))
	draw_rect(win, Color("#c09030"), false, 3.0)
	draw_rect(win.grow(4), Color("#1a120a"), false, 2.0)
	for c in range(1, 3):
		draw_rect(Rect2(REEL_O.x + c * RCELL - 1, win.position.y, 2, win.size.y), Color("#3a2a1a"))
	# kazanan hatlar sırayla açılır; marka hattı markanın renginde ve kalın
	var show_lines: Array = lines if reel == "pending" else (flash_lines if line_flash > 0.0 else [])
	for li in show_lines.size():
		if reel == "pending" and line_reveal < li * 0.14:
			continue
		var L: Dictionary = show_lines[li]
		var pts := PackedVector2Array()
		for p in LINES[L.i]:
			pts.append(REEL_O + Vector2(p.x * RCELL + RCELL * 0.5, p.y * RCELL + RCELL * 0.5))
		var dir := (pts[2] - pts[0]).normalized()
		var grow := clampf((line_reveal - li * 0.14) / 0.14, 0.0, 1.0) if reel == "pending" else 1.0
		var a := pts[0] - dir * 30.0
		var b := a.lerp(pts[2] + dir * 30.0, grow)
		var bl: bool = L.get("bline", false)
		var col: Color = BRANDS[L.br][1].lightened(0.2) if bl else CLS[L.cls].color.lightened(0.35)
		col.a = 0.75 + 0.25 * sin(t * 10.0)
		draw_line(a, b, Color(0, 0, 0, 0.6), 15.0 if bl else 11.0)
		draw_line(a, b, col, 10.0 if bl else 6.0)
		draw_line(a, b, Color(1, 1, 1, 0.75), 2.0)
		if bl and grow >= 1.0:
			var tag := b + Vector2(-48, -22)
			draw_rect(Rect2(tag, Vector2(96, 18)), Color(0.05, 0.05, 0.08, 0.9))
			draw_rect(Rect2(tag, Vector2(96, 18)), BRANDS[L.br][1], false, 2.0)
			txt(tag + Vector2(0, 14), "MARKA HATTI", 11, BRANDS[L.br][1].lightened(0.3), 1, 96)
	# kıvılcımlar ve paralar
	for sp in slot_parts:
		var al2: float = clampf(sp.t / 0.3, 0.0, 1.0)
		if sp.coin:
			coin(sp.p, 4.0)
		else:
			draw_rect(Rect2(sp.p - Vector2(1.5, 1.5), Vector2(3, 3)), Color(sp.col, al2))
	# çifte kazanç
	if reel == "pending" and lines.size() >= 2 and line_reveal > 0.3:
		var big := "ÇİFTE KAZANÇ!" if lines.size() == 2 else "%d HAT!" % lines.size()
		var sc := 1.0 + 0.08 * sin(t * 9.0)
		txt(Vector2(win.position.x, win.get_center().y + 10), big, int(30 * sc), C_GOLD, 1, win.size.x, 6)
	# tabela
	var plate := Rect2(40, 64, 320, 30)
	draw_rect(plate, Color("#1a1320"))
	draw_rect(Rect2(plate.position, Vector2(plate.size.x, 3)), Color("#8a6a4a"))
	draw_rect(plate, Color("#6b4a3a"), false, 2.0)
	for rp2 in [plate.position + Vector2(7, 15), plate.end - Vector2(7, 15)]:
		draw_circle(rp2, 2.5, Color("#c09030"))
	txt(Vector2(plate.position.x, 86), "HURDA MAKİNESİ", 18, C_GOLD, 1, plate.size.x, 3)
	if press_left > 0:
		txt(Vector2(300, 108), "PRES %d" % press_left, 11, C_RED, 0, -1, 2)
		add_tip(Rect2(296, 96, 60, 16), "Hidrolik Pres: sonuç gelince tabloda en az 2 kez görünen bir sembole tıkla, hepsi ezilip yenilenir.")
	if reel == "pending" and press_left > 0:
		var rc := reel_cell_at(mouse)
		if rc.x >= 0 and sym_count(grid[rc.x][rc.y]) >= 2:
			for c2 in 3:
				for r2 in 3:
					if grid[c2][r2] == grid[rc.x][rc.y]:
						draw_rect(Rect2(REEL_O + Vector2(c2 * RCELL + 4, r2 * RCELL + 4), Vector2(RCELL - 8, RCELL - 8)), Color(1, 0.3, 0.2, 0.35))
			tip = "PRES: bu sembolün %d kopyası ezilip yenilenir." % sym_count(grid[rc.x][rc.y])
	# sembol ipucu: marka
	if reel != "spinning":
		var hc := reel_cell_at(mouse)
		if hc.x >= 0 and tip == "" and grid[hc.x][hc.y] != JOKER:
			tip = "%s · %s\nAynı sınıftan 3'lü hat = robot. Hattaki semboller aynı markadaysa MARKA HATTI: robot o markadan ve +1 nadirlik." % [CLS[grid[hc.x][hc.y]].name, BRANDS[grid_br[hc.x][hc.y]][0]]
	# tekme
	for c in 3:
		var kr := Rect2(REEL_O.x + c * RCELL + 6, 410, RCELL - 12, 28)
		var can := reel == "pending" and (kicks_left > 0 or gold >= KICK_COST)
		var lab := "TEKME ×%d" % kicks_left if kicks_left > 0 else "TEKME %dh" % KICK_COST
		button("kick:%d" % c, kr, lab, can and modal == "", Color("#8a5a2a"), 13,
			"Bu sütunu bir aşağı kaydır: alttaki sembol düşer, tepeye yenisi gelir. (Kısayol: %d)\nBedava tekme: %d. Sonrası %d hurda." % [c + 1, kicks_left, KICK_COST])
	# ana düğme
	var sb := Rect2(REEL_O.x - 4, 446, RCELL * 3 + 8, 34)
	if reel == "pending":
		var n := lines.size()
		var lab2 := "TOPLA: %d robot" % n if n > 0 else "TOPLA (hat yok, %%30 iade)"
		if n > bench_free():
			lab2 = "TOPLA (%d sığar, raf dolu!)" % bench_free()
		button("spin", sb, lab2, modal == "", Color("#2f9e5a") if n > 0 else Color("#5a6078"), 17, "Çıkan robotları rafa al. (Boşluk)")
	elif reel == "spinning":
		button("spin", sb, "DURDUR", modal == "", Color("#8a4a2a"), 17, "Makaraları hemen durdur. (Boşluk)")
	else:
		var blk := spin_block()
		var lab3 := "ÇEVİR  ·  %d hurda  ·  %d/%d" % [spin_cost(), spins_total() - spins_used, spins_total()]
		if spins_used >= spins_total():
			lab3 = "HAK BİTTİ"
		button("spin", sb, lab3, blk == "" and modal == "", Color("#d0482f"), 18,
			(blk if blk != "" else "Makineyi çevir. (Boşluk)\nBir hatta aynı 3 sembol gelirse o sınıftan robot çıkar. 8 hat var: 3 yatay, 3 dikey, 2 çapraz.\nHattaki semboller aynı markadaysa MARKA HATTI: +1 nadirlik."))
	draw_lever()


func draw_lever() -> void:
	var can := reel == "idle" and spin_block() == "" and modal == "" and state == "prep"
	var base := Vector2(392, 300)
	var bob := sin(t * 3.0) * 3.0 if can and lever_t > 1.5 else 0.0
	var top := Vector2(392, 152 + 128 * lever + bob)
	# yuva
	draw_rect(Rect2(376, 282, 32, 48), Color("#1a1320"))
	draw_rect(Rect2(378, 284, 28, 44), Color("#6b4a3a"))
	draw_rect(Rect2(378, 284, 28, 3), Color("#a07a5a"))
	draw_rect(Rect2(382, 292, 20, 4), Color("#2a1e18"))
	# krom çubuk
	draw_line(base, top, Color("#16121f"), 9.0)
	draw_line(base, top, Color("#7d86a2"), 5.0)
	draw_line(base + Vector2(-1.5, 0), top + Vector2(-1.5, 0), Color("#e4e9f2"), 1.5)
	draw_line(base + Vector2(1.5, 0), top + Vector2(1.5, 0), Color("#4a5068"), 1.0)
	# ağır top
	draw_circle(top + Vector2(2, 3), 13, Color(0, 0, 0, 0.35))
	draw_circle(top, 13, Color("#16121f"))
	draw_circle(top, 11, Color("#c02a30"))
	draw_circle(top + Vector2(1, 2), 8, C_RED)
	draw_circle(top + Vector2(-4, -4), 4, Color(1, 0.78, 0.78))
	draw_circle(top + Vector2(-5, -5), 1.5, Color.WHITE)
	var lr := Rect2(370, 136, 40, 196)
	hits.append({"r": lr, "id": "lever", "en": can})
	if lr.has_point(mouse) and can:
		tip = "Kolu çek! (%d hurda)" % spin_cost()


func draw_symbol(sym: int, r: Rect2, blur: bool, k := 1.0, br := -1) -> void:
	if k != 1.0:
		var c := r.get_center()
		r = Rect2(c - r.size * k * 0.5, r.size * k)
	# nötr metal hücre; sınıf rengi hafifçe, marka rengi çerçevede
	var tint: Color = Color("#5a3a8a") if sym == JOKER else CLS[sym].color
	draw_rect(r, Color("#1c1e28"))
	draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.55)), Color("#262938"))
	draw_rect(r.grow(-3), Color(tint, 0.16))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(r.size.x, 3)), Color(0, 0, 0, 0.35))
	if br >= 0:
		var bc: Color = BRANDS[br][1]
		draw_rect(r, Color(bc, 0.9), false, 3.0)
		draw_rect(r.grow(-3), Color(bc, 0.25), false, 1.0)
		brand_emblem(r.position + Vector2(10, 10) * k, br, 1.0)
	else:
		draw_rect(r, Color(tint.darkened(0.4), 0.9), false, 2.0)
	var center := r.get_center()
	var feet := center + Vector2(0, r.size.y * 0.38)
	ellipse(feet + Vector2(0, -2), 20 * k, 5 * k, Color(0, 0, 0, 0.35))
	if sym == JOKER:
		spr(tex_joker, center, 5.0 * k, Color.WHITE if not blur else Color(1, 1, 1, 0.55))
		return
	var tex: Texture2D = tex_robot[sym]
	var sc: float = minf(2.6, (r.size.y * 0.8) / float(tex.get_height())) * (1.0 if k == 1.0 else 1.0)
	if blur:
		var sz := tex.get_size() * sc
		draw_texture_rect(tex, Rect2(feet - Vector2(sz.x * 0.5, sz.y * 1.3), Vector2(sz.x, sz.y * 1.5)), false, Color(1, 1, 1, 0.5))
		for i in 3:
			draw_rect(Rect2(r.position.x + 10 + i * 30, r.position.y, 2, r.size.y), Color(1, 1, 1, 0.05))
	else:
		spr_feet(tex, feet, Vector2(sc, sc))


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
		var help := "• Kolu çevir. Aynı sembolden 3'ü yan yana, alt alta ya da çapraz gelirse o sınıftan robot çıkar.\n• TEKME ile bir sütunu kaydırıp hattı tamamla.\n• Robotu rafından sahaya sürükle. Sağ tık = hızlı yerleştir.\n• E: EMME MODU. Açıkken robotu diğerinin üstüne bırak = EM (kapalıyken yer değiştirir).\n• Robotlar savaşta enerji toplar ve YETENEK kullanır."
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
	add_tip(Rect2(166, 530, 126, 16), brand_tip(r.brand))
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
