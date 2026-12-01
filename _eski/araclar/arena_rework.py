from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('const RECRUIT_SLOT', '''const GATE_POINTS := [Vector2(56, 274), Vector2(984, 274), Vector2(520, 123), Vector2(520, 425)]
const GATE_NAMES := ["Batı", "Doğu", "Kuzey", "Güney"]
const PLATFORMS := [Vector2(293, 274), Vector2(747, 274)]
const PLATFORM_RADIUS := 41.0
const PLATFORM_RANGE := 45
const RECRUIT_SLOT''')
s=s.replace('var remaining := 0', '''var remaining := 0
var gate_plan: Array[int] = []
var approach_order: Array[int] = [0, 1, 2, 3]
var approach_text := ""
var impact_flash := 0.0''')
s=s.replace('shots.clear()\n\treserve', 'shots.clear()\n\timpact_flash = 0.0\n\tapproach_order.shuffle()\n\treserve')
s=s.replace('func prepare() -> void:\n', 'func prepare() -> void:\n\tplan_wave()\n')
a=s.index('\tvar parts := prep_card')
b=s.index('\n\tvar robot := prep_card',a)
s=s[:a]+'''	var parts := prep_card(cards, "Modül tezgâhı")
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
		var install := "Tak · " + PARTS[offer[selected]] if unit.part < 0 else "%s → %s" % [PARTS[unit.part], PARTS[offer[selected]]]
		button(parts, install, mount.bind(focused_unit), unit.pos == RECRUIT_SLOT, true,
			"Önce robotu arenaya yerleştir." if unit.pos == RECRUIT_SLOT else "Enerji harcamaz. Robotun tek modül yuvası var.")
	elif not mounted:
		label_in(parts, "Etkisini görmek için bir modül seç.")
'''+s[b:]
s=s.replace('label_in(robot, "Takılı parça · " + (PARTS[unit.part] if unit.part >= 0 else "Yok"))', '''var installed: String = "%s · %s" % [PARTS[unit.part], EFFECTS[unit.part][kind]] if unit.part >= 0 else "Modül yuvası boş"
	label_in(robot, installed)''')
s=s.replace('label_in(robot, " · ".join(bonus) if not bonus.is_empty() else "Sinerji bağı yok")','''if on_platform(unit.pos):
		bonus.append("◎ +45 menzil")
	label_in(robot, " · ".join(bonus) if not bonus.is_empty() else "Aktif konum bonusu yok")''')
s=s.replace('return "✦ Farklı sınıflar: robot başına +2 hasar.   ◆ İki yakın Zırhlı: toplam +8 siper. Bonuslar robot başına bir kez."', 'return "Turuncu oklar düşman girişlerini gösterir.   ◎ Mavi platform +45 atış menzili verir."')
s=s.replace('return RANGES[unit.kind] + (45 if unit.kind == 1 and unit.skilled else 0)', '''return range_at(unit, unit.pos)

func range_at(unit: Dictionary, point: Vector2) -> float:
	return RANGES[unit.kind] + (45 if unit.kind == 1 and unit.skilled else 0) + (PLATFORM_RANGE if on_platform(point) else 0)

func on_platform(point: Vector2) -> bool:
	for center in PLATFORMS:
		if point.distance_to(center) <= PLATFORM_RADIUS:
			return true
	return false''')
s=s.replace('func mount(robot: int) -> void:\n\tunits', '''func mount(robot: int) -> void:
	if active or game_over or mounted or selected < 0 or units[robot].pos == RECRUIT_SLOT:
		return
	units''')
s=s.replace('remaining = 4 + wave * 2','remaining = gate_plan.size()')
s=s.replace('message = "Reaktörü savunuyorsun. Son dalgada Kuşatma Makinesi geliyor."', 'message = "Kuşatma Makinesi geliyor." if wave == 5 else "Robotlar reaktörü savunuyor."')
s=s.replace('hud.text = "DALGA %d / 5     ·     REAKTÖR %d%%     ·     ENERJİ %d     ·     SİPER %d" % [wave, reactor, energy, shield]', '''hud.text = "DALGA %d / 5     ·     REAKTÖR %d%%     ·     ENERJİ %d     ·     SİPER %d" % [wave, reactor, energy, shield]
	if active:
		hud.text += "     ·     KALAN DÜŞMAN %d" % (remaining + hostiles.size())''')
s=s.replace('\tif not active:\n\t\treturn\n\tspawn_clock', '\timpact_flash = maxf(0.0, impact_flash - delta)\n\tif not active:\n\t\treturn\n\tspawn_clock')
s=s.replace('var speed := 72.0 if enemy.boss else 105.0 + wave * 9', 'var speed: float = enemy.get("speed", 105.0 + wave * 9)')
s=s.replace('shield -= absorbed\n', 'shield -= absorbed\n\t\t\timpact_flash = 0.24\n')
a=s.index('func spawn_enemy()')
b=s.index('func fire()',a)
s=s[:a]+'''func plan_wave() -> void:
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

'''+s[b:]
s=s.replace('title_at(Vector2(551, 65), "ESC   Ana menü", 17, MINT)', '''title_at(Vector2(319, 65), approach_text, 16, ORANGE)
	title_at(Vector2(715, 65), "ESC", 15, MINT)''')
a=s.index('\tdraw_circle(CORE, 55,')
s=s[:a]+'''	for center in PLATFORMS:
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
			for offset in [-16, 0, 16]:
				var marker: Vector2 = point + side * offset + direction * 12
				draw_polyline(PackedVector2Array([marker - direction * 5 - side * 4, marker, marker - direction * 5 + side * 4]), tint, 2)
'''+s[a:]
s=s.replace('title_at(CORE + Vector2(-28, 43), "REAKTÖR", 12, MINT)', '''var health_bar := Rect2(CORE + Vector2(-34, 34), Vector2(68, 6))
	draw_rect(health_bar, Color("#0b1421"))
	draw_rect(Rect2(health_bar.position, Vector2(68.0 * reactor / 100.0, 6)), MINT if reactor > 30 else ORANGE)
	if impact_flash > 0:
		draw_arc(CORE, 57 + (0.24 - impact_flash) * 80, 0, TAU, 48, Color(ORANGE, impact_flash / 0.24), 3, true)
	title_at(CORE + Vector2(-28, 55), "REAKTÖR", 12, MINT)''')
s=s.replace('draw_circle(drag_position, attack_range(units[dragged_unit.kind])', 'draw_circle(drag_position, range_at(units[dragged_unit], drag_position)')
s=s.replace('draw_circle(drag_position, attack_range(units[dragged_unit])', 'draw_circle(drag_position, range_at(units[dragged_unit], drag_position)')
s=s.replace('var bar_y := -33 if enemy.boss else -24','var bar_y := -33.0 if enemy.boss else -24.0\n\t\tbar_y = maxf(bar_y, ARENA.position.y + 5 - center.y)')
s=s.replace('58 if enemy.boss else 33)', '58 if enemy.boss else (24 if enemy.get("scout", false) else 33))')
p.write_text(s,encoding="utf-8")
