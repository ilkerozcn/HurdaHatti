extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func mouse_at(game: Control, point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = pressed
	game.get_viewport().push_input(event, true)

func check(condition: bool, detail: String) -> bool:
	if not condition:
		printerr(detail)
	return condition

func run() -> void:
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var ok := check(game.menu_open and not game.workbench.visible, "Menu initial state")
	game.close_menu()
	await process_frame
	await process_frame
	print(game.workbench.get_rect(), game.workbench.get_combined_minimum_size())
	ok = check(game.workbench.get_rect().end.y <= 720, "Preparation panel within viewport") and ok
	var die_button: Button = game.ui.get_child(1).get_child(0).get_child(0).get_child(2).get_child(0)
	die_button.mouse_entered.emit()
	ok = check(game.help_line.text.contains("d20 at"), "Hover description") and ok
	die_button.mouse_exited.emit()
	ok = check(game.help_line.text == game.default_help(), "Hover reset") and ok
	var die_point := die_button.get_global_rect().get_center()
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
	game.restart()
	game.roll_die(true)
	game.roll_die(false)
	game.units[game.recruit].kind = 0
	game.units[game.recruit].rarity = 0
	game.units[game.recruit].pos = game.CORE + Vector2(-88, 60)
	game.refresh()
	ok = check(game.armor_link_shield() == 8, "Two Armored grant 8 shield") and ok
	game.units[1].kind = 0
	game.units[1].pos = game.CORE + Vector2(-88, -60)
	ok = check(game.armor_link_shield() == 12, "Three Armored grant 12 shield without duplicating the central unit") and ok
	game.units[1].pos = game.CORE + Vector2(320, 0)
	ok = check(game.armor_link_shield() == 8, "Distant Armored excluded") and ok
	game.choose(0)
	await process_frame
	await process_frame
	print(game.workbench.get_rect(), game.workbench.get_combined_minimum_size())
	ok = check(game.workbench.get_rect().end.y <= 720 and game.workbench.get_rect().end.x <= 1040, "Cards fit with selected part") and ok
	game.start_wave()
	ok = check(game.shield == 30, "Armor link shield applied at wave start") and ok
	var first_gate: int = game.gate_plan[0]
	game.spawn_enemy()
	var spawned_at: Vector2 = game.hostiles[0].pos
	ok = check(spawned_at.distance_to(game.GATE_POINTS[first_gate]) <= 33.1, "Forecast matches spawn gate") and ok
	game.restart()
	var gunner: Dictionary = game.units[1]
	var plain_range: float = game.attack_range(gunner)
	gunner.pos = game.PLATFORMS[0]
	ok = check(game.attack_range(gunner) == plain_range + 45, "Platform adds firing range") and ok
	game.energy = 1
	game.choose(0)
	var mounted_part: int = game.offer[0]
	game.mount(1)
	ok = check(game.units[1].part == mounted_part and game.energy == 1 and game.offer.size() == 2, "Module consumes offer, not energy") and ok
	game.choose(0)
	ok = check(game.energy == 3 and game.reserve >= 0, "Salvage awards energy") and ok
	var wins := 0
	for run_seed in range(20):
		seed(run_seed)
		game.restart()
		for current_wave in range(1, 6):
			ok = check(game.wave == current_wave and not game.rerolled and game.units.size() == 3 + current_wave, "Wave preparation") and ok
			ok = check(game.class_die == 0 and game.rarity_die == 0, "Dice reset each wave") and ok
			game.roll_die(current_wave % 2 == 1)
			game.roll_die(current_wave % 2 == 0)
			ok = check(game.class_die in range(1, 21) and game.rarity_die in range(1, 21), "d20 bounds") and ok
			var start: Vector2 = game.units[game.recruit].pos
			var first: int = game.rarity_die if current_wave % 2 == 1 else game.class_die
			game.roll_die(current_wave % 2 == 1)
			ok = check(game.rerolled and first == (game.rarity_die if current_wave % 2 == 1 else game.class_die), "One die only") and ok
			var class_after: int = game.class_die
			var rarity_after: int = game.rarity_die
			game.roll_die(current_wave % 2 == 0)
			ok = check(game.class_die == class_after and game.rarity_die == rarity_after, "Second reroll blocked") and ok
			game.start_wave()
			ok = check(not game.active, "Unplaced recruit blocks combat") and ok
			mouse_at(game, start, true)
			mouse_at(game, game.CORE, false)
			ok = check(game.units[game.recruit].pos == start, "Core placement blocked") and ok
			mouse_at(game, start, true)
			mouse_at(game, game.units[0].pos, false)
			ok = check(game.units[game.recruit].pos == start, "Overlap blocked") and ok
			var placement: Vector2 = game.CORE + Vector2.from_angle(0.12 + (current_wave - 1) * TAU / 5) * 145
			mouse_at(game, start, true)
			mouse_at(game, placement, false)
			ok = check(game.units[game.recruit].pos == placement, "Valid placement on wave %d" % current_wave) and ok
			if run_seed == 0 and current_wave == 1:
				var prior: Vector2 = game.units[0].pos
				mouse_at(game, prior, true)
				mouse_at(game, prior + Vector2(-12, 0), false)
				ok = check(game.units[0].pos == prior + Vector2(-12, 0), "Existing unit movable") and ok
				game.choose(0)
				game.mount(0)
				game.choose(0)
				ok = check(game.energy == 2 and game.reserve >= 0, "Part and salvage") and ok
			game.start_wave()
			var boss_seen := false
			for tick in 1500:
				if not game.active:
					break
				game._process(1.0 / 60.0)
				for enemy in game.hostiles:
					boss_seen = boss_seen or enemy.boss
			ok = check(not game.active, "Wave finished") and ok
			if current_wave == 5:
				ok = check(boss_seen and game.game_over, "Boss and five-wave ending") and ok
			if game.game_over:
				wins += int(game.reactor > 0)
				break
	ok = check(wins == 20, "Wins: %d / 20" % wins) and ok
	game.restart()
	game.roll_die(true)
	game.roll_die(false)
	game.units[game.recruit].pos = game.CORE + Vector2(145, 0)
	game.start_wave()
	game.reactor = 1
	game.shield = 0
	game.hostiles.append({"pos": game.CORE, "hp": 70, "max_hp": 70, "boss": false})
	game._process(1.0 / 60.0)
	ok = check(game.game_over and game.message.begins_with("Reaktör düştü"), "Defeat ending") and ok
	game.restart()
	game.show_menu()
	await process_frame
	game.close_menu()
	await process_frame
	print("Arena smoke test: ", "PASS" if ok else "FAIL", " — wins ", wins, "/20")
	quit(0 if ok else 1)




