class_name CharacterAppearance
extends RefCounted
## Runtime palette compositor for the LPC-derived Ryu sheet.
const SOURCE := "res://assets/art/characters/ryu/ryu_sheet.png"
const HAIR_RAMPS := {
	"Midnight":[Color8(0,0,0),Color8(8,10,10),Color8(16,20,20),Color8(28,34,34),Color8(49,49,62),Color8(74,80,87)],
	"Chestnut":[Color8(22,10,6),Color8(42,20,12),Color8(67,35,20),Color8(94,53,29),Color8(128,82,48),Color8(170,119,73)],
	"Ash":[Color8(25,27,33),Color8(42,46,54),Color8(65,70,80),Color8(91,98,110),Color8(126,134,146),Color8(166,174,186)],
	"Sand":[Color8(58,38,16),Color8(88,60,22),Color8(122,85,31),Color8(158,113,43),Color8(194,145,66),Color8(226,185,105)]}
const SKIN_RAMPS := {
	"Warm":[Color8(80,55,52),Color8(120,89,70),Color8(147,104,73),Color8(186,132,84),Color8(199,147,95)],
	"Tan":[Color8(58,38,31),Color8(98,62,43),Color8(130,83,54),Color8(170,115,73),Color8(194,140,91)],
	"Deep":[Color8(43,29,27),Color8(79,49,38),Color8(111,69,49),Color8(145,94,65),Color8(173,121,86)],
	"Porcelain":[Color8(105,76,73),Color8(153,115,100),Color8(181,137,116),Color8(213,174,153),Color8(229,199,183)]}
const SUIT_RAMPS := {
	"Navy":[Color8(8,7,11),Color8(14,12,18),Color8(20,18,26),Color8(26,24,32),Color8(30,28,37),Color8(43,41,52),Color8(51,48,60),Color8(85,80,95)],
	"Teal":[Color8(5,24,29),Color8(8,42,48),Color8(12,61,68),Color8(17,82,91),Color8(28,106,113),Color8(39,130,137),Color8(59,157,162),Color8(111,199,198)],
	"Burgundy":[Color8(29,7,14),Color8(49,10,21),Color8(69,16,29),Color8(91,22,38),Color8(112,31,48),Color8(137,45,60),Color8(164,66,77),Color8(202,112,119)],
	"Ivory":[Color8(44,43,41),Color8(67,66,62),Color8(91,90,84),Color8(119,118,109),Color8(145,145,136),Color8(172,172,162),Color8(203,202,190),Color8(235,232,215)]}
const ACCENTS := {"Cyan":Color8(35,210,220),"Amber":Color8(240,166,55),"Rose":Color8(224,104,135),"Lime":Color8(160,210,100)}
const HAIR_SOURCE := [Color8(0,0,0),Color8(8,10,10),Color8(16,20,20),Color8(28,34,34),Color8(49,49,62),Color8(74,80,87)]
const SKIN_SOURCE := [Color8(80,55,52),Color8(120,89,70),Color8(147,104,73),Color8(186,132,84),Color8(199,147,95)]
const SUIT_SOURCE := [Color8(8,7,11),Color8(14,12,18),Color8(20,18,26),Color8(26,24,32),Color8(30,28,37),Color8(43,41,52),Color8(51,48,60),Color8(85,80,95)]
const ACCENT_SOURCE := [Color8(28,9,10),Color8(42,15,16),Color8(69,22,21),Color8(94,31,28),Color8(122,42,35),Color8(142,51,42),Color8(168,69,57),Color8(194,90,76),Color8(224,138,118)]

static func make_texture(look: Dictionary) -> Texture2D:
	var source := load(SOURCE) as Texture2D
	if source == null:
		push_warning("CharacterAppearance: sheet karakter tidak ditemukan.")
		return null
	var img: Image = source.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed() and img.decompress() != OK:
		push_warning("CharacterAppearance: tidak bisa membuka sheet karakter untuk recolor.")
		return null
	var hair: Array = HAIR_RAMPS.get(str(look.get("hair","Midnight")), HAIR_RAMPS["Midnight"])
	var skin: Array = SKIN_RAMPS.get(str(look.get("skin","Warm")), SKIN_RAMPS["Warm"])
	var suit: Array = SUIT_RAMPS.get(str(look.get("suit","Navy")), SUIT_RAMPS["Navy"])
	var accent: Color = ACCENTS.get(str(look.get("accent","Cyan")), ACCENTS["Cyan"])
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			var c := img.get_pixel(x,y)
			if c.a <= 0.01: continue
			var rgb := Color8(roundi(c.r*255.0),roundi(c.g*255.0),roundi(c.b*255.0))
			var idx := HAIR_SOURCE.find(rgb)
			if idx >= 0:
				var h: Color = hair[idx]
				img.set_pixel(x,y,Color(h.r,h.g,h.b,c.a))
				continue
			idx = SKIN_SOURCE.find(rgb)
			if idx >= 0:
				var sk: Color = skin[idx]
				img.set_pixel(x,y,Color(sk.r,sk.g,sk.b,c.a))
				continue
			idx = SUIT_SOURCE.find(rgb)
			if idx >= 0:
				var cl: Color = suit[idx]
				img.set_pixel(x,y,Color(cl.r,cl.g,cl.b,c.a))
				continue
			idx = ACCENT_SOURCE.find(rgb)
			if idx >= 0:
				img.set_pixel(x,y,Color(accent.r,accent.g,accent.b,c.a))
	return ImageTexture.create_from_image(img)
