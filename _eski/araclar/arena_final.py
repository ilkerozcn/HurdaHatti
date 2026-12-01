from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8")
s=s.replace('message = "Sağ üstteki yeni robotu arenaya sürükle. Hazırlıkta tüm robotları taşıyabilirsin."','message = "Sağ üstteki yeni robotu arenaya sürükle. Hazırlıkta tüm robotları taşıyabilirsin."')
s=s.replace('units[dragged_unit].pos = point\n\t\t\tdragged_unit', '''var arriving: bool = units[dragged_unit].pos == RECRUIT_SLOT
				units[dragged_unit].pos = point
				if arriving:
					message = "Yeni robot yerleşti. Dizilimi ayarla veya dalgayı başlat."
			dragged_unit''')
s=s.replace('if not active and not game_over and index == focused_unit:', 'if index != dragged_unit and not active and not game_over and index == focused_unit:')
p.write_text(s, encoding="utf-8")
p=Path(".godot/arena_smoke.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace("game._input(event)", "game.get_viewport().push_input(event)")
s=s.replace("game.close_menu()\n\tvar wins", '''game.close_menu()
	await process_frame
	await process_frame
	ok = check(game.workbench.get_rect().end.y <= 720, "Preparation panel within viewport") and ok
	var wins''')
s=s.replace('game.reactor = 0\n\tgame.finish_wave()', '''game.units[game.recruit].pos = game.CORE + Vector2(145, 0)
	game.start_wave()
	game.reactor = 1
	game.shield = 0
	game.hostiles.append({"pos": game.CORE, "hp": 70, "max_hp": 70, "boss": false})
	game._process(1.0 / 60.0)''')
p.write_text(s, encoding="utf-8")
