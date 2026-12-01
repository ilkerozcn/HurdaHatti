extends RefCounted
# Kodla piksel sprite çizimi: elle çizilmiş ızgaralar (kod/sprite_veri.gd) + 5 tonlu rampa gölgesi
# + seçici kontur. Robotlar sağa (32x32), düşmanlar sola bakar (en fazla 32x32, bosslar 56x56).
# Ayak tabanı her karede alt kenarın bir üstünde; en alt satır dış hattır.

const OUT := Color("#120e18")
const WHITE := Color("#ffffff")
const CLEAR := Color(0, 0, 0, 0)

var img: Image


func begin(w: int, h: int) -> void:
	img = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)


func px(x: int, y: int, c: Color) -> void:
	x += ox
	y += oy
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func white(src: Image) -> Image:
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.5:
				im.set_pixel(x, y, WHITE)
	return im

# ================================================================ ROBOTLAR (katmanlı iskelet animasyonu)
# Her robot parçalara ayrılır: back, legl, legr, body, head, weapon.
# Parçalar ayrı gölgelenir, her animasyon karesinde ayrı ayrı kaydırılır/döndürülür, sonra birleştirilir.
# Kareler: 0-3 bekleme, 4-7 yürüme, 8 hazırlık, 9 vuruş, 10 iz, 11 toparlanma, 12-13 yetenek, 14 hasar
const V = preload("res://kod/sprite_veri.gd")
const RW := 32
const RH := 32
const LAYERS := ["back", "legl", "legr", "body", "head", "weapon"]
const STYLE := ["bash", "shoot", "swing", "staff", "thrust", "swing", "shoot", "swing", "staff"]
# silah dönme merkezi (kare koordinatı)
const PIVOT := [Vector2(21, 20), Vector2(14, 21), Vector2(18, 21), Vector2(22, 21), Vector2(15, 20), Vector2(21, 20), Vector2(20, 18), Vector2(21, 20), Vector2(20, 21)]
const REACH := [10.0, 12.0, 11.0, 10.0, 12.0, 10.0, 10.0, 10.0, 8.0]
const NFRAMES := 15
var ox := 0
var oy := 0
var atk := false
var lay := {}

# ---------------------------------------------------------------- RAMPA PALETİ
# Her malzeme 5 tonlu bir rampa: 0 = renkli kontur tonu, 2 = ana renk, 4 = parlama.
const MATS := {"C": 1, "S": 1, "K": 1, "G": 1, "R": 1, "A": 1, "E": 1, "M": 1, "B": 1}
const TONE := {
	"1": ["C", 0], "2": ["C", 1], "3": ["C", 2], "4": ["C", 3], "5": ["C", 4],
	"a": ["S", 0], "b": ["S", 1], "c": ["S", 2], "d": ["S", 3], "e": ["S", 4],
	"k": ["K", 0], "l": ["K", 1], "m": ["K", 2], "n": ["K", 3], "o": ["K", 4],
	"p": ["R", 0], "q": ["R", 1], "r": ["R", 2], "s": ["R", 3], "t": ["R", 4],
	"u": ["G", 0], "v": ["G", 1], "w": ["G", 2], "x": ["G", 3], "y": ["G", 4],
	"f": ["A", 0], "g": ["A", 1], "h": ["A", 2], "i": ["A", 3], "j": ["A", 4],
	"0": ["E", 0], "6": ["E", 1], "7": ["E", 2], "8": ["E", 3], "9": ["E", 4],
}
const GLOW_CYAN := [Color("#0e3550"), Color("#1d7fa8"), Color("#3fcff0"), Color("#9af8ff"), Color("#f2ffff")]
const GLOW_RED := [Color("#3a0a12"), Color("#8c1420"), Color("#e8322a"), Color("#ff7a4a"), Color("#fff0b0")]
var ramps := {}


static func hue_toward(h: float, target: float, amt: float) -> float:
	var d := fposmod(target - h + 0.5, 1.0) - 0.5
	return fposmod(h + clampf(d, -amt, amt), 1.0)


# Piksel sanat rampası: gölgeler maviye/mora, ışıklar sarıya kayar.
static func ramp(c: Color) -> Array:
	var h := c.h
	var s := c.s
	var v := c.v
	return [
		Color.from_hsv(hue_toward(h, 0.70, 0.07), minf(1.0, s * 0.85 + 0.2), v * 0.30),
		Color.from_hsv(hue_toward(h, 0.70, 0.035), minf(1.0, s * 0.95 + 0.1), v * 0.60),
		c,
		Color.from_hsv(hue_toward(h, 0.14, 0.03), s * 0.78, v + (1.0 - v) * 0.55),
		Color.from_hsv(hue_toward(h, 0.14, 0.05), s * 0.42, v + (1.0 - v) * 0.88),
	]


func set_pal(c: Color, accent: Color, glow: Array = GLOW_CYAN) -> void:
	ramps = {
		"C": ramp(c),
		"S": ramp(Color("#9aa4bd")),
		"K": ramp(Color("#4d5270")),
		"G": ramp(Color("#e8b43a")),
		"R": ramp(Color("#b8642e")),
		"A": ramp(accent),
		"M": ramp(Color("#d9823b")),
		"B": ramp(Color("#8f6038")),
		"E": glow,
	}


func cell(g: Array, x: int, y: int) -> String:
	if y < 0 or y >= g.size() or x < 0:
		return "."
	var row: String = g[y]
	if x >= row.length():
		return "."
	return row[x]


func tone_col(ch: String, dark: int) -> Color:
	if TONE.has(ch):
		var tt: Array = TONE[ch]
		return ramps[tt[0]][maxi(int(tt[1]) - dark, 0)]
	if ch == "W":
		return WHITE
	if ch == "#":
		return OUT
	return Color.MAGENTA


# Izgarayı (x0, y0) konumuna damgala. Büyük harfli bölgeler hacim gölgesi alır.
# dark > 0: bütün tonlar o kadar basamak koyulaşır (arkadaki bacak vb.)
func stamp(g: Array, x0: int, y0: int, dark := 0) -> void:
	var done := {}
	for y in g.size():
		var row: String = g[y]
		for x in row.length():
			var ch := row[x]
			if ch == "." or ch == " ":
				continue
			if MATS.has(ch):
				if done.has(Vector2i(x, y)):
					continue
				shade_comp(g, flood(g, x, y, ch, done), ch, x0, y0, dark)
			else:
				px(x0 + x, y0 + y, tone_col(ch, dark))


func flood(g: Array, sx: int, sy: int, ch: String, done: Dictionary) -> Array:
	var out: Array = []
	var st: Array = [Vector2i(sx, sy)]
	done[Vector2i(sx, sy)] = true
	while not st.is_empty():
		var p: Vector2i = st.pop_back()
		out.append(p)
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + o
			if not done.has(q) and cell(g, q.x, q.y) == ch:
				done[q] = true
				st.append(q)
	return out


func shade_comp(g: Array, comp: Array, mat: String, x0: int, y0: int, dark: int) -> void:
	var R: Array = ramps[mat]
	var inset := {}
	var mn := Vector2i(9999, 9999)
	var mx := Vector2i(-9999, -9999)
	for p in comp:
		inset[p] = true
		mn = mn.min(p)
		mx = mx.max(p)
	var cx := (mn.x + mx.x + 1) * 0.5
	var cy := (mn.y + mx.y + 1) * 0.5
	var hx := maxf((mx.x - mn.x + 1) * 0.5, 1.0)
	var hy := maxf((mx.y - mn.y + 1) * 0.5, 1.0)
	var spec := Vector2i(int(floor(cx - hx * 0.45)), int(floor(cy - hy * 0.55)))
	var big := comp.size() >= 14
	for p: Vector2i in comp:
		var nx := (p.x + 0.5 - cx) / hx
		var ny := (p.y + 0.5 - cy) / hy
		var up := inset.has(p + Vector2i.UP)
		var dn := inset.has(p + Vector2i.DOWN)
		var lf := inset.has(p + Vector2i.LEFT)
		var rt := inset.has(p + Vector2i.RIGHT)
		var t := 2
		if mat == "E":
			var d := sqrt(nx * nx + ny * ny)
			t = 4 if d < 0.5 else (3 if d < 0.9 else 2)
		elif comp.size() < 6:
			t = 3 if not up else 2
		else:
			var L := -0.5 * nx - 0.85 * ny
			t = 3 if L > 0.3 else (2 if L > -0.3 else 1)
			if not lf and not rt:
				t = 3 if not up else (1 if not dn else 2)
			elif not up and not dn:
				t = 3 if cell(g, p.x, p.y - 1) == "." else 2
			elif not dn:
				t = 0 if cell(g, p.x, p.y + 1) == "." else mini(t, 1)
			elif not rt and cell(g, p.x + 1, p.y) == ".":
				t = mini(t, 1)
			elif not up and cell(g, p.x, p.y - 1) == "." and L > -0.6:
				t = maxi(t, 3)
			elif not lf and cell(g, p.x - 1, p.y) == "." and L > -0.1:
				t = maxi(t, 3)
			if big and (p == spec or p == spec + Vector2i.RIGHT or (comp.size() >= 40 and p == spec + Vector2i.DOWN)):
				t = 4
		px(x0 + p.x, y0 + p.y, R[clampi(t - dark, 0, 4)])


func set_layer(n: String) -> void:
	img = lay[n]


func draw_layers(cls: int, c: Color, br: int, tier: int, fire: bool) -> Dictionary:
	lay = {}
	for n in LAYERS:
		var im := Image.create_empty(RW, RH, false, Image.FORMAT_RGBA8)
		im.fill(CLEAR)
		lay[n] = im
	atk = fire
	img = lay["body"]
	match cls:
		0:
			kalkan2(c, br, tier)
		1:
			nisanci2(c, br, tier)
		2:
			kesici2(c, br, tier)
		3:
			tesla2(c, br, tier)
		4:
			akinci2(c, br, tier)
		5:
			tamirci2(c, br, tier)
		6:
			topcu2(c, br, tier)
		7:
			muhendis2(c, br, tier)
		8:
			dronist2(c, br, tier)
	var out := lay
	return out


# standart chibi bacakları: arka bacak koyu
func legs2(xb: int, xf: int, y := 25) -> void:
	set_layer("legl")
	stamp(V.LEG, xb, y, 1)
	set_layer("legr")
	stamp(V.LEG, xf, y)
	set_layer("body")


func robot_frames(cls: int, c: Color, br := -1, tier := 0) -> Array:
	var L := draw_layers(cls, c, br, tier, false)
	var F := draw_layers(cls, c, br, tier, true)
	var frames: Array = []
	for f in NFRAMES:
		frames.append(compose(cls, c, L, F, f, tier))
	return frames


# geriye dönük uyumluluk: tek kare
func robot(cls: int, f: int, c: Color, br := -1, tier := 0) -> Image:
	return robot_frames(cls, c, br, tier)[f]


func frame_spec(cls: int, f: int) -> Dictionary:
	var z := Vector2i.ZERO
	var sp := {"body": z, "head": z, "legl": z, "legr": z, "back": z, "w": z, "rot": 0.0, "fire": false, "smear": 0.0, "spark": 0, "lines": false}
	var style: String = STYLE[cls]
	if f < 4:
		var b: int = [0, 0, 1, 1][f]
		var hd: int = [1, 0, 0, 1][f]
		sp.body = Vector2i(0, b)
		sp.back = sp.body
		sp.w = sp.body
		sp.head = Vector2i(0, hd)
		if cls == 4:
			sp.body = z
			sp.back = z
			sp.w = Vector2i(0, b)
			sp.head = Vector2i(0, b)
	elif f < 8:
		var i := f - 4
		var b2: int = [0, -1, 0, -1][i]
		sp.body = Vector2i(0, b2)
		sp.head = sp.body
		sp.back = sp.body
		sp.w = sp.body
		if i == 0:
			sp.legl = Vector2i(1, -1)
			sp.legr = Vector2i(-1, 0)
		elif i == 2:
			sp.legl = Vector2i(-1, 0)
			sp.legr = Vector2i(1, -1)
		if cls == 4:
			sp.legl = Vector2i(i % 2, 0)
			sp.body = Vector2i(0, i % 2)
			sp.back = sp.body
	elif f < 12:
		var k := f - 8
		match style:
			"swing":
				var rots := [-0.6, 0.45, 0.85, 0.2]
				var bx: int = [-1, 2, 1, 0][k]
				sp.rot = rots[k]
				sp.body = Vector2i(bx, 0)
				sp.head = Vector2i(bx, 0)
				sp.back = sp.body
				sp.w = Vector2i(bx, 0)
				sp.smear = [0.0, 1.0, 0.5, 0.0][k]
			"thrust":
				var wx: int = [-2, 4, 3, 1][k]
				var bx2: int = [-1, 1, 1, 0][k]
				sp.w = Vector2i(wx, 0)
				sp.body = Vector2i(bx2, 0)
				sp.head = sp.body
				sp.back = sp.body
				sp.lines = k == 1 or k == 2
			"bash":
				var wx2: int = [-1, 0, 2, 1][k]
				var bx3: int = [-1, 1, 1, 0][k]
				sp.w = Vector2i(wx2, 0)
				sp.fire = k == 1
				sp.body = Vector2i(bx3, 0)
				sp.head = sp.body
				sp.back = sp.body
			"shoot":
				var bx4: int = [0, -1, -1, 0][k]
				sp.fire = k == 1
				sp.body = Vector2i(bx4, 1 if k == 0 else 0)
				sp.head = sp.body
				sp.back = sp.body
				sp.w = Vector2i(bx4 - (1 if k == 2 else 0), 1 if k == 0 else 0)
			"staff":
				var wy: int = [-2, -1, -1, 0][k]
				sp.w = Vector2i(0, wy)
				sp.fire = k == 1
				sp.head = Vector2i(0, -1 if k < 3 else 0)
	elif f < 14:
		sp.body = Vector2i(0, -1)
		sp.head = Vector2i(0, -1)
		sp.back = Vector2i(0, -1)
		sp.w = Vector2i(0, -3)
		if style == "swing":
			sp.rot = -0.35
		sp.spark = f - 11
	else:
		sp.body = Vector2i(-1, 0)
		sp.head = Vector2i(-2, 0)
		sp.back = Vector2i(-1, 0)
		sp.w = Vector2i(-1, 0)
		if style == "swing":
			sp.rot = -0.2
	return sp


func compose(cls: int, c: Color, L: Dictionary, F: Dictionary, f: int, tier: int) -> Image:
	var sp := frame_spec(cls, f)
	var out := Image.create_empty(RW, RH, false, Image.FORMAT_RGBA8)
	out.fill(CLEAR)
	var pv: Vector2 = PIVOT[cls]
	var first := true
	for n in LAYERS:
		var src: Image = L[n]
		var off: Vector2i = sp.get(n, Vector2i.ZERO)
		if n == "weapon":
			if sp.fire:
				src = F["weapon"]
			off = sp.w
			if sp.rot != 0.0:
				src = rotate_img(src, pv, sp.rot)
		if not first:
			# katmanlar arası seçici kontur: üstteki parçanın çevresi alttakini koyulaştırır
			for q in ring_of(src):
				var X: int = q.x + off.x
				var Y: int = q.y + off.y
				if X >= 0 and Y >= 0 and X < RW and Y < RH:
					var bc := out.get_pixel(X, Y)
					if bc.a > 0.5:
						out.set_pixel(X, Y, bc.darkened(0.55))
		if not src.is_invisible():
			first = false
		out.blend_rect(src, Rect2i(0, 0, RW, RH), off)
	img = out
	outline(out, Color("#4a2e06") if tier == 2 else OUT)
	var glow := c.lightened(0.55)
	if sp.smear > 0.0:
		var center := pv + Vector2(sp.w)
		var rr: float = REACH[cls]
		for a in range(-80, 56, 3):
			var ang := deg_to_rad(float(a))
			var fade := 1.0 - absf(a + 12.0) / 70.0
			if fade <= 0.0:
				continue
			for d in [rr, rr + 1.0, rr + 2.0]:
				var p: Vector2 = center + Vector2(cos(ang), sin(ang)) * float(d)
				var col: Color = WHITE if d > rr + 1.5 else glow
				col.a = clampf(fade * sp.smear, 0.0, 1.0) * (0.9 if d < rr + 1.5 else 0.6)
				blend_px(int(p.x), int(p.y), col)
	if sp.lines:
		for i in 3:
			for x in range(0, 5 - i):
				blend_px(x + 1, 18 + i * 3, Color(1, 1, 1, 0.75))
	if sp.spark > 0:
		var pts := [Vector2i(2, 10), Vector2i(29, 8), Vector2i(2, 22), Vector2i(30, 18), Vector2i(16, 1), Vector2i(7, 4), Vector2i(26, 3)]
		for i in pts.size():
			if (i + sp.spark) % 2 == 0:
				var q: Vector2i = pts[i]
				blend_px(q.x, q.y, WHITE)
				blend_px(q.x - 1, q.y, glow)
				blend_px(q.x + 1, q.y, glow)
				blend_px(q.x, q.y - 1, glow)
				blend_px(q.x, q.y + 1, glow)
	return out


func blend_px(x: int, y: int, col: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	var base := img.get_pixel(x, y)
	if base.a < 0.05:
		img.set_pixel(x, y, col)
	else:
		img.set_pixel(x, y, Color(base.lerp(col, col.a), 1.0))


func rotate_img(src: Image, pivot: Vector2, ang: float) -> Image:
	var out := Image.create_empty(RW, RH, false, Image.FORMAT_RGBA8)
	out.fill(CLEAR)
	var ca := cos(-ang)
	var sa := sin(-ang)
	for y in RH:
		for x in RW:
			var vx := x + 0.5 - pivot.x
			var vy := y + 0.5 - pivot.y
			var sx := int(floor(vx * ca - vy * sa + pivot.x))
			var sy := int(floor(vx * sa + vy * ca + pivot.y))
			if sx >= 0 and sy >= 0 and sx < RW and sy < RH:
				var col := src.get_pixel(sx, sy)
				if col.a > 0.5:
					out.set_pixel(x, y, col)
	return out


var ring_cache := {}


# bir katmanın dış çevresi (boş olup dolu komşusu olan pikseller); katman başına bir kez hesaplanır
func ring_of(src: Image) -> Array:
	var id := src.get_instance_id()
	if ring_cache.has(id):
		return ring_cache[id]
	var out: Array = []
	var w := src.get_width()
	var h := src.get_height()
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.5:
				continue
			if (x > 0 and src.get_pixel(x - 1, y).a > 0.5) or (x < w - 1 and src.get_pixel(x + 1, y).a > 0.5) or (y > 0 and src.get_pixel(x, y - 1).a > 0.5) or (y < h - 1 and src.get_pixel(x, y + 1).a > 0.5):
				out.append(Vector2i(x, y))
	if ring_cache.size() > 400:
		ring_cache.clear()
	ring_cache[id] = out
	return out


# dış hat: koyu, ama komşu pikselin renginden hafif bir ton alır
func outline(im: Image, col: Color) -> void:
	var base: Image = im.duplicate()
	var w := im.get_width()
	var h := im.get_height()
	for y in h:
		for x in w:
			if base.get_pixel(x, y).a > 0.5:
				continue
			var nb := Color(0, 0, 0, 0)
			for o in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				var X: int = x + o.x
				var Y: int = y + o.y
				if X >= 0 and Y >= 0 and X < w and Y < h:
					var c2 := base.get_pixel(X, Y)
					if c2.a > 0.5:
						nb = c2
						break
			if nb.a > 0.5:
				im.set_pixel(x, y, col.lerp(nb.darkened(0.6), 0.22))


# ---------------------------------------------------------------- yardımcılar (yeni stil)
static func recolor(g: Array, from: String, to: String) -> Array:
	var out: Array = []
	for row in g:
		out.append(String(row).replace(from, to))
	return out


# dikey diken: taban (x, y), yukarı doğru n piksel
func spike(x: int, y: int, n: int) -> void:
	var S: Array = ramps["S"]
	for i in n:
		px(x, y - i, S[4] if i == n - 1 else S[3])
		if i < n - 1:
			px(x + 1, y - i, S[1])


func sparkle(x: int, y: int, col: Color) -> void:
	px(x, y, WHITE)
	px(x - 1, y, col)
	px(x + 1, y, col)
	px(x, y - 1, col)
	px(x, y + 1, col)


# ---------------------------------------------------------------- KALKAN
func kalkan2(c: Color, br: int, tier: int) -> void:
	var body := c
	if br == 1:
		body = c.darkened(0.3).lerp(Color("#40365a"), 0.3)
	set_pal(body, Color("#d8463a"), GLOW_RED if br == 1 else GLOW_CYAN)
	var sx := 2 if atk else 0
	set_layer("back")
	if br == 0 and tier == 2:
		stamp(V.KALKAN_CAPE, 2, 17)
	legs2(9, 13)
	stamp(V.KALKAN_BODY, 6, 17)
	if br == 1 and tier == 2:
		spike(7, 17, 2)
		spike(9, 17, 2)
	set_layer("head")
	stamp(V.KALKAN_HEAD, 4, 3)
	if br == 0:
		if tier == 2:
			ramps["A"] = ramp(Color("#ffd447"))
			stamp(V.KALKAN_CREST_GOLD, 6, 0)
		else:
			stamp(V.KALKAN_CREST, 8, 0)
	elif br == 1:
		var n := 3 if tier == 2 else 2
		spike(8, 4, n)
		spike(12, 2, n + 1)
		spike(16, 4, n)
		if tier == 2:
			spike(5, 7, n - 1)
			for i in 3:
				px(7 + i * 4, 8, ramps["G"][3])
	set_layer("weapon")
	var sh: Array = V.KALKAN_SHIELD
	var sy := 12
	if br == 0:
		if tier == 2:
			sh = V.KALKAN_SHIELD_SUR
			sy = 9
		else:
			sh = recolor(V.KALKAN_SHIELD_SUR.slice(1), "G", "S")
			sy = 10
	elif br == 1:
		sh = V.KALKAN_SHIELD_DIKEN
		if tier == 2:
			sh = recolor(sh, ".S", "dS")
		stamp(sh, 18 + sx, sy)
		sh = []
	if not sh.is_empty():
		stamp(sh, 19 + sx, sy)
	if atk:
		sparkle(30, 9, ramps["E"][3])
		sparkle(30, 22, ramps["E"][3])
		px(31, 15, WHITE)


# ---------------------------------------------------------------- TESLA
func tesla2(c: Color, br: int, tier: int) -> void:
	set_pal(c, Color("#a8dcff"))
	set_layer("back")
	if br == 1 and tier == 2:
		stamp(V.TESLA_RING, 4, 18)
	if br == 0 and tier >= 1:
		var n := 3 if tier == 2 else 2
		for i in n:
			var rx: int = [6, 16, 11][i]
			px(rx, 4, ramps["G"][4] if tier == 2 else ramps["M"][3])
			px(rx, 5, ramps["M"][2])
			px(rx, 6, ramps["M"][1])
			px(rx, 3, ramps["E"][3])
	set_layer("legl")
	stamp(V.FOOT, 7, 29, 1)
	set_layer("legr")
	stamp(V.FOOT, 12, 29)
	set_layer("body")
	if tier == 2:
		ramps["M"] = ramps["G"]
	stamp(V.TESLA_BODY, 4, 17)
	set_layer("head")
	stamp(V.TESLA_HEAD, 4, 3)
	if br == 1 and tier == 2:
		for i in 5:
			px(6 + i * 3, 8, ramps["G"][4])
			px(6 + i * 3, 7, ramps["G"][2])
	set_layer("weapon")
	stamp(V.TESLA_STAFF, 18, 8)
	stamp(V.TESLA_HAND, 18, 19)
	if atk:
		ramps["E"] = [GLOW_CYAN[1], GLOW_CYAN[2], GLOW_CYAN[3], GLOW_CYAN[4], WHITE]
	if br == 1:
		stamp(V.TESLA_FORK, 20, 3)
		px(22, 4, ramps["E"][3])
		px(22, 6, ramps["E"][4])
	elif br == 0 and tier == 2:
		stamp(V.ORB_BIG, 18, 0)
		for a in 8:
			var ang := TAU * a / 8.0
			px(int(round(22.5 + cos(ang) * 6.0)), int(round(4.5 + sin(ang) * 5.0)), ramps["G"][3])
	else:
		stamp(V.ORB, 19, 2)
	if atk:
		ramps["E"] = GLOW_CYAN
		stamp(V.TESLA_BOLT, 24, 1)


# ---------------------------------------------------------------- NİŞANCI
func nisanci2(c: Color, br: int, tier: int) -> void:
	var glow: Array = GLOW_RED if br == 0 and tier == 2 else GLOW_CYAN
	set_pal(c, Color("#7a5236"), glow)
	set_layer("back")
	if br == 1:
		stamp(V.TOP_RACK, 2, 17)
	else:
		stamp(V.NIS_PACK, 2, 17)
	if br == 0 and tier == 2:
		ramps["A"] = ramp(Color("#3c3a5c"))
		stamp(V.KALKAN_CAPE, 1, 17)
	legs2(9, 13)
	stamp(V.NIS_BODY, 6, 17)
	set_layer("head")
	stamp(V.NIS_HEAD, 4, 3)
	if br == 0:
		ramps["A"] = ramp(Color("#3c3a5c"))
		stamp(V.HOOD, 4, 2)
		if tier == 2:
			var G: Array = ramps["G"]
			px(5, 2, G[4])
			px(4, 1, G[3])
			px(3, 0, G[2])
			px(4, 2, G[2])
	elif br == 1 and tier == 2:
		var G2: Array = ramps["G"]
		for i in 9:
			px(6 + i, 6, G2[3] if i % 2 == 0 else G2[1])
	set_layer("weapon")
	var mx := 29
	if br == 0:
		stamp(V.NIS_SNIPER, 8, 19)
		mx = 30
	elif br == 1:
		stamp(V.NIS_MINIGUN, 10, 18)
		mx = 28
		if tier == 2:
			var G3: Array = ramps["G"]
			for y in range(19, 23):
				px(20, y, G3[3])
				px(24, y, G3[2])
	else:
		stamp(V.NIS_RIFLE, 9, 19)
	stamp(V.TESLA_HAND, 13, 21)
	if atk:
		stamp(V.MUZZLE, mx, 20)


# ---------------------------------------------------------------- KESİCİ
func kesici2(c: Color, br: int, tier: int) -> void:
	var body := c
	if br == 1:
		body = c.darkened(0.3).lerp(Color("#3a2030"), 0.35)
	var acc := Color("#4ab3e0") if br == 0 else Color("#e8322a")
	set_pal(body, acc, GLOW_RED if br == 1 else GLOW_CYAN)
	set_layer("back")
	if br == 0 and tier == 2:
		stamp(V.SAW, 0, 9)
		for a in 10:
			var ang := TAU * a / 10.0
			px(int(round(13 + cos(ang) * 13.0)), int(round(14 + sin(ang) * 11.0)), ramps["A"][3])
	legs2(9, 13)
	stamp(V.KES_BODY, 6, 17)
	set_layer("head")
	stamp(V.KES_HEAD, 4, 4)
	var horns: Array = V.KES_HORNS
	if br == 1:
		horns = recolor(horns, "G", "A" if tier == 2 else "C")
		stamp(horns, 6, 1 if tier == 2 else 2)
		if tier == 2:
			stamp(V.KES_HORNS.slice(0, 1), 6, 0)
	elif br == 0:
		ramps["G"] = ramps["A"] if tier == 2 else ramps["S"]
		stamp(horns, 6, 2)
		if tier == 2:
			for i in 7:
				px(7 + i, 3, ramps["A"][3 if i % 2 == 0 else 2])
	else:
		stamp(recolor(horns.slice(1), "G", "C"), 6, 3)
	set_layer("weapon")
	if br == 1:
		var cl: Array = V.CLEAVER
		if tier < 2:
			cl = recolor(cl, "A", "S")
		stamp(cl, 18, 6 if tier == 2 else 7)
		stamp(V.TESLA_HAND, 18, 18)
	else:
		stamp(V.SAW_ARM, 15, 19)
		stamp(V.SAW, 18, 13)


# ---------------------------------------------------------------- AKINCI
func akinci2(c: Color, br: int, tier: int) -> void:
	var body := c
	if br == 0:
		body = c.lerp(Color("#2a2a44"), 0.55)
	var scarf := Color("#e0623a")
	if br == 0:
		scarf = Color("#9a5af0")
	elif br == 1:
		scarf = Color("#d83a3a")
	set_pal(body, scarf, GLOW_RED if br == 0 else GLOW_CYAN)
	set_layer("back")
	if br == 1:
		for y in range(5, 22):
			px(3, y, ramps["B"][3])
			px(4, y, ramps["B"][1])
		stamp(V.PIRATE_FLAG, 5, 5)
		stamp(V.SACK, 1, 15 if tier == 2 else 16)
		if tier == 2:
			px(3, 15, ramps["G"][4])
			px(5, 16, ramps["G"][3])
	if br == 0 and tier == 2:
		var gh := ramps["C"][3] as Color
		gh.a = 0.4
		for y in range(19, 25):
			for x in range(2, 8):
				px(x, y, gh)
	set_layer("legl")
	stamp(V.TRACK, 5, 25)
	set_layer("body")
	stamp(V.AKI_BODY, 8, 19)
	set_layer("head")
	var sc: Array = V.SCARF
	if br == 0 and tier == 2:
		sc = V.SCARF + [".AA........", "AA........."]
	stamp(sc, 1, 16)
	stamp(V.AKI_HEAD, 5, 6)
	if br == 0:
		for x in range(12, 21):
			px(x, 12, ramps["K"][0])
	if br == 1 and tier == 2:
		stamp(V.PIRATE_HAT, 4, 3)
	set_layer("weapon")
	if br == 0:
		stamp(V.DAGGERS, 17, 13)
	else:
		stamp(V.LANCE, 13, 19)
	stamp(V.TESLA_HAND, 15, 20)


# ---------------------------------------------------------------- TAMİRCİ
func tamirci2(c: Color, br: int, tier: int) -> void:
	set_pal(c, Color("#6a9ad0"))
	set_layer("back")
	if br == 1:
		stamp(V.TAM_BATT, 1, 15)
		if tier == 2:
			stamp(V.DRN_ANT, 3, 10)
	else:
		stamp(V.TAM_PACK, 2, 12)
	if br == 0 and tier == 2:
		for a in 9:
			var ang := PI + PI * a / 8.0
			px(int(round(12 + cos(ang) * 10.0)), int(round(9 + sin(ang) * 8.0)), ramps["E"][3])
	legs2(9, 13)
	var bd: Array = V.TAM_BODY
	if br == 0:
		bd = recolor(bd, "W", "8")
	elif br == 1:
		bd = recolor(bd, "W", "x")
	stamp(bd, 6, 17)
	if br == 1 and tier == 2:
		px(11, 20, WHITE)
		px(12, 20, WHITE)
	set_layer("head")
	stamp(V.TAM_HEAD, 4, 3)
	if tier == 2:
		for i in 5:
			px(8 + i * 2, 3, ramps["G"][3])
	set_layer("weapon")
	var wr: Array = V.WRENCH
	if tier == 2:
		wr = recolor(wr, "S", "G")
	stamp(wr, 19, 7)
	stamp(V.TESLA_HAND, 18, 18)


# ---------------------------------------------------------------- TOPÇU
func topcu2(c: Color, br: int, tier: int) -> void:
	set_pal(c, Color("#e0702a"))
	set_layer("back")
	if br == 0:
		stamp(V.TOP_TANK, 2, 16)
		if tier == 2:
			px(3, 14, ramps["A"][4])
			px(3, 15, ramps["A"][2])
	else:
		stamp(V.TOP_RACK, 2, 17)
	legs2(9, 13)
	stamp(V.TOP_BODY, 6, 17)
	if tier == 2:
		var G: Array = ramps["G"]
		for x in range(7, 18):
			px(x, 21, G[3] if x % 2 == 0 else G[2])
	set_layer("head")
	stamp(V.TOP_HEAD, 3, 4)
	if br == 1 and tier == 2:
		var G2: Array = ramps["G"]
		for x in range(4, 21):
			px(x, 10, G2[3])
	set_layer("weapon")
	var top := Vector2i(26, 9)
	if br == 1:
		stamp(V.MORTAR_BIG, 18, 7)
		top = Vector2i(27, 7)
		if tier == 2:
			for i in 4:
				px(22 + i, 13 - i, ramps["G"][3])
				px(23 + i, 13 - i, ramps["G"][3])
	else:
		stamp(V.MORTAR, 19, 9)
		if br == 0:
			px(28, 9, ramps["A"][3])
			px(29, 9, ramps["A"][4])
	stamp(V.TESLA_HAND, 18, 17)
	if atk:
		stamp(V.SMOKE, top.x - 1, top.y - 6)


# ---------------------------------------------------------------- MÜHENDİS
func muhendis2(c: Color, br: int, tier: int) -> void:
	set_pal(c, Color("#ff9a2a"))
	set_layer("back")
	if br == 1:
		stamp(V.MUH_MINES, 1, 17)
	else:
		ramps["A"] = ramp(Color("#4a86d0"))
		stamp(V.MUH_ROLL, 1, 15)
		ramps["A"] = ramp(Color("#ff9a2a"))
		if br == 0 and tier == 2:
			stamp(V.MUH_MINITURRET, 0, 11)
	legs2(9, 13)
	stamp(V.MUH_BODY, 6, 17)
	if br == 1:
		stamp(V.MUH_STRIPES, 7, 19)
	set_layer("head")
	if br == 0 and tier == 2:
		ramps["A"] = ramps["G"]
	stamp(V.MUH_HEAD, 3, 3)
	px(19, 6, ramps["E"][4])
	px(20, 7, ramps["E"][3])
	if br == 1 and tier == 2:
		stamp(V.GASMASK, 14, 11)
	set_layer("weapon")
	var hm: Array = V.HAMMER
	if tier == 2:
		hm = recolor(hm, "S", "G")
	stamp(hm, 19, 9)
	stamp(V.TESLA_HAND, 18, 18)


# ---------------------------------------------------------------- DRON USTASI
func dronist2(c: Color, br: int, tier: int) -> void:
	set_pal(c, Color("#c8303a"), GLOW_RED if br == 1 else GLOW_CYAN)
	set_layer("back")
	stamp(V.DRN_ANT, 4, 0)
	legs2(9, 13)
	stamp(V.DRN_BODY, 6, 17)
	set_layer("head")
	stamp(V.DRN_HEAD, 4, 3)
	if br == 0:
		var spots := [Vector2i(23, 1), Vector2i(0, 5), Vector2i(25, 9), Vector2i(0, 12)]
		var nd := 2 if tier == 1 else 4
		for i in nd:
			stamp(V.MINI_DRONE, spots[i].x, spots[i].y)
		if tier == 2:
			for i in 5:
				px(9 + i * 2, 3, ramps["G"][3])
	elif br == 1:
		stamp(V.BIG_DRONE, 22, 0)
		if tier == 2:
			stamp(V.BIG_DRONE, 0, 6)
			for i in 5:
				px(9 + i * 2, 3, ramps["G"][3])
	else:
		stamp(V.MINI_DRONE, 23, 1)
	set_layer("weapon")
	if atk:
		ramps["E"] = [GLOW_CYAN[2], GLOW_CYAN[3], GLOW_CYAN[4], WHITE, WHITE]
	stamp(V.REMOTE, 18, 17)
	if atk:
		sparkle(22, 14, GLOW_CYAN[3])
		px(24, 12, GLOW_CYAN[4])
		px(26, 10, GLOW_CYAN[3])


# ================================================================ DÜŞMANLAR (sola bakar)
# Paslı hurda yaratıkları. Izgara + 1 piksel kontur payı; ayaklar alt kenarda.
# En fazla 32x32 (bosslar 56x56).
const EN_GRID := {
	"bug": V.EN_BUG, "walker": V.EN_WALKER, "flyer": V.EN_FLYER, "shield": V.EN_SHIELD,
	"gunner": V.EN_GUNNER, "bomber": V.EN_BOMBER, "welder": V.EN_WELDER, "splitter": V.EN_SPLITTER,
	"stalker": V.EN_STALKER, "jammer": V.EN_JAMMER, "ram": V.EN_RAM, "leaper": V.EN_LEAPER,
	"bulwark": V.EN_BULWARK, "hive": V.EN_HIVE, "magma": V.EN_MAGMA, "frost": V.EN_FROST,
}
const GLOW_LAVA := [Color("#4a1206"), Color("#b0300c"), Color("#ff7a1a"), Color("#ffc43a"), Color("#fff4c0")]
const GLOW_ICE := [Color("#0c2a5a"), Color("#1a4a9a"), Color("#3a8ae0"), Color("#9ad8ff"), Color("#f0ffff")]
const GLOW_PINK := [Color("#3a0a30"), Color("#901a70"), Color("#ff4ad8"), Color("#ff9aec"), Color("#fff0ff")]
const RUST := Color("#b8642e")


func enemy_pal(kind: String) -> void:
	match kind:
		"magma":
			set_pal(Color("#4a302a"), Color("#ff7a1a"), GLOW_LAVA)
		"frost":
			set_pal(Color("#7ab4e4"), Color("#d8f4ff"), GLOW_ICE)
		"stalker":
			set_pal(Color("#5a3270"), Color("#ff4ad8"), GLOW_PINK)
		"bulwark":
			set_pal(RUST, Color("#4a9ad0"), GLOW_RED)
		"jammer":
			set_pal(RUST, Color("#ffd447"), GLOW_RED)
		"welder":
			set_pal(RUST, Color("#3a3f50"), [GLOW_LAVA[1], GLOW_LAVA[2], Color("#ffcf3a"), Color("#fff09a"), WHITE])
		_:
			set_pal(RUST, Color("#7a7f96"), GLOW_RED)
	if kind in ["magma", "frost", "stalker"]:
		ramps["R"] = ramps["C"]


func enemy(kind: String) -> Image:
	ox = 0
	oy = 0
	if kind == "dev":
		return boss_dev()
	if kind == "queen":
		return boss_queen()
	var g: Array = EN_GRID[kind]
	var w := 0
	for row in g:
		w = maxi(w, String(row).length())
	enemy_pal(kind)
	begin(w + 2, g.size() + 2)
	stamp(g, 1, 1)
	outline(img, OUT)
	return img


# şekil ızgaraları (bosslar için): elips ve kutu, otomatik gölge alır
static func oval(w: int, h: int, ch: String) -> Array:
	var out: Array = []
	for y in h:
		var row := ""
		for x in w:
			var dx := (x + 0.5 - w * 0.5) / (w * 0.5)
			var dy := (y + 0.5 - h * 0.5) / (h * 0.5)
			row += ch if dx * dx + dy * dy <= 1.0 else "."
		out.append(row)
	return out


static func box(w: int, h: int, ch: String) -> Array:
	var out: Array = []
	for y in h:
		out.append(ch.repeat(w))
	return out


# pas lekeleri: yalnızca dolu piksellere, deterministik
func rust_spots(x0: int, y0: int, w: int, h: int, n: int, seed_: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var R: Array = ramps["R"]
	for i in n:
		var x := g.randi_range(x0, x0 + w - 1)
		var y := g.randi_range(y0, y0 + h - 1)
		if img.get_pixel(x, y).a > 0.5:
			px(x, y, R[1])
			if x + 1 < img.get_width() and img.get_pixel(x + 1, y).a > 0.5:
				px(x + 1, y, R[3] if i % 2 == 0 else R[1])


func boss_dev() -> Image:
	set_pal(RUST, Color("#7a7f96"), GLOW_RED)
	begin(54, 56)
	# arka kol
	stamp(oval(10, 16, "R"), 41, 19, 1)
	stamp(box(11, 8, "K"), 40, 33, 1)
	# bacaklar
	stamp(box(8, 12, "K"), 15, 40)
	stamp(box(8, 12, "K"), 30, 40, 1)
	stamp(box(12, 3, "K"), 12, 50)
	stamp(box(12, 3, "K"), 28, 50, 1)
	for x in range(12, 40):
		if img.get_pixel(x, 52).a > 0.5:
			px(x, 53, ramps["K"][0])
	# baca + duman
	stamp(box(5, 9, "S"), 37, 3)
	stamp(box(7, 2, "K"), 36, 3)
	stamp(V.SMOKE, 36, 0)
	# gövde
	stamp(oval(36, 28, "R"), 9, 15)
	stamp(box(18, 11, "S"), 15, 26)
	for i in 4:
		px(16 + i * 5, 27, ramps["S"][4])
		px(16 + i * 5, 35, ramps["S"][0])
	stamp(box(10, 3, "K"), 19, 30)
	for i in 4:
		px(20 + i * 2, 31, ramps["E"][3])
	stamp(box(36, 2, "K"), 9, 40)
	rust_spots(9, 15, 36, 25, 26, 7)
	# kafa
	stamp(oval(24, 18, "R"), 12, 2)
	stamp(box(15, 6, "K"), 13, 8)
	stamp(V.EN_GRID_EYE, 15, 9)
	stamp(V.EN_GRID_EYE, 22, 9)
	for i in 6:
		px(15 + i * 2, 16, ramps["S"][4])
		px(16 + i * 2, 16, ramps["K"][0])
	rust_spots(12, 2, 24, 7, 10, 3)
	# ön kol + yumruk
	stamp(oval(11, 17, "R"), 2, 18)
	stamp(box(13, 10, "K"), 1, 33)
	for i in 3:
		px(3 + i * 4, 34, ramps["S"][4])
		px(3 + i * 4, 41, ramps["K"][0])
	stamp(box(5, 5, "S"), 4, 17)
	outline(img, OUT)
	return img


func boss_queen() -> Image:
	set_pal(RUST, Color("#cfe8ff"), GLOW_RED)
	begin(56, 50)
	# kanatlar
	stamp(oval(20, 11, "A"), 30, 2, 1)
	stamp(oval(18, 10, "A"), 24, 5)
	for i in 8:
		px(27 + i * 2, 9, ramps["A"][4])
	# bacaklar
	var K: Array = ramps["K"]
	for i in 4:
		var bx := 16 + i * 8
		for j in 10:
			px(bx - j / 2, 34 + j, K[2] if j < 9 else K[0])
			px(bx - j / 2 + 1, 34 + j, K[1])
	# karın (çizgili)
	stamp(oval(30, 24, "R"), 25, 13)
	for b in 4:
		var x := 30 + b * 6
		for y in range(13, 37):
			if img.get_pixel(x, y).a > 0.5:
				px(x, y, ramps["R"][0])
				px(x + 1, y, ramps["R"][1])
	stamp(box(3, 4, "K"), 53, 23)
	rust_spots(25, 13, 30, 24, 20, 11)
	# göğüs
	stamp(oval(16, 16, "R"), 14, 19)
	stamp(box(10, 2, "G"), 17, 26)
	# kafa + taç
	stamp(oval(17, 16, "R"), 1, 14)
	stamp(V.EN_GRID_EYE, 3, 19)
	stamp(V.EN_GRID_EYE, 9, 19)
	for i in 5:
		px(4 + i * 2, 26, ramps["S"][4])
		px(5 + i * 2, 26, ramps["K"][0])
	stamp(V.QUEEN_CROWN, 3, 10)
	outline(img, OUT)
	return img


# ================================================================ DEKOR
const PROP_GRID := {
	"drone": V.PR_DRONE, "drone_big": V.PR_DRONE_BIG, "turret": V.PR_TURRET, "barrel": V.PR_BARREL,
	"crate": V.PR_CRATE, "tires": V.PR_TIRES, "girder": V.PR_GIRDER,
}


func prop(kind: String) -> Image:
	ox = 0
	oy = 0
	match kind:
		"drone":
			set_pal(Color("#ff6fb0"), Color("#c8303a"))
		"drone_big":
			set_pal(Color("#ff6fb0"), Color("#c8303a"), GLOW_RED)
		"turret":
			set_pal(Color("#e4d24a"), Color("#ff9a2a"))
		"barrel":
			set_pal(RUST, Color("#5a7c40"))
		"crate":
			set_pal(RUST, Color("#6a4426"))
		"tires":
			set_pal(RUST, Color("#3a3a44"))
		_:
			set_pal(RUST, Color("#7a7f96"))
	var g: Array = PROP_GRID[kind]
	var w := 0
	for row in g:
		w = maxi(w, String(row).length())
	begin(w + 2, g.size() + 2)
	stamp(g, 1, 1)
	outline(img, OUT)
	return img


static func walk_frame(src: Image) -> Image:
	var im: Image = src.duplicate()
	var w := im.get_width()
	var h := im.get_height()
	var y0 := int(h * 0.72)
	im.fill_rect(Rect2i(0, y0 - 1, w / 2, h - y0 + 1), Color(0, 0, 0, 0))
	for y in range(y0, h):
		for x in range(0, w / 2):
			im.set_pixel(x, y - 1, src.get_pixel(x, y))
	return im
