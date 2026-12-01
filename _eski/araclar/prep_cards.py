from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('const SYNERGY_DISTANCE := 116.0','''const SYNERGY_DISTANCE := 116.0
const ARMOR_LINK_SHIELD := 4
const ARMOR_LINK_COLOR := Color("#ffce73")
enum Link { NONE, SUPPORT, ARMOR }''')
s=s.replace('Temas hasarı','Atış hasarı').replace('Üs onarımı','Reaktör onarımı')
s=s.replace('selected = 0\n\tmounted = false','selected = -1\n\tmounted = false')
a=s.index('\tvar dice := row()')
b=s.index('func learn_skill(',a)
s=s[:a]+'''	help_line = Label.new()
	help_line.add_theme_color_override("font_color", Color("#a9bdd4"))
	help_line.add_theme_font_size_override("font_size", 14)
	help_line.text = default_help()

	var cards := row()
	var arrival := units[recruit]
	var dice := prep_card(cards, "Gelen robot")
	label_in(dice, "%s · %s" % [ROBOTS[arrival.kind], RARITIES[arrival.rarity]], RARITY_COLORS[arrival.rarity])
	button(dice, "↻ Sınıf zarı · %d" % class_die, reroll.bind(true), rerolled, false,
		"Sınıf zarını yeniden at. Nadirlik aynı kalır.")
	button(dice, "↻ Nadirlik zarı · %d" % rarity_die, reroll.bind(false), rerolled, false,
		"Nadirlik zarını yeniden at. Sınıf aynı kalır.")
	label_in(dice, "Tekrar hakkı kullanıldı" if rerolled else "İki zardan birini tekrar atabilirsin.")

	var unit := units[focused_unit]
	var kind: int = unit.kind
	var parts := prep_card(cards, "Parça tezgâhı")
	label_in(parts, "Gelecek dalga için bir parça sakla." if mounted else "Parça seç, arenadaki robota tıkla.")
	var choices := HBoxContainer.new()
	parts.add_child(choices)
	for index in offer.size():
		var part: int = offer[index]
		var detail: String = "%s: %s" % [ROBOTS[kind], EFFECTS[part][kind]]
		if mounted:
			detail = "Bu parçayı sakla. Diğer parça 2 enerjiye dönüşür."
		button(choices, PARTS[part], choose.bind(index), false, index == selected, detail)
	if reserve >= 0:
		label_in(parts, "Saklanan parça · " + PARTS[reserve], MINT)
	elif selected >= 0:
		label_in(parts, EFFECTS[offer[selected]][kind])
		button(parts, "%s → %s robotuna tak" % [PARTS[offer[selected]], ROBOTS[kind]], mount.bind(focused_unit), false, true,
			"Seçili parçayı robota takar. Doluysa önceki modülün yerini alır.")
	elif mounted:
		label_in(parts, "Diğer parça sana 2 enerji verir.")

	var robot := prep_card(cards, "Seçili robot")
	label_in(robot, "%s #%d · %s" % [ROBOTS[kind], focused_unit + 1, RARITIES[unit.rarity]], RARITY_COLORS[unit.rarity])
	label_in(robot, "Takılı parça · " + (PARTS[unit.part] if unit.part >= 0 else "Boş"))
	var skill_title: String = "Beceri açık · " + SKILLS[kind] if unit.skilled else "%s · 3 enerji" % SKILLS[kind]
	button(robot, skill_title, learn_skill.bind(focused_unit), unit.skilled or energy < SKILL_COST or unit.pos == RECRUIT_SLOT, false,
		SKILL_HELP[kind] + " Beceri koşu boyunca kalır.")
	var bonus: Array[String] = []
	if has_synergy(focused_unit):
		bonus.append("✦ +2 hasar")
	if has_link(focused_unit, Link.ARMOR):
		bonus.append("◆ +%d siper" % ARMOR_LINK_SHIELD)
	label_in(robot, " · ".join(bonus) if not bonus.is_empty() else "Sinerji bağı yok")

	var actions := row()
	var support_count := 0
	for index in units.size():
		support_count += int(has_synergy(index))
	label_in(actions, "✦ Hasar bağı · %d robot" % support_count, MINT)
	label_in(actions, "◆ Zırhlı bağı · +%d siper" % armor_link_shield(), ARMOR_LINK_COLOR)
	button(actions, "Reaktörü onar · 3 enerji", repair, energy < 3 or reactor >= 100, false,
		"Reaktörün canını en fazla 16 puan yeniler.")
	button(actions, "Dalgayı başlat  →", start_wave, arrival.pos == RECRUIT_SLOT, true,
		"Önce yeni robotu arenaya sürükle." if arrival.pos == RECRUIT_SLOT else "Robotlar otomatik savaşır. Konumları dalga boyunca kilitlenir.")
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
	return "✦ Farklı sınıflar: robot başına +2 hasar.   ◆ İki yakın Zırhlı: toplam +8 siper. Bonuslar robot başına bir kez."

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

'''+s[b:]
s=s.replace('34 if parent != menu else 38','28 if parent != menu else 38').replace('("font_size", 16)\n\tcontrol.disabled','("font_size", 14 if parent != menu else 16)\n\tcontrol.disabled')
s=s.replace('shield = 12\n', 'shield = 12 + armor_link_shield()\n')
s=s.replace('''				if linked_units(left, right):
					draw_line(left.pos, right.pos, Color(MINT, 0.55), 2)''','''				var link := link_type(left, right)
				if link != Link.NONE:
					var color := ARMOR_LINK_COLOR if link == Link.ARMOR else MINT
					draw_line(left.pos, right.pos, Color(color, 0.7), 3 if link == Link.ARMOR else 2)
					var midpoint: Vector2 = (left.pos + right.pos) / 2
					draw_circle(midpoint, 9, INK)
					title_at(midpoint + Vector2(-6, 5), "◆" if link == Link.ARMOR else "✦", 14, color)''')
s=s.replace('PARTS[unit.part] if unit.part >= 0 else ROBOTS[unit.kind]', '"%s #%d" % [ROBOTS[unit.kind], index + 1]')
s=s.replace('message = "Saklayacağın parçayı seç. Diğeri hurdaya ayrılacak."', 'message = "%s, %s #%d robotuna takıldı." % [PARTS[units[robot].part], ROBOTS[units[robot].kind], robot + 1]')
p.write_text(s,encoding="utf-8")
