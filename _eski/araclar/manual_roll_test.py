from pathlib import Path
p=Path(".godot/arena_smoke.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('contains("yeniden at")','contains("d20 at")')
a=s.index('\tgame.units[0].pos')
s=s[:a]+'''	var die_point := die_button.get_global_rect().get_center()
	mouse_at(game, die_point, true)
	mouse_at(game, die_point, false)
	ok = check(game.class_die in range(1, 21) and game.rarity_die == 0, "Class button rolls only class") and ok
	var rolled_class: int = game.class_die
	game.roll_die(true)
	ok = check(game.class_die == rolled_class and not game.rerolled, "Reroll waits for both dice") and ok
	mouse_at(game, game.RECRUIT_SLOT, true)
	mouse_at(game, game.CORE + Vector2(145, 0), false)
	game.start_wave()
	ok = check(game.units[game.recruit].pos == game.RECRUIT_SLOT and not game.active, "Recruit and wave wait for both dice") and ok
	await process_frame
	await process_frame
	var rarity_button: Button = game.ui.get_child(1).get_child(0).get_child(0).get_child(2).get_child(1)
	die_point = rarity_button.get_global_rect().get_center()
	mouse_at(game, die_point, true)
	mouse_at(game, die_point, false)
	ok = check(game.dice_ready() and game.class_die == rolled_class and game.focused_unit == game.recruit, "Second button reveals recruit") and ok
'''+s[a:]
s=s.replace('game.restart()\n\tgame.units[game.recruit]', 'game.restart()\n\tgame.roll_die(true)\n\tgame.roll_die(false)\n\tgame.units[game.recruit]')
s=s.replace('game.reroll(', 'game.roll_die(')
s=s.replace('\t\t\tok = check(game.class_die in range', '''			ok = check(game.class_die == 0 and game.rarity_die == 0, "Dice reset each wave") and ok
			game.roll_die(current_wave % 2 == 1)
			game.roll_die(current_wave % 2 == 0)
			ok = check(game.class_die in range''')
p.write_text(s,encoding="utf-8")
