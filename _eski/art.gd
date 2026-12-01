extends RefCounted

const PALETTE := {
	".": Color.TRANSPARENT, "k": Color("#0b101c"), "d": Color("#223047"),
	"s": Color("#4c6478"), "l": Color("#829bac"), "w": Color("#ddf4f1"),
	"m": Color("#65efd0"), "g": Color("#268f82"), "a": Color("#ffc479"),
	"o": Color("#eb795a"), "r": Color("#a44357"), "p": Color("#b4a2ff")
}
const ROBOTS := [
	["...kkkkkk...","..kssssssk..",".klsdwdslsk.","klsmmmmmsssk","kssgggggsssk","klsssssssssk","klddsssddsk",".kddkkddk...","..kk..kk...."],
	["....kkk.....","...kslsk....","..ksmmsskkk.","..kdggslwaak",".kslssskkkk.","ksdddssk....","kssssssk....",".kdkkdk....","..kk.kk....."],
	["....k.......","...kmk......","..klllk.....",".ksmmmsk....","kksgggskkk..","kpkswskpkk..","..ksssk.....","..kd.dk.....","..kk.kk....."]
]
const DRONE := ["...kkk...","..krrrk..",".krorork.","kroaaorkk","krrrrrrrk",".kdkdkdk.","..k...k.."]
const BOSS := ["...kkkkkkk...","..krororork..",".krrolworrk..","krrooaaorrrk.","krraaaaorrrk.","krrrorrroork.",".krddrddrrk..","..kkk.kkk...."]

static func texture(rows: Array) -> ImageTexture:
	var width := 0
	for line in rows:
		width = maxi(width, line.length())
	var img := Image.create_empty(width, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			img.set_pixel(x, y, PALETTE.get(line[x], Color.TRANSPARENT))
	return ImageTexture.create_from_image(img)
