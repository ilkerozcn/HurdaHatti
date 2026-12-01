from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('class_die = randi_range(1, 20)\n\trarity_die = randi_range(1, 20)','class_die = 0\n\trarity_die = 0',1)
s=s.replace('\tupdate_recruit()\n\tfocused_unit = recruit','\tfocused_unit = 0',1)
s=s.replace('message = "Sağ üstteki yeni robotu arenaya sürükle. Hazırlıkta tüm robotları taşıyabilirsin."', 'message = "Gelen robotu belirlemek için sınıf ve nadirlik zarlarını at."')
a=s.index('\tlabel_in(dice, "%s · %s"')
b=s.index('\n\tvar unit := units[focused_unit]',a)
s=s[:a]+'''	var class_result: String = ROBOTS[arrival.kind] if class_die > 0 else "Sınıf bekleniyor"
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
'''+s[b:]
s=s.replace('arrival.pos == RECRUIT_SLOT, true,\n\t\t"Önce yeni robotu arenaya sürükle." if arrival.pos == RECRUIT_SLOT else "Robotlar otomatik savaşır. Konumları dalga boyunca kilitlenir.")','not dice_ready() or arrival.pos == RECRUIT_SLOT, true,\n\t\twave_start_help())')
a=s.index('func reroll(')
b=s.index('func row()',a)
s=s[:a]+'''func dice_ready() -> bool:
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

'''+s[b:]
s=s.replace('for index in range(units.size() - 1, -1, -1):\n\t\t\t\tif point', 'for index in range(units.size() - 1, -1, -1):\n\t\t\t\tif index == recruit and not dice_ready():\n\t\t\t\t\tcontinue\n\t\t\t\tif point')
s=s.replace('if active or game_over or units[recruit].pos == RECRUIT_SLOT:', 'if active or game_over or not dice_ready() or units[recruit].pos == RECRUIT_SLOT:')
s=s.replace('or mounted or rerolled or units[recruit]', 'or mounted or class_die > 0 or rarity_die > 0 or units[recruit]')
s=s.replace('if not active and not game_over and units[recruit].pos == RECRUIT_SLOT:', 'if not active and not game_over and dice_ready() and units[recruit].pos == RECRUIT_SLOT:')
s=s.replace('for index in units.size():\n\t\tvar unit := units[index]\n\t\tvar center:', 'for index in units.size():\n\t\tif index == recruit and not dice_ready():\n\t\t\tcontinue\n\t\tvar unit := units[index]\n\t\tvar center:')
p.write_text(s,encoding="utf-8")
p=Path("BASLAT.txt")
s=p.read_text(encoding="utf-8-sig").replace("Her dalga öncesinde iki d20 yeni robotun sınıfını ve nadirliğini belirler.", "Her dalga öncesinde sınıf ve nadirlik düğmelerine tıklayarak iki d20 at.\nHer sonuç hemen görünür, iki atış tamamlanınca yeni robot gelir.")
p.write_text(s,encoding="utf-8")
