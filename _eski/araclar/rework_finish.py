from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('var help_line: Label','var help_line: Label\nvar wave_progress: ProgressBar')
s=s.replace('func refresh() -> void:\n', 'func refresh() -> void:\n\twave_progress = null\n')
s=s.replace('if active:\n\t\treturn\n\thelp_line', '''if active:
		label_in(ui, approach_text, ORANGE)
		wave_progress = ProgressBar.new()
		wave_progress.show_percentage = false
		wave_progress.max_value = gate_plan.size()
		wave_progress.custom_minimum_size.y = 12
		wave_progress.add_theme_stylebox_override("background", box(Color("#0c1728"), Color("#314763")))
		wave_progress.add_theme_stylebox_override("fill", box(Color("#307e76"), MINT))
		ui.add_child(wave_progress)
		label_in(ui, "Etkisiz hale getirilen düşmanlar   ·   Esc ile duraklat")
		return
	help_line''')
s=s.replace('label_in(ui, "Etkisiz hale getirilen düşmanlar   ·   Esc ile duraklat")','label_in(ui, "Dalga ilerlemesi   ·   Esc ile duraklat")')
s=s.replace('if active:\n\t\thud.text += "     ·     KALAN DÜŞMAN %d" % (remaining + hostiles.size())', '''if active:
		var enemies_left := remaining + hostiles.size()
		hud.text += "     ·     KALAN DÜŞMAN %d" % enemies_left
		if is_instance_valid(wave_progress):
			wave_progress.value = gate_plan.size() - enemies_left''')
s=s.replace('if open:\n\t\t\tfor offset', '''if open:
			if not active and not game_over:
				draw_dashed_line(point + direction * 28, CORE - direction * 64, Color(ORANGE, 0.24), 1, 7)
			for offset''')
s=s.replace('if dragged_unit >= 0:\n\t\tvar preview:', '''if not active and not game_over and dragged_unit < 0 and focused_unit >= 0:
		var focus := units[focused_unit]
		if focus.pos != RECRUIT_SLOT:
			draw_circle(focus.pos, attack_range(focus), Color(MINT, 0.16), false, 1)
	if dragged_unit >= 0:
		var preview:''')
p.write_text(s,encoding="utf-8")
p=Path("BASLAT.txt")
s=p.read_text(encoding="utf-8-sig")
a=s.index("İstersen bir parça")
b=s.index("Bir düğmenin",a)
s=s[:a]+"""Turuncu oklar o dalgada açılacak düşman girişlerini gösterir. Mavi
platformlar üzerindeki robota +45 atış menzili verir. Robota tıklayarak
menzilini ve modülünü görebilirsin.

Dalga başına bir modülü enerji harcamadan takabilirsin. Arenadaki robotu
ve bir modülü seç, gösterilen etkiyi oku ve Tak düğmesine bas. Robotun
bir yuvası var. Yeni modül eskisinin yerini alır.
Kalan iki modülden birini saklarsan diğeri 2 enerjiye dönüşür.
Enerjiyi reaktörü onarmak veya robot becerisi açmak için kullanırsın.

"""+s[b:]
p.write_text(s,encoding="utf-8")
p=Path(".godot/arena_smoke.gd")
s=p.read_text(encoding="utf-8-sig")
a=s.index("\tvar wins := 0")
s=s[:a]+'''	var first_gate: int = game.gate_plan[0]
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
'''+s[a:]
p.write_text(s,encoding="utf-8")
