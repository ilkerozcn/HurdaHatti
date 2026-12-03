extends "res://kod/cizim_hud.gd"
# =====================================================================
#  HURDA HATTI — ÇİZİM: HARİTA
#  Demiryolu haritası ekranı, tren, istasyon ikonları; maden ve tamirhane seçimleri.
# =====================================================================

# ================================================================ HARİTA EKRANI
func draw_map() -> void:
	# arka plan: bölgenin manzarası karartılmış, üstünde harita kağıdı
	if backdrop_tex == null:
		backdrop_tex = make_backdrop(sector)
	draw_texture_rect(backdrop_tex, Rect2(0, 0, 1280, 720), false, Color(0.45, 0.45, 0.5))
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.04, 0.04, 0.07, 0.55))
	var paper := Rect2(40, 96, 1200, 560)
	panel(paper, Color(0.10, 0.09, 0.12, 0.92), Color("#6b4a3a"))
	# başlık
	txt(Vector2(0, 52), "HURDA HATTI  ·  BÖLGE %d/%d: %s" % [region + 1, REGIONS, tr_up(REGION_NAMES[region])], 28, C_GOLD, 1, 1280, 5)
	var lk := Rect2(60, 66, 220, 16)
	draw_rect(lk, Color("#2a1016"))
	draw_rect(Rect2(lk.position, Vector2(lk.size.x * clampf(reactor_hp / reactor_max, 0, 1), lk.size.y)), C_RED)
	draw_rect(lk, Color.BLACK, false, 2.0)
	txt(Vector2(lk.position.x, lk.position.y + 13), "LOKOMOTİF %d / %d" % [ceili(reactor_hp), reactor_max], 12, C_TEXT, 1, lk.size.x, 2)
	draw_wagon_row(Vector2(300, 62))
	coin(Vector2(1060, 74), 8)
	txt(Vector2(1074, 81), str(gold), 18, C_GOLD, 0, -1, 2)
	txt(Vector2(1130, 81), "Savaş %d" % wave, 14, C_DIM, 0, -1, 2)
	if map.is_empty():
		return
	var choices := map_choices()
	# raylar
	for nd in map.nodes:
		for nx in nd.next:
			var b: Dictionary = map.nodes[nx]
			var lit: bool = nd.id == cur_node or (cur_node >= 0 and map.nodes[cur_node].next.has(nx) and nd.id == cur_node)
			draw_rail(Vector2(nd.x, nd.y), Vector2(b.x, b.y), lit, nd.done and b.done)
	# başlangıç noktası → ilk sütun
	var start := Vector2(MAP_X0 - 90.0, MAP_YC)
	for s in map.cols[0]:
		draw_rail(start, Vector2(map.nodes[s].x, map.nodes[s].y), cur_node < 0, cur_node >= 0)
	draw_circle(start, 10, Color("#3a2a1a"))
	txt(Vector2(start.x - 40, start.y + 28), "İSTASYON", 10, C_DIM, 1, 80)
	# istasyonlar
	var hov_node := -1
	for nd in map.nodes:
		var p := Vector2(nd.x, nd.y)
		var can: bool = choices.has(nd.id) and map_anim <= 0.0
		var hov := can and p.distance_to(mouse) < 26.0
		if hov:
			hov_node = nd.id
		draw_node_icon(nd, p, can, hov)
		if can:
			hits.append({"r": Rect2(p - Vector2(26, 26), Vector2(52, 52)), "id": "node:%d" % nd.id, "en": true})
	# tren
	var tp: Vector2
	if cur_node < 0:
		tp = start
	else:
		tp = Vector2(map.nodes[cur_node].x, map.nodes[cur_node].y)
	if map_anim > 0.0:
		var k := 1.0 - map_anim / 0.7
		k = k * k * (3.0 - 2.0 * k)
		tp = map_from.lerp(tp, k)
	draw_map_train(tp + Vector2(0, -30))
	if hov_node >= 0:
		var nd2: Dictionary = map.nodes[hov_node]
		var info: Array = NODE_INFO[nd2.kind]
		tip = "%s\n%s" % [info[0], info[1]]
		if nd2.kind == "boss":
			var lt: String = LORDS[clampi(region, 0, LORDS.size() - 1)]
			tip += "\n\n%s: %s" % [EN[lt].name, EN[lt].desc]
	if choices.is_empty() and cur_node >= 0:
		txt(Vector2(0, 690), "Hat sonu.", 14, C_DIM, 1, 1280)
	else:
		txt(Vector2(0, 690), "Parlayan istasyonlardan birini seç. Rota senin kararın: savaş, pazar, olay, maden, tamir...", 14, C_DIM, 1, 1280, 2)


func draw_rail(a: Vector2, b: Vector2, lit: bool, used: bool) -> void:
	var d := (b - a)
	var l := d.length()
	if l < 1.0:
		return
	var dir := d / l
	var nrm := Vector2(-dir.y, dir.x)
	var col := Color("#8a6a4a") if not used else Color("#4a3a2a")
	if lit:
		col = C_GOLD.darkened(0.2)
	# traversler
	var n := int(l / 14.0)
	for i in n:
		var c := a + dir * (i + 0.5) * 14.0
		draw_line(c - nrm * 7.0, c + nrm * 7.0, Color("#3a2618"), 3.0)
	draw_line(a - nrm * 4.0, b - nrm * 4.0, col, 2.0)
	draw_line(a + nrm * 4.0, b + nrm * 4.0, col, 2.0)


func draw_node_icon(nd: Dictionary, p: Vector2, can: bool, hov: bool) -> void:
	var info: Array = NODE_INFO[nd.kind]
	var col: Color = info[2]
	var r := 22.0 if nd.kind != "boss" else 30.0
	if can:
		draw_circle(p, r + 7 + 2 * sin(t * 5.0), Color(col, 0.25))
	draw_circle(p, r + 2, Color("#120e18"))
	draw_circle(p, r, col.darkened(0.55) if nd.done or not can else col.darkened(0.15))
	draw_arc(p, r, 0, TAU, 32, col.lightened(0.3) if hov else col, 2.0 if not hov else 3.0)
	var ic := Color(1, 1, 1, 0.45) if nd.done else Color.WHITE
	match nd.kind:
		"battle":
			draw_line(p + Vector2(-8, -8), p + Vector2(8, 8), ic, 3.0)
			draw_line(p + Vector2(8, -8), p + Vector2(-8, 8), ic, 3.0)
		"elite":
			draw_circle(p + Vector2(0, -2), 9, ic)
			draw_rect(Rect2(p + Vector2(-5, -5), Vector2(3, 3)), col.darkened(0.6))
			draw_rect(Rect2(p + Vector2(2, -5), Vector2(3, 3)), col.darkened(0.6))
			draw_rect(Rect2(p + Vector2(-5, 6), Vector2(10, 3)), ic)
		"shop":
			coin(p, 9.0)
		"event":
			txt(p + Vector2(-12, 9), "?", 26, ic, 1, 24, 2)
		"mine":
			draw_line(p + Vector2(-8, 8), p + Vector2(6, -6), ic, 3.0)
			draw_arc(p + Vector2(6, -6), 8, PI * 0.8, PI * 1.9, 8, ic, 3.0)
		"rest":
			draw_line(p + Vector2(-7, 7), p + Vector2(5, -5), ic, 4.0)
			draw_circle(p + Vector2(6, -6), 5, ic)
			draw_circle(p + Vector2(6, -6), 2, col.darkened(0.4))
		"boss":
			var crown := PackedVector2Array([p + Vector2(-12, 6), p + Vector2(-12, -6), p + Vector2(-6, 0), p + Vector2(0, -10), p + Vector2(6, 0), p + Vector2(12, -6), p + Vector2(12, 6)])
			draw_colored_polygon(crown, ic)
	if nd.done:
		draw_line(p + Vector2(-r * 0.7, -r * 0.7), p + Vector2(r * 0.7, r * 0.7), Color(0, 0, 0, 0.5), 3.0)
	var lb: String = info[0]
	if nd.kind == "boss":
		lb = tr_up(EN[LORDS[clampi(region, 0, LORDS.size() - 1)]].name)
	txt(Vector2(p.x - 60, p.y + r + 16), lb, 11, col.lightened(0.2) if can else C_DIM, 1, 120, 2)


func draw_map_train(p: Vector2) -> void:
	# küçük lokomotif + vagon (piksel tarzı)
	var bob := sin(t * 10.0) * 1.0 if map_anim > 0.0 else 0.0
	var b := p + Vector2(0, bob)
	draw_rect(Rect2(b + Vector2(-30, -4), Vector2(22, 12)), Color("#5a4a3a"))
	draw_rect(Rect2(b + Vector2(-30, -4), Vector2(22, 3)), Color("#8a6a4a"))
	draw_rect(Rect2(b + Vector2(-6, -12), Vector2(26, 20)), Color("#7a2a22"))
	draw_rect(Rect2(b + Vector2(-6, -12), Vector2(26, 4)), Color("#c04a3a"))
	draw_rect(Rect2(b + Vector2(10, -20), Vector2(6, 9)), Color("#2a2228"))
	draw_rect(Rect2(b + Vector2(0, -8), Vector2(7, 6)), Color("#ffd447"))
	for wx in [-24, -14, -2, 14]:
		draw_circle(b + Vector2(wx, 9), 4, Color("#16121f"))
		draw_circle(b + Vector2(wx, 9), 2, Color("#a9b3cc"))
	for i in 3:
		var sp := fmod(t * 0.8 + i * 0.33, 1.0)
		draw_circle(b + Vector2(13 - sp * 16, -24 - sp * 22), 3 + sp * 5, Color(0.8, 0.8, 0.85, 0.5 * (1.0 - sp)))


# ---------------------------------------------------------------- MADEN & TAMİRHANE
func card(r: Rect2, accent: Color) -> void:
	var hover := r.has_point(mouse)
	panel(r.grow(4 if hover else 0), Color("#1d2233") if not hover else Color("#252c42"), accent if hover else accent.darkened(0.35))


func draw_mine_modal() -> void:
	var r := Rect2(390, 200, 500, 300)
	card(r, Color("#c0a040"))
	txt(Vector2(r.position.x, r.position.y + 46), "HURDA MADENİ", 30, Color("#e0c060"), 1, r.size.x, 4)
	wraptext(Vector2(r.position.x + 30, r.position.y + 76), "Raylar eski bir madenin yanından geçiyor. Bir şey alıp yoluna devam et.", r.size.x - 60, 14, C_TEXT)
	button("mine:0", Rect2(r.position.x + 40, r.position.y + 142, r.size.x - 80, 40), "KAZ: +%d hurda" % (40 + 6 * wave), true, Color("#8a6a2a"), 15)
	button("mine:1", Rect2(r.position.x + 40, r.position.y + 190, r.size.x - 80, 40), "ENKAZI KARIŞTIR: bedava robot (nadirlik +1)", bench_free() > 0, Color("#2f6fc8"), 15, "" if bench_free() > 0 else "Raf dolu.")
	button("mine:2", Rect2(r.position.x + 40, r.position.y + 238, r.size.x - 80, 40), "VAGON ENKAZI: %40 ihtimalle vagon (yoksa +20 hurda)", true, Color("#7a2a22"), 15)


func draw_wagon_modal() -> void:
	var ids: Array = modal_data
	txt(Vector2(0, 150), "YENİ VAGON!", 38, C_GOLD, 1, 1280, 6)
	txt(Vector2(0, 182), "Trene bir vagon tak. Vagonlar koşu boyunca oyunun kurallarını değiştirir.", 15, C_DIM, 1, 1280, 2)
	var n := ids.size()
	var cw := 300.0
	var x0 := 640.0 - (cw * n + 20.0 * (n - 1)) * 0.5
	for i in n:
		var v := wagon_def(ids[i])
		var r := Rect2(x0 + i * (cw + 20.0), 214, cw, 300)
		card(r, v.col)
		draw_rect(Rect2(r.position + Vector2(20, 20), Vector2(r.size.x - 40, 110)), Color(0, 0, 0, 0.3))
		draw_line(r.position + Vector2(30, 112), r.position + Vector2(r.size.x - 30, 112), Color("#8a6a4a"), 3.0)
		draw_wagon_icon(r.position + Vector2(r.size.x * 0.5, 104), v.id, 4.0)
		txt(Vector2(r.position.x, r.position.y + 162), v.name, 22, v.col.lightened(0.35), 1, r.size.x, 3)
		wraptext(Vector2(r.position.x + 24, r.position.y + 188), v.desc, r.size.x - 48, 14, C_TEXT, 4)
		button("wag:%d" % i, Rect2(r.position.x + 50, r.end.y - 52, r.size.x - 100, 36), "TAK", true, v.col.darkened(0.3), 16)


func draw_rest_modal() -> void:
	var r := Rect2(390, 200, 500, 300)
	card(r, Color("#4ab3e0"))
	txt(Vector2(r.position.x, r.position.y + 46), "TAMİRHANE", 30, Color("#7fd0ff"), 1, r.size.x, 4)
	wraptext(Vector2(r.position.x + 30, r.position.y + 76), "Yaşlı bir makinist atölyesini açıyor. Birini seç.", r.size.x - 60, 14, C_TEXT)
	button("rest:0", Rect2(r.position.x + 40, r.position.y + 140, r.size.x - 80, 44), "LOKOMOTİFİ ONAR: +%d can" % (reactor_max * 0.35), true, Color("#2f9e5a"), 16)
	button("rest:1", Rect2(r.position.x + 40, r.position.y + 196, r.size.x - 80, 44), "USTA İŞİ: bir robota +2 Sv", not robots.is_empty(), Color("#7a3a8a"), 16)
