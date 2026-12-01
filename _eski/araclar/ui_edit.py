from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8")
a=s.index('const RANGES')
b=s.index('\n',a)
s=s[:b]+'''
const SYNERGY_DISTANCE := 116.0
const SKILLS := ["Kalkan Takviyesi", "Uzun Namlu", "Yedek Hücre"]
const SKILL_COST := 3
const SKILL_HELP := [
	"Reaktöre 155 px mesafe içindeyken dalga başında +8 siper.",
	"Atış menzili +45 px.",
	"Reaktöre 155 px mesafe içindeyken dalga sonunda +4 onarım."
]'''+s[b:]
s=s.replace('var hud: Label','var hud: Label\nvar help_line: Label')
s=s.replace('Vector2(28, 481)', 'Vector2(28, 476)').replace('Vector2(984, 224)', 'Vector2(984, 233)')
s=s.replace('"part": -1,','"part": -1, "skilled": false,')
a=s.index('\tvar dice := row()')
b=s.index('\nfunc update_recruit()',a)
s=s[:a]+'''	var dice := row()
	var arrival := units[recruit]
	row_label(dice, "Yeni robot")
	button(dice, "Sınıf  %d · %s" % [class_die, ROBOTS[arrival.kind]], reroll.bind(true), rerolled, false,
		"Sınıf zarını yeniden at. Nadirlik aynı kalır.")
	button(dice, "Nadirlik  %d · %s" % [rarity_die, RARITIES[arrival.rarity]], reroll.bind(false), rerolled, false,
		"Nadirlik zarını yeniden at. Sınıf aynı kalır. Nadirlik hasarı ve sınıf bonuslarını etkiler.")
	row_label(dice, "Tekrar hakkı  %d/1" % int(not rerolled), 124)
	var belt := row()
	row_label(belt, "Parçalar")
	for index in offer.size():
		var part: int = offer[index]
		var caption: String = PARTS[part]
		var explanation := "Parçayı seç, sonra hedef robota tak."
		if mounted:
			caption = "Sakla · " + caption
			explanation = "Bu parça sonraki dalgaya kalır. Diğer parça 2 enerji verir."
		button(belt, caption, choose.bind(index), false, index == selected, explanation)
	if focused_unit >= 0:
		var unit := units[focused_unit]
		var kind: int = unit.kind
		if selected >= 0:
			button(belt, "%s robotuna tak" % ROBOTS[kind], mount.bind(focused_unit), false, false,
				"%s · Mevcut modülün yerini alır." % EFFECTS[offer[selected]][kind])
		var upgrades := row()
		row_label(upgrades, ROBOTS[kind])
		var linked := unit.pos != RECRUIT_SLOT and has_synergy(focused_unit)
		row_label(upgrades, "Sinerji  +2 hasar" if linked else "Sinerji  —", 138)
		var skill_title: String = SKILLS[kind] + (" · Açık" if unit.skilled else " · 3 enerji")
		button(upgrades, skill_title, learn_skill.bind(focused_unit), unit.skilled or energy < SKILL_COST or unit.pos == RECRUIT_SLOT, false,
			SKILL_HELP[kind] + " Beceri koşu boyunca kalır.")
		button(upgrades, "Reaktörü onar · 3 enerji", repair, energy < 3 or reactor >= 100, false,
			"Reaktörün canını en fazla 16 puan yeniler.")
		button(upgrades, "Dalgayı başlat  →", start_wave, arrival.pos == RECRUIT_SLOT, true,
			"Robotlar otomatik savaşır. Dalga sırasında konumları kilitlenir.")
	help_line = Label.new()
	help_line.add_theme_color_override("font_color", Color("#a9bdd4"))
	help_line.add_theme_font_size_override("font_size", 14)
	help_line.text = default_help()
	ui.add_child(help_line)

func row_label(parent: Control, caption: String, width := 95) -> void:
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size.x = width
	label.add_theme_color_override("font_color", MINT)
	parent.add_child(label)

func default_help() -> String:
	return "Farklı sınıfları yan yana getir. Yeşil çizgi, iki robota da +2 atış hasarı verir."

func has_synergy(index: int) -> bool:
	for other in units:
		if linked_units(units[index], other):
			return true
	return false

func linked_units(first: Dictionary, second: Dictionary) -> bool:
	return first.kind != second.kind and first.pos != RECRUIT_SLOT and second.pos != RECRUIT_SLOT and first.pos.distance_to(second.pos) <= SYNERGY_DISTANCE

func learn_skill(index: int) -> void:
	var unit := units[index]
	if active or game_over or unit.skilled or unit.pos == RECRUIT_SLOT or energy < SKILL_COST:
		return
	energy -= SKILL_COST
	unit.skilled = true
	message = "%s, %s becerisini kazandı." % [ROBOTS[unit.kind], SKILLS[unit.kind]]
	refresh()

func attack_range(unit: Dictionary) -> float:
	return RANGES[unit.kind] + (45 if unit.kind == 1 and unit.skilled else 0)
'''+s[b:]
s=s.replace('accent := false) -> void:', 'accent := false, explanation := "") -> void:')
s=s.replace('control.pressed.connect(action)', '''control.pressed.connect(action)
	if not explanation.is_empty():
		control.tooltip_text = explanation
		control.mouse_entered.connect(func(): help_line.text = explanation)
		control.mouse_exited.connect(func(): help_line.text = default_help())
		control.focus_entered.connect(func(): help_line.text = explanation)
		control.focus_exited.connect(func(): help_line.text = default_help())''')
s=s.replace('shield += 5 + unit.rarity * 2','shield += 5 + unit.rarity * 2 + (8 if unit.skilled else 0)')
s=s.replace('func fire() -> void:\n\tfor unit in units:', 'func fire() -> void:\n\tfor index in units.size():\n\t\tvar unit := units[index]')
s=s.replace('<= RANGES[unit.kind]', '<= attack_range(unit)')
s=s.replace('target.hp -= damage', 'target.hp -= damage + (2 if has_synergy(index) else 0)')
s=s.replace('healing += 2 + unit.rarity','healing += 2 + unit.rarity + (4 if unit.skilled else 0)')
s=s.replace('wave += 1\n\tshield = 0','wave += 1\n\tenergy += 2\n\tshield = 0')
s=s.replace('RANGES[units[dragged_unit].kind]', 'attack_range(units[dragged_unit])')
a=s.index('\tfor index in units.size():\n\t\tvar unit := units[index]\n\t\tvar center:')
s=s[:a]+'''	if not active and not game_over:
		for first in units.size():
			for second in range(first + 1, units.size()):
				var left := units[first].duplicate()
				var right := units[second].duplicate()
				if dragged_unit == first:
					left.pos = drag_position
				elif dragged_unit == second:
					right.pos = drag_position
				if dragged_unit >= 0 and (dragged_unit == first or dragged_unit == second) and not valid_position(drag_position, dragged_unit):
					continue
				if linked_units(left, right):
					draw_line(left.pos, right.pos, Color(MINT, 0.55), 2)
'''+s[a:]
s=s.replace('title_at(center + Vector2(-label_width / 2, 27), caption, 12, color)','''title_at(center + Vector2(-label_width / 2, 27), caption, 12, color)
			if unit.skilled:
				draw_rect(Rect2(center + Vector2(17, -21), Vector2(5, 5)), MINT)''')
p.write_text(s,encoding="utf-8")
