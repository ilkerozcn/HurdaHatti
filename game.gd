extends "res://kod/otomatik.gd"
# =====================================================================
#  HURDA HATTI — OYUN
#  Giriş noktası: _ready / _process.
#
#  Kod, kod/ klasöründe katmanlara bölünmüştür. Her dosya bir alttakini
#  extends eder; üstteki katman alttakinin her şeyine erişir, tersi olmaz.
#  Zincir (alttan üste):
#    veri → durum → ses → gorsel → robotlar → makine → pazar → kosu → savas_temel → yetenekler → savas → cizim_saha → cizim_hud → cizim_ekran → girdi → otomatik → game
# =====================================================================

# ================================================================ LIFECYCLE
func _ready() -> void:
	font_body = ThemeDB.fallback_font
	var pf = load("res://fonts/PixelifySans-Medium.ttf")
	font = pf if pf != null else font_body
	rng.randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	load_save()
	for k in ["music", "sfx", "shake", "full"]:
		if save_data.has("set_" + k):
			settings[k] = save_data["set_" + k]
	if save_data.has("roster"):
		var rs: Array = []
		for v in save_data.roster:
			rs.append(int(v))
		if rs.size() == 6:
			sel_roster = rs
	build_textures()
	build_sfx()
	floor_tex = make_floor(213, 138, 7, SECTORS[0].floor)
	backdrop_tex = make_backdrop(0)
	menu_tex = make_floor(320, 180, 3, SECTORS[0].floor)
	for i in 3:
		sector_prev.append(make_floor(70, 30, 11 + i, SECTORS[i].floor))
	var gt := GradientTexture2D.new()
	gt.width = 64
	gt.height = 64
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	gr.add_point(0.3, Color(1, 1, 1, 0.45))
	gt.gradient = gr
	glow_tex = gt
	glow_node = Node2D.new()
	var gm := CanvasItemMaterial.new()
	gm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow_node.material = gm
	glow_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(glow_node)
	glow_node.draw.connect(_draw_glow)
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var post_rect := ColorRect.new()
	post_rect.position = Vector2.ZERO
	post_rect.size = Vector2(1280, 720)
	post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://post.gdshader")
	post_rect.material = post_mat
	layer.add_child(post_rect)
	for i in 46:
		dust.append({"p": Vector2(rng.randf_range(FIELD.position.x, FIELD.end.x), rng.randf_range(FIELD.position.y, FIELD.end.y)), "v": Vector2(rng.randf_range(-9, -3), rng.randf_range(-3, 3)), "s": rng.randf_range(1.0, 2.5)})
	for a in OS.get_cmdline_user_args():
		if a == "--autotest":
			autotest = true
		if a == "--wagontest":
			wagon_test()
			state = "menu"
			get_tree().quit()
			return
		if a == "--abilitytest":
			ability_test()
			state = "menu"
			get_tree().quit()
			return
		if a == "--maptest":
			map_test()
			state = "menu"
			get_tree().quit()
			return
		if a == "--brandtest":
			brand_test()
			state = "menu"
			get_tree().quit()
			return
		if a == "--absorbtest":
			absorb_test()
			state = "menu"
			get_tree().quit()
			return
		if a == "--skilltest":
			skill_test()
			state = "menu"
			get_tree().quit()
			return
		if a.begins_with("--roster="):
			sel_roster = []
			for v in a.substr(9).split(","):
				sel_roster.append(int(v))
		if a.begins_with("--shots="):
			shot_dir = a.substr(8)
			muted = true
		if a.begins_with("--sheet="):
			save_sheet(a.substr(8))
			get_tree().quit()
	apply_settings()
	if autotest:
		muted = true
		new_run()
	elif shot_dir == "":
		start_music()


func _exit_tree() -> void:
	if music_thread != null and music_thread.is_started():
		music_thread.wait_to_finish()


func save_sheet(path: String) -> void:
	var sheet := Image.create_empty(1530, 900, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#2a2f40"))
	var all: Array = []
	for i in CLS.size():
		for br in [-1, 0, 1]:
			for tier in ([0] if br < 0 else [1, 2]):
				all.append(tex_var[vkey(i, br, tier, 0)])
	for k in tex_enemy:
		all.append(tex_enemy[k])
	for k in tex_props:
		all.append(tex_props[k])
	var x := 0
	var y := 0
	for tx in all:
		var im: Image = tx.get_image()
		im.resize(im.get_width() * 3, im.get_height() * 3, Image.INTERPOLATE_NEAREST)
		if x + im.get_width() > sheet.get_width():
			x = 0
			y += 130
		sheet.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i(x, y))
		x += im.get_width() + 8
	sheet.save_png(path)


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	t += delta
	mouse = get_global_mouse_position()
	for k in sound_cd.keys():
		sound_cd[k] -= delta
	if autotest:
		auto_step()
		return
	upd_reels(delta)
	upd_absorb(delta)
	var fdt := delta
	if state == "battle" and modal == "":
		if hitstop > 0.0:
			hitstop -= delta
			fdt = delta * 0.15
		else:
			var sdt := delta * (0.3 if aiming >= 0 else 1.0)   # nişan alırken zaman yavaşlar
			for i in speed:
				sim(sdt)
				if state != "battle":
					break
			fdt = delta * speed
	if modal == "" or state != "battle":
		upd_fx(fdt)
	upd_ui_fx(delta)
	upd_ambient(delta)
	banner_t -= delta
	line_flash -= delta
	line_reveal += delta
	wave_intro -= delta
	fade = maxf(0.0, fade - delta * 2.5)
	map_anim = maxf(0.0, map_anim - delta)
	reactor_flash = maxf(0.0, reactor_flash - delta)
	shake = maxf(0.0, shake - delta * 25.0)
	aberr = maxf(0.0, aberr - delta * 3.0)
	flash_white = maxf(0.0, flash_white - delta * 2.5)
	gold_pulse = maxf(0.0, gold_pulse - delta)
	shown_gold = lerpf(shown_gold, float(gold), minf(1.0, delta * 9.0))
	if absf(shown_gold - gold) < 0.6:
		shown_gold = float(gold)
	var sk: float = shake if settings.shake else 0.0
	shake_off = Vector2(rng.randf_range(-sk, sk), rng.randf_range(-sk, sk)) * 0.5 if sk > 0.0 else Vector2.ZERO
	if post_mat != null:
		post_mat.set_shader_parameter("aberr", aberr if settings.shake else 0.0)
		post_mat.set_shader_parameter("flash", flash_white * 0.55)
		post_mat.set_shader_parameter("time", t)
	upd_music(delta)
	queue_redraw()
	glow_node.queue_redraw()
	if shot_dir != "":
		shot_driver()


func upd_ambient(delta: float) -> void:
	for d in dust:
		var v: Vector2 = d.v
		if sector == 2:
			v = Vector2(d.v.x * 2.5, 26.0 + d.s * 8.0)
		d.p += v * delta
		if d.p.x < FIELD.position.x:
			d.p.x = FIELD.end.x
		if d.p.y > FIELD.end.y:
			d.p.y = FIELD.position.y
		elif d.p.y < FIELD.position.y:
			d.p.y = FIELD.end.y
	if state == "battle" and modal == "":
		smoke_t -= delta
		if smoke_t <= 0.0:
			# baca dumanı: lokomotif hasarlıyken koyu ve yoğun
			var hurt := reactor_hp / reactor_max < 0.35
			smoke_t = 0.12 if hurt else 0.45
			fx.append({"k": "smoke", "p": LOCO_STACK + Vector2(rng.randf_range(-4, 4), 0), "v": Vector2(rng.randf_range(-14, -4), -40), "t": 1.6, "t0": 1.6, "sz": rng.randf_range(4.0, 8.0), "col": Color(0.25, 0.22, 0.22) if hurt else Color(0.85, 0.85, 0.9, 0.7)})


func upd_ui_fx(delta: float) -> void:
	for r in robots:
		if r.evo_t > 0.0:
			r.evo_t = maxf(0.0, r.evo_t - delta)
	for f in ui_fx:
		f.t += delta
		if f.t >= f.dur and not f.done:
			f.done = true
			if f.k == "fly":
				add_ring(f.b, RAR[f.rar][1], 42.0)
				for i in 8 + f.rar * 4:
					add_part(f.b, RAR[f.rar][1], 170.0)
				sfx("stop")
				if f.rar >= 3:
					fx.append({"k": "pillar", "p": f.b, "t": 1.0, "t0": 1.0, "col": RAR[f.rar][1]})
			elif f.k == "coin":
				gold_pulse = 0.2
				sfx("tick")
	ui_fx = ui_fx.filter(func(x): return not x.done)
