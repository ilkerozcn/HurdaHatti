from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('"Sınıf  %d · %s" % [class_die, ROBOTS[arrival.kind]]', '"Sınıf  %d · %s%s" % [class_die, ROBOTS[arrival.kind], "" if rerolled else "  ↻"]')
s=s.replace('"Nadirlik  %d · %s" % [rarity_die, RARITIES[arrival.rarity]]', '"Nadirlik  %d · %s%s" % [rarity_die, RARITIES[arrival.rarity], "" if rerolled else "  ↻"]')
s=s.replace('return "Farklı sınıfları yan yana getir. Yeşil çizgi, iki robota da +2 atış hasarı verir."', 'return "Yeşil çizgi +2 atış hasarını gösterir. Bonus birikmez. Beceri için bir robotu seç."')
s=s.replace('Sınıf aynı kalır. Nadirlik hasarı ve sınıf bonuslarını etkiler.', 'Sınıf aynı kalır. Yüksek nadirlik daha güçlü robot demektir.')
s=s.replace('var left := units[first].duplicate()\n\t\t\t\tvar right := units[second].duplicate()', 'var left := units[first]\n\t\t\t\tvar right := units[second]')
s=s.replace('left.pos = drag_position','left = {"kind": left.kind, "pos": drag_position}').replace('right.pos = drag_position','right = {"kind": right.kind, "pos": drag_position}')
p.write_text(s,encoding="utf-8")
p=Path(".godot/arena_smoke.gd")
s=p.read_text(encoding="utf-8-sig")
where=s.index("\tvar wins")
s=s[:where]+'''	var die_button: Button = game.ui.get_child(1).get_child(1)
	die_button.mouse_entered.emit()
	ok = check(game.help_line.text.contains("yeniden at"), "Hover description") and ok
	die_button.mouse_exited.emit()
	ok = check(game.help_line.text == game.default_help(), "Hover reset") and ok
	game.units[0].pos = game.CORE + Vector2(100, 0)
	game.units[1].pos = game.CORE + Vector2(100, 60)
	game.units[2].pos = game.CORE + Vector2(-100, 0)
	ok = check(game.has_synergy(0) and game.has_synergy(1) and not game.has_synergy(2), "Nearby cross-class synergy") and ok
	game.learn_skill(1)
	ok = check(not game.units[1].skilled, "Skill requires energy") and ok
	game.energy = 9
	for index in range(3):
		game.learn_skill(index)
	ok = check(game.energy == 0 and game.attack_range(game.units[1]) == 250, "Class skill purchase and range") and ok
	game.energy = 3
	game.learn_skill(1)
	ok = check(game.energy == 3, "Skill cannot be purchased twice") and ok
	game.units[game.recruit].pos = game.CORE + Vector2(0, 140)
	game.start_wave()
	ok = check(game.shield >= 25, "Armor skill adds shield") and ok
	game.reactor = 70
	game.finish_wave()
	ok = check(game.reactor >= 81 and game.units[1].skilled, "Repair skill and skill persistence") and ok
'''+s[where:]
p.write_text(s,encoding="utf-8")
