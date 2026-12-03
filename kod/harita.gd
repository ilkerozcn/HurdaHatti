extends "res://kod/pazar.gd"
# =====================================================================
#  HURDA HATTI — HARİTA
#  Demiryolu haritası: bölge başına dallanan istasyonlar, üretim ve yardımcılar.
#  Bir istasyona girmek (enter_node) kosu.gd'de, çizimi cizim_harita.gd'de.
# =====================================================================

# ================================================================ HARİTA
func map_x(col: int) -> float:
	return MAP_X0 + col * MAP_DX


func gen_map(reg: int) -> Dictionary:
	# MAP_COLS sütun + boss. Sütun 0: savaş; son normal sütun: tamirhane; sonra boss.
	var g := RandomNumberGenerator.new()
	g.seed = rng.randi()
	var nodes: Array = []
	var cols: Array = []
	for c in MAP_COLS + 1:
		var n := 1 if c == MAP_COLS else g.randi_range(2, 3)
		if c == MAP_COLS - 1:
			n = g.randi_range(1, 2)
		var ids: Array = []
		for i in n:
			var kind := "battle"
			if c == MAP_COLS:
				kind = "boss"
			elif c == MAP_COLS - 1:
				kind = "rest"
			elif c > 0:
				kind = roll_node_kind(g, c)
			var y := MAP_YC + (i - (n - 1) * 0.5) * MAP_DY + g.randf_range(-14.0, 14.0)
			nodes.append({"id": nodes.size(), "col": c, "kind": kind, "next": [], "done": false,
				"x": map_x(c) + g.randf_range(-12.0, 12.0), "y": y})
			ids.append(nodes.size() - 1)
		cols.append(ids)
	# bölge başına en az bir pazar: yoksa orta sütunlardan rastgele birini pazara çevir
	var has_shop := false
	for nd in nodes:
		if nd.kind == "shop":
			has_shop = true
	if not has_shop:
		var mid: Array = cols[g.randi_range(2, MAP_COLS - 3)]
		nodes[mid[g.randi_range(0, mid.size() - 1)]].kind = "shop"
	# bağlantılar: sıradaki sütunda en yakın 1-2 istasyon; gelen bağlantısı olmayan kalmaz
	for c in MAP_COLS:
		var a: Array = cols[c]
		var b: Array = cols[c + 1]
		for k in a.size():
			var t: float = 0.0 if a.size() == 1 else float(k) / float(a.size() - 1)
			var j := int(round(t * (b.size() - 1)))
			nodes[a[k]].next.append(b[j])
			if b.size() > 1 and g.randf() < 0.45:
				var j2 := clampi(j + (1 if g.randf() < 0.5 else -1), 0, b.size() - 1)
				if not nodes[a[k]].next.has(b[j2]):
					nodes[a[k]].next.append(b[j2])
		for j in b.size():
			var incoming := false
			for k in a.size():
				if nodes[a[k]].next.has(b[j]):
					incoming = true
			if not incoming:
				var best: int = a[0]
				for k in a.size():
					if absf(nodes[a[k]].y - nodes[b[j]].y) < absf(nodes[best].y - nodes[b[j]].y):
						best = a[k]
				nodes[best].next.append(b[j])
	return {"region": reg, "nodes": nodes, "cols": cols}


func roll_node_kind(g: RandomNumberGenerator, col: int) -> String:
	var total := 0.0
	for k in NODE_KINDS:
		if k == "elite" and col < 2:
			continue
		total += float(NODE_W[k])
	var roll := g.randf() * total
	for k in NODE_KINDS:
		if k == "elite" and col < 2:
			continue
		roll -= float(NODE_W[k])
		if roll <= 0.0:
			return k
	return "battle"


func map_choices() -> Array:
	# şu an seçilebilecek istasyonlar
	if map.is_empty():
		return []
	if cur_node < 0:
		return map.cols[0]
	return map.nodes[cur_node].next


func node_is_battle(kind: String) -> bool:
	return kind == "battle" or kind == "elite" or kind == "boss"


func region_battles_on_path() -> int:
	# en kısa yoldaki savaş sayısı (test ve bilgi için)
	var best := 99
	for s in map.cols[0]:
		best = mini(best, _path_battles(s))
	return best


func _path_battles(id: int) -> int:
	var nd: Dictionary = map.nodes[id]
	var own := 1 if node_is_battle(nd.kind) else 0
	if nd.next.is_empty():
		return own
	var best := 99
	for n2 in nd.next:
		best = mini(best, _path_battles(n2))
	return own + best
