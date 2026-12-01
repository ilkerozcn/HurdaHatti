from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8")
s=s.replace('label_in(parts, "Gelecek dalga için bir parça sakla." if mounted else "Parça seç, arenadaki robota tıkla.")','''if reserve < 0:
		label_in(parts, "Gelecek dalga için bir parça sakla." if mounted else "Parça seç, arenadaki robota tıkla.")''')
s=s.replace('label_in(parts, EFFECTS[offer[selected]][kind])', 'label_in(parts, "%s #%d · %s" % [ROBOTS[kind], focused_unit + 1, EFFECTS[offer[selected]][kind]])')
s=s.replace('"Gelecek dalga için bir parça sakla."', '"Saklamak istediğin parçayı seç."')
s=s.replace('"Takılı parça · " + (PARTS[unit.part] if unit.part >= 0 else "Boş")', '"Takılı parça · " + (PARTS[unit.part] if unit.part >= 0 else "Yok")')
p.write_text(s,encoding="utf-8")
p=Path("BASLAT.txt")
s=p.read_text(encoding="utf-8-sig")
s=s.replace("Yeşil çizgi bu bağı gösterir. Birden fazla bağ hasar bonusunu artırmaz.","Yeşil ✦ hasar bağını, altın ◆ Zırhlı bağını gösterir. İki yakın Zırhlı\ndalga başında toplam 8 siper ekler. Bonuslar robot başına bir kez işler.")
p.write_text(s,encoding="utf-8")
p=Path(".godot/arena_smoke.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace("game.ui.get_child(1).get_child(1)", "game.ui.get_child(1).get_child(0).get_child(0).get_child(2)")
s=s.replace("var wins := 0",'''game.restart()
	game.units[game.recruit].kind = 0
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
	ok = check(game.workbench.get_rect().end.y <= 720 and game.workbench.get_rect().end.x <= 1040, "Cards fit with selected part") and ok
	game.start_wave()
	ok = check(game.shield == 30, "Armor link shield applied at wave start") and ok
	var wins := 0''')
s=s.replace("game.mount(0)", "game.choose(0)\n\t\t\t\tgame.mount(0)")
p.write_text(s,encoding="utf-8")
