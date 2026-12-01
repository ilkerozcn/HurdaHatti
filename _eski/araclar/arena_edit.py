from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8")
s=s.replace('const ROWS := [161.0, 234.0, 307.0]', '''const ARENA := Rect2(28, 105, 984, 366)
const PLACEMENT := Rect2(52, 129, 936, 318)
const CORE := Vector2(520, 288)
const RECRUIT_SLOT := Vector2(951, 59)
const RARITIES := ["Yaygın", "Nadir", "Epik", "Efsanevi"]
const RARITY_COLORS := [Color("#bccbda"), Color("#77c9ff"), Color("#d4a5ff"), Color("#ffce73")]
const RANGES := [132.0, 205.0, 150.0]''')
s=s.replace('var loadout: Array[int] = [-1, -1, -1]\nvar lanes: Array[int] = [0, 1, 2]', '''var units: Array[Dictionary] = []
var class_die := 0
var rarity_die := 0
var rerolled := false
var recruit := -1
var focused_unit := -1
var dragged_unit := -1
var drag_position := Vector2.ZERO
var shots: Array[Dictionary] = []''')
s=s.replace('var flash := 0.0\n','').replace('var shot_from := Vector2.ZERO\nvar shot_to := Vector2.ZERO\n','')
s=s.replace('Vector2(28, 365)','Vector2(28, 481)').replace('Vector2(984, 321)','Vector2(984, 224)').replace('content_margin_top = 15','content_margin_top = 9').replace('content_margin_bottom = 12','content_margin_bottom = 8').replace('"separation", 8)\n\tframe.add_child(ui)','"separation", 4)\n\tframe.add_child(ui)')
s=s.replace('loadout.assign([-1, -1, -1])\n\tlanes.assign([0, 1, 2])','''units.clear()
	for kind in ROBOTS.size():
		units.append({"kind": kind, "rarity": 0, "part": -1,
			"pos": CORE + Vector2.from_angle(PI + kind * TAU / 3.0) * 88})''').replace('flash = 0','shots.clear()')
s=s.replace('func prepare() -> void:\n', '''func prepare() -> void:
	class_die = randi_range(1, 20)
	rarity_die = randi_range(1, 20)
	rerolled = false
	recruit = units.size()
	units.append({"kind": 0, "rarity": 0, "part": -1, "pos": RECRUIT_SLOT})
	update_recruit()
	focused_unit = recruit
	dragged_unit = -1
''')
s=s.replace('message = "Bir parça seç ve bir robota tak."','message = "Sağ üstteki yeni robotu arenaya sürükle. Hazırlıkta tüm robotları taşıyabilirsin."')
start=s.index('\tvar belt := row()')
end=s.index('\nfunc row()',start)
s=s[:start]+'''	var dice := row()
	var arrival := units[recruit]
	button(dice, "Sınıf d20 · %d → %s   ↻" % [class_die, ROBOTS[arrival.kind]], reroll.bind(true), rerolled)
	button(dice, "Nadirlik d20 · %d → %s   ↻" % [rarity_die, RARITIES[arrival.rarity]], reroll.bind(false), rerolled)
	var allowance := Label.new()
	allowance.text = "Tekrar hakkı: %d / 1" % int(not rerolled)
	dice.add_child(allowance)
	var belt := row()
	for index in offer.size():
		var prefix := "● " if index == selected else ""
		var caption := "Sakla · " if mounted else prefix
		button(belt, caption + PARTS[offer[index]], choose.bind(index), false, index == selected)
	if selected >= 0 and focused_unit >= 0:
		var kind: int = units[focused_unit].kind
		button(belt, "%s · %s" % [ROBOTS[kind], EFFECTS[offer[selected]][kind]], mount.bind(focused_unit))
	var actions := row()
	button(actions, "Onar · 3 enerji", repair, energy < 3 or reactor >= 100)
	button(actions, "Dalgayı başlat   →", start_wave, units[recruit].pos == RECRUIT_SLOT, true)

func update_recruit() -> void:
	units[recruit].kind = 0 if class_die <= 7 else (1 if class_die <= 14 else 2)
	units[recruit].rarity = 0 if rarity_die <= 10 else (1 if rarity_die <= 16 else (2 if rarity_die <= 19 else 3))

func reroll(is_class: bool) -> void:
	if active or game_over or rerolled:
		return
	rerolled = true
	if is_class:
		class_die = randi_range(1, 20)
	else:
		rarity_die = randi_range(1, 20)
	update_recruit()
	refresh()
''' + s[end:]
s=s.replace('custom_minimum_size.y = 38','custom_minimum_size.y = 34 if parent != menu else 38')
s=s.replace('loadout[robot] = offer[selected]', 'units[robot].part = offer[selected]')
start=s.index('func move_lane(')
end=s.index('func repair()',start)
s=s[:start]+'''func valid_position(point: Vector2, moving: int) -> bool:
	if not PLACEMENT.has_point(point) or point.distance_to(CORE) < 61:
		return false
	for index in units.size():
		if index != moving and point.distance_to(units[index].pos) < 52:
			return false
	return true

func _input(event: InputEvent) -> void:
	if menu_open or active or game_over:
		return
	if event is InputEventMouseMotion and dragged_unit >= 0:
		drag_position = get_local_mouse_position()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_local_mouse_position()
		if event.pressed:
			for index in range(units.size() - 1, -1, -1):
				if point.distance_to(units[index].pos) <= 26:
					dragged_unit = index
					focused_unit = index
					drag_position = point
					get_viewport().set_input_as_handled()
					return
		elif dragged_unit >= 0:
			if valid_position(point, dragged_unit):
				units[dragged_unit].pos = point
			dragged_unit = -1
			get_viewport().set_input_as_handled()
			refresh()

''' + s[end:]
start=s.index('func start_wave()')
end=s.index('func box(',start)
s=s[:start]+'''func start_wave() -> void:
	if active or game_over or units[recruit].pos == RECRUIT_SLOT:
		return
	active = true
	remaining = 4 + wave * 2
	spawn_clock = 0.15
	attack_clock = 0.3
	shield = 12
	for unit in units:
		if unit.kind == 0 and unit.pos.distance_to(CORE) <= 155:
			shield += 5 + unit.rarity * 2
			shield += 22 if unit.part == 2 else (12 if unit.part == 4 else 0)
		if unit.kind == 2 and unit.pos.distance_to(CORE) <= 155:
			shield += 12 if unit.part == 0 else (4 if unit.part == 2 else 0)
	message = "Reaktörü savunuyorsun. Son dalgada Kuşatma Makinesi geliyor."
	refresh()

func update_hud() -> void:
	hud.text = "DALGA %d / 5     ·     REAKTÖR %d%%     ·     ENERJİ %d     ·     SİPER %d" % [wave, reactor, energy, shield]

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()
	if menu_open:
		return
	for index in range(sparks.size() - 1, -1, -1):
		var spark := sparks[index]
		spark.life -= delta
		spark.pos += spark.speed * delta
		if spark.life <= 0:
			sparks.remove_at(index)
	for index in range(shots.size() - 1, -1, -1):
		shots[index].life -= delta
		if shots[index].life <= 0:
			shots.remove_at(index)
	if not active:
		return
	spawn_clock -= delta
	attack_clock -= delta
	if spawn_clock <= 0 and remaining > 0:
		spawn_enemy()
	for enemy in hostiles:
		var speed := 72.0 if enemy.boss else 105.0 + wave * 9
		for unit in units:
			if unit.kind == 0 and unit.part == 0 and enemy.pos.distance_to(unit.pos) < RANGES[0]:
				speed *= 0.62
				break
		enemy.pos = enemy.pos.move_toward(CORE, speed * delta)
	if attack_clock <= 0:
		attack_clock = 0.38
		fire()
	for index in range(hostiles.size() - 1, -1, -1):
		var enemy := hostiles[index]
		if enemy.hp <= 0:
			burst(enemy.pos)
			hostiles.remove_at(index)
		elif enemy.pos.distance_to(CORE) < 30:
			var damage := 44 if enemy.boss else 11 + wave
			var absorbed := mini(shield, damage)
			shield -= absorbed
			reactor = maxi(0, reactor - damage + absorbed)
			burst(enemy.pos)
			hostiles.remove_at(index)
	update_hud()
	if reactor == 0 or (remaining == 0 and hostiles.is_empty()):
		finish_wave()

func spawn_enemy() -> void:
	var boss := wave == 5 and remaining == 1
	var origin := Vector2(randf_range(ARENA.position.x + 28, ARENA.end.x - 28),
		randf_range(ARENA.position.y + 24, ARENA.end.y - 24))
	match randi_range(0, 3):
		0: origin.x = ARENA.position.x + 22
		1: origin.x = ARENA.end.x - 22
		2: origin.y = ARENA.position.y + 22
		3: origin.y = ARENA.end.y - 22
	var health := 185 if boss else 25 + wave * 7
	hostiles.append({"pos": origin, "hp": health, "max_hp": health, "boss": boss})
	remaining -= 1
	spawn_clock = 0.48 if wave >= 4 else 0.7

func fire() -> void:
	for unit in units:
		var target: Dictionary = {}
		var nearest := INF
		for enemy in hostiles:
			var core_distance: float = enemy.pos.distance_squared_to(CORE)
			if enemy.hp > 0 and core_distance < nearest and enemy.pos.distance_to(unit.pos) <= RANGES[unit.kind]:
				target = enemy
				nearest = core_distance
		if target.is_empty():
			continue
		var damage: int = [8, 12, 5][unit.kind] + unit.rarity * 2
		if unit.kind == 0:
			damage += 4 if unit.part == 1 else (5 if unit.part == 3 else 0)
		elif unit.kind == 1 and unit.part >= 0:
			damage += [7, 6, 3, 8, 5, 4][unit.part]
		target.hp -= damage
		shots.append({"from": unit.pos, "to": target.pos, "life": 0.12})

func finish_wave() -> void:
	active = false
	if reactor <= 0 or wave == 5:
		game_over = true
		if reactor == 0:
			message = "Reaktör düştü · %d. dalga" % wave
		else:
			message = "İstasyon kurtarıldı · Reaktör %d%%" % reactor
		refresh()
		return
	var healing := 5
	for unit in units:
		if unit.pos.distance_to(CORE) <= 155:
			if unit.kind == 2:
				healing += 2 + unit.rarity + [0, 4, 0, 3, 5, 6][unit.part] if unit.part >= 0 else 2 + unit.rarity
			elif unit.kind == 0 and unit.part == 5:
				healing += 3
	reactor = mini(100, reactor + healing)
	wave += 1
	shield = 0
	prepare()

''' + s[end:]
s=s.replace('menu_open = true\n\tworkbench.hide()', 'menu_open = true\n\tdragged_unit = -1\n\tworkbench.hide()').replace('active or wave > 1 or mounted','active or wave > 1 or mounted or rerolled or units[recruit].pos != RECRUIT_SLOT')
start=s.index('func robot_position(')
end=s.index('func burst(',start)
s=s[:start]+s[end:]
start=s.index('\tdraw_rect(Rect2(28, 27, 984, 70)')
end=s.index('\nfunc draw_menu_scene()',start)
s=s[:start]+'''	draw_rect(Rect2(28, 27, 984, 65), Color("#142039"))
	draw_rect(Rect2(28, 27, 5, 65), MINT)
	title_at(Vector2(48, 68), "HURDA HATTI", 34, Color("#edf6ff"))
	title_at(Vector2(551, 65), "ESC   Ana menü", 17, MINT)
	draw_rect(ARENA, Color("#172840"))
	for y in range(113, 471, 24):
		for x in range(36, 1012, 24):
			draw_rect(Rect2(x, y, 2, 2), Color("#30465f"))
	draw_rect(ARENA, Color("#47627e"), false, 3)
	draw_circle(CORE, 52, Color("#203c50"))
	draw_circle(CORE, 47, Color("#477177"), false, 2)
	draw_rect(Rect2(CORE - Vector2(25, 25), Vector2(50, 50)), Color("#0b1628"))
	draw_rect(Rect2(CORE - Vector2(20, 20), Vector2(40, 40)), Color("#35616d"))
	draw_rect(Rect2(CORE - Vector2(12, 15), Vector2(24, 30)), MINT.darkened(0.25 + sin(clock * 3) * 0.13))
	draw_rect(Rect2(CORE - Vector2(5, 11), Vector2(10, 22)), MINT)
	title_at(CORE + Vector2(-28, 39), "REAKTÖR", 12, MINT)
	if not active and not game_over and units[recruit].pos == RECRUIT_SLOT:
		title_at(Vector2(782, 65), "Yeni robot   →", 17, MINT)
	if dragged_unit >= 0:
		var preview: Color = MINT if valid_position(drag_position, dragged_unit) else ORANGE
		draw_circle(drag_position, RANGES[units[dragged_unit].kind], Color(preview, 0.16), false, 2)
		draw_circle(drag_position, 24, preview, false, 2)
	for index in units.size():
		var unit := units[index]
		var center: Vector2 = drag_position if index == dragged_unit else unit.pos
		var color: Color = RARITY_COLORS[unit.rarity]
		if not active and not game_over and index == focused_unit:
			draw_circle(center, 23, color, false, 2)
		sprite_at(unit.kind, center, 4)
		if unit.pos != RECRUIT_SLOT or index == dragged_unit:
			var caption: String = PARTS[unit.part] if unit.part >= 0 else ROBOTS[unit.kind]
			var label_width := ThemeDB.fallback_font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			title_at(center + Vector2(-label_width / 2, 27), caption, 12, color)
	for enemy in hostiles:
		var center: Vector2 = enemy.pos.round()
		sprite_at(4 if enemy.boss else 3, center, 5 if enemy.boss else 3)
		draw_rect(Rect2(center.x - 17, center.y - 25, 34, 4), Color("#151524"))
		draw_rect(Rect2(center.x - 17, center.y - 25, 34.0 * enemy.hp / enemy.max_hp, 4), ORANGE)
	for shot in shots:
		draw_line(shot.from, shot.to, Color(1, 0.64, 0.35, shot.life * 6), 2)
	for spark in sparks:
		var pixel: Vector2 = spark.pos
		draw_rect(Rect2(pixel.round(), Vector2(4, 4)), Color(1, 0.63, 0.4, spark.life / 0.27))
''' + s[end:]
p.write_text(s,encoding="utf-8")
