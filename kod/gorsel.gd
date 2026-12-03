extends "res://kod/ses.gd"
# =====================================================================
#  HURDA HATTI — GÖRSEL
#  Doku üretimi ve temel çizim yardımcıları (yazı, panel, buton...).
# =====================================================================

# ================================================================ DRAW HELPERS
func txt(p: Vector2, s: String, fs := 14, col := C_TEXT, align := 0, w := -1.0, outline := 0) -> void:
	var ha := HORIZONTAL_ALIGNMENT_LEFT
	if align == 1:
		ha = HORIZONTAL_ALIGNMENT_CENTER
	elif align == 2:
		ha = HORIZONTAL_ALIGNMENT_RIGHT
	var f: Font = font if fs >= 24 else font_body
	if outline > 0:
		draw_string_outline(f, p, s, ha, w, fs, outline, Color(0, 0, 0, 0.9 * col.a))
	draw_string(f, p, s, ha, w, fs, col)


func wraptext(p: Vector2, s: String, w: float, fs := 13, col := C_TEXT, max_lines := -1) -> float:
	draw_multiline_string(font_body, p, s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, max_lines, col)
	return font_body.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, max_lines).y


func panel(r: Rect2, bg := C_PANEL, edge := C_EDGE) -> void:
	draw_rect(Rect2(r.position + Vector2(0, 5), r.size), Color(0, 0, 0, 0.4))
	draw_rect(r, bg)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), bg.lightened(0.14))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 3), Vector2(r.size.x, 3)), bg.darkened(0.25))
	draw_rect(r, edge, false, 2.0)
	draw_rect(r.grow(-3), Color(0, 0, 0, 0.25), false, 1.0)
	if r.size.x > 70 and r.size.y > 50:
		for cp in [r.position + Vector2(5, 5), Vector2(r.end.x - 8, r.position.y + 5), Vector2(r.position.x + 5, r.end.y - 8), r.end - Vector2(8, 8)]:
			draw_rect(Rect2(cp, Vector2(3, 3)), edge.lightened(0.3))
			draw_rect(Rect2(cp + Vector2(1, 1), Vector2(1, 1)), edge.darkened(0.3))


func button(id: String, r: Rect2, label: String, enabled := true, col := Color("#3a6fd8"), fs := 16, tip_s := "") -> void:
	var hover := r.has_point(mouse)
	var h: float = hover_anim.get(id, 0.0)
	h = move_toward(h, 1.0 if hover and enabled else 0.0, 0.18)
	hover_anim[id] = h
	var base: Color = col if enabled else Color("#33384a")
	base = base.lightened(0.15 * h)
	var down := hover and enabled and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var rr := r.grow(h * 2.0)
	var off := Vector2(0, 3) if down else Vector2.ZERO
	draw_rect(Rect2(rr.position + Vector2(0, 5), rr.size), base.darkened(0.6))
	draw_rect(Rect2(rr.position + off, rr.size), base)
	draw_rect(Rect2(rr.position + off, Vector2(rr.size.x, 4)), base.lightened(0.28))
	draw_rect(Rect2(rr.position + off + Vector2(0, rr.size.y - 4), Vector2(rr.size.x, 4)), base.darkened(0.22))
	draw_rect(Rect2(rr.position + off, rr.size), base.darkened(0.5), false, 2.0)
	txt(Vector2(rr.position.x, rr.position.y + rr.size.y * 0.5 + fs * 0.36) + off, label, fs, C_TEXT if enabled else C_DIM, 1, rr.size.x, 3 if enabled else 0)
	hits.append({"r": r, "id": id, "en": enabled})
	if hover and tip_s != "":
		tip = tip_s


func spr_feet(tex: Texture2D, feet: Vector2, sc: Vector2, rot := 0.0, mod := Color.WHITE) -> void:
	draw_set_transform(feet + cur_off, rot, sc)
	var sz := tex.get_size()
	draw_texture_rect(tex, Rect2(Vector2(-sz.x * 0.5, -sz.y), sz), false, mod)
	draw_set_transform(cur_off)


func gl(p: Vector2, radius: float, col: Color) -> void:
	glow_node.draw_texture_rect(glow_tex, Rect2(p - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, col)


func add_tip(r: Rect2, s: String) -> void:
	if r.has_point(mouse):
		tip = s


func ellipse(c: Vector2, rx: float, ry: float, col: Color, filled := true, width := 2.0) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	if filled:
		draw_colored_polygon(pts, col)
	else:
		pts.append(pts[0])
		draw_polyline(pts, col, width)


func spr(tex: Texture2D, center: Vector2, sc: float, mod := Color.WHITE) -> void:
	var sz := tex.get_size() * sc
	draw_texture_rect(tex, Rect2(center - sz * 0.5, sz), false, mod)


func coin(p: Vector2, r := 7.0) -> void:
	draw_circle(p, r + 1.5, Color("#2a1f0a"))
	draw_circle(p, r, C_GOLD)
	draw_circle(p + Vector2(-1, -1), r * 0.55, Color("#fff0a8"))
	draw_rect(Rect2(p - Vector2(1.5, r * 0.6), Vector2(3, r * 1.2)), Color("#b8860b"))


func stars(p: Vector2, n: int, sc := 2.0) -> void:
	var w := 7.0 * sc
	var x0 := p.x - w * n * 0.5 + w * 0.5
	for i in n:
		spr(tex_star, Vector2(x0 + i * w, p.y), sc)


func roman(n: int) -> String:
	return ["", "I", "II", "III", "IV", "V"][clampi(n, 0, 5)]


func rar_color(rar: int) -> Color:
	if rar == 4:
		return Color.from_hsv(fmod(t * 0.4, 1.0), 0.55, 1.0)
	return RAR[rar][1]


# ================================================================ ASSETS
func make_tex(rows: Array, cmap: Dictionary, white := false) -> ImageTexture:
	var w := 0
	for row in rows:
		w = maxi(w, row.length())
	var img := Image.create_empty(w, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch := row[x]
			if ch == ".":
				continue
			var col: Color = cmap.get(ch, PAL.get(ch, Color.MAGENTA))
			if white:
				col = Color.WHITE
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func vkey(cls: int, br: int, tier: int, f: int) -> String:
	return "%d_%d_%d_%d" % [cls, br, tier, f]


func tier_of(r: Dictionary) -> int:
	if r.branch < 0:
		return 0
	return 1 if r.star < 3 else 2


func rkey(r: Dictionary, f: int) -> String:
	# hibrit (branch 2) için çizilmiş ayrı sprite yok: temel gövde kullanılır, üstüne aşı rengi parlar
	if r.branch == HYBRID:
		return vkey(r.cls, -1, 0, f)
	return vkey(r.cls, r.branch, tier_of(r), f)


func rtex(r: Dictionary, f := 0) -> Texture2D:
	return tex_var[rkey(r, f)]


func rtex_w(r: Dictionary, f := 0) -> Texture2D:
	var k := rkey(r, f)
	if tex_var_w.has(k):
		return tex_var_w[k]
	return tex_var_w[rkey(r, 0)]


func build_textures() -> void:
	var SP = load("res://kod/sprites.gd")
	var pen = SP.new()
	var t0 := Time.get_ticks_msec()
	for i in CLS.size():
		var c: Color = CLS[i].color
		for br in [-1, 0, 1]:
			for tier in ([0] if br < 0 else [1, 2]):
				var frames: Array = pen.robot_frames(i, c, br, tier)
				for f in frames.size():
					var key := vkey(i, br, tier, f)
					tex_var[key] = ImageTexture.create_from_image(frames[f])
					if f == 0 or f == 14:
						tex_var_w[key] = ImageTexture.create_from_image(SP.white(frames[f]))
		tex_robot.append(tex_var[vkey(i, -1, 0, 0)])
		tex_robot_w.append(tex_var_w[vkey(i, -1, 0, 0)])
		tex_robot_atk.append(tex_var[vkey(i, -1, 0, 9)])
	if autotest or shot_dir != "":
		print("robot kareleri: %d ms" % (Time.get_ticks_msec() - t0))
	for k in ["barrel", "crate", "tires", "girder", "drone", "drone_big", "turret"]:
		tex_props[k] = ImageTexture.create_from_image(pen.prop(k))
	for k in EN.keys():
		var im2: Image = lava_tint(pen.enemy("dev")) if k == "king" else pen.enemy(k)
		tex_enemy[k] = ImageTexture.create_from_image(im2)
		tex_enemy_walk[k] = ImageTexture.create_from_image(SP.walk_frame(im2))
		tex_enemy_w[k] = ImageTexture.create_from_image(SP.white(im2))
	tex_reactor = make_tex(SPR_REACTOR, {})
	tex_joker = make_tex(SPR_JOKER, {})
	tex_star = make_tex(SPR_STAR, {})


func make_backdrop(sec: int) -> ImageTexture:
	# Yandan arena manzarası: 284x184 piksel çizilir, FIELD'e ×3 büyütülür (piksel-art dokusu).
	# Üstte gökyüzü + uzak hurda dağları + vinçler + yakın yığınlar, ufuktan sonra yer şeridi.
	var W := 284
	var H := 184
	var hz := int((GROUND_Y - FIELD.position.y) / 3.0)   # ufuk satırı
	var pal: Array = [
		# gök üst, gök alt, güneş, uzak, orta, yer üst, yer alt, yer koyu, pas/ışık
		[Color("#2b3a5e"), Color("#e9a06a"), Color("#ffe2a0"), Color("#4b3c55"), Color("#5c4036"), Color("#5a4232"), Color("#7a5a40"), Color("#3a2a20"), Color("#b25a2e")],
		[Color("#2a1418"), Color("#ff7a34"), Color("#ffd070"), Color("#331a1c"), Color("#4a2a22"), Color("#3a2620"), Color("#55382a"), Color("#22140f"), Color("#ff7a1a")],
		[Color("#7fa6d4"), Color("#e6f1ff"), Color("#ffffff"), Color("#7486a8"), Color("#8796b4"), Color("#b9c7da"), Color("#dbe6f2"), Color("#8a9ab4"), Color("#6a8cae")],
	][sec]
	var g := RandomNumberGenerator.new()
	g.seed = 1234 + sec * 77
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	# gökyüzü: dikey gradyan, 2x2 sıralı titreme (dither) ile bantlı
	var bayer := [[0.0, 0.5], [0.75, 0.25]]
	for y in hz:
		var k := float(y) / float(hz)
		for x in W:
			var kk := clampf(k + (bayer[y % 2][x % 2] - 0.375) * 0.09, 0.0, 1.0)
			var steps := 7.0
			kk = floor(kk * steps) / steps
			img.set_pixel(x, y, pal[0].lerp(pal[1], kk))
	# güneş ve hale
	var sun := Vector2(58, hz - 26)
	for y in hz:
		for x in W:
			var d := Vector2(x, y).distance_to(sun)
			if d < 11.0:
				img.set_pixel(x, y, pal[2])
			elif d < 15.0 and (x + y) % 2 == 0:
				img.set_pixel(x, y, pal[2].lerp(img.get_pixel(x, y), 0.5))
	# uzak hurda dağları (silüet)
	var far := []
	for x in W:
		var hgt := 14.0 + 6.0 * sin(x * 0.045) + 4.0 * sin(x * 0.11 + 1.3) + g.randf_range(-1.0, 1.0)
		far.append(int(hz - hgt))
	for x in W:
		for y in range(far[x], hz):
			img.set_pixel(x, y, pal[3])
	# vinçler (uzak katmanda)
	for cx in [150, 236]:
		var top := hz - 44
		for y in range(top, hz):
			img.set_pixel(cx, y, pal[3].darkened(0.25))
			img.set_pixel(cx + 1, y, pal[3].darkened(0.25))
			if (y - top) % 4 == 0:
				img.set_pixel(cx - 1, y, pal[3].darkened(0.25))
				img.set_pixel(cx + 2, y, pal[3].darkened(0.25))
		for x in range(cx - 22, cx + 14):
			img.set_pixel(clampi(x, 0, W - 1), top, pal[3].darkened(0.25))
		for y in range(top, top + 12):
			img.set_pixel(cx - 18, y, pal[3].darkened(0.35))
	# Döküm: alevli bacalar
	if sec == 1:
		for bx in [100, 190, 262]:
			for y in range(hz - 36, hz):
				for x in range(bx, bx + 4):
					img.set_pixel(x, y, pal[3].darkened(0.3))
			for i in 6:
				img.set_pixel(bx + 1 + i % 2, hz - 37 - i, pal[8].lerp(pal[2], i / 6.0))
	# yakın hurda yığınları
	var mid := []
	for x in W:
		var hgt2 := 6.0 + 4.0 * absf(sin(x * 0.07 + 0.7)) + 3.0 * sin(x * 0.19) + g.randf_range(-1.0, 1.0)
		mid.append(int(hz - hgt2))
	for x in W:
		for y in range(mid[x], hz):
			var c: Color = pal[4]
			if y == mid[x]:
				c = pal[4].lightened(0.18)
				if sec == 2:
					c = Color.WHITE
			elif g.randf() < 0.05:
				c = pal[8].darkened(0.2)
			img.set_pixel(x, y, c)
	# yer şeridi: arkadan (ufuk) öne doğru koyudan açığa, plaka dikişleri ve döküntü
	for y in range(hz, H):
		var k2 := float(y - hz) / float(H - hz)
		for x in W:
			var c2: Color = pal[5].lerp(pal[6], clampf(k2 * 1.2, 0.0, 1.0))
			var n := g.randf()
			if n < 0.07:
				c2 = c2.darkened(0.12)
			elif n > 0.96:
				c2 = c2.lightened(0.1)
			img.set_pixel(x, y, c2)
	# ufuk çizgisi ve gölgesi
	for x in W:
		img.set_pixel(x, hz, pal[7])
		img.set_pixel(x, hz + 1, pal[7].lerp(pal[5], 0.5))
	# yatay plaka dikişleri (perspektif: arkada sık, önde seyrek)
	for row in [hz + 8, hz + 20, hz + 37, hz + 60]:
		if row < H:
			for x in W:
				if (x / 3) % 2 == 0:
					img.set_pixel(x, row, pal[7].lerp(img.get_pixel(x, row), 0.4))
	# döküntü / pas lekeleri / sektöre özel
	for i in 140:
		var px := g.randi_range(0, W - 1)
		var py := g.randi_range(hz + 3, H - 1)
		var c3: Color = pal[8] if g.randf() < 0.5 else pal[7]
		if sec == 1 and g.randf() < 0.3:
			c3 = pal[8].lightened(0.2)
		img.set_pixel(px, py, c3)
		if g.randf() < 0.5 and px + 1 < W:
			img.set_pixel(px + 1, py, c3.darkened(0.2))
	if sec == 1:
		# lav çatlakları
		for i in 6:
			var lx := g.randi_range(10, W - 30)
			var ly := g.randi_range(hz + 10, H - 6)
			for j in 18:
				lx += 1
				ly += g.randi_range(-1, 1)
				if lx < W and ly > hz and ly < H:
					img.set_pixel(lx, ly, pal[8])
	return ImageTexture.create_from_image(img)


func make_floor(w: int, h: int, seed_: int, pal: Array) -> ImageTexture:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var c0: Color = pal[0]
	var c1: Color = pal[1]
	var rust: Color = pal[2]
	for y in h:
		for x in w:
			var tx := x / 16
			var ty := y / 16
			var px := x % 16
			var py := y % 16
			var c := c0 if (tx + ty) % 2 == 0 else c1
			if px == 0 or py == 0:
				c = c0.darkened(0.3)
			elif px == 1 or py == 1:
				c = c.lightened(0.07)
			if (px == 3 or px == 13) and (py == 3 or py == 13):
				c = c.lightened(0.25)
			var n := g.randf()
			if n < 0.05:
				c = c.darkened(0.12)
			elif n < 0.07:
				c = c.lightened(0.05)
			img.set_pixel(x, y, c)
	for i in int(w * h / 420.0):
		var cx := g.randi_range(0, w - 1)
		var cy := g.randi_range(0, h - 1)
		var rr := g.randi_range(1, 3)
		var col := rust if g.randf() < 0.65 else rust.darkened(0.4)
		for yy in range(-rr, rr + 1):
			for xx in range(-rr, rr + 1):
				var X := cx + xx
				var Y := cy + yy
				if X >= 0 and Y >= 0 and X < w and Y < h and xx * xx + yy * yy <= rr * rr and g.randf() < 0.7:
					img.set_pixel(X, Y, img.get_pixel(X, Y).lerp(col, 0.5))
	return ImageTexture.create_from_image(img)


func lava_tint(src: Image) -> Image:
	# Erimiş Kral: Hurda Dev'in renklerini parlaklığına göre lav rampasına eşle
	var im: Image = src.duplicate()
	var ramp: Array = [Color("#2a0a06"), Color("#6a1a08"), Color("#c0400e"), Color("#ff8a1a"), Color("#ffd447")]
	for y in im.get_height():
		for x in im.get_width():
			var c: Color = im.get_pixel(x, y)
			if c.a < 0.05:
				continue
			var l: float = c.get_luminance()
			var k: float = clampf(l * 1.3, 0.0, 0.999) * (ramp.size() - 1)
			var i: int = int(k)
			im.set_pixel(x, y, Color((ramp[i] as Color).lerp(ramp[i + 1], k - i), c.a))
	return im


func tr_up(s: String) -> String:
	# Türkçe büyük harf: to_upper() "i"yi "I" yapar, oysa "İ" olmalı
	return s.replace("i", "İ").replace("ı", "I").to_upper()
