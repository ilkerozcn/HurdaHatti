extends Control

const PARTS := ["Mıknatıs", "Bobin", "Zırh", "Optik", "Batarya", "Nanokit"]
const ROBOTS := ["Zırhlı", "Topçu", "Tamirci"]
const EFFECTS := [
	["Düşmanı yavaşlatır", "Atış hasarı +7", "Siper gücü +12"],
	["Atış hasarı +4", "Atış hasarı +6", "Onarım +4"],
	["Siper gücü +22", "Atış hasarı +3", "Siper gücü +4"],
	["Atış hasarı +5", "Atış hasarı +8", "Onarım +3"],
	["Siper gücü +12", "Atış hasarı +5", "Onarım +5"],
	["Reaktör onarımı +3", "Atış hasarı +4", "Onarım +6"]
]
const ARENA := Rect2(28, 105, 984, 338)
const PLACEMENT := Rect2(52, 129, 936, 291)
const CORE := Vector2(520, 274)
const GATE_POINTS := [Vector2(56, 274), Vector2(984, 274), Vector2(520, 123), Vector2(520, 425)]
const GATE_NAMES := ["Batı", "Doğu", "Kuzey", "Güney"]
const PLATFORMS := [Vector2(293, 274), Vector2(747, 274)]
const PLATFORM_RADIUS := 41.0
const PLATFORM_RANGE := 45
const RECRUIT_SLOT := Vector2(951, 59)
const RARITIES := ["Yaygın", "Nadir", "Epik", "Efsanevi"]
const RARITY_COLORS := [Color("#bccbda"), Color("#77c9ff"), Color("#d4a5ff"), Color("#ffce73")]
const RANGES := [132.0, 205.0, 150.0]
const SYNERGY_DISTANCE := 116.0
const ARMOR_LINK_SHIELD := 4
const ARMOR_LINK_COLOR := Color("#ffce73")
enum Link { NONE, SUPPORT, ARMOR }
const SKILLS := ["Kalkan Takviyesi", "Uzun Namlu", "Yedek Hücre"]
const SKILL_COST := 3
const SKILL_HELP := [
	"Reaktöre 155 px mesafe içindeyken dalga başında +8 siper.",
	"Atış menzili +45 px.",
	"Reaktöre 155 px mesafe içindeyken dalga sonunda +4 onarım."
]
const Art = preload("res://art.gd")
const ARENA_ART := [
	preload("res://assets/kenney/armored.png"),
	preload("res://assets/kenney/gunner.png"),
	preload("res://assets/kenney/mechanic.png"),
	preload("res://assets/kenney/raider.png"),
	preload("res://assets/kenney/siege.png"),
	preload("res://assets/kenney/reactor.png")
]
const INK := Color("#08111c")
const MINT := Color("#7de6c3")
const ORANGE := Color("#ffad68")

var units: Array[Dictionary] = []
var class_die := 0
var rarity_die := 0
var rerolled := false
var recruit := -1
var focused_unit := -1
var dragged_unit := -1
var drag_position := Vector2.ZERO
var shots: Array[Dictionary] = []
var offer: Array[int] = []
var hostiles: Array[Dictionary] = []
var reserve := -1
var selected := -1
var mounted := false
var wave := 1
var reactor := 100
var energy := 0
var shield := 0
var remaining := 0
var gate_plan: Array[int] = []
var approach_order: Array[int] = [0, 1, 2, 3]
var approach_text := ""
var impact_flash := 0.0
var spawn_clock := 0.0
var attack_clock := 0.0
var active := false
var game_over := false
var message := ""
var clock := 0.0
var menu_open := true
var menu: VBoxContainer
var workbench: PanelContainer
var sprites: Array[Texture2D] = []
var arena_sprites: Array[AtlasTexture] = []
var sparks: Array[Dictionary] = []
var ui: VBoxContainer
var hud: Label
var help_line: Label
var wave_progress: ProgressBar

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for design in Art.ROBOTS:
		sprites.append(Art.texture(design))
	for source in ARENA_ART:
		var trimmed := AtlasTexture.new()
		trimmed.atlas = source
		trimmed.region = Rect2(source.get_image().get_used_rect())
		trimmed.filter_clip = true
		arena_sprites.append(trimmed)
	workbench = PanelContainer.new()
	workbench.position = Vector2(28, 449)
	workbench.size = Vector2(984, 263)
	var style := box(Color("#142037"), Color("#314763"))
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 9
	style.content_margin_bottom = 8
	workbench.add_theme_stylebox_override("panel", style)
	add_child(workbench)
	var frame := VBoxContainer.new()
	workbench.add_child(frame)
	hud = Label.new()
	hud.add_theme_color_override("font_color", MINT)
	frame.add_child(hud)
	ui = VBoxContainer.new()
	ui.add_theme_constant_override("separation", 4)
	frame.add_child(ui)
	restart()
	show_menu()

func restart() -> void:
	units.clear()
	for kind in ROBOTS.size():
		units.append({"kind": kind, "rarity": 0, "part": -1, "skilled": false,
			"pos": CORE + Vector2.from_angle(PI + kind * TAU / 3.0) * 88})
	hostiles.clear()
	sparks.clear()
	shots.clear()
	impact_flash = 0.0
	approach_order.shuffle()
	reserve = -1
	wave = 1
	reactor = 100
	energy = 0
	shield = 0
	game_over = false
	active = false
	prepare()

func prepare() -> void:
	plan_wave()
	class_die = 0
	rarity_die = 0
	rerolled = false
	recruit = units.size()
	units.append({"kind": 0, "rarity": 0, "part": -1, "skilled": false, "pos": RECRUIT_SLOT})
	focused_unit = 0
	dragged_unit = -1
	offer.clear()
	if reserve >= 0:
		offer.append(reserve)
	var pool := range(PARTS.size())
	pool.erase(reserve)
	pool.shuffle()
	while offer.size() < 3:
		offer.append(pool.pop_back())
	reserve = -1
	selected = -1
	mounted = false
	message = "Gelen robotu belirlemek için sınıf ve nadirlik zarlarını at."
	refresh()

func refresh() -> void:
	wave_progress = null
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	update_hud()
	var status := Label.new()
	status.text = message
	ui.add_child(status)
	if game_over:
		button(ui, "Yeni koşu", restart)
		return
	if active:
		label_in(ui, approach_text, ORANGE)
		wave_progress = ProgressBar.new()
		wave_progress.show_percentage = false
		wave_progress.max_value = gate_plan.size()
		wave_progress.custom_minimum_size.y = 12
		wave_progress.add_theme_stylebox_override("background", box(Color("#0c1728"), Color("#314763")))
		wave_progress.add_theme_stylebox_override("fill", box(Color("#307e76"), MINT))
		ui.add_child(wave_progress)
		label_in(ui, "Dalga ilerlemesi   ·   Esc ile duraklat")
		return
	help_line = Label.new()
	help_line.add_theme_color_override("font_color", Color("#a9bdd4"))
	help_line.add_theme_font_size_override("font_size", 14)
	help_line.text = default_help()

	var cards := row()
	var arrival := units[recruit]
	var dice := prep_card(cards, "Gelen robot")
	var class_result: String = ROBOTS[arrival.kind] if class_die > 0 else "Sınıf bekleniyor"
	var rarity_result: String = RARITIES[arrival.rarity] if rarity_die > 0 else "Nadirlik bekleniyor"
	var result_color: Color = RARITY_COLORS[arrival.rarity] if rarity_die > 0 else Color("#bdcee0")
	label_in(dice, "%s · %s" % [class_result, rarity_result], result_color)
	var dice_buttons := HBoxContainer.new()
	dice.add_child(dice_buttons)
	die_button(dice_buttons, "Sınıf", class_die, true)
	die_button(dice_buttons, "Nadirlik", rarity_die, false)
	var dice_hint := "İki zarı da tıklayıp at."
	if dice_ready():
		dice_hint = "Tekrar hakkı kullanıldı" if rerolled else "Bir zarı tekrar atabilirsin."
	label_in(dice, dice_hint)

	var unit := units[focused_unit]
	var kind: int = unit.kind
	var parts := prep_card(cards, "Modül tezgâhı")
	if reserve < 0:
		label_in(parts, "1 tanesini sakla  ·  Diğeri +2 enerji" if mounted else "Dalga başına 1 modül  ·  Enerji harcamaz")
	var choices := HBoxContainer.new()
	parts.add_child(choices)
	for index in offer.size():
		var part: int = offer[index]
		var detail: String = "%s: %s" % [ROBOTS[kind], EFFECTS[part][kind]]
		if mounted:
			detail = "Bu parçayı sakla. Diğer parça 2 enerjiye dönüşür."
		button(choices, PARTS[part], choose.bind(index), false, index == selected, detail)
	if reserve >= 0:
		label_in(parts, "Sonraki dalgaya saklandı · " + PARTS[reserve], MINT)
	elif selected >= 0:
		label_in(parts, "%s #%d · %s" % [ROBOTS[kind], focused_unit + 1, EFFECTS[offer[selected]][kind]])
		var install: String = "Tak · " + PARTS[offer[selected]] if unit.part < 0 else "%s → %s" % [PARTS[unit.part], PARTS[offer[selected]]]
		button(parts, install, mount.bind(focused_unit), unit.pos == RECRUIT_SLOT, true,
			"Önce robotu arenaya yerleştir." if unit.pos == RECRUIT_SLOT else "Enerji harcamaz. Robotun tek modül yuvası var.")
	elif not mounted:
		label_in(parts, "Etkisini görmek için bir modül seç.")

	var robot := prep_card(cards, "Seçili robot")
	label_in(robot, "%s #%d · %s" % [ROBOTS[kind], focused_unit + 1, RARITIES[unit.rarity]], RARITY_COLORS[unit.rarity])
	var installed: String = "%s · %s" % [PARTS[unit.part], EFFECTS[unit.part][kind]] if unit.part >= 0 else "Modül yuvası boş"
	label_in(robot, installed)
	var skill_title: String = "Beceri açık · " + SKILLS[kind] if unit.skilled else "%s · 3 enerji" % SKILLS[kind]
	button(robot, skill_title, learn_skill.bind(focused_unit), unit.skilled or energy < SKILL_COST or unit.pos == RECRUIT_SLOT, false,
		SKILL_HELP[kind] + " Beceri koşu boyunca kalır.")
	var bonus: Array[String] = []
	if has_synergy(focused_unit):
		bonus.append("✦ +2 hasar")
	if has_link(focused_unit, Link.ARMOR):
		bonus.append("◆ +%d siper" % ARMOR_LINK_SHIELD)
	if on_platform(unit.pos):
		bonus.append("◎ +45 menzil")
	label_in(robot, " · ".join(bonus) if not bonus.is_empty() else "Aktif konum bonusu yok")

	var actions := row()
	var support_count := 0
	for index in units.size():
		support_count += int(has_synergy(index))
	label_in(actions, "✦ Hasar bağı · %d robot" % support_count, MINT)
	label_in(actions, "◆ Zırhlı bağı · +%d siper" % armor_link_shield(), ARMOR_LINK_COLOR)
	button(actions, "Reaktörü onar · 3 enerji", repair, energy < 3 or reactor >= 100, false,
		"Reaktörün canını en fazla 16 puan yeniler.")
	button(actions, "Dalgayı başlat  →", start_wave, not dice_ready() or arrival.pos == RECRUIT_SLOT, true,
		wave_start_help())
	ui.add_child(help_line)

func prep_card(parent: HBoxContainer, heading: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.x = 295
	var style := box(Color("#101b2d"), Color("#314763"))
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 2)
	panel.add_child(body)
	label_in(body, heading, MINT)
	return body

func label_in(parent: Control, caption: String, color := Color("#bdcee0")) -> void:
	var label := Label.new()
	label.text = caption
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 14)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(label)

func default_help() -> String:
	return "Turuncu oklar düşman girişlerini gösterir.   ◎ Mavi platform +45 atış menzili verir."

func has_synergy(index: int) -> bool:
	return has_link(index, Link.SUPPORT)

func has_link(index: int, kind: Link) -> bool:
	for other in units.size():
		if index != other and link_type(units[index], units[other]) == kind:
			return true
	return false

func link_type(first: Dictionary, second: Dictionary) -> Link:
	if first.pos == RECRUIT_SLOT or second.pos == RECRUIT_SLOT or first.pos.distance_to(second.pos) > SYNERGY_DISTANCE:
		return Link.NONE
	if first.kind != second.kind:
		return Link.SUPPORT
	if first.kind == 0:
		return Link.ARMOR
	return Link.NONE

func armor_link_shield() -> int:
	var total := 0
	for index in units.size():
		if has_link(index, Link.ARMOR):
			total += ARMOR_LINK_SHIELD
	return total

func learn_skill(index: int) -> void:
	var unit := units[index]
	if active or game_over or unit.skilled or unit.pos == RECRUIT_SLOT or energy < SKILL_COST:
		return
	energy -= SKILL_COST
	unit.skilled = true
	message = "%s, %s becerisini kazandı." % [ROBOTS[unit.kind], SKILLS[unit.kind]]
	refresh()

func attack_range(unit: Dictionary) -> float:
	return range_at(unit, unit.pos)

func range_at(unit: Dictionary, point: Vector2) -> float:
	return RANGES[unit.kind] + (45 if unit.kind == 1 and unit.skilled else 0) + (PLATFORM_RANGE if on_platform(point) else 0)

func on_platform(point: Vector2) -> bool:
	for center in PLATFORMS:
		if point.distance_to(center) <= PLATFORM_RADIUS:
			return true
	return false

func update_recruit() -> void:
	units[recruit].kind = 0 if class_die <= 7 else (1 if class_die <= 14 else 2)
	units[recruit].rarity = 0 if rarity_die <= 10 else (1 if rarity_die <= 16 else (2 if rarity_die <= 19 else 3))

func dice_ready() -> bool:
	return class_die > 0 and rarity_die > 0

func die_button(parent: Container, die_name: String, result: int, is_class: bool) -> void:
	var rolled := result > 0
	var caption := "%s at" % ("Sınıf zarı" if is_class else "Nadirlik zarı")
	var explanation := "%s için d20 at. Sonuç 1 ile 20 arasında gelir." % die_name
	if rolled:
		caption = "%s%s · %d" % ["↻ " if dice_ready() and not rerolled else "", die_name, result]
		if rerolled:
			explanation = "Bu dalganın tekrar hakkı kullanıldı."
		elif dice_ready():
			explanation = "Bu zarı yeniden at. Diğer sonuç aynı kalır."
		else:
			explanation = "Tekrar atmak için önce diğer zarı da at."
	button(parent, caption, roll_die.bind(is_class), rolled and (not dice_ready() or rerolled), not rolled, explanation)

func roll_die(is_class: bool) -> void:
	if active or game_over or menu_open:
		return
	var current := class_die if is_class else rarity_die
	var was_ready := dice_ready()
	if current > 0:
		if not was_ready or rerolled:
			return
		rerolled = true
	if is_class:
		class_die = randi_range(1, 20)
	else:
		rarity_die = randi_range(1, 20)
	update_recruit()
	if not was_ready:
		if dice_ready():
			focused_unit = recruit
			message = "Yeni robot hazır. Sağ üstten arenaya sürükle."
		else:
			message = "İlk sonuç geldi. Yeni robot için diğer zarı da at."
	refresh()

func wave_start_help() -> String:
	if not dice_ready():
		return "Önce sınıf ve nadirlik zarlarını at."
	if units[recruit].pos == RECRUIT_SLOT:
		return "Önce yeni robotu arenaya sürükle."
	return "Robotlar otomatik savaşır. Konumları dalga boyunca kilitlenir."

func row() -> HBoxContainer:
	var result := HBoxContainer.new()
	result.add_theme_constant_override("separation", 8)
	ui.add_child(result)
	return result

func button(parent: Container, title: String, action: Callable, locked := false, accent := false, explanation := "") -> void:
	var control := Button.new()
	control.text = title
	control.custom_minimum_size.y = 28 if parent != menu else 38
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.add_theme_stylebox_override("normal", box(Color("#285a5c") if accent else Color("#1c2c46"), MINT if accent else Color("#405778")))
	control.add_theme_stylebox_override("hover", box(Color("#39676d"), MINT))
	control.add_theme_stylebox_override("pressed", box(Color("#254849"), MINT))
	control.add_theme_stylebox_override("disabled", box(Color("#131d2d"), Color("#24334a")))
	control.add_theme_font_size_override("font_size", 14 if parent != menu else 16)
	control.disabled = locked
	control.pressed.connect(action)
	if not explanation.is_empty():
		control.tooltip_text = explanation
		control.mouse_entered.connect(func(): help_line.text = explanation)
		control.mouse_exited.connect(func(): help_line.text = default_help())
		control.focus_entered.connect(func(): help_line.text = explanation)
		control.focus_exited.connect(func(): help_line.text = default_help())
	parent.add_child(control)

func choose(index: int) -> void:
	if mounted:
		reserve = offer[index]
		energy += 2
		offer.clear()
		selected = -1
		message = "%s saklandı. Diğer parça 2 enerjiye dönüştü." % PARTS[reserve]
	else:
		selected = index
	refresh()

func mount(robot: int) -> void:
	if active or game_over or mounted or selected < 0 or units[robot].pos == RECRUIT_SLOT:
		return
	units[robot].part = offer[selected]
	offer.remove_at(selected)
	selected = -1
	mounted = true
	message = "%s, %s #%d robotuna takıldı." % [PARTS[units[robot].part], ROBOTS[units[robot].kind], robot + 1]
	refresh()

func valid_position(point: Vector2, moving: int) -> bool:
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
		drag_position = make_input_local(event).position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = make_input_local(event).position
		if event.pressed:
			for index in range(units.size() - 1, -1, -1):
				if index == recruit and not dice_ready():
					continue
				if point.distance_to(units[index].pos) <= 26:
					dragged_unit = index
					focused_unit = index
					drag_position = point
					get_viewport().set_input_as_handled()
					return
		elif dragged_unit >= 0:
			if valid_position(point, dragged_unit):
				var arriving: bool = units[dragged_unit].pos == RECRUIT_SLOT
				units[dragged_unit].pos = point
				if arriving:
					message = "Yeni robot yerleşti. Dizilimi ayarla veya dalgayı başlat."
			dragged_unit = -1
			get_viewport().set_input_as_handled()
			refresh()

func repair() -> void:
	energy -= 3
	reactor = mini(100, reactor + 16)
	refresh()

func start_wave() -> void:
	if active or game_over or not dice_ready() or units[recruit].pos == RECRUIT_SLOT:
		return
	active = true
	remaining = gate_plan.size()
	spawn_clock = 0.15
	attack_clock = 0.3
	shield = 12 + armor_link_shield()
	for unit in units:
		if unit.kind == 0 and unit.pos.distance_to(CORE) <= 155:
			shield += 5 + unit.rarity * 2 + (8 if unit.skilled else 0)
			shield += 22 if unit.part == 2 else (12 if unit.part == 4 else 0)
		if unit.kind == 2 and unit.pos.distance_to(CORE) <= 155:
			shield += 12 if unit.part == 0 else (4 if unit.part == 2 else 0)
	message = "Kuşatma Makinesi geliyor." if wave == 5 else "Robotlar reaktörü savunuyor."
	refresh()

func update_hud() -> void:
	hud.text = "DALGA %d / 5     ·     REAKTÖR %d%%     ·     ENERJİ %d     ·     SİPER %d" % [wave, reactor, energy, shield]
	if active:
		var enemies_left := remaining + hostiles.size()
		hud.text += "     ·     KALAN DÜŞMAN %d" % enemies_left
		if is_instance_valid(wave_progress):
			wave_progress.value = gate_plan.size() - enemies_left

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
	impact_flash = maxf(0.0, impact_flash - delta)
	if not active:
		return
	spawn_clock -= delta
	attack_clock -= delta
	if spawn_clock <= 0 and remaining > 0:
		spawn_enemy()
	for enemy in hostiles:
		var speed: float = enemy.get("speed", 105.0 + wave * 9)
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
			impact_flash = 0.24
			reactor = maxi(0, reactor - damage + absorbed)
			burst(enemy.pos)
			hostiles.remove_at(index)
	update_hud()
	if reactor == 0 or (remaining == 0 and hostiles.is_empty()):
		finish_wave()

func plan_wave() -> void:
	gate_plan.clear()
	var gates: Array[int] = [approach_order[(wave - 1) % 4], approach_order[wave % 4]]
	if wave >= 3:
		gates.append(approach_order[(wave + 1) % 4])
	if wave >= 5:
		gates.append(approach_order[(wave + 2) % 4])
	for index in 4 + wave * 2:
		gate_plan.append(gates[index % gates.size()])
	var labels: Array[String] = []
	for gate in gates:
		labels.append(GATE_NAMES[gate])
	approach_text = "Girişler · " + " / ".join(labels)

func spawn_enemy() -> void:
	var arrival := gate_plan.size() - remaining
	var gate := gate_plan[arrival]
	var origin: Vector2 = GATE_POINTS[gate]
	var boss := wave == 5 and remaining == 1
	var scout := not boss and wave >= 2 and arrival % 4 == 2
	var side_shift := randf_range(-33, 33)
	origin += Vector2(0, side_shift) if gate < 2 else Vector2(side_shift, 0)
	var health := 215 if boss else (19 + wave * 5 if scout else 25 + wave * 8)
	var speed := 72.0 if boss else (155.0 + wave * 9 if scout else 105.0 + wave * 9)
	hostiles.append({"pos": origin, "hp": health, "max_hp": health, "boss": boss, "scout": scout, "speed": speed})
	remaining -= 1
	spawn_clock = 0.48 if wave >= 4 else 0.7

func fire() -> void:
	for index in units.size():
		var unit := units[index]
		var target: Dictionary = {}
		var nearest := INF
		for enemy in hostiles:
			var core_distance: float = enemy.pos.distance_squared_to(CORE)
			if enemy.hp > 0 and core_distance < nearest and enemy.pos.distance_to(unit.pos) <= attack_range(unit):
				target = enemy
				nearest = core_distance
		if target.is_empty():
			continue
		var damage: int = [8, 12, 5][unit.kind] + unit.rarity * 2
		if unit.kind == 0:
			damage += 4 if unit.part == 1 else (5 if unit.part == 3 else 0)
		elif unit.kind == 1 and unit.part >= 0:
			damage += [7, 6, 3, 8, 5, 4][unit.part]
		target.hp -= damage + (2 if has_synergy(index) else 0)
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
				healing += 2 + unit.rarity + (4 if unit.skilled else 0)
				if unit.part >= 0:
					healing += [0, 4, 0, 3, 5, 6][unit.part]
			elif unit.kind == 0 and unit.part == 5:
				healing += 3
	reactor = mini(100, reactor + healing)
	wave += 1
	energy += 2
	shield = 0
	prepare()

func box(fill: Color, border: Color) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = fill
	result.border_color = border
	result.set_border_width_all(1)
	result.border_width_bottom = 3
	result.set_corner_radius_all(3)
	return result

func show_menu() -> void:
	menu_open = true
	dragged_unit = -1
	workbench.hide()
	menu = VBoxContainer.new()
	menu.position = Vector2(66, 418)
	menu.custom_minimum_size.x = 280
	menu.add_theme_constant_override("separation", 10)
	add_child(menu)
	button(menu, "▶   " + ("Devam et" if active or wave > 1 or mounted or class_die > 0 or rarity_die > 0 or units[recruit].pos != RECRUIT_SLOT else "Oyuna başla"), close_menu, false, true)
	button(menu, "Yeni koşu", new_run)
	button(menu, "Çıkış", get_tree().quit)

func close_menu() -> void:
	menu_open = false
	menu.queue_free()
	workbench.show()

func new_run() -> void:
	restart()
	close_menu()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if menu_open:
			close_menu()
		else:
			show_menu()
		get_viewport().set_input_as_handled()

func burst(position: Vector2) -> void:
	for index in 7:
		var angle := index * TAU / 7.0
		sparks.append({"pos": position, "speed": Vector2.from_angle(angle) * (36 + index * 8), "life": 0.27})

func title_at(at: Vector2, value: String, points: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, points, color)

func sprite_at(index: int, at: Vector2, scale_factor: int) -> void:
	var tex := sprites[index]
	var extent := tex.get_size() * scale_factor
	draw_rect(Rect2(at.x - extent.x * 0.42, at.y + extent.y * 0.4, extent.x * 0.84, 5), Color("#090f1c"))
	draw_texture_rect(tex, Rect2((at - extent / 2).round(), extent), false)

func skyline() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0b1222"))
	for index in 100:
		var point := Vector2((index * 179 + 29) % 1040, (index * 83 + 23) % 720)
		var glow := 0.32 + sin(clock * 1.4 + index) * 0.16
		draw_rect(Rect2(point, Vector2(2, 2)), Color(0.48, 0.7, 0.83, glow))

func arena_sprite_at(index: int, center: Vector2, max_side: float) -> void:
	var texture := arena_sprites[index]
	var extent := texture.get_size()
	extent *= max_side / maxf(extent.x, extent.y)
	draw_set_transform(center)
	draw_circle(Vector2(0, extent.y * 0.36), max_side * 0.30, Color("#101924"))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(texture, Rect2((center - extent / 2).round(), extent), false)

func _draw() -> void:
	if sprites.size() < 3 or arena_sprites.size() < 6:
		return
	skyline()
	if menu_open:
		draw_menu_scene()
		return
	draw_rect(Rect2(28, 27, 984, 65), Color("#142039"))
	draw_rect(Rect2(28, 27, 5, 65), MINT)
	title_at(Vector2(48, 68), "HURDA HATTI", 34, Color("#edf6ff"))
	title_at(Vector2(319, 65), approach_text, 16, ORANGE)
	title_at(Vector2(715, 65), "ESC", 15, MINT)
	draw_rect(ARENA, Color("#152432"))
	for y in range(117, int(ARENA.end.y) - 8, 43):
		for x in range(42, 1000, 89):
			var tile := Rect2(x, y, 85, 39).intersection(ARENA.grow(-8))
			draw_rect(tile, Color("#203343") if (x + y) % 3 == 0 else Color("#1d2f3f"))
			draw_rect(Rect2(tile.position + Vector2(5, 5), Vector2(2, 2)), Color("#3d5668"))
	draw_rect(ARENA, Color("#506879"), false, 3)
	draw_rect(ARENA.grow(-8), Color("#253f52"), false, 2)
	for x in [ARENA.position.x + 18, ARENA.end.x - 43]:
		for y in [ARENA.position.y + 16, ARENA.end.y - 22]:
			for stripe in 3:
				draw_rect(Rect2(x + stripe * 9, y, 5, 6), Color("#a97743"))
	for center in PLATFORMS:
		draw_circle(center, PLATFORM_RADIUS, Color("#203f53"))
		draw_arc(center, PLATFORM_RADIUS, 0, TAU, 36, Color("#599ac0"), 2, true)
		draw_circle(center, PLATFORM_RADIUS - 8, Color("#35566b"), false, 1)
		title_at(center + Vector2(-34, 5), "◎ MENZİL", 13, Color("#97d8ff"))
	for gate in GATE_POINTS.size():
		var point: Vector2 = GATE_POINTS[gate]
		var direction := point.direction_to(CORE)
		var side := direction.orthogonal()
		var open := gate_plan.has(gate)
		var tint := ORANGE if open else Color("#496071")
		draw_line(point - side * 31, point + side * 31, Color("#101925"), 15)
		draw_line(point - side * 29, point + side * 29, tint, 3)
		if open:
			if not active and not game_over:
				draw_dashed_line(point + direction * 28, CORE - direction * 64, Color(ORANGE, 0.24), 1, 7)
			for offset in [-16, 0, 16]:
				var marker: Vector2 = point + side * offset + direction * 12
				draw_polyline(PackedVector2Array([marker - direction * 5 - side * 4, marker, marker - direction * 5 + side * 4]), tint, 2)
	draw_circle(CORE, 55, Color("#132638"))
	draw_arc(CORE, 54, 0, TAU, 48, Color("#426778"), 2, true)
	draw_arc(CORE, 49, clock * 0.5, clock * 0.5 + TAU * 0.29, 24, MINT, 2, true)
	arena_sprite_at(5, CORE, 52)
	var health_bar := Rect2(CORE + Vector2(-34, 34), Vector2(68, 6))
	draw_rect(health_bar, Color("#0b1421"))
	draw_rect(Rect2(health_bar.position, Vector2(68.0 * reactor / 100.0, 6)), MINT if reactor > 30 else ORANGE)
	if impact_flash > 0:
		draw_arc(CORE, 57 + (0.24 - impact_flash) * 80, 0, TAU, 48, Color(ORANGE, impact_flash / 0.24), 3, true)
	title_at(CORE + Vector2(-28, 55), "REAKTÖR", 12, MINT)
	if not active and not game_over and dice_ready() and units[recruit].pos == RECRUIT_SLOT:
		title_at(Vector2(782, 65), "Yeni robot   →", 17, MINT)
	if not active and not game_over and dragged_unit < 0 and focused_unit >= 0:
		var focus := units[focused_unit]
		if focus.pos != RECRUIT_SLOT:
			draw_circle(focus.pos, attack_range(focus), Color(MINT, 0.16), false, 1)
	if dragged_unit >= 0:
		var preview: Color = MINT if valid_position(drag_position, dragged_unit) else ORANGE
		draw_circle(drag_position, range_at(units[dragged_unit], drag_position), Color(preview, 0.16), false, 2)
		draw_circle(drag_position, 24, preview, false, 2)
	if not active and not game_over:
		for first in units.size():
			for second in range(first + 1, units.size()):
				var left := units[first]
				var right := units[second]
				if dragged_unit == first:
					left = {"kind": left.kind, "pos": drag_position}
				elif dragged_unit == second:
					right = {"kind": right.kind, "pos": drag_position}
				if dragged_unit >= 0 and (dragged_unit == first or dragged_unit == second) and not valid_position(drag_position, dragged_unit):
					continue
				var link := link_type(left, right)
				if link != Link.NONE:
					var color := ARMOR_LINK_COLOR if link == Link.ARMOR else MINT
					draw_line(left.pos, right.pos, Color(color, 0.7), 3 if link == Link.ARMOR else 2)
					var midpoint: Vector2 = (left.pos + right.pos) / 2
					draw_circle(midpoint, 9, INK)
					title_at(midpoint + Vector2(-6, 5), "◆" if link == Link.ARMOR else "✦", 14, color)
	for index in units.size():
		if index == recruit and not dice_ready():
			continue
		var unit := units[index]
		var center: Vector2 = drag_position if index == dragged_unit else unit.pos
		var color: Color = RARITY_COLORS[unit.rarity]
		if index != dragged_unit and not active and not game_over and index == focused_unit:
			draw_circle(center, 23, color, false, 2)
		arena_sprite_at(unit.kind, center, 39)
		if unit.pos != RECRUIT_SLOT or index == dragged_unit:
			var caption: String = "%s #%d" % [ROBOTS[unit.kind], index + 1]
			var label_width := ThemeDB.fallback_font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			title_at(center + Vector2(-label_width / 2, 27), caption, 12, color)
			if unit.skilled:
				draw_rect(Rect2(center + Vector2(17, -21), Vector2(5, 5)), MINT)
	for enemy in hostiles:
		var center: Vector2 = enemy.pos.round()
		var bar_y := -33.0 if enemy.boss else -24.0
		bar_y = maxf(bar_y, ARENA.position.y + 5 - center.y)
		arena_sprite_at(4 if enemy.boss else 3, center, 58 if enemy.boss else (24 if enemy.get("scout", false) else 33))
		draw_rect(Rect2(center.x - 17, center.y + bar_y, 34, 4), Color("#151524"))
		draw_rect(Rect2(center.x - 17, center.y + bar_y, 34.0 * enemy.hp / enemy.max_hp, 4), ORANGE)
	for shot in shots:
		draw_line(shot.from, shot.to, Color(1, 0.64, 0.35, shot.life * 6), 2)
	for spark in sparks:
		var pixel: Vector2 = spark.pos
		draw_rect(Rect2(pixel.round(), Vector2(4, 4)), Color(1, 0.63, 0.4, spark.life / 0.27))

func draw_menu_scene() -> void:
	draw_rect(Rect2(28, 28, 984, 660), Color("#15243b"), false, 2)
	draw_rect(Rect2(42, 42, 956, 132), Color("#142137"))
	for layer in 4:
		draw_rect(Rect2(42, 635 - layer * 28, 956, 26), Color("#263b55").darkened(layer * 0.12))
	for segment in 19:
		draw_rect(Rect2(54 + segment * 49, 653, 30, 4), Color("#576b7b"))
	for panel in 8:
		draw_rect(Rect2(564 + panel * 46, 224, 35, 151), Color("#192841"))
		draw_rect(Rect2(572 + panel * 46, 237, 4, 97), Color("#253853"))
	draw_circle(Vector2(742, 413), 139, Color("#1e3852"))
	draw_circle(Vector2(742, 413), 117, Color("#2b566a"), false, 2)
	sprite_at(0, Vector2(725, 431 + roundf(sin(clock * 2) * 5)), 17)
	sprite_at(1, Vector2(883, 504 + roundf(sin(clock * 2.5) * 4)), 9)
	sprite_at(2, Vector2(572, 520 + roundf(sin(clock * 3) * 4)), 8)
	title_at(Vector2(66, 126), "İSTASYON SAVUNMASI", 18, MINT)
	title_at(Vector2(61, 247), "HURDA", 84, Color("#e7f5fc"))
	title_at(Vector2(61, 332), "HATTI", 84, ORANGE)
	title_at(Vector2(67, 376), "Robotlarını donat. Reaktörü savun.", 20, Color("#b6c9dc"))



