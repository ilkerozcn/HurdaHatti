from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8-sig")
s=s.replace('const Art = preload("res://art.gd")', '''const Art = preload("res://art.gd")
const ARENA_ART := [
	preload("res://assets/kenney/armored.png"),
	preload("res://assets/kenney/gunner.png"),
	preload("res://assets/kenney/mechanic.png"),
	preload("res://assets/kenney/raider.png"),
	preload("res://assets/kenney/siege.png"),
	preload("res://assets/kenney/reactor.png")
]''')
s=s.replace('var sprites: Array[Texture2D] = []', 'var sprites: Array[Texture2D] = []\nvar arena_sprites: Array[AtlasTexture] = []')
s=s.replace('for design in Art.ROBOTS + [Art.DRONE, Art.BOSS]:', 'for design in Art.ROBOTS:')
s=s.replace('sprites.append(Art.texture(design))\n', '''sprites.append(Art.texture(design))
	for source in ARENA_ART:
		var trimmed := AtlasTexture.new()
		trimmed.atlas = source
		trimmed.region = Rect2(source.get_image().get_used_rect())
		trimmed.filter_clip = true
		arena_sprites.append(trimmed)
''')
s=s.replace('"Yeşil çizgi +2 atış hasarını gösterir. Bonus birikmez. Beceri için bir robotu seç."', '"Farklı sınıfları yakınlaştır. Yeşil bağ her robota +2 hasar verir. Bonus birikmez."')
s=s.replace('"Robotlar otomatik savaşır. Dalga sırasında konumları kilitlenir.")', '"Önce yeni robotu arenaya sürükle." if arrival.pos == RECRUIT_SLOT else "Robotlar otomatik savaşır. Dalga sırasında konumları kilitlenir.")')
s=s.replace('func _draw() -> void:\n\tif sprites.size() < 5:', '''func arena_sprite_at(index: int, center: Vector2, max_side: float) -> void:
	var texture := arena_sprites[index]
	var extent := texture.get_size()
	extent *= max_side / maxf(extent.x, extent.y)
	draw_set_transform(center)
	draw_circle(Vector2(0, extent.y * 0.36), max_side * 0.30, Color("#101924"))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(texture, Rect2((center - extent / 2).round(), extent), false)

func _draw() -> void:
	if sprites.size() < 3 or arena_sprites.size() < 6:''')
a=s.index('\tdraw_rect(ARENA, Color("#172840"))')
b=s.index('\tif not active and not game_over and units[recruit]',a)
s=s[:a]+'''	draw_rect(ARENA, Color("#152432"))
	for y in range(117, 463, 43):
		for x in range(42, 1000, 89):
			var tile := Rect2(x, y, 85, 39).intersection(ARENA.grow(-8))
			draw_rect(tile, Color("#203343") if (x + y) % 3 == 0 else Color("#1d2f3f"))
			draw_rect(Rect2(tile.position + Vector2(5, 5), Vector2(2, 2)), Color("#3d5668"))
	draw_rect(ARENA, Color("#506879"), false, 3)
	draw_rect(ARENA.grow(-8), Color("#253f52"), false, 2)
	for x in [ARENA.position.x + 18, ARENA.end.x - 43]:
		for y in [ARENA.position.y + 16, ARENA.end.y - 22]:
			for stripe in 3:
				draw_rect(Rect2(x + stripe * 9, y, 5, 6), Color("#a97743"))
	draw_circle(CORE, 55, Color("#132638"))
	draw_arc(CORE, 54, 0, TAU, 48, Color("#426778"), 2, true)
	draw_arc(CORE, 49, clock * 0.5, clock * 0.5 + TAU * 0.29, 24, MINT, 2, true)
	arena_sprite_at(5, CORE, 52)
	title_at(CORE + Vector2(-28, 43), "REAKTÖR", 12, MINT)
'''+s[b:]
s=s.replace('sprite_at(unit.kind, center, 4)', 'arena_sprite_at(unit.kind, center, 39)')
s=s.replace('sprite_at(4 if enemy.boss else 3, center, 5 if enemy.boss else 3)', 'arena_sprite_at(4 if enemy.boss else 3, center, 58 if enemy.boss else 33)')
s=s.replace('var center: Vector2 = enemy.pos.round()\n\t\tarena_sprite_at', 'var center: Vector2 = enemy.pos.round()\n\t\tvar bar_y := -33 if enemy.boss else -24\n\t\tarena_sprite_at').replace('center.y - 25', 'center.y + bar_y')
p.write_text(s,encoding="utf-8")
p=Path("BASLAT.txt")
s=p.read_text(encoding="utf-8-sig")
s=s.replace("Windows EXE", """Bir düğmenin üzerine gelerek hazırlık panelinde açıklamasını okuyabilirsin.
Farklı sınıftaki robotlar yakın durduğunda her biri +2 atış hasarı alır.
Yeşil çizgi bu bağı gösterir. Birden fazla bağ hasar bonusunu artırmaz.
Dalga bitiminde 2 enerji kazanırsın. Bir robotu seçip 3 enerji harcayarak
ona koşu boyunca kalacak kendi sınıf becerisini açabilirsin.

Windows EXE""")
p.write_text(s,encoding="utf-8")
