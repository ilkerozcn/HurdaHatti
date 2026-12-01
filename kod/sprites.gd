extends RefCounted
# Kodla piksel sprite çizimi: şekiller + otomatik gölge + dış hat.
# Robotlar sağa, düşmanlar sola bakar. Her robotun 0 = bekleme, 1 = saldırı karesi var.

const OUT := Color("#120e18")
const S1 := Color("#e4e9f2")
const S2 := Color("#a3adc4")
const S3 := Color("#646d88")
const D := Color("#2b2f45")
const EYE := Color("#8ff7ff")
const GOLD := Color("#ffd447")
const WHITE := Color("#ffffff")
const COPPER := Color("#d9823b")
const WOOD := Color("#8a5a32")
const R1 := Color("#e39150")
const R2 := Color("#b25a2e")
const R3 := Color("#713521")
const RD := Color("#3d1d15")
const RED := Color("#ff3b3b")
const E1 := Color("#9a98a6")
const E2 := Color("#5d5b6b")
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


func rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			px(xx, yy, c)


func disc(cx: float, cy: float, r: float, c: Color, ry := -1.0) -> void:
	if ry < 0.0:
		ry = r
	for yy in range(int(floor(cy - ry)) - 1, int(ceil(cy + ry)) + 2):
		for xx in range(int(floor(cx - r)) - 1, int(ceil(cx + r)) + 2):
			var dx := (xx + 0.5 - cx) / r
			var dy := (yy + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				px(xx, yy, c)


func line(x0: float, y0: float, x1: float, y1: float, c: Color, th := 1) -> void:
	var steps := int(maxf(absf(x1 - x0), absf(y1 - y0))) + 1
	for i in steps + 1:
		var f := float(i) / steps
		rect(int(round(lerpf(x0, x1, f))), int(round(lerpf(y0, y1, f))), th, th, c)


func finish(shade := true, outline := OUT) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	if shade:
		var src: Image = img.duplicate()
		for y in h:
			for x in w:
				var c := src.get_pixel(x, y)
				if c.a < 0.5:
					continue
				var up := y == 0 or src.get_pixel(x, y - 1).a < 0.5
				var dn := y == h - 1 or src.get_pixel(x, y + 1).a < 0.5
				var lf := x == 0 or src.get_pixel(x - 1, y).a < 0.5
				if up:
					img.set_pixel(x, y, c.lightened(0.28))
				elif dn:
					img.set_pixel(x, y, c.darkened(0.3))
				elif lf:
					img.set_pixel(x, y, c.lightened(0.1))
	var base: Image = img.duplicate()
	for y in h:
		for x in w:
			if base.get_pixel(x, y).a > 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var X: int = x + o.x
				var Y: int = y + o.y
				if X >= 0 and Y >= 0 and X < w and Y < h and base.get_pixel(X, Y).a > 0.5:
					img.set_pixel(x, y, outline)
					break
	return img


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
const RW := 38
const RH := 32
const LAYERS := ["back", "legl", "legr", "body", "head", "weapon"]
const STYLE := ["bash", "shoot", "swing", "staff", "thrust", "swing", "shoot", "swing", "staff"]
const PIVOT := [Vector2(19, 13), Vector2(11, 13), Vector2(16, 12), Vector2(19, 14), Vector2(12, 11), Vector2(16, 17), Vector2(12, 12), Vector2(15, 15), Vector2(17, 13)]
const REACH := [10.0, 12.0, 11.0, 10.0, 12.0, 10.0, 10.0, 10.0, 8.0]
const NFRAMES := 15
var ox := 0
var oy := 0
var atk := false
var lay := {}


func set_layer(n: String) -> void:
	img = lay[n]


func draw_layers(cls: int, c: Color, br: int, tier: int, fire: bool) -> Dictionary:
	lay = {}
	for n in LAYERS:
		var im := Image.create_empty(RW, RH, false, Image.FORMAT_RGBA8)
		im.fill(CLEAR)
		lay[n] = im
	ox = 6
	oy = 8
	atk = fire
	img = lay["body"]
	var cl := c.lightened(0.3)
	var cd := c.darkened(0.35)
	match cls:
		0:
			kalkan(c, cl, cd, br, tier)
		1:
			nisanci(c, cl, cd, br, tier)
		2:
			kesici(c, cl, cd, br, tier)
		3:
			tesla(c, cl, cd, br, tier)
		4:
			akinci(c, cl, cd, br, tier)
		5:
			tamirci(c, cl, cd, br, tier)
		6:
			topcu(c, cl, cd, br, tier)
		7:
			muhendis(c, cl, cd, br, tier)
		8:
			dronist(c, cl, cd, br, tier)
	ox = 0
	oy = 0
	var out := lay
	for n in LAYERS:
		shade(out[n])
	return out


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
	var pv: Vector2 = PIVOT[cls] + Vector2(6, 8)
	for n in LAYERS:
		var src: Image = L[n]
		var off: Vector2i = sp.get(n, Vector2i.ZERO)
		if n == "weapon":
			if sp.fire:
				src = F["weapon"]
			off = sp.w
			if sp.rot != 0.0:
				src = rotate_img(src, pv, sp.rot)
		out.blend_rect(src, Rect2i(0, 0, RW, RH), off)
	img = out
	outline(out, Color("#7a5410") if tier == 2 else OUT)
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
		var pts := [Vector2i(3, 10), Vector2i(33, 8), Vector2i(4, 22), Vector2i(34, 20), Vector2i(18, 2), Vector2i(10, 5), Vector2i(28, 4)]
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


func shade(im: Image) -> void:
	var src: Image = im.duplicate()
	var w := im.get_width()
	var h := im.get_height()
	for y in h:
		for x in w:
			var c := src.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var up := y == 0 or src.get_pixel(x, y - 1).a < 0.5
			var up2 := y < 2 or src.get_pixel(x, y - 2).a < 0.5
			var dn := y == h - 1 or src.get_pixel(x, y + 1).a < 0.5
			var dn2 := y >= h - 2 or src.get_pixel(x, y + 2).a < 0.5
			var lf := x == 0 or src.get_pixel(x - 1, y).a < 0.5
			var rt := x == w - 1 or src.get_pixel(x + 1, y).a < 0.5
			var k := 0.0
			if up:
				k += 0.3
			elif up2:
				k += 0.1
			if dn:
				k -= 0.32
			elif dn2:
				k -= 0.1
			if lf:
				k += 0.1
			if rt:
				k -= 0.14
			if k > 0.0:
				im.set_pixel(x, y, c.lightened(k))
			elif k < 0.0:
				im.set_pixel(x, y, c.darkened(-k))


func outline(im: Image, col: Color) -> void:
	var base: Image = im.duplicate()
	var w := im.get_width()
	var h := im.get_height()
	for y in h:
		for x in w:
			if base.get_pixel(x, y).a > 0.5:
				continue
			if (x > 0 and base.get_pixel(x - 1, y).a > 0.5) or (x < w - 1 and base.get_pixel(x + 1, y).a > 0.5) or (y > 0 and base.get_pixel(x, y - 1).a > 0.5) or (y < h - 1 and base.get_pixel(x, y + 1).a > 0.5):
				im.set_pixel(x, y, col)


func legs(x1: int, x2: int, w: int) -> void:
	set_layer("legl")
	rect(x1, 18, w, 4, S3.darkened(0.25))
	rect(x1 - 1, 21, w + 2, 2, D.darkened(0.2))
	set_layer("legr")
	rect(x2, 18, w, 4, S3)
	rect(x2, 21, w + 2, 2, D)
	set_layer("body")


func kalkan(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	var sx := 2 if atk else 0
	set_layer("back")
	if br == 0 and tier == 2:
		rect(0, 9, 5, 14, Color("#8a2a2a"))
		rect(0, 9, 5, 1, Color("#c04a3a"))
		rect(0, 21, 5, 2, Color("#5a1a1a"))
	legs(6, 12, 4)
	set_layer("body")
	var body := c if br != 1 else c.darkened(0.25)
	rect(4, 9, 13, 10, body)
	rect(4, 16, 13, 3, cd)
	rect(6, 12, 8, 3, S2)
	rect(7, 13, 6, 1, S3)
	if br == 0 and tier >= 1:
		rect(2, 7, 7, 6, GOLD.darkened(0.15))
		rect(2, 7, 7, 1, GOLD)
	else:
		rect(2, 8, 6, 5, S2)
		rect(2, 8, 6, 1, S1)
	if br == 1:
		px(2, 7, S1)
		px(4, 6, S1)
		px(6, 7, S1)
		if tier == 2:
			line(1, 7, -1, 4, S1)
			line(4, 6, 4, 3, S1)
			line(7, 7, 8, 4, S1)
			for i in 3:
				px(3 + i * 4, 17, S1)
	set_layer("head")
	rect(6, 2, 10, 8, S2)
	rect(6, 2, 10, 2, S1)
	rect(8, 5, 8, 2, D)
	rect(12, 5, 3, 2, RED if br == 1 else EYE)
	if br == 0:
		var ch := 3 if tier == 2 else 2
		rect(9, 2 - ch, 4, ch, GOLD if tier == 2 else c)
		if tier == 2:
			rect(10, -3, 2, 1, RED)
	elif br == 1:
		px(7, 1, S1)
		px(10, 0, S1)
		px(13, 1, S1)
		if tier == 2:
			line(8, 1, 6, -2, S1)
			line(11, 1, 11, -3, S1)
			line(14, 1, 16, -2, S1)
	else:
		rect(8, 0, 1, 2, S3)
		px(8, 0, cl)
	set_layer("weapon")
	var top := 5
	var hgt := 17
	if br == 0:
		top = 3 if tier == 1 else 1
		hgt = 20 if tier == 1 else 22
	rect(15 + sx, top, 8, hgt, S2)
	rect(16 + sx, top + 1, 6, hgt - 2, S1)
	if br == 0:
		rect(15 + sx, top, 8, 1, GOLD)
		rect(15 + sx, top, 1, hgt, GOLD.darkened(0.2))
		rect(22 + sx, top, 1, hgt, GOLD.darkened(0.2))
		if tier == 2:
			for i in 3:
				rect(15 + sx + i * 3, top - 2, 2, 2, S2)
	var em := GOLD if (br == 0 and tier == 2) else c
	rect(18 + sx, 8, 2, 11, em)
	rect(16 + sx, 11, 6, 3, em)
	rect(18 + sx, 12, 2, 1, cl)
	rect(15 + sx, top + hgt - 2, 8, 2, S3)
	if br == 1:
		for y in [6, 9, 12, 15, 18]:
			px(23 + sx, y, S1)
			if tier == 2:
				px(24 + sx, y, S1)
				px(25 + sx, y, S3)
		if tier == 2:
			px(17 + sx, 3, S1)
			px(20 + sx, 3, S1)
	if atk:
		px(27, 4, WHITE)
		px(28, 12, WHITE)
		px(27, 21, WHITE)
		px(28, 8, GOLD)
		px(28, 17, GOLD)


func nisanci(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	set_layer("back")
	if br == 0 and tier == 2:
		rect(2, 9, 4, 13, Color("#3a2a4a"))
		rect(2, 9, 4, 1, Color("#5a4a6a"))
	if br == 1:
		rect(1, 9, 6, 9, S3)
		rect(2, 10, 4, 7, GOLD.darkened(0.45))
		for i in 3:
			rect(2, 11 + i * 2, 4, 1, GOLD)
	else:
		rect(3, 10, 4, 7, cd)
		for i in 3:
			rect(4, 11 + i * 2, 2, 1, GOLD)
	legs(7, 12, 3)
	set_layer("body")
	rect(6, 10, 9, 9, c)
	rect(6, 16, 9, 3, cd)
	rect(6, 15, 9, 1, D)
	if br == 1 and tier == 2:
		line(6, 10, 14, 17, GOLD)
	set_layer("head")
	rect(7, 3, 8, 7, S2)
	if br == 0:
		rect(6, 1, 10, 4, Color("#3a3a52"))
		rect(5, 4, 3, 5, Color("#3a3a52"))
		if tier == 2:
			px(6, 0, GOLD)
			px(5, -1, GOLD)
			px(4, -2, GOLD)
	elif br == 1:
		rect(7, 1, 8, 3, S3)
		rect(8, 3, 6, 2, GOLD)
		px(12, 3, EYE)
	else:
		rect(5, 2, 12, 2, cd)
		rect(7, 1, 8, 2, c)
	rect(12, 5, 3, 3, D)
	px(13, 6, RED if br == 0 else EYE)
	px(14, 6, EYE)
	set_layer("weapon")
	if br == 0:
		rect(4, 12, 5, 3, WOOD)
		rect(9, 12, 17, 1, D)
		rect(9, 13, 8, 1, D)
		rect(12, 9, 8, 2, S3)
		px(19, 9, RED if tier == 2 else EYE)
		px(19, 10, RED if tier == 2 else EYE)
		if atk:
			rect(26, 11, 2, 3, GOLD)
			px(28, 12, WHITE)
			px(29, 12, GOLD)
	elif br == 1:
		rect(9, 11, 12, 5, S3)
		rect(10, 11, 10, 1, S2)
		var spin := 1 if atk else 0
		for i in 3:
			rect(21, 11 + i * 2 + spin * (1 if i < 2 else -2), 4, 1, D)
		rect(11, 15, 4, 3, GOLD.darkened(0.3))
		if tier == 2:
			rect(9, 9, 10, 2, S3)
			rect(21, 9, 3, 1, D)
		if atk:
			rect(25, 10, 2, 7, GOLD)
			px(27, 12, WHITE)
			px(27, 14, WHITE)
			px(28, 13, GOLD)
	else:
		rect(5, 12, 5, 3, WOOD)
		rect(9, 12, 13, 2, D)
		rect(13, 10, 5, 2, S3)
		px(17, 10, EYE)
		if atk:
			rect(22, 11, 2, 4, GOLD)
			px(24, 12, GOLD)
			px(24, 13, WHITE)
			px(25, 12, GOLD)
	rect(11, 13, 2, 2, S2)


func kesici(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	legs(6, 12, 3)
	set_layer("body")
	rect(1, 11, 4, 4, S3)
	rect(5, 9, 11, 10, c if br != 1 else c.darkened(0.3))
	rect(5, 16, 11, 3, cd)
	for i in 3:
		rect(7 + i * 2, 11, 1, 3, cd)
	if br == 0:
		saw(1.5, 15.0, 3.0, 0.0)
	set_layer("back")
	if br == 0 and tier == 2:
		saw(3.0, 4.0, 3.2, 0.1)
		for a in 8:
			var ang := TAU * a / 8.0
			px(int(11 + cos(ang) * 14), int(12 + sin(ang) * 12), Color("#4ab3e0"))
	set_layer("head")
	rect(6, 2, 9, 7, S2)
	if br == 1:
		rect(5, 0, 11, 5, Color("#2a2030"))
		rect(4, 3, 2, 6, Color("#2a2030"))
		rect(9, 5, 5, 1, RED)
		px(12, 6, RED)
		var hl := 3 if tier == 2 else 2
		line(5, 1, 5 - hl, 1 - hl, RED if tier == 2 else c)
		line(15, 1, 15 + hl, 1 - hl, RED if tier == 2 else c)
	else:
		rect(5, 1, 2, 2, c)
		rect(14, 1, 2, 2, c)
		rect(8, 5, 6, 2, D)
		rect(10, 5, 4, 1, RED)
		px(13, 6, RED)
		if br == 0 and tier == 2:
			rect(7, -1, 7, 2, Color("#4ab3e0"))
	set_layer("weapon")
	rect(15, 11, 3, 3, S3)
	if br == 1:
		line(16, 15, 20, 7, WOOD)
		var big := tier == 2
		var bx := 17 if not big else 16
		var by := 1 if not big else -1
		var bw := 7 if not big else 9
		var bh := 8 if not big else 11
		rect(bx, by, bw, bh, S1)
		rect(bx, by, bw, 1, WHITE)
		rect(bx + bw - 1, by, 1, bh, RED if big else S2)
		rect(bx + 1, by + bh - 2, 3, 2, CLEAR)
	else:
		saw(20.5, 13.0, 4.6, 0.0)


func topcu(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	set_layer("back")
	if br == 0:
		rect(1, 8, 5, 10, Color("#5a3a20"))
		rect(2, 9, 3, 8, Color("#c05a20"))
		rect(2, 9, 3, 1, Color("#ff9a3c"))
		if tier == 2:
			rect(0, 6, 2, 3, S3)
			px(0, 5, Color("#ff9a3c"))
	else:
		rect(2, 10, 4, 7, cd)
		for i in 3:
			disc(4.0, 11.5 + i * 2.2, 1.2, D)
	legs(7, 12, 4)
	set_layer("body")
	rect(5, 10, 11, 9, c)
	rect(5, 16, 11, 3, cd)
	rect(5, 13, 11, 1, D)
	rect(7, 14, 2, 1, GOLD)
	if tier == 2:
		rect(5, 10, 11, 1, GOLD)
	set_layer("head")
	rect(6, 3, 9, 7, S2)
	rect(5, 2, 11, 3, c.darkened(0.15))
	rect(5, 2, 11, 1, cl)
	rect(9, 5, 5, 2, D)
	rect(10, 5, 2, 2, GOLD)
	rect(12, 5, 2, 2, GOLD)
	if br == 1 and tier == 2:
		rect(4, 1, 13, 1, GOLD)
	set_layer("weapon")
	if br == 1:
		var th := 4 if tier == 2 else 3
		line(10, 14, 22, 3, S3, th)
		line(11, 14, 23, 3, S2, 1)
		rect(21, 0, 5, 5, D)
		if tier == 2:
			rect(20, -1, 7, 2, GOLD)
	else:
		line(11, 13, 21, 4, S3, 3)
		line(12, 13, 22, 4, S2, 1)
		rect(20, 2, 4, 4, D)
		if br == 0:
			rect(20, 2, 4, 1, Color("#ff9a3c"))
			if tier == 2:
				line(14, 15, 23, 7, S3, 2)
				rect(22, 6, 3, 3, D)
	rect(9, 14, 5, 3, S3)
	rect(10, 13, 2, 2, S2)
	if atk:
		rect(22, -2, 4, 3, Color("#d8d8d8"))
		rect(24, -4, 3, 3, Color("#b0b0b0"))
		px(23, 1, GOLD)
		px(25, 1, WHITE)


func muhendis(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	set_layer("back")
	if br == 0:
		rect(1, 9, 6, 8, Color("#3a5a8a"))
		rect(2, 10, 4, 6, Color("#6a9ad0"))
		px(3, 12, WHITE)
		px(4, 13, WHITE)
		if tier == 2:
			rect(1, 3, 6, 4, S3)
			rect(5, 4, 4, 1, D)
			px(2, 3, EYE)
	elif br == 1:
		rect(1, 9, 6, 8, Color("#5a4a30"))
		disc(3.5, 11.5, 2.0, D)
		disc(3.5, 15.0, 2.0, D)
		px(3, 11, RED)
		px(3, 15, RED)
	else:
		rect(2, 9, 5, 8, S3)
		rect(3, 10, 3, 2, cl)
	legs(7, 12, 3)
	set_layer("body")
	rect(6, 10, 10, 9, c if br != 1 else Color("#e0a020"))
	rect(6, 16, 10, 3, cd)
	rect(6, 15, 10, 1, WOOD)
	for i in 3:
		px(7 + i * 3, 16, S2)
	if br == 1:
		for i in 4:
			line(6 + i * 3, 10, 8 + i * 3, 14, D)
	set_layer("head")
	rect(7, 3, 8, 7, S2)
	rect(12, 5, 3, 2, D)
	px(13, 5, EYE)
	var hat := Color("#ffd447") if br != 0 else Color("#ff8a2a")
	rect(6, 1, 10, 3, hat)
	rect(5, 3, 12, 1, hat.darkened(0.2))
	rect(10, 0, 2, 1, hat.lightened(0.3))
	if br == 1 and tier == 2:
		rect(8, 6, 7, 4, Color("#3a3a3a"))
		disc(12.0, 8.0, 1.5, Color("#6a6a6a"))
		px(10, 6, EYE)
		px(13, 6, EYE)
	set_layer("weapon")
	line(14, 17, 18, 9, WOOD, 2)
	rect(16, 5, 7, 4, S2)
	rect(16, 5, 7, 1, S1)
	rect(15, 15, 2, 2, S2)
	if tier == 2:
		rect(16, 5, 2, 4, GOLD)


func dronist(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	set_layer("back")
	rect(4, 4, 1, 6, S3)
	px(4, 3, RED if br == 1 else EYE)
	legs(8, 12, 3)
	set_layer("body")
	rect(7, 10, 8, 9, c)
	rect(7, 16, 8, 3, cd)
	rect(9, 12, 4, 2, D)
	px(10, 12, EYE)
	set_layer("head")
	rect(7, 3, 8, 7, S2)
	rect(8, 5, 7, 2, c.darkened(0.3))
	rect(11, 5, 4, 1, EYE)
	if br == 0:
		var nd := 2 if tier == 1 else 4
		var spots := [Vector2(1, -2), Vector2(19, -3), Vector2(-2, 6), Vector2(22, 4)]
		for i in nd:
			mini_drone(spots[i].x, spots[i].y, c, false)
		if tier == 2:
			rect(8, 1, 6, 2, GOLD)
			px(8, 0, GOLD)
			px(13, 0, GOLD)
	elif br == 1:
		mini_drone(18.0, -4.0, c, true)
		if tier == 2:
			mini_drone(0.0, -3.0, c, true)
	else:
		mini_drone(18.0, -2.0, c, false)
	set_layer("weapon")
	rect(15, 12, 5, 4, S3)
	rect(16, 13, 3, 2, D)
	px(17, 13, RED if atk else EYE)
	rect(18, 8, 1, 4, S3)
	px(18, 7, WHITE if atk else EYE)
	rect(13, 13, 2, 2, S2)
	if atk:
		px(19, 5, EYE)
		px(20, 4, EYE)
		px(21, 3, WHITE)


func mini_drone(x: float, y: float, c: Color, big: bool) -> void:
	var w := 6 if big else 4
	rect(int(x) - 1, int(y), w + 2, 1, S1)
	rect(int(x), int(y) + 1, w, 3 if big else 2, c.darkened(0.2) if not big else Color("#a02a2a"))
	px(int(x) + w / 2, int(y) + 2, RED if big else EYE)


func saw(cx: float, cy: float, rr: float, rot: float) -> void:
	for i in 8:
		var a := rot + TAU * i / 8.0
		px(int(cx + cos(a) * (rr + 1.0)), int(cy + sin(a) * (rr + 1.0)), S3)
	disc(cx, cy, rr, S1)
	disc(cx, cy, rr - 1.6, S2)
	disc(cx, cy, 1.4, D)


func tesla(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	set_layer("back")
	if br == 1 and tier == 2:
		for a in 12:
			var ang := TAU * a / 12.0
			px(int(10 + cos(ang) * 11), int(15 + sin(ang) * 4), EYE)
	set_layer("body")
	for y in range(11, 23):
		var half := 3.0 + (y - 11) * 0.5
		rect(int(10.5 - half), y, int(half * 2.0), 1, c if y < 20 else cd)
	rect(5, 21, 12, 1, GOLD)
	rect(9, 11, 3, 9, cl)
	if tier == 2:
		for i in 3:
			line(6 + i * 4, 13 + i, 8 + i * 4, 19, GOLD)
	set_layer("head")
	rect(7, 5, 8, 7, S2)
	rect(8, 4, 6, 1, S2)
	px(11, 7, EYE)
	px(13, 7, EYE)
	if br == 0:
		disc(11.0, 1.5, 3.4, Color("#c8d0e0"), 2.2)
		disc(9.0, 2.5, 2.2, Color("#e4e9f2"))
		if tier == 2:
			for i in 3:
				rect(6 + i * 4, -4, 2, 3, COPPER)
				px(6 + i * 4, -5, GOLD)
	else:
		rect(10, 0, 2, 1, GOLD)
		rect(10, 1, 2, 1, COPPER)
		rect(10, 2, 2, 1, GOLD)
		rect(10, 3, 2, 1, COPPER)
	set_layer("weapon")
	rect(16, 12, 3, 2, S2)
	if br == 1:
		rect(19, 6, 1, 17, S3)
		rect(17, 1, 1, 6, S2)
		rect(21, 1, 1, 6, S2)
		rect(17, 6, 5, 1, S2)
		var sp := WHITE if atk else EYE
		px(19, 2, sp)
		px(18, 4, sp)
		px(20, 3, sp)
	else:
		rect(19, 6, 1, 17, WOOD)
		var orb := EYE if not atk else WHITE
		var orr := 2.6 if br < 0 else (3.2 if tier == 1 else 3.8)
		disc(19.5, 4.0, orr, c)
		disc(19.5, 4.0, orr - 0.9, orb)
		if tier == 2:
			for a in 6:
				var ang2 := TAU * a / 6.0
				px(int(19.5 + cos(ang2) * 5.5), int(4 + sin(ang2) * 5.5), GOLD)
	if atk:
		line(21, 3, 27, -1, GOLD)
		line(21, 5, 27, 9, GOLD)
		line(22, 4, 28, 4, WHITE)


func akinci(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	var body := c
	if br == 0:
		body = c.lerp(Color("#2a2a44"), 0.55)
	set_layer("back")
	if br == 0 and tier == 2:
		var ghost := Color(c.r, c.g, c.b, 0.35)
		for y in range(12, 18):
			for x in range(-2, 4):
				px(x, y, ghost)
	if br == 1:
		var sack := 4.5 if tier == 2 else 3.5
		disc(4.0, 9.0, sack, Color("#a07a4a"))
		px(3, 8, GOLD)
		px(5, 10, GOLD)
		px(2, 10, GOLD)
	set_layer("legl")
	rect(2, 18, 18, 5, D)
	rect(2, 18, 18, 1, S3)
	for i in 4:
		disc(4.5 + i * 4.5, 20.5, 1.5, S3)
	for i in 9:
		px(2 + i * 2, 22, S3)
	set_layer("body")
	rect(5, 12, 13, 6, body)
	rect(5, 16, 13, 2, body.darkened(0.35))
	rect(18, 14, 2, 4, body)
	rect(7, 13, 3, 2, RED if br == 0 else EYE)
	set_layer("head")
	rect(10, 7, 5, 6, S2)
	rect(9, 2, 7, 6, S2)
	rect(9, 2, 7, 1, S1)
	if br == 0:
		rect(9, 4, 7, 3, Color("#1a1a2a"))
		rect(12, 5, 3, 1, RED)
		var sc := Color("#9a5af0")
		rect(1, 3, 8, 2, sc)
		rect(-2, 4, 4, 1, sc)
		if tier == 2:
			rect(-3, 5, 3, 1, sc)
	else:
		rect(12, 4, 3, 2, EYE)
		rect(5, 3, 4, 2, cl)
		rect(3, 4, 2, 1, cl)
	if br == 1 and tier == 2:
		rect(7, 0, 11, 2, D)
		rect(9, -2, 7, 2, D)
		rect(9, 0, 7, 1, GOLD)
		px(12, -1, WHITE)
	set_layer("weapon")
	if br == 0:
		line(14, 10, 21, 6, S1)
		line(14, 12, 22, 13, S1)
		px(22, 6, WHITE)
	else:
		line(11, 11, 21, 8, S2)
		rect(20, 7, 4, 2, S1)
		px(24, 8, S1)
		if br == 1:
			rect(15, 3, 4, 3, Color("#1a1a1a"))
			px(16, 4, WHITE)
			px(17, 4, WHITE)
			line(15, 3, 15, 8, WOOD)
		else:
			rect(15, 7, 2, 3, cl)


func tamirci(c: Color, cl: Color, cd: Color, br: int, tier: int) -> void:
	set_layer("back")
	if br == 0:
		rect(1, 9, 6, 8, S3)
		disc(3.0, 6.0, 3.0, S2)
		disc(3.0, 6.0, 1.8, EYE)
	elif br == 1:
		rect(1, 9, 6, 8, GOLD.darkened(0.45))
		for i in 3:
			rect(2, 10 + i * 2, 4, 1, GOLD)
		rect(3, 5, 1, 4, S3)
		px(3, 4, GOLD)
		if tier == 2:
			rect(5, 4, 1, 5, S3)
			px(5, 3, GOLD)
	else:
		rect(2, 9, 5, 8, S3)
		rect(3, 6, 1, 3, S3)
		px(3, 5, Color("#b9ff9a"))
	legs(7, 12, 3)
	set_layer("body")
	disc(11.0, 14.0, 6.0, c, 5.0)
	rect(6, 17, 10, 2, cd)
	var mark := WHITE
	if br == 0:
		mark = EYE
	if br == 1:
		line(12, 10, 9, 14, GOLD)
		line(9, 14, 13, 14, GOLD)
		line(13, 14, 10, 18, GOLD)
	else:
		rect(10, 11, 2, 6, mark)
		rect(8, 13, 6, 2, mark)
	if br == 1 and tier == 2:
		disc(11.0, 14.0, 1.6, Color("#fff6a0"))
	set_layer("head")
	rect(7, 2, 9, 7, S2)
	rect(7, 2, 9, 1, S1)
	rect(8, 4, 3, 3, GOLD)
	rect(12, 4, 3, 3, GOLD)
	px(9, 5, EYE)
	px(13, 5, EYE)
	if br == 0 and tier == 2:
		for a in 9:
			var ang := PI + PI * a / 8.0
			px(int(11 + cos(ang) * 9), int(4 + sin(ang) * 5), EYE)
	set_layer("weapon")
	line(16, 18, 20, 9, S2, 2)
	rect(18, 4, 6, 5, S1)
	rect(20, 4, 2, 3, CLEAR)
	rect(15, 15, 2, 2, S2)


# ================================================================ DÜŞMANLAR (sola bakar)
func enemy(kind: String) -> Image:
	match kind:
		"bug":
			begin(18, 13)
			line(6, 9, 3, 12, RD)
			line(9, 10, 9, 12, RD)
			line(12, 9, 15, 12, RD)
			line(3, 5, 1, 1, RD)
			disc(9.5, 6.5, 5.5, R2, 4.0)
			rect(8, 4, 2, 1, R1)
			rect(11, 5, 2, 1, R1)
			disc(4.0, 7.0, 2.6, R3)
			px(2, 6, RED)
			px(3, 6, RED)
		"walker":
			begin(20, 23)
			rect(7, 16, 3, 6, E2)
			rect(12, 16, 3, 6, E2)
			rect(6, 21, 4, 2, RD)
			rect(12, 21, 4, 2, RD)
			rect(5, 8, 11, 9, R2)
			rect(10, 10, 3, 3, E1)
			px(11, 11, E2)
			rect(4, 2, 8, 7, R2)
			rect(5, 4, 3, 2, RED)
			rect(9, 7, 3, 1, RD)
			line(5, 15, 1, 6, WOOD, 2)
			rect(0, 4, 4, 4, E2)
			px(0, 4, E1)
			px(3, 7, E1)
		"flyer":
			begin(20, 15)
			rect(2, 1, 16, 1, E1)
			rect(9, 2, 2, 3, E2)
			disc(10.0, 8.5, 5.0, R2, 4.0)
			rect(9, 6, 3, 1, R1)
			rect(5, 7, 3, 3, RD)
			rect(5, 8, 2, 1, RED)
			line(8, 12, 6, 14, E2)
			line(12, 12, 14, 14, E2)
		"shield":
			begin(22, 23)
			rect(10, 16, 3, 6, E2)
			rect(15, 16, 3, 6, E2)
			rect(9, 21, 4, 2, RD)
			rect(15, 21, 4, 2, RD)
			rect(8, 8, 11, 9, R2)
			rect(9, 2, 8, 7, R2)
			rect(10, 4, 2, 2, RED)
			rect(1, 4, 8, 17, E2)
			rect(2, 5, 6, 15, E1)
			rect(3, 9, 3, 4, R2)
			rect(4, 15, 2, 2, R3)
			for i in 3:
				px(2, 6 + i * 6, E2)
				px(7, 6 + i * 6, E2)
		"gunner":
			begin(23, 19)
			rect(4, 13, 17, 5, RD)
			rect(4, 13, 17, 1, R3)
			for i in 4:
				disc(6.5 + i * 4.2, 15.5, 1.4, E2)
			rect(7, 6, 12, 7, R2)
			rect(9, 3, 7, 4, R2)
			rect(10, 4, 3, 1, RED)
			rect(0, 8, 9, 3, E2)
			rect(0, 7, 2, 5, E1)
			rect(17, 5, 2, 3, E2)
		"bomber":
			begin(16, 19)
			rect(4, 16, 2, 3, E2)
			rect(10, 16, 2, 3, E2)
			rect(2, 6, 12, 11, R2)
			rect(2, 8, 12, 1, RD)
			rect(2, 14, 12, 1, RD)
			rect(4, 10, 2, 2, RED)
			rect(8, 10, 2, 2, RED)
			rect(5, 12, 4, 1, RD)
			line(8, 6, 11, 2, E1)
			px(11, 1, GOLD)
			px(12, 1, Color("#ff8a2a"))
			px(12, 0, GOLD)
		"dev":
			begin(42, 42)
			rect(12, 31, 7, 9, E2)
			rect(23, 31, 7, 9, E2)
			rect(10, 39, 10, 3, RD)
			rect(22, 39, 10, 3, RD)
			rect(8, 12, 26, 20, R2)
			rect(13, 18, 16, 9, E1)
			for i in 4:
				px(14 + i * 4, 19, E2)
				px(14 + i * 4, 25, E2)
			rect(15, 4, 12, 9, R2)
			rect(17, 7, 3, 2, RED)
			rect(23, 7, 3, 2, RED)
			rect(18, 10, 6, 1, RD)
			rect(28, 5, 3, 7, E2)
			rect(28, 3, 3, 2, Color(0.6, 0.6, 0.6, 0.6))
			rect(1, 13, 7, 15, R2)
			rect(0, 27, 10, 8, E2)
			rect(34, 13, 7, 15, R2)
			rect(32, 27, 10, 8, E2)
			rect(2, 13, 5, 2, R1)
			rect(35, 13, 5, 2, R1)
		"welder":
			begin(19, 16)
			disc(5.0, 13.5, 2.0, E2)
			disc(13.0, 13.5, 2.0, E2)
			rect(4, 5, 11, 8, R2)
			rect(5, 6, 9, 1, R1)
			rect(6, 8, 3, 2, Color("#ffcf3a"))
			rect(12, 2, 2, 3, E2)
			line(5, 10, 1, 7, E1)
			px(0, 6, GOLD)
			px(0, 5, Color("#ff8a2a"))
			px(1, 5, WHITE)
		"splitter":
			begin(23, 20)
			rect(7, 16, 3, 4, E2)
			rect(14, 16, 3, 4, E2)
			disc(8.0, 10.0, 7.0, R2, 7.0)
			disc(15.0, 10.0, 7.0, R3, 7.0)
			line(11, 3, 12, 17, RD)
			rect(4, 8, 2, 2, RED)
			rect(17, 8, 2, 2, RED)
			rect(6, 5, 3, 1, R1)
		"stalker":
			begin(18, 21)
			rect(5, 16, 2, 5, RD)
			rect(11, 16, 2, 5, RD)
			rect(4, 7, 10, 10, Color("#4a2a5a"))
			rect(3, 2, 11, 7, Color("#3a1f48"))
			rect(4, 4, 5, 2, Color("#ff4ad8"))
			line(13, 9, 17, 6, E1)
			line(14, 12, 17, 14, E1)
		"jammer":
			begin(20, 21)
			rect(6, 16, 3, 5, E2)
			rect(12, 16, 3, 5, E2)
			rect(4, 8, 13, 9, R2)
			rect(6, 10, 3, 2, RED)
			rect(10, 6, 2, 3, E2)
			disc(11.0, 3.5, 5.0, E1, 2.5)
			disc(11.0, 3.0, 2.0, Color("#ffd447"))
			px(3, 2, Color("#ffd447"))
			px(18, 2, Color("#ffd447"))
			px(2, 4, Color("#ffd447"))
			px(19, 4, Color("#ffd447"))
		"ram":
			begin(25, 18)
			rect(7, 13, 16, 5, RD)
			for i in 4:
				disc(9.0 + i * 4.0, 15.5, 1.4, E2)
			rect(8, 5, 14, 8, R2)
			rect(10, 6, 3, 2, RED)
			rect(0, 6, 9, 7, E1)
			rect(0, 5, 3, 9, E2)
			rect(3, 8, 5, 1, E2)
			rect(3, 11, 5, 1, E2)
		"leaper":
			begin(20, 18)
			line(5, 12, 2, 17, E2, 2)
			line(14, 12, 18, 17, E2, 2)
			rect(1, 16, 4, 2, RD)
			rect(16, 16, 4, 2, RD)
			disc(10.0, 9.0, 6.5, R2, 4.5)
			rect(3, 6, 4, 3, RED)
			px(4, 7, Color("#ffd447"))
			rect(8, 4, 8, 1, R1)
		"bulwark":
			begin(22, 23)
			rect(7, 17, 3, 6, E2)
			rect(13, 17, 3, 6, E2)
			disc(16.0, 9.0, 5.0, Color("#4a9ad0"))
			disc(16.0, 9.0, 3.0, Color("#bff0ff"))
			rect(4, 8, 13, 10, R2)
			rect(5, 3, 8, 6, R2)
			rect(6, 5, 2, 2, RED)
			rect(6, 12, 9, 2, Color("#4a9ad0"))
		"hive":
			begin(27, 25)
			rect(6, 20, 4, 5, E2)
			rect(17, 20, 4, 5, E2)
			disc(13.5, 12.0, 12.5, R2, 10.0)
			disc(9.0, 8.0, 2.2, RD)
			disc(17.0, 9.0, 2.0, RD)
			disc(12.0, 15.0, 2.4, RD)
			disc(20.0, 14.0, 1.8, RD)
			px(9, 8, RED)
			px(12, 15, RED)
			rect(4, 6, 2, 2, RED)
			rect(8, 4, 10, 1, R1)
		"magma":
			begin(20, 23)
			rect(5, 17, 3, 6, Color("#2a1a18"))
			rect(12, 17, 3, 6, Color("#2a1a18"))
			rect(3, 7, 14, 11, Color("#3a2420"))
			rect(4, 2, 9, 7, Color("#3a2420"))
			line(5, 9, 9, 15, Color("#ff7a1a"))
			line(10, 8, 14, 13, Color("#ffb03a"))
			rect(5, 4, 3, 2, Color("#ffd447"))
			line(6, 3, 11, 6, Color("#ff7a1a"))
		"frost":
			begin(20, 23)
			rect(5, 17, 3, 6, Color("#4a6a8a"))
			rect(12, 17, 3, 6, Color("#4a6a8a"))
			rect(3, 7, 14, 11, Color("#7ab0e0"))
			rect(4, 2, 9, 7, Color("#9ad0f0"))
			rect(5, 4, 3, 2, Color("#1a4a8a"))
			line(14, 1, 17, -2, WHITE)
			line(10, 2, 11, -2, Color("#d8f4ff"))
			line(3, 8, 0, 5, Color("#d8f4ff"))
			rect(6, 11, 8, 2, Color("#d8f4ff"))
		"queen":
			begin(42, 38)
			disc(30.0, 10.0, 8.0, Color(0.85, 0.95, 1.0, 0.55), 5.0)
			for i in 3:
				line(14 + i * 5, 26, 10 + i * 6, 36, RD, 2)
			disc(28.0, 23.0, 11.0, R2, 9.0)
			for i in 3:
				rect(22 + i * 5, 15, 2, 16, R3)
			disc(15.0, 21.0, 6.5, R3)
			disc(8.0, 17.0, 6.0, R2)
			rect(4, 15, 3, 2, RED)
			rect(8, 15, 2, 2, RED)
			rect(3, 8, 10, 3, GOLD)
			px(3, 6, GOLD)
			px(3, 7, GOLD)
			px(8, 6, GOLD)
			px(8, 7, GOLD)
			px(12, 6, GOLD)
			px(12, 7, GOLD)
			px(8, 9, RED)
	return finish()


# ================================================================ DEKOR
func prop(kind: String) -> Image:
	match kind:
		"drone":
			begin(11, 8)
			rect(0, 0, 11, 1, S1)
			rect(5, 1, 1, 2, S3)
			disc(5.5, 5.0, 4.0, Color("#ff6fb0"), 2.6)
			px(3, 5, EYE)
			px(4, 5, EYE)
		"drone_big":
			begin(15, 11)
			rect(0, 0, 15, 1, S1)
			rect(7, 1, 1, 2, S3)
			disc(7.5, 6.5, 6.0, Color("#a02a2a"), 4.0)
			rect(2, 6, 3, 2, RED)
			px(13, 9, S1)
			px(1, 9, S1)
		"turret":
			begin(14, 9)
			rect(1, 5, 12, 4, S3)
			rect(0, 8, 14, 1, D)
			disc(7.0, 4.5, 4.0, Color("#f0d24a"), 3.0)
			px(7, 3, EYE)
		"barrel":
			begin(12, 15)
			rect(1, 2, 10, 12, Color("#4d6b3a"))
			rect(1, 5, 10, 1, Color("#2c3d22"))
			rect(1, 10, 10, 1, Color("#2c3d22"))
			disc(6.0, 2.0, 5.0, Color("#6b8f50"), 1.6)
			rect(4, 7, 3, 2, Color("#ffd447"))
		"crate":
			begin(14, 13)
			rect(0, 0, 14, 13, Color("#8a5a32"))
			rect(1, 1, 12, 11, Color("#a06c3c"))
			line(1, 1, 12, 11, Color("#6a4224"), 2)
			rect(0, 0, 14, 1, Color("#6a4224"))
		"tires":
			begin(17, 13)
			disc(8.5, 9.5, 8.0, Color("#2a2a30"), 3.5)
			disc(8.5, 9.5, 3.0, Color("#16161a"), 1.2)
			disc(8.5, 4.5, 7.0, Color("#33333a"), 3.0)
			disc(8.5, 4.5, 2.6, Color("#16161a"), 1.0)
		"girder":
			begin(26, 8)
			rect(0, 0, 26, 2, R2)
			rect(0, 6, 26, 2, R2)
			rect(0, 2, 26, 4, R3)
			for i in 4:
				disc(3.5 + i * 6.5, 4.0, 1.2, RD)
	return finish()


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
