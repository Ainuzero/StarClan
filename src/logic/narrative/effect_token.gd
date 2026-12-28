class_name EffectToken
extends RefCounted
## Parsed representation of a DSL effect string.

const VALID_STATS: Array[StringName] = [
	&"fuel", &"oxygen", &"hull",
	&"stamina", &"kenyang", &"kebersihan", &"stres", &"moral",
	&"credits"
]

var valid: bool = false
var kind: StringName = &""
var target: StringName = &""
var op: String = ""
var value: Variant = null
var raw: String = ""
var future_phase: int = 0


static func parse(token_str: String) -> EffectToken:
	var tok: EffectToken = EffectToken.new()
	tok.raw = token_str.strip_edges()
	var raw: String = tok.raw
	if raw.is_empty():
		return tok

	# Check operators in order: +=, -=, =
	if raw.contains("+="):
		tok.op = "+="
		var parts: PackedStringArray = raw.split("+=", false, 1)
		if parts.size() != 2:
			return tok
		_parse_kv(tok, parts[0].strip_edges(), parts[1].strip_edges(), "+=")
	elif raw.contains("-="):
		tok.op = "-="
		var parts: PackedStringArray = raw.split("-=", false, 1)
		if parts.size() != 2:
			return tok
		_parse_kv(tok, parts[0].strip_edges(), parts[1].strip_edges(), "-=")
	elif raw.contains("="):
		tok.op = "="
		var parts: PackedStringArray = raw.split("=", false, 1)
		if parts.size() != 2:
			return tok
		_parse_kv(tok, parts[0].strip_edges(), parts[1].strip_edges(), "=")

	return tok


static func _parse_kv(tok: EffectToken, lhs: String, rhs: String, op_str: String) -> void:
	# 1. Stat (fuel+=10, credits-=50, moral+=5)
	var lhs_sn: StringName = StringName(lhs)
	if VALID_STATS.has(lhs_sn):
		if rhs.is_valid_float():
			tok.valid = true
			tok.kind = &"stat"
			tok.target = lhs_sn
			tok.value = float(rhs)
		return

	# 2. item+=id:qty or item-=id:qty
	if lhs == "item":
		tok.kind = &"item"
		if rhs.contains(":"):
			var sub: PackedStringArray = rhs.split(":", false, 1)
			tok.target = StringName(sub[0].strip_edges())
			tok.value = maxi(1, int(sub[1].strip_edges()))
		else:
			tok.target = StringName(rhs.strip_edges())
			tok.value = 1
		tok.valid = not String(tok.target).is_empty()
		return

	# 3. flag=id or flag-=id
	if lhs == "flag":
		tok.kind = &"flag"
		tok.target = StringName(rhs.strip_edges())
		tok.valid = not String(tok.target).is_empty()
		return

	# 4. counter+=id:n or counter-=id:n
	if lhs == "counter":
		tok.kind = &"counter"
		if rhs.contains(":"):
			var sub: PackedStringArray = rhs.split(":", false, 1)
			tok.target = StringName(sub[0].strip_edges())
			tok.value = int(sub[1].strip_edges())
		else:
			tok.target = StringName(rhs.strip_edges())
			tok.value = 1
		tok.valid = not String(tok.target).is_empty()
		return

	# 5. time+=minutes
	if lhs == "time":
		if rhs.is_valid_float():
			tok.valid = true
			tok.kind = &"time"
			tok.target = &"minutes"
			tok.value = float(rhs)
		return

	# 6. skill+=name:xp
	if lhs == "skill":
		tok.kind = &"skill"
		if rhs.contains(":"):
			var sub: PackedStringArray = rhs.split(":", false, 1)
			tok.target = StringName(sub[0].strip_edges())
			tok.value = float(sub[1].strip_edges())
			tok.valid = not String(tok.target).is_empty()
		return

	# 7. quest=id:action (start|advance|complete)
	if lhs == "quest":
		tok.kind = &"quest"
		if rhs.contains(":"):
			var sub: PackedStringArray = rhs.split(":", false, 1)
			tok.target = StringName(sub[0].strip_edges())
			tok.value = sub[1].strip_edges()
			tok.valid = not String(tok.target).is_empty()
		return

	# 8. unlock=recipe:id
	if lhs == "unlock":
		tok.kind = &"unlock"
		if rhs.begins_with("recipe:"):
			tok.target = &"recipe"
			tok.value = StringName(rhs.substr(7).strip_edges())
			tok.valid = not String(tok.value).is_empty()
		else:
			tok.target = &"unknown"
			tok.value = rhs
			tok.valid = true
		return

	# 9. goto=node_id
	if lhs == "goto":
		tok.kind = &"goto"
		tok.target = StringName(rhs.strip_edges())
		tok.valid = not String(tok.target).is_empty()
		return

	# 10. start_event=event_id
	if lhs == "start_event":
		tok.kind = &"start_event"
		tok.target = StringName(rhs.strip_edges())
		tok.valid = not String(tok.target).is_empty()
		return

	# 11. toast=loc_key
	if lhs == "toast":
		tok.kind = &"toast"
		tok.target = StringName(rhs.strip_edges())
		tok.valid = not String(tok.target).is_empty()
		return

	# 12. Future phase: recruit=crew_id (Phase 09)
	if lhs == "recruit":
		tok.kind = &"recruit"
		tok.target = StringName(rhs.strip_edges())
		tok.future_phase = 9
		tok.valid = not String(tok.target).is_empty()
		return

	# 13. Future phase: affection+=crew_id:n (Phase 10)
	if lhs == "affection":
		tok.kind = &"affection"
		tok.future_phase = 10
		if rhs.contains(":"):
			var sub: PackedStringArray = rhs.split(":", false, 1)
			tok.target = StringName(sub[0].strip_edges())
			tok.value = int(sub[1].strip_edges())
		else:
			tok.target = StringName(rhs.strip_edges())
			tok.value = 1
		tok.valid = not String(tok.target).is_empty()
		return

	# 14. Future phase: faction+=id:n (Phase 15)
	if lhs == "faction":
		tok.kind = &"faction"
		tok.future_phase = 15
		if rhs.contains(":"):
			var sub: PackedStringArray = rhs.split(":", false, 1)
			tok.target = StringName(sub[0].strip_edges())
			tok.value = int(sub[1].strip_edges())
		else:
			tok.target = StringName(rhs.strip_edges())
			tok.value = 1
		tok.valid = not String(tok.target).is_empty()
		return

	# 15. Future phase: battle=enemy_group_id (Phase 16)
	if lhs == "battle":
		tok.kind = &"battle"
		tok.target = StringName(rhs.strip_edges())
		tok.future_phase = 16
		tok.valid = not String(tok.target).is_empty()
		return
