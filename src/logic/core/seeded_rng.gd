class_name SeededRng
extends RefCounted
# S8: dibungkus RandomNumberGenerator. setup(seed); randf(); randi_range(a,b); chance(p);
#   pick(arr); weighted_index(weights); shuffle(arr); to_dict() -> {"seed":int,"state":int}; from_dict(d).
# Tes: urutan sama untuk seed sama; simpan di tengah lalu pulihkan = lanjutan identik.

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(seed: int) -> void:
	_rng.seed = seed


func randf() -> float:
	return _rng.randf()


func randi_range(a: int, b: int) -> int:
	return _rng.randi_range(a, b)


func chance(p: float) -> bool:
	return _rng.randf() < p


func pick(arr: Array) -> Variant:
	if arr.is_empty():
		return null
	return arr[_rng.randi_range(0, arr.size() - 1)]


func weighted_index(weights: Array) -> int:
	var total: float = 0.0
	for w: Variant in weights:
		total += float(w)
	if total <= 0.0:
		return 0
	var roll: float = _rng.randf() * total
	var acc: float = 0.0
	for i: int in range(weights.size()):
		acc += float(weights[i])
		if roll < acc:
			return i
	return weights.size() - 1


func shuffle(arr: Array) -> void:
	for i: int in range(arr.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func to_dict() -> Dictionary:
	return {"seed": _rng.seed, "state": _rng.state}


func from_dict(d: Dictionary) -> void:
	_rng.seed = int(d.get("seed", 0))
	_rng.state = int(d.get("state", 0))
