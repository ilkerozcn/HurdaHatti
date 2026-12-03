extends "res://kod/veri.gd"
# =====================================================================
#  HURDA HATTI — DURUM
#  Oyun durumu değişkenleri, kayıt dosyası ve efekt (parçacık/yazı) yardımcıları.
# =====================================================================

# ---------------------------------------------------------------- STATE
var font: Font
var font_body: Font
var t := 0.0
var mouse := Vector2.ZERO
var hits: Array = []
var tip := ""
var state := "menu"          # menu, shop, prep, battle, over
var modal := ""              # "", chip, branch, pause, help
var modal_data = null
var rng := RandomNumberGenerator.new()
var save_data := {"cores": 0, "up": {}, "best": 0, "runs": 0, "wins": 0}
var autotest := false
var shot_dir := ""
var shot_step := 0
var shot_wait := 30
var muted := false
var won := false

var robots: Array = []
var next_id := 1
var wave := 1
var gold := 0
var reactor_hp := 100.0
var reactor_max := 100.0
var reactor_flash := 0.0
var spins_used := 0
var spins_max := 6
var kicks_free := 1
var kicks_left := 1
var press_left := 0
var total_spins := 0
var next_chip_at := 4
var chip_gap := 6
var chips := {}
var field_limit := 5
var bench_cap := 6
var hot_chance := 0.40
var luck := 0.0
var kills := 0
var run_cores := 0
var selected = null
var speed := 1
var last_cost := 0
var joker_cls := 0
var gained_cores := 0

var grid := [[0, 1, 2], [3, 4, 5], [1, 2, 0]]
var grid_br := [[0, 1, 2], [3, 4, 0], [1, 2, 3]]   # her hücrenin markası (-1 = Joker, her markaya uyar)
var lever_t := 9.0                 # kol çekileli geçen süre (yay animasyonu)
var slot_parts: Array = []         # makine kıvılcımları/paraları (ekran uzayı)
var lines_shown := 0               # sırayla açılan kazanan hat sayısı (efekt tetiklemek için)
var reel := "idle"            # idle, spinning, pending
var reel_t := [0.0, 0.0, 0.0]
var reel_kick := [0.0, 0.0, 0.0]
var tick_t := 0.0
var lines: Array = []
var flash_lines: Array = []
var line_flash := 0.0

var enemies: Array = []
var queue: Array = []
var wave_time := 0.0
var overtime := 1.0
var overtime_lv := 0
var absorb_mode := false            # EMME MODU (E): kapalıyken üstüne bırakmak yer değiştirir
var absorbing: Array = []           # süren emme animasyonları {a, b, t, dur, p0}
var absorb_queue: Array = []        # RAFTAKİLERİ EM sırası
var map := {}                       # bölge haritası (gen_map)
var cur_node := -1                  # trenin bulunduğu istasyon (-1: bölge başı)
var region := 0
var stop_kind := "battle"           # içinde bulunulan istasyonun türü
var map_anim := 0.0                 # tren kayma animasyonu
var map_from := Vector2.ZERO
var boss_tries := 0
var wagons := {}                   # takılı vagonlar (id → true)
var wagon_stats := {}              # vagon kurallarının kaç kez çalıştığı (--wagontest)
var spare_used := false
var cannon_cd := 3.0
var steam := 0.0                   # makinist buharı
var aiming := -1                   # nişan alınan yetenek (-1: yok)
var ab_stats := {}                 # yetenek kullanım sayaçları (--abilitytest)
var final_tries := 0               # son dalgada kaybedilen deneme sayısı
var shots: Array = []
var fx: Array = []
var texts: Array = []
var shake := 0.0
var turret_cd := 0.0
var preview := {}
var banner := ""
var banner_col := C_GOLD
var banner_t := 0.0
var brand_cnt := [0, 0, 0, 0, 0]
var brand_stats := {}               # marka kurallarının kaç kez tetiklendiği (--brandtest)

var drag = null
var drag_from := Vector2.ZERO
var dragging := false

var tex_robot: Array = []
var tex_robot_w: Array = []
var tex_robot_atk: Array = []
var tex_var := {}
var tex_enemy_walk := {}
var tex_var_w := {}
var tex_enemy := {}
var tex_enemy_w := {}
var tex_reactor: ImageTexture
var tex_joker: ImageTexture
var tex_star: ImageTexture
var floor_tex: ImageTexture
var backdrop_tex: ImageTexture    # yandan arena manzarası (sektöre göre)
var menu_tex: ImageTexture
var sounds := {}
var sound_cd := {}
var players: Array = []
var player_i := 0

var glow_node: Node2D
var post_mat: ShaderMaterial
var glow_tex: Texture2D
var cur_off := Vector2.ZERO
var shake_off := Vector2.ZERO
var hitstop := 0.0
var aberr := 0.0
var flash_white := 0.0
var shown_gold := 0.0
var gold_pulse := 0.0
var ui_fx: Array = []
var wrecks: Array = []
var hover_anim := {}
var reel_stop := [9.0, 9.0, 9.0]
var reel_pos := [0.0, 0.0, 0.0]
var spin_seed := 0
var tension := false
var lever := 0.0
var line_reveal := 0.0
var wave_intro := 0.0
var fade := 1.0
var music_calm: AudioStreamPlayer
var music_fight: AudioStreamPlayer
var music_ready := false
var music_thread: Thread
var dust: Array = []
var vents: Array = []
var smoke_t := 0.0
var tex_props := {}
var sector_prev: Array = []
var sector := 0
var danger := 0
var shop_offers: Array = []
var shop_rerolls := 0
var shop_seen := false
var applying = null
var class_buff := [0, 0, 0, 0, 0, 0, 0, 0, 0]
var roster: Array = [0, 1, 2, 3, 4, 5]
var sel_roster: Array = [0, 1, 2, 3, 4, 5]
var minions: Array = []
var zones: Array = []
var items_owned := {}
var event_waves := [2, 4, 7, 11, 16]
var next_wave_mod := {}
var spins_bonus := 0
var tut_step := -1
var mines: Array = []
var settings_back := ""
var codex_tab := 0   # kodeks sekmesi: 0 düşmanlar, 1 vagonlar
var settings := {"music": 2, "sfx": 2, "shake": true, "full": false}


# ================================================================ SAVE
func load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			for k in d:
				save_data[k] = d[k]


func write_save() -> void:
	if autotest or shot_dir != "":
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save_data))


func up(id: String) -> int:
	return int(save_data.up.get(id, 0))


# ================================================================ FX
func add_text(p: Vector2, s: String, col: Color, fs: int) -> void:
	if texts.size() > 80:
		texts.pop_front()
	texts.append({"p": p, "s": s, "col": col, "fs": fs, "t": 0.9})


func add_part(p: Vector2, col: Color, sp: float) -> void:
	if fx.size() > 500:
		return
	var a := rng.randf() * TAU
	fx.append({"k": "part", "p": p, "v": Vector2(cos(a), sin(a)) * rng.randf_range(0.3, 1.0) * sp, "t": rng.randf_range(0.3, 0.7), "t0": 0.7, "col": col, "sz": rng.randf_range(2.0, 4.0)})


func shatter(tex: Texture2D, p: Vector2, sc: float, power := 1.0) -> void:
	var sz := tex.get_size()
	var hw := sz.x * 0.5
	var hh := sz.y * 0.5
	for qy in 2:
		for qx in 2:
			var reg := Rect2(qx * hw, qy * hh, hw, hh)
			var off := Vector2((qx - 0.5) * hw, (qy - 1.0) * hh) * sc
			fx.append({"k": "shard", "tex": tex, "reg": reg, "p": p + off, "v": Vector2((qx - 0.5) * 220.0 + rng.randf_range(-60, 60), rng.randf_range(-320, -140)) * power, "rot": 0.0, "rv": rng.randf_range(-9, 9), "t": 1.1, "t0": 1.1, "floor": p.y + rng.randf_range(2, 14), "sc": sc})


func add_chunk(p: Vector2, col: Color, sz: float) -> void:
	if fx.size() > 650:
		return
	fx.append({"k": "chunk", "p": p, "v": Vector2(rng.randf_range(-120, 120), rng.randf_range(-280, -90)), "t": rng.randf_range(0.8, 1.3), "t0": 1.3, "col": col, "sz": rng.randf_range(sz, sz + 2.0), "floor": p.y + rng.randf_range(6, 18)})


func add_ring(p: Vector2, col: Color, radius: float) -> void:
	fx.append({"k": "ring", "p": p, "r": radius, "t": 0.4, "t0": 0.4, "col": col})


func show_banner(s: String, col: Color) -> void:
	banner = s
	banner_col = col
	banner_t = 2.6


func upd_fx(dt: float) -> void:
	for f in fx:
		f.t -= dt
		match f.k:
			"part":
				f.p += f.v * dt
				f.v *= 0.9
			"chunk":
				f.v.y += 750.0 * dt
				f.p += f.v * dt
				if f.p.y > f.floor:
					f.p.y = f.floor
					f.v.y *= -0.35
					f.v.x *= 0.6
			"smoke":
				f.p += f.v * dt
			"shard":
				f.v.y += 800.0 * dt
				f.p += f.v * dt
				f.rot += f.rv * dt
				if f.p.y > f.floor:
					f.p.y = f.floor
					f.v.y *= -0.3
					f.v.x *= 0.5
					f.rv *= 0.5
	fx = fx.filter(func(x): return x.t > 0.0)
	for x in texts:
		x.t -= dt
		x.p.y -= 28.0 * dt
	texts = texts.filter(func(x): return x.t > 0.0)


# ================================================================ VAGON YARDIMCILARI
func has_w(id: String) -> bool:
	return wagons.has(id)


func wagon_hit(id: String) -> void:
	wagon_stats[id] = int(wagon_stats.get(id, 0)) + 1

