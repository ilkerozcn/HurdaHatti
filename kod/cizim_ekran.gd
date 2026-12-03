extends "res://kod/cizim_harita.gd"
# =====================================================================
#  HURDA HATTI — ÇİZİM: EKRANLAR
#  Ana çizim, modallar, menü, atölye, kodeks.
# =====================================================================

# ================================================================ DRAW
func _draw() -> void:
	hits.clear()
	tip = ""
	cur_off = Vector2.ZERO
	draw_rect(Rect2(0, 0, 1280, 720), C_BG)
	match state:
		"menu":
			draw_menu()
		"shop":
			draw_shop()
		"select":
			draw_select()
		"codex":
			draw_codex()
		"map":
			draw_map()
		"prep", "battle":
			draw_game()
		"over":
			draw_game()
			draw_over()
	draw_ui_fx()
	if (state == "prep" or state == "battle") and modal == "":
		draw_wave_intro()
		draw_tutorial()
		if applying != null:
			var ap := Rect2(mouse + Vector2(14, 10), Vector2(150, 24))
			draw_rect(ap, Color(0.1, 0.2, 0.4, 0.9))
			draw_rect(ap, C_BLUE, false, 2.0)
			txt(ap.position + Vector2(0, 17), applying.name, 13, C_TEXT, 1, ap.size.x)
	if modal != "":
		hits.clear()
		tip = ""
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.66))
		match modal:
			"chip":
				draw_chip_modal()
			"branch":
				draw_branch_modal()
			"mine":
				draw_mine_modal()
			"wagon":
				draw_wagon_modal()
			"rest":
				draw_rest_modal()
			"modfull":
				draw_modfull_modal()
			"pause":
				draw_pause()
			"help":
				draw_help()
			"market":
				draw_market()
			"event":
				draw_event()
			"settings":
				draw_settings()
	if tip != "":
		draw_tip(tip)
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, clampf(fade, 0.0, 1.0)))


func draw_game() -> void:
	draw_field()
	draw_bench()
	draw_slot()
	draw_info()
	draw_top()
	draw_absorb_bar()
	draw_absorbs()
	if dragging and drag != null:
		var p := mouse
		var c := cell_at(p)
		var si := slot_at(p)
		var other = null
		if c.x >= 0:
			other = robot_at_cell(c)
		elif si >= 0:
			other = robot_at_slot(si)
		if other != null and other != drag:
			if absorb_mode_on():
				tip = melt_preview(drag, other)
				if other.get("lock", false) or drag.get("lock", false):
					tip = "Kilitli robot emilemez."
			else:
				tip = "YER DEĞİŞTİR\n(Emmek için E ile EMME MODU'nu aç)"
		elif BIN.has_point(p):
			tip = "SAT: +%d hurda" % sell_value(drag)
		draw_robot(drag, p + Vector2(0, -4), UNIT_SC, 0.85, false)
	if banner_t > 0.0:
		var a := clampf(banner_t / 0.5, 0.0, 1.0)
		var w := font_body.get_string_size(banner, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 40
		var r := Rect2(FIELD.get_center().x - w * 0.5, FIELD.end.y - 86, w, 38)
		draw_rect(r, Color(0.05, 0.06, 0.1, 0.85 * a))
		draw_rect(r, Color(banner_col, a), false, 2.0)
		txt(Vector2(r.position.x, r.position.y + 26), banner, 20, Color(banner_col, a), 1, r.size.x, 3)


# ---------------------------------------------------------------- MODALS


func draw_chip_modal() -> void:
	var ids: Array = modal_data
	txt(Vector2(0, 150), "ÇİP SEÇ", 34, C_BLUE, 1, 1280, 5)
	txt(Vector2(0, 182), "Makineni ya da ordunu kalıcı olarak değiştir. Birini seç.", 15, C_DIM, 1, 1280)
	var n := ids.size()
	var w := 250.0
	var gap := 24.0
	var x0 := 640.0 - (n * w + (n - 1) * gap) * 0.5
	for i in n:
		var ch := chip_def(ids[i])
		var r := Rect2(x0 + i * (w + gap), 220, w, 300)
		card(r, C_BLUE)
		# çip ikonu
		var ic := Rect2(r.get_center().x - 34, r.position.y + 26, 68, 68)
		draw_rect(ic, Color("#16304f"))
		draw_rect(ic, C_BLUE, false, 3.0)
		for k in 4:
			draw_rect(Rect2(ic.position.x - 8, ic.position.y + 10 + k * 14, 8, 4), C_GOLD)
			draw_rect(Rect2(ic.end.x, ic.position.y + 10 + k * 14, 8, 4), C_GOLD)
		txt(Vector2(ic.position.x, ic.position.y + 46), ch.name.substr(0, 1), 32, C_TEXT, 1, 68, 4)
		txt(Vector2(r.position.x, r.position.y + 130), ch.name, 20, C_TEXT, 1, w, 3)
		if chip_count(ch.id) > 0:
			txt(Vector2(r.position.x, r.position.y + 152), "Sahip: %d / %d" % [chip_count(ch.id), ch.max], 12, C_GOLD, 1, w)
		wraptext(Vector2(r.position.x + 18, r.position.y + 180), ch.desc, w - 36, 14, Color("#c9d3ea"))
		button("chip:%d" % i, Rect2(r.position.x + 30, r.end.y - 52, w - 60, 36), "SEÇ", true, Color("#2f6fc8"), 16)


func draw_branch_modal() -> void:
	var b = modal_data
	var hy := hybrid_of(b)
	var opts: Array = [0, 1]
	if hy >= 0:
		opts.append(HYBRID)
	txt(Vector2(0, 120), "TERFİ ZAMANI!", 38, C_GOLD, 1, 1280, 6)
	var sub := "%s Sv.%d oldu. Bir yol seç: pasifi ve yeteneği değişecek." % [CLS[b.cls].name, lvl(b)]
	if hy >= 0:
		sub += "  Emdiğin %s parçaları hibrit yolu açtı!" % CLS[hy].name
	txt(Vector2(0, 152), sub, 16, C_DIM, 1, 1280, 2)
	var n := opts.size()
	var cw := 340.0 if n == 2 else 300.0
	var gap := 24.0 if n == 2 else 16.0
	var x0 := 640.0 - (cw * n + gap * (n - 1)) * 0.5
	var cyc := fmod(t, 3.0)
	var fr := int(t * 5.0) % 4
	if cyc > 1.6 and cyc < 2.0:
		fr = 8 + int((cyc - 1.6) / 0.1)
	elif cyc > 2.4:
		fr = 12 + int(t * 12.0) % 2
	for k in n:
		var i: int = opts[k]
		var hyb := i == HYBRID
		var accent: Color = CLS[hy].color if hyb else C_GOLD
		var r := Rect2(x0 + k * (cw + gap), 176, cw, 430)
		card(r, accent)
		var pw := cw - 160.0
		var pv := Rect2(r.position.x + 16, r.position.y + 18, pw, 140)
		draw_rect(pv, CLS[b.cls].color.darkened(0.68))
		draw_rect(Rect2(pv.position, Vector2(pv.size.x, 70)), CLS[b.cls].color.darkened(0.58))
		draw_rect(pv, Color.BLACK, false, 2.0)
		var feet := pv.position + Vector2(pw * 0.5, 132)
		ellipse(feet + Vector2(0, -2), 40, 8, Color(0, 0, 0, 0.4))
		if hyb:
			ellipse(feet + Vector2(0, -2), 46, 11, Color(accent, 0.6 + 0.3 * sin(t * 4.0)), false, 3.0)
		spr_feet(tex_var[vkey(b.cls, -1 if hyb else i, 0 if hyb else 1, fr)], feet, Vector2(3, 3))
		var pv2 := Rect2(r.position.x + pw + 28, r.position.y + 38, cw - pw - 44, 120)
		draw_rect(pv2, Color(0, 0, 0, 0.3))
		draw_rect(pv2, accent.darkened(0.4), false, 1.0)
		txt(Vector2(pv2.position.x, pv2.position.y - 6), "SON FORM (Sv.%d)" % PROMO2_LV, 11, accent, 1, pv2.size.x)
		var f2 := pv2.position + Vector2(pv2.size.x * 0.5, 114)
		if hyb:
			ellipse(f2 + Vector2(0, -2), 26, 7, Color(accent, 0.7), false, 2.0)
		spr_feet(tex_var[vkey(b.cls, -1 if hyb else i, 0 if hyb else 2, int(t * 5.0 + 2) % 4)], f2, Vector2(2, 2))
		var title: String = hybrid_name(b.cls, hy, false) if hyb else BRANCH[b.cls][i][0]
		var fin: String = hybrid_name(b.cls, hy, true) if hyb else BRANCH[b.cls][i][1]
		var pas: String = INFUSE[hy][1] if hyb else BRANCH[b.cls][i][2]
		txt(Vector2(r.position.x, r.position.y + 196), title, 24 if hyb else 26, accent.lightened(0.3) if hyb else C_TEXT, 1, r.size.x, 3)
		txt(Vector2(r.position.x, r.position.y + 216), "Son formda: %s" % fin, 13, accent, 1, r.size.x)
		var yy := r.position.y + 240
		yy += wraptext(Vector2(r.position.x + 20, yy), ("AŞI: " if hyb else "PASİF: ") + pas, r.size.x - 40, 13, Color("#c9d3ea"), 3) + 6
		var sk: String = SKILL_MAP[b.cls][0 if hyb else i + 1]
		wraptext(Vector2(r.position.x + 20, yy), "YETENEK · %s: %s" % [SKILLS[sk][0], SKILLS[sk][1]], r.size.x - 40, 13, Color("#7fe8ff"), 3)
		var bcol := accent.darkened(0.35) if hyb else Color("#b8862a")
		button("branch:%d" % i, Rect2(r.position.x + 40, r.end.y - 50, r.size.x - 80, 36), "HİBRİTLEŞ" if hyb else "BU YOLU SEÇ", true, bcol, 15)


func draw_modfull_modal() -> void:
	var d = modal_data
	var b: Dictionary = d.b
	var r := Rect2(390, 170, 500, 360)
	card(r, C_BLUE)
	txt(Vector2(r.position.x, r.position.y + 44), "MODÜL YUVASI DOLU", 28, C_BLUE, 1, r.size.x, 4)
	wraptext(Vector2(r.position.x + 30, r.position.y + 70), "%s yeni bir modül getirdi: %s I (%s).\nBirini sök ve yerine tak, ya da modülü bu robotun emme seviyesine çevir." % [rname(b), MODS[d.m][0], MODS[d.m][1]], r.size.x - 60, 14, C_TEXT)
	var y := r.position.y + 140
	for k in b.mods:
		button("modrep:%d" % int(k), Rect2(r.position.x + 40, y, r.size.x - 80, 34), "%s %s  →  sök, %s I tak" % [MODS[k][0], roman(b.mods[k]), MODS[d.m][0]], true, Color("#2f5a8a"), 14, MODS[k][1])
		y += 40
	button("modconv", Rect2(r.position.x + 40, r.end.y - 54, r.size.x - 80, 38), "SEVİYEYE ÇEVİR  ·  +%d Sv" % int(d.conv), true, Color("#b8862a"), 16)


func draw_pause() -> void:
	var r := Rect2(440, 190, 400, 320)
	panel(r, C_PANEL, C_EDGE)
	txt(Vector2(r.position.x, r.position.y + 56), "DURAKLATILDI", 30, C_TEXT, 1, r.size.x, 4)
	button("resume", Rect2(r.position.x + 70, r.position.y + 90, 260, 44), "DEVAM ET", true, Color("#2f9e5a"), 18)
	button("help", Rect2(r.position.x + 70, r.position.y + 144, 260, 40), "NASIL OYNANIR", true, Color("#3a4360"), 16)
	button("settings", Rect2(r.position.x + 70, r.position.y + 194, 260, 40), "AYARLAR", true, Color("#3a4360"), 16)
	button("abandon", Rect2(r.position.x + 70, r.position.y + 250, 260, 40), "KOŞUYU BIRAK", true, Color("#a03a3a"), 15, "Koşuyu bitirir. Şimdiye kadar kazandığın çekirdekleri alırsın.")


func draw_settings() -> void:
	var r := Rect2(440, 170, 400, 380)
	panel(r, C_PANEL, C_EDGE)
	txt(Vector2(r.position.x, r.position.y + 52), "AYARLAR", 30, C_TEXT, 1, r.size.x, 4)
	var lv := ["KAPALI", "DÜŞÜK", "YÜKSEK"]
	button("set_music", Rect2(r.position.x + 50, r.position.y + 80, 300, 40), "MÜZİK: " + lv[int(settings.music)], true, Color("#3a4360"), 16)
	button("set_sfx", Rect2(r.position.x + 50, r.position.y + 130, 300, 40), "EFEKT SESİ: " + lv[int(settings.sfx)], true, Color("#3a4360"), 16)
	button("set_shake", Rect2(r.position.x + 50, r.position.y + 180, 300, 40), "EKRAN SARSINTISI: " + ("AÇIK" if settings.shake else "KAPALI"), true, Color("#3a4360"), 16)
	button("set_full", Rect2(r.position.x + 50, r.position.y + 230, 300, 40), "TAM EKRAN: " + ("AÇIK" if settings.full else "KAPALI"), true, Color("#3a4360"), 16)
	if Engine.is_embedded_in_editor():
		txt(Vector2(r.position.x, r.end.y - 74), "Editör içinde tam ekran çalışmaz (F11 ayrı pencerede çalışır).", 12, C_DIM, 1, r.size.x)
	if muted:
		txt(Vector2(r.position.x, r.end.y - 74), "Ses M tuşuyla kapatılmış. Açmak için M'ye bas.", 12, C_RED, 1, r.size.x)
	button("close", Rect2(r.position.x + 110, r.end.y - 62, 180, 42), "TAMAM", true, Color("#2f9e5a"), 17)


func draw_market() -> void:
	txt(Vector2(0, 112), "PAZAR", 40, C_GREEN, 1, 1280, 6)
	coin(Vector2(590, 140), 8)
	txt(Vector2(604, 147), "%d hurda" % gold, 18, C_GOLD, 0, -1, 3)
	for i in shop_offers.size():
		var o: Dictionary = shop_offers[i]
		var it := item_def(o.id)
		var r := Rect2(112 + i * 270, 172, 246, 320)
		var acc: Color = {"class": C_BLUE, "now": C_GREEN, "robot": Color("#b17ae8"), "perm": C_GOLD}[it.kind]
		card(r, acc)
		var ic := Rect2(r.get_center().x - 44, r.position.y + 22, 88, 88)
		draw_rect(ic, acc.darkened(0.7))
		draw_rect(ic, acc, false, 3.0)
		if it.kind == "class":
			spr(tex_robot[it.cls], ic.get_center(), 3.0)
		else:
			var glyph: String = {"repair": "+", "token": "J", "boots": "T", "polish": "C", "train": "E", "rewire": "?", "rebrand": "M", "mines": "!", "plating": "R", "scope": "%", "cooler": "S"}.get(it.id, "*")
			txt(Vector2(ic.position.x, ic.position.y + 60), glyph, 46, acc.lightened(0.3), 1, ic.size.x, 5)
		var kind_s: String = {"class": "SINIF GÜÇLENDİRME", "now": "ANINDA", "robot": "ROBOTA UYGULA", "perm": "KALICI"}[it.kind]
		txt(Vector2(r.position.x, r.position.y + 132), kind_s, 11, acc, 1, r.size.x)
		txt(Vector2(r.position.x, r.position.y + 156), it.name, 19, C_TEXT, 1, r.size.x, 3)
		wraptext(r.position + Vector2(18, 182), it.desc, r.size.x - 36, 14, Color("#c9d3ea"))
		if it.kind == "class" and class_buff[it.cls] > 0:
			txt(Vector2(r.position.x, r.end.y - 66), "Sahip: %d" % class_buff[it.cls], 12, C_GOLD, 1, r.size.x)
		var c := item_cost(it)
		if o.sold:
			txt(Vector2(r.position.x, r.end.y - 28), "SATILDI", 18, C_DIM, 1, r.size.x)
		else:
			button("buy_item:%d" % i, Rect2(r.position.x + 30, r.end.y - 52, r.size.x - 60, 38), "AL  %d" % c, gold >= c, Color("#2f7a5a"), 17)
	button("reroll", Rect2(440, 520, 190, 42), "YENİLE  %d" % reroll_cost(), gold >= reroll_cost(), Color("#8a5a2a"), 16, "Teklifleri yenile. Her yenilemede fiyat artar.")
	button("close", Rect2(650, 520, 190, 42), "KAPAT", true, Color("#3a4360"), 16)
	var owned: Array = []
	for k in CLS.size():
		if class_buff[k] > 0:
			owned.append("%s x%d" % [CLS[k].name, class_buff[k]])
	for k in items_owned:
		var d := item_def(k)
		owned.append("%s x%d" % [d.get("name", "Aşırı Gerilim"), items_owned[k]])
	if owned.size() > 0:
		txt(Vector2(0, 600), "Sahip olunanlar: " + ", ".join(owned), 13, C_DIM, 1, 1280, 2)


func draw_event() -> void:
	var ev: Dictionary = modal_data
	var r := Rect2(340, 150, 600, 400)
	panel(r, Color("#221d2c"), Color("#ff9a3c"))
	txt(Vector2(r.position.x, r.position.y + 28), "OLAY", 13, Color("#ff9a3c"), 1, r.size.x)
	txt(Vector2(r.position.x, r.position.y + 66), ev.title, 32, C_TEXT, 1, r.size.x, 4)
	draw_rect(Rect2(r.position.x + 60, r.position.y + 82, r.size.x - 120, 2), Color("#ff9a3c").darkened(0.4))
	wraptext(r.position + Vector2(50, 116), ev.text, r.size.x - 100, 17, Color("#d9def0"))
	var opts: Array = ev.opts
	for i in opts.size():
		var c := event_cost(opts[i][1])
		button("ev:%d" % i, Rect2(r.position.x + 50, r.position.y + 220 + i * 60, r.size.x - 100, 46), opts[i][0], gold >= c, Color("#8a5a2a") if i == 0 else Color("#3a4360"), 15)


func draw_help() -> void:
	var r := Rect2(190, 24, 900, 680)
	panel(r, C_PANEL, C_GOLD.darkened(0.3))
	txt(Vector2(r.position.x, r.position.y + 44), "NASIL OYNANIR", 28, C_GOLD, 1, r.size.x, 4)
	var s := """YOLCULUK
• Hurda treninle 3 bölgeyi geçersin: Hurdalık → Döküm Fabrikası → Buzul Deposu. Her bölge dallanan bir demiryolu haritası; sıradaki istasyonu sen seçersin.
• İstasyonlar: ⚔ SAVAŞ · ☠ ELİT (zor, ödülü vagon) · PAZAR (alışveriş yalnızca burada) · OLAY · MADEN (hurda, robot ya da vagon enkazı) · TAMİR (lokomotifi onar ya da robotu geliştir) · LORD (bölgenin sonu).
• HURDA LORDLARI: Paslı Baron, Erimiş Kral, Pas Kraliçesi. Lord en fazla 2 kez denenir. Üçüncü lordu yenersen zafer.
• VAGONLAR: Trene takılan, oyunun kuralını değiştiren parçalar (ör. buhar hızlı dolar, ilk çevirme bedava, lokomotif bir kez kurtulur). Tüm liste Kodeks'te.

HAZIRLIK
• ÇEVİR: 3×3 makinede 8 hat var. Bir hatta aynı 3 sembol = o sınıftan robot. TEKME: bir sütunu aşağı kaydırır. TOPLA: robotlar rafa gelir.
• Raftan sahaya sürükle (sağ tık = hızlı yerleştir). Saha limiti bölge geçtikçe artar.
• EMME: E ile EMME MODU'nu aç, robotu başka bir robotun üstüne bırak. Alttaki onu emer: seviye (Sv.1-10) ve modül kazanır. Sv.3'te TERFİ (iki dal ya da HİBRİT), Sv.7'de SON FORM.
• MARKALAR: Sahada aynı markadan 2/4/6 robot olunca kademe kuralları açılır. ÇİPLER: belirli sayıda çevirmeden sonra 3 çipten biri.

SAVAŞ
• İki ordu kendi kendine çarpışır; robotlar enerji dolunca yeteneklerini kullanır. 45 sn sonra AŞIRI ISINMA.
• MAKİNİST: Savaşta BUHAR dolar (zamanla ve öldürdükçe). 1 Buhar Patlaması · 2 Hurda Yağmuru · 3 Acil Tamir. Nişan alırken zaman yavaşlar; sağ tık / Esc iptal.
• Robotların hepsi düşerse savaş kaybedilir: kalan düşmanlar kadar LOKOMOTİF hasar alır (en fazla %50). Lokomotif sıfırlanırsa koşu biter. Kazanılan her savaş %10 onarır.
• Koşu bitince ÇEKİRDEK kazanırsın; Atölye'de kalıcı geliştirmeler alırsın. Tehlike seviyeleri kazandıkça açılır.

KISAYOLLAR: Boşluk = çevir/topla/durdur   1-2-3 = tekme (hazırlık) / yetenek (savaş)   E = emme   Enter = savaş   F = hız   M = ses   Esc = menü"""
	wraptext(Vector2(r.position.x + 30, r.position.y + 76), s, r.size.x - 60, 13, C_TEXT)
	button("close", Rect2(r.get_center().x - 90, r.end.y - 56, 180, 40), "KAPAT", true, Color("#3a4360"), 16)


func draw_over() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.65))
	var r := Rect2(370, 90, 540, 560)
	panel(r, C_PANEL, C_GOLD if won else C_RED)
	txt(Vector2(r.position.x, r.position.y + 64), "ZAFER!" if won else "LOKOMOTİF DEVRİLDİ", 42, C_GOLD if won else C_RED, 1, r.size.x, 6)
	txt(Vector2(r.position.x, r.position.y + 92), "%s  ·  Tehlike %d" % [SECTORS[sector].name, danger], 14, C_DIM, 1, r.size.x)
	var ls := [
		"Ulaşılan bölge: %d / %d  ·  %d savaş" % [region + 1, REGIONS, wave - 1],
		"Yok edilen düşman: %d" % kills,
		"Kazanılan çekirdek: +%d" % gained_cores,
		"Toplam çekirdek: %d" % int(save_data.cores),
	]
	for i in ls.size():
		txt(Vector2(r.position.x, r.position.y + 134 + i * 30), ls[i], 18, C_TEXT if i != 2 else C_BLUE, 1, r.size.x, 2)
	var top: Array = robots.duplicate()
	top.sort_custom(func(a, b): return a.dmg_total > b.dmg_total)
	txt(Vector2(r.position.x, r.position.y + 270), "EN İYİ ROBOTLAR", 15, C_GOLD, 1, r.size.x, 2)
	for i in mini(3, top.size()):
		var rb: Dictionary = top[i]
		var row := Rect2(r.position.x + 70, r.position.y + 286 + i * 50, r.size.x - 140, 44)
		draw_rect(row, Color(1, 1, 1, 0.04))
		draw_rect(row, rar_color(rb.rar).darkened(0.3), false, 1.0)
		spr_feet(rtex(rb, 0), row.position + Vector2(30, 42), Vector2(1.2, 1.2))
		txt(row.position + Vector2(58, 20), "%d. %s" % [i + 1, rname(rb)], 16, C_TEXT, 0, -1, 2)
		txt(row.position + Vector2(58, 37), "%s · Sv.%d" % [RAR[rb.rar][0], lvl(rb)], 12, rar_color(rb.rar))
		txt(Vector2(row.position.x, row.position.y + 28), "%d hasar" % rb.dmg_total, 15, Color("#ff9a3c"), 2, row.size.x - 12, 2)
	button("again", Rect2(r.position.x + 40, r.end.y - 104, 220, 44), "TEKRAR OYNA", true, Color("#2f9e5a"), 16)
	button("shop", Rect2(r.end.x - 260, r.end.y - 104, 220, 44), "ATÖLYE", true, Color("#2f6fc8"), 16)
	button("menu", Rect2(r.get_center().x - 100, r.end.y - 52, 200, 38), "ANA MENÜ", true, Color("#3a4360"), 15)


# ---------------------------------------------------------------- MENU & SHOP
func draw_menu_bg() -> void:
	draw_texture_rect(menu_tex, Rect2(0, 0, 1280, 720), false)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.04, 0.08, 0.55))
	# yürüyen robotlar ve düşmanlar
	for i in 6:
		var x := fmod(t * 40.0 + i * 220.0, 1500.0) - 110.0
		var y := 560.0 + (i % 2) * 40.0
		ellipse(Vector2(x, y + 18), 16, 5, Color(0, 0, 0, 0.4))
		spr(tex_var[vkey(i, -1, 0, 4 + int(t * 10.0 + i) % 4)], Vector2(x, y), 2.0)
	for i in 5:
		var tp: String = ["bug", "walker", "flyer", "shield", "splitter"][i]
		var x2 := 1400.0 - fmod(t * 30.0 + i * 280.0, 1500.0)
		var y2 := 470.0 + (i % 2) * 30.0
		spr(tex_enemy_walk[tp] if int(t * 6.0 + i) % 2 == 0 else tex_enemy[tp], Vector2(x2, y2), 2.0)


func draw_menu() -> void:
	draw_menu_bg()
	var title := "HURDA HATTI"
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x
	var x0 := 640.0 - tw * 0.5
	var xx := x0
	for i in title.length():
		var ch := title[i]
		var cw := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x
		var yy := 196.0 + sin(t * 3.0 + i * 0.45) * 6.0
		txt(Vector2(xx + 5, yy + 7), ch, 92, Color(0, 0, 0, 0.6))
		txt(Vector2(xx, yy), ch, 92, C_GOLD.lerp(Color("#ff9a3c"), 0.5 + 0.5 * sin(t * 2.0 + i * 0.6)), 0, -1, 10)
		xx += cw
	txt(Vector2(0, 242), "Makineyi çevir · Robotlarını emdir · Arenada kazan", 20, C_TEXT, 1, 1280, 4)
	for i in 3:
		var r := Rect2(640 - 150 + i * 104, 270, 92, 92)
		var sym := int(t * 2.0 + i * 2) % 6
		draw_symbol(sym, r, false, 1.0 + 0.04 * sin(t * 4.0 + i))
		draw_rect(r.grow(2), C_GOLD.darkened(0.3), false, 2.0)
	button("new", Rect2(530, 384, 220, 46), "YENİ KOŞU", true, Color("#d0482f"), 21)
	button("shop", Rect2(530, 438, 220, 38), "ATÖLYE", true, Color("#2f6fc8"), 17)
	button("codex", Rect2(530, 484, 220, 38), "KODEKS", true, Color("#6a3a8a"), 17, "Karşılaştığın düşmanlar ve ne yaptıkları.")
	button("help", Rect2(530, 530, 220, 38), "NASIL OYNANIR", true, Color("#3a4360"), 17)
	button("settings", Rect2(530, 576, 106, 32), "AYARLAR", true, Color("#3a4360"), 14)
	button("quit", Rect2(644, 576, 106, 32), "ÇIKIŞ", true, Color("#3a2a3a"), 14)
	txt(Vector2(20, 700), "Çekirdek: %d   En iyi dalga: %d   Koşu: %d   Zafer: %d   Tehlike: %d" % [int(save_data.cores), int(save_data.best), int(save_data.runs), int(save_data.wins), int(save_data.get("danger_max", 0))], 14, C_DIM, 0, -1, 2)


func draw_select() -> void:
	draw_menu_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.5))
	txt(Vector2(0, 62), "YENİ KOŞU  ·  GÜZERGÂH: 3 BÖLGE", 32, C_GOLD, 1, 1280, 6)
	for i in 3:
		var r := Rect2(115 + i * 360, 80, 330, 262)
		var un := true
		var sel := false
		if i < 2:
			txt(Vector2(r.end.x - 2, r.position.y + 136), "→", 34, C_GOLD, 1, 40, 4)
		var hov := r.has_point(mouse) and un
		panel(r.grow(4 if sel else (2 if hov else 0)), Color("#1d2233") if un else Color("#121420"), C_GOLD if sel else (C_EDGE.lightened(0.2) if hov else C_EDGE))
		draw_texture_rect(sector_prev[i], Rect2(r.position + Vector2(16, 14), Vector2(r.size.x - 32, 92)), false, Color.WHITE if un else Color(0.35, 0.35, 0.4))
		draw_rect(Rect2(r.position + Vector2(16, 14), Vector2(r.size.x - 32, 92)), Color.BLACK, false, 2.0)
		spr(tex_var[vkey([1, 2, 4][i], -1, 0, int(t * 5.0) % 4)], r.position + Vector2(110, 64), 2.0, Color.WHITE if un else Color(0.2, 0.2, 0.25))
		spr(tex_enemy[["walker", "magma", "frost"][i]], r.position + Vector2(230, 66), 2.0, Color.WHITE if un else Color(0.2, 0.2, 0.25))
		txt(Vector2(r.position.x, r.position.y + 136), SECTORS[i].name, 24, C_TEXT if un else C_DIM, 1, r.size.x, 3)
		wraptext(r.position + Vector2(20, 160), SECTORS[i].desc, r.size.x - 40, 13, Color("#c9d3ea") if un else C_DIM, 4)
		if not un:
			draw_rect(Rect2(r.position.x + 16, r.end.y - 42, r.size.x - 32, 30), Color(0, 0, 0, 0.5))
			txt(Vector2(r.position.x, r.end.y - 22), "KİLİTLİ: " + SECTORS[i].unlock, 12, C_RED, 1, r.size.x)
	var n := sel_roster.size()
	txt(Vector2(0, 370), "KADRO: makinede çıkacak 6 sınıfı seç  (%d / 6)" % n, 16, C_GOLD if n == 6 else C_RED, 1, 1280, 3)
	for i in CLS.size():
		var rr := Rect2(640 - CLS.size() * 42 + i * 84 + 4, 380, 76, 92)
		var un2 := class_unlocked(i)
		var on: bool = sel_roster.has(i)
		if un2:
			hits.append({"r": rr, "id": "ros:%d" % i, "en": true})
		var hv := rr.has_point(mouse)
		draw_rect(rr, CLS[i].color.darkened(0.6) if on else Color("#151824"))
		draw_rect(rr, C_GOLD if on else (C_EDGE.lightened(0.2) if hv and un2 else C_EDGE), false, 2.0 if not on else 3.0)
		spr(tex_var[vkey(i, -1, 0, int(t * 5.0 + i) % 4 if on else 0)], rr.get_center() + Vector2(0, -14), 2.0, Color.WHITE if un2 else Color(0.12, 0.12, 0.16))
		txt(Vector2(rr.position.x, rr.end.y - 8), CLS[i].name, 11, C_TEXT if un2 else C_DIM, 1, rr.size.x, 2)
		if not un2:
			txt(Vector2(rr.position.x, rr.position.y + 50), "KİLİTLİ", 11, C_RED, 1, rr.size.x, 2)
		add_tip(rr, "%s\n%s%s" % [CLS[i].name, CLS[i].desc, ("\nKilitli: Atölye'den lisans al." if not un2 else "\nTıkla: kadroya ekle / çıkar.")])
	var dm := int(save_data.get("danger_max", 0))
	var dr := Rect2(390, 486, 500, 82)
	panel(dr, C_PANEL, Color("#a03a3a") if danger > 0 else C_EDGE)
	txt(Vector2(dr.position.x, dr.position.y + 30), "TEHLİKE SEVİYESİ  %d / %d" % [danger, dm], 22, C_RED if danger > 0 else C_TEXT, 1, dr.size.x, 3)
	txt(Vector2(dr.position.x, dr.position.y + 54), "Her seviye: düşman canı +%15, hasar +%10, çekirdek ödülü +%20", 13, C_DIM, 1, dr.size.x)
	txt(Vector2(dr.position.x, dr.position.y + 72), "Bir koşuyu en üst seviyede kazanınca sonraki seviye açılır.", 12, C_DIM, 1, dr.size.x)
	button("dng-", Rect2(dr.position.x + 14, dr.position.y + 10, 36, 32), "-", danger > 0, Color("#3a4360"), 20)
	button("dng+", Rect2(dr.end.x - 50, dr.position.y + 10, 36, 32), "+", danger < dm, Color("#a03a3a"), 20)
	button("go", Rect2(540, 586, 200, 48), "BAŞLA", sector_unlocked(sector) and n == 6, Color("#d0482f"), 22, "" if n == 6 else "Kadroda tam 6 sınıf olmalı.")
	button("menu", Rect2(560, 644, 160, 34), "GERİ", true, Color("#3a4360"), 15)


func draw_codex() -> void:
	draw_menu_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55))
	txt(Vector2(0, 56), "KODEKS", 38, Color("#c08aff"), 1, 1280, 6)
	button("cdx0", Rect2(462, 68, 170, 30), "DÜŞMANLAR", true, Color("#5a3a8a") if codex_tab == 0 else Color("#3a4360"), 14)
	button("cdx1", Rect2(648, 68, 170, 30), "VAGONLAR", true, Color("#5a3a8a") if codex_tab == 1 else Color("#3a4360"), 14)
	if codex_tab == 0:
		draw_codex_enemies()
	else:
		draw_codex_wagons()
	button("menu", Rect2(560, 620, 160, 40), "GERİ", true, Color("#3a4360"), 16)


func draw_codex_enemies() -> void:
	var seen: Array = save_data.get("seen", [])
	var keys: Array = EN.keys()
	txt(Vector2(0, 686), "Karşılaştığın düşmanlar: %d / %d   ·   kırmızı çerçeve: Hurda Lordu, altın: bölgeye özel" % [seen.size(), keys.size()], 13, C_DIM, 1, 1280, 2)
	for i in keys.size():
		var k: String = keys[i]
		var col := i % 7
		var row := i / 7
		var r := Rect2(54 + col * 168, 106 + row * 170, 160, 162)
		var known := seen.has(k)
		var d: Dictionary = EN[k]
		var edge := C_RED if EN[k].get("lord", false) else (C_GOLD if d.has("sector") else C_EDGE)
		panel(r, C_PANEL if known else Color("#121420"), edge)
		var tex: Texture2D = tex_enemy[k]
		var sc := 2.0 if tex.get_width() < 30 else 1.0
		spr(tex_enemy_walk[k] if known and int(t * 4.0 + i) % 2 == 0 else tex, r.position + Vector2(80, 44), sc, Color.WHITE if known else Color(0, 0, 0, 0.9))
		txt(Vector2(r.position.x, r.position.y + 92), d.name if known else "???", 14, C_TEXT if known else C_DIM, 1, r.size.x, 2)
		if known:
			wraptext(r.position + Vector2(8, 106), d.desc, r.size.x - 16, 10, Color("#c9d3ea"), 4)
		else:
			txt(Vector2(r.position.x, r.position.y + 118), "Henüz karşılaşılmadı", 11, C_DIM, 1, r.size.x)


func draw_codex_wagons() -> void:
	txt(Vector2(0, 686), "Vagonlar elit ve lord savaşlarından sonra seçilir; madenden de çıkabilir. Koşu boyunca trende kalır.", 13, C_DIM, 1, 1280, 2)
	for i in VAGONS.size():
		var v: Dictionary = VAGONS[i]
		var r := Rect2(54 + (i % 4) * 296, 108 + (i / 4) * 126, 286, 116)
		panel(r, C_PANEL, (v.col as Color).darkened(0.2))
		draw_wagon_icon(r.position + Vector2(44, 52), v.id, 2.6)
		txt(r.position + Vector2(88, 30), v.name, 15, (v.col as Color).lightened(0.35), 0, -1, 2)
		wraptext(r.position + Vector2(88, 48), v.desc, r.size.x - 98, 11, Color("#c9d3ea"), 4)


func draw_shop() -> void:
	draw_menu_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.45))
	txt(Vector2(0, 58), "ATÖLYE", 40, C_BLUE, 1, 1280, 6)
	txt(Vector2(0, 84), "Çekirdeklerinle kalıcı geliştirmeler al. Her koşuda geçerli olurlar.", 14, C_DIM, 1, 1280, 2)
	txt(Vector2(0, 112), "ÇEKİRDEK: %d" % int(save_data.cores), 22, C_BLUE, 1, 1280, 4)
	for i in META.size():
		var m: Dictionary = META[i]
		var col := i % 2
		var row := i / 2
		var r := Rect2(150 + col * 500, 122 + row * 64, 480, 60)
		var is_cls: bool = str(m.id).begins_with("cls")
		panel(r, C_PANEL if not is_cls else Color("#2a2034"), C_EDGE if not is_cls else Color("#8a5aa0"))
		var lv := up(m.id)
		var tx := 18.0
		if is_cls:
			var ci := int(str(m.id).substr(3))
			spr(tex_var[vkey(ci, -1, 0, int(t * 5.0) % 4 if lv > 0 else 0)], r.position + Vector2(36, 34), 1.6, Color.WHITE if lv > 0 else Color(0.4, 0.4, 0.5))
			tx = 70.0
		txt(r.position + Vector2(tx, 22), m.name, 17, C_TEXT, 0, -1, 2)
		txt(r.position + Vector2(tx, 40), m.desc, 13, C_DIM)
		for k in m.max:
			draw_rect(Rect2(r.position.x + tx + k * 20, r.position.y + 47, 14, 8), C_BLUE if k < lv else Color(1, 1, 1, 0.1))
		if lv >= m.max:
			txt(Vector2(r.end.x - 150, r.position.y + 44), "TAMAM", 16, C_GREEN, 1, 130)
		else:
			var cost: int = m.cost[lv]
			button("buy:" + m.id, Rect2(r.end.x - 140, r.position.y + 18, 120, 36), "AL  %d" % cost, int(save_data.cores) >= cost, Color("#2f6fc8"), 16)
	button("menu", Rect2(540, 646, 200, 40), "GERİ", true, Color("#3a4360"), 17)
