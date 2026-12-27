class_name PropFacing
extends RefCounted
# Arah gambar prop menurut dinding yang ditempelinya.
# dinding atas -> front, bawah -> back, kiri -> right, kanan -> left.

const NONE: StringName = &""


static func view_for(layout: ShipLayout, cell: Vector2i, footprint: Vector2i) -> StringName:
	var top: bool = _wall_row(layout, cell + Vector2i(0, -1), footprint.x)
	var bottom: bool = _wall_row(layout, cell + Vector2i(0, footprint.y), footprint.x)
	var left: bool = _wall_column(layout, cell + Vector2i(-1, 0), footprint.y)
	var right: bool = _wall_column(layout, cell + Vector2i(footprint.x, 0), footprint.y)
	var side: StringName = NONE
	if left:
		side = &"right"
	elif right:
		side = &"left"
	# di sudut: prop yang memanjang ke bawah mengikuti dinding samping
	if side != NONE and (footprint.y > footprint.x or not (top or bottom)):
		return side
	if top:
		return &"front"
	if bottom:
		return &"back"
	return NONE


static func _wall_row(layout: ShipLayout, start: Vector2i, length: int) -> bool:
	for i: int in length:
		if layout.is_walkable(start + Vector2i(i, 0)):
			return false
	return true


static func _wall_column(layout: ShipLayout, start: Vector2i, length: int) -> bool:
	for i: int in length:
		if layout.is_walkable(start + Vector2i(0, i)):
			return false
	return true
