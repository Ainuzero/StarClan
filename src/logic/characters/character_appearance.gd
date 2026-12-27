class_name CharacterAppearance
extends RefCounted
## Palette-preserving live recolor for the LPC-derived Ryu sheet.
const SOURCE := "res://assets/art/characters/ryu/ryu_sheet.png"
const HAIR_SOURCE := [Color8(0,0,0),Color8(8,10,10),Color8(16,20,20),Color8(28,34,34),Color8(49,49,62),Color8(74,80,87)]
const SKIN_SOURCE := [Color8(80,55,52),Color8(120,89,70),Color8(147,104,73),Color8(186,132,84),Color8(199,147,95)]
const SUIT_SOURCE := [Color8(8,7,11),Color8(14,12,18),Color8(20,18,26),Color8(26,24,32),Color8(30,28,37),Color8(43,41,52),Color8(51,48,60),Color8(85,80,95)]
const ARMOR_SOURCE := [Color8(28,9,10),Color8(42,15,16),Color8(69,22,21),Color8(94,31,28),Color8(122,42,35),Color8(142,51,42),Color8(168,69,57),Color8(194,90,76),Color8(224,138,118)]
const DEFAULT_COLORS := {
	"hair_color": Color("#252b38"),
	"skin_color": Color("#bd896b"),
	"suit_color": Color("#263b59"),
	"armor_color": Color("#27aebd")
}

static func _ramp(source: Array, base: Color) -> Array[Color]:
	var result: Array[Color] = []
	var middle: float = maxf(0.08, source[int(source.size() / 2)].v)
	for source_color: Color in source:
		var ratio: float = source_color.v / middle
		var value: float = clampf(base.v * ratio, 0.025, 1.0)
		result.append(Color.from_hsv(base.h, base.s, value, 1.0))
	return result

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
	var hair_base: Color = look.get("hair_color", DEFAULT_COLORS["hair_color"])
	var skin_base: Color = look.get("skin_color", DEFAULT_COLORS["skin_color"])
	var suit_base: Color = look.get("suit_color", DEFAULT_COLORS["suit_color"])
	var armor_base: Color = look.get("armor_color", DEFAULT_COLORS["armor_color"])
	var hair_ramp: Array[Color] = _ramp(HAIR_SOURCE, hair_base)
	var skin_ramp: Array[Color] = _ramp(SKIN_SOURCE, skin_base)
	var suit_ramp: Array[Color] = _ramp(SUIT_SOURCE, suit_base)
	var armor_ramp: Array[Color] = _ramp(ARMOR_SOURCE, armor_base)
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.a <= 0.01:
				continue
			var rgb := Color8(roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0))
			var idx: int = HAIR_SOURCE.find(rgb)
			if idx >= 0:
				var h: Color = hair_ramp[idx]
				img.set_pixel(x, y, Color(h.r, h.g, h.b, c.a))
				continue
			idx = SKIN_SOURCE.find(rgb)
			if idx >= 0:
				var sk: Color = skin_ramp[idx]
				img.set_pixel(x, y, Color(sk.r, sk.g, sk.b, c.a))
				continue
			idx = SUIT_SOURCE.find(rgb)
			if idx >= 0:
				var suit: Color = suit_ramp[idx]
				img.set_pixel(x, y, Color(suit.r, suit.g, suit.b, c.a))
				continue
			idx = ARMOR_SOURCE.find(rgb)
			if idx >= 0:
				var armor: Color = armor_ramp[idx]
				img.set_pixel(x, y, Color(armor.r, armor.g, armor.b, c.a))
	return ImageTexture.create_from_image(img)
