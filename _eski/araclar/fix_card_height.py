from pathlib import Path
p=Path("game.gd")
s=p.read_text(encoding="utf-8")
s=s.replace('button(dice, "↻ Sınıf zarı', 'var dice_buttons := HBoxContainer.new()\n\tdice.add_child(dice_buttons)\n\tbutton(dice_buttons, "↻ Sınıf zarı').replace('button(dice, "↻ Nadirlik zarı','button(dice_buttons, "↻ Nadirlik zarı')
p.write_text(s,encoding="utf-8")
p=Path(".godot/arena_smoke.gd")
s=p.read_text(encoding="utf-8-sig").replace('get_child(0).get_child(2)\n','get_child(0).get_child(2).get_child(0)\n')
p.write_text(s,encoding="utf-8")
