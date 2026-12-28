class_name SeededRng
extends RefCounted
## Deterministic saveable PRNG (save key "rng").

var _seed: int = 1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(p_seed: int = 1) -> void:
	setup(p_seed)


func setup(p_seed: int) -> void:
	_seed = p_seed
	_rng.seed = p_seed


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


func to_dict() -> Dictionary:
	return {"seed": _seed, "state": _rng.state}


func from_dict(d: Dictionary) -> void:
	_seed = int(d.get("seed", 1))
	_rng.seed = _seed
	if d.has("state"):
		_rng.state = int(d.get("state", _rng.state))
