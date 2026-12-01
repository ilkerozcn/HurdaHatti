from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8")
s=s.replace("drag_position = get_local_mouse_position()", "drag_position = make_input_local(event).position")
s=s.replace("var point := get_local_mouse_position()", "var point: Vector2 = make_input_local(event).position")
s=s.replace("healing += 2 + unit.rarity + [0, 4, 0, 3, 5, 6][unit.part] if unit.part >= 0 else 2 + unit.rarity", "healing += 2 + unit.rarity\n\t\t\t\tif unit.part >= 0:\n\t\t\t\t\thealing += [0, 4, 0, 3, 5, 6][unit.part]")
p.write_text(s,encoding="utf-8")
p=Path("BASLAT.txt")
s=p.read_text(encoding="utf-8")
a=s.index("Her dalgada")
b=s.index("Windows EXE", a)
s=s[:a]+"""Her dalga öncesinde iki d20 yeni robotun sınıfını ve nadirliğini belirler.
Zar düğmelerinden biriyle seçtiğin zarı dalga başına bir kez tekrar atabilirsin.
Sağ üstteki yeni robotu arenaya sürükle. Hazırlıkta diğer robotları da
taşıyabilirsin. Kırmızı halka geçersiz bir konumu gösterir.
Dalgayı başlatınca robotlar ortadaki reaktörü otomatik savunur.

İstersen bir parça seç, arenadaki robotu tıkla ve parça etkisini gösteren
düğmeyle parçayı tak. Kalan iki parçadan birini saklarsan diğeri iki enerji
verir. Üç enerjiyle reaktörü onarabilirsin. Yeni modül eskisinin yerini alır.

"""+s[b:]
p.write_text(s,encoding="utf-8")
