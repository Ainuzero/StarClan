class_name FuzzyFinder
extends RefCounted
## Single project-wide fuzzy search wrapper: uses Godot 4.8 FuzzySearch via ClassDB when available, with deterministic Damerau-Levenshtein fallback.

static var force_fallback: bool = false


static func search(query: String, targets: PackedStringArray, max_results: int = 10) -> Array[int]:
	var limit: int = maxi(0, max_results)
	if limit == 0 or targets.is_empty():
		return []

	var cleaned_query: String = query.strip_edges()
	if cleaned_query.is_empty():
		var initial: Array[int] = []
		for i: int in range(mini(limit, targets.size())):
			initial.append(i)
		return initial

	var fallback_hits: Array[int] = _fallback_search(cleaned_query, targets, limit)
	if fallback_hits.is_empty() or force_fallback or not ClassDB.class_exists(&"FuzzySearch"):
		return fallback_hits

	var native_hits: Array[int] = _search_godot_native(cleaned_query, targets, limit)
	var ranked_hits: Array[int] = []
	for idx: int in native_hits:
		if fallback_hits.has(idx):
			ranked_hits.append(idx)
	for idx: int in fallback_hits:
		if not ranked_hits.has(idx):
			ranked_hits.append(idx)
	return ranked_hits.slice(0, limit)


static func _search_godot_native(query: String, targets: PackedStringArray, max_results: int) -> Array[int]:
	var fs: Variant = ClassDB.instantiate(&"FuzzySearch")
	if fs == null or not (fs is Object):
		return []
	var fs_obj: Object = fs as Object
	fs_obj.set("case_sensitive", false)
	var raw_matches: Variant = fs_obj.call("search_all", query, targets)
	if not (raw_matches is Array):
		return []

	var out: Array[int] = []
	for m_v: Variant in (raw_matches as Array):
		if m_v is Object:
			var idx_v: Variant = (m_v as Object).get("original_index")
			if idx_v is int:
				var idx: int = int(idx_v)
				if idx >= 0 and idx < targets.size() and not out.has(idx):
					out.append(idx)
					if out.size() >= max_results:
						break
	return out


static func _fallback_search(query: String, targets: PackedStringArray, max_results: int) -> Array[int]:
	var norm_q: String = _normalize(query)
	var tokens: PackedStringArray = norm_q.split(" ", false)
	if tokens.is_empty():
		return []

	var scored: Array[Dictionary] = []
	for idx: int in range(targets.size()):
		var norm_t: String = _normalize(targets[idx])
		var score: int = _score_target(norm_q, tokens, norm_t)
		if score > 0:
			scored.append({"idx": idx, "score": score})

	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa: int = int(a["score"])
		var sb: int = int(b["score"])
		if sa != sb:
			return sa > sb
		return int(a["idx"]) < int(b["idx"])
	)

	var out: Array[int] = []
	for i: int in range(mini(max_results, scored.size())):
		out.append(int(scored[i]["idx"]))
	return out


static func _score_target(norm_q: String, tokens: PackedStringArray, norm_t: String) -> int:
	if norm_t.is_empty():
		return 0
	var words: PackedStringArray = norm_t.split(" ", false)
	var total_score: int = 0

	if norm_t == norm_q:
		total_score += 500
	elif norm_t.begins_with(norm_q):
		total_score += 260
	elif norm_t.contains(norm_q):
		total_score += 180

	for tok: String in tokens:
		var tok_best: int = _score_token(tok, norm_t, words)
		if tok_best <= 0:
			return 0
		total_score += tok_best

	# Mild preference for concise matches
	return maxi(1, total_score - mini(30, norm_t.length() / 4))


static func _score_token(tok: String, norm_t: String, words: PackedStringArray) -> int:
	var best: int = 0
	for w: String in words:
		if w == tok:
			best = maxi(best, 220)
		elif w.begins_with(tok):
			best = maxi(best, 165)
		elif w.contains(tok):
			best = maxi(best, 120)
		else:
			var max_dist: int = 1 if tok.length() <= 4 else 2
			var dist: int = _damerau_levenshtein(tok, w, max_dist)
			if dist <= max_dist:
				best = maxi(best, 110 - dist * 30)
			elif w.length() > tok.length():
				var pref: String = w.substr(0, mini(w.length(), tok.length() + 1))
				var pdist: int = _damerau_levenshtein(tok, pref, max_dist)
				if pdist <= max_dist:
					best = maxi(best, 95 - pdist * 28)

	if best == 0:
		var compact_t: String = norm_t.replace(" ", "")
		var sub_score: int = _subsequence_score(tok, compact_t)
		if sub_score > 0:
			best = maxi(best, sub_score)
	return best


static func _subsequence_score(needle: String, haystack: String) -> int:
	if needle.is_empty() or haystack.is_empty():
		return 0
	var ni: int = 0
	var consecutive: int = 0
	var bonus: int = 0
	for hi: int in range(haystack.length()):
		if ni >= needle.length():
			break
		if haystack[hi] == needle[ni]:
			ni += 1
			consecutive += 1
			bonus += consecutive * 4
		else:
			consecutive = 0
	if ni < needle.length():
		return 0
	return 35 + bonus - (haystack.length() - needle.length())


static func _damerau_levenshtein(a: String, b: String, limit: int = 2) -> int:
	var la: int = a.length()
	var lb: int = b.length()
	if absi(la - lb) > limit + 1:
		return limit + 1
	if la == 0:
		return lb
	if lb == 0:
		return la

	var prev2: Array[int] = []
	var prev1: Array[int] = []
	var curr: Array[int] = []
	prev2.resize(lb + 1)
	prev1.resize(lb + 1)
	curr.resize(lb + 1)

	for j: int in range(lb + 1):
		prev1[j] = j

	for i: int in range(1, la + 1):
		curr[0] = i
		var row_min: int = curr[0]
		for j: int in range(1, lb + 1):
			var cost: int = 0 if a[i - 1] == b[j - 1] else 1
			var del_v: int = prev1[j] + 1
			var ins_v: int = curr[j - 1] + 1
			var sub_v: int = prev1[j - 1] + cost
			var val: int = mini(mini(del_v, ins_v), sub_v)
			if i > 1 and j > 1 and a[i - 1] == b[j - 2] and a[i - 2] == b[j - 1]:
				val = mini(val, prev2[j - 2] + 1)
			curr[j] = val
			row_min = mini(row_min, val)
		if row_min > limit + 1:
			return limit + 1
		for k: int in range(lb + 1):
			prev2[k] = prev1[k]
			prev1[k] = curr[k]
	return prev1[lb]


static func _normalize(s: String) -> String:
	var out: String = s.to_lower()
	out = out.replace("_", " ").replace("-", " ").replace(".", " ")
	var pairs: Dictionary = {
		"á": "a", "à": "a", "â": "a", "ä": "a", "ã": "a",
		"é": "e", "è": "e", "ê": "e", "ë": "e",
		"í": "i", "ì": "i", "î": "i", "ï": "i",
		"ó": "o", "ò": "o", "ô": "o", "ö": "o", "õ": "o",
		"ú": "u", "ù": "u", "û": "u", "ü": "u",
		"ñ": "n", "ç": "c",
	}
	for k: Variant in pairs.keys():
		out = out.replace(str(k), str(pairs[k]))
	return out.strip_edges()
