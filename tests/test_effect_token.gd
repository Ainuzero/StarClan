extends TestCase
## Unit tests for EffectToken parser.


func test_stat_tokens() -> void:
	var t1: EffectToken = EffectToken.parse("fuel+=10")
	assert_true(t1.valid, "fuel+=10 must be valid")
	assert_eq(t1.kind, &"stat")
	assert_eq(t1.target, &"fuel")
	assert_eq(t1.op, "+=")
	assert_eq(float(t1.value), 10.0)

	var t2: EffectToken = EffectToken.parse("credits-=50")
	assert_true(t2.valid)
	assert_eq(t2.kind, &"stat")
	assert_eq(t2.target, &"credits")
	assert_eq(t2.op, "-=")
	assert_eq(float(t2.value), 50.0)


func test_item_tokens() -> void:
	var t1: EffectToken = EffectToken.parse("item+=scrap:3")
	assert_true(t1.valid)
	assert_eq(t1.kind, &"item")
	assert_eq(t1.target, &"scrap")
	assert_eq(t1.op, "+=")
	assert_eq(int(t1.value), 3)

	var t2: EffectToken = EffectToken.parse("item-=besi:1")
	assert_true(t2.valid)
	assert_eq(t2.kind, &"item")
	assert_eq(t2.target, &"besi")
	assert_eq(t2.op, "-=")
	assert_eq(int(t2.value), 1)


func test_flag_and_counter_tokens() -> void:
	var tf: EffectToken = EffectToken.parse("flag=kejora_explored")
	assert_true(tf.valid)
	assert_eq(tf.kind, &"flag")
	assert_eq(tf.target, &"kejora_explored")
	assert_eq(tf.op, "=")

	var tc: EffectToken = EffectToken.parse("counter+=visits:1")
	assert_true(tc.valid)
	assert_eq(tc.kind, &"counter")
	assert_eq(tc.target, &"visits")
	assert_eq(int(tc.value), 1)


func test_quest_and_skill_tokens() -> void:
	var tq: EffectToken = EffectToken.parse("quest=mercusuar_kejora:advance")
	assert_true(tq.valid)
	assert_eq(tq.kind, &"quest")
	assert_eq(tq.target, &"mercusuar_kejora")
	assert_eq(str(tq.value), "advance")

	var ts: EffectToken = EffectToken.parse("skill+=engineering:25")
	assert_true(ts.valid)
	assert_eq(ts.kind, &"skill")
	assert_eq(ts.target, &"engineering")
	assert_eq(float(ts.value), 25.0)


func test_future_phase_tokens() -> void:
	var tr: EffectToken = EffectToken.parse("recruit=crew_elena")
	assert_true(tr.valid)
	assert_eq(tr.kind, &"recruit")
	assert_eq(tr.future_phase, 9)

	var ta: EffectToken = EffectToken.parse("affection+=crew_elena:2")
	assert_true(ta.valid)
	assert_eq(ta.kind, &"affection")
	assert_eq(ta.future_phase, 10)

	var tf: EffectToken = EffectToken.parse("faction+=solaria:5")
	assert_true(tf.valid)
	assert_eq(tf.kind, &"faction")
	assert_eq(tf.future_phase, 15)

	var tb: EffectToken = EffectToken.parse("battle=pirate_squadron")
	assert_true(tb.valid)
	assert_eq(tb.kind, &"battle")
	assert_eq(tb.future_phase, 16)


func test_invalid_tokens() -> void:
	var bad1: EffectToken = EffectToken.parse("")
	assert_false(bad1.valid)

	var bad2: EffectToken = EffectToken.parse("random_gibberish_without_operator")
	assert_false(bad2.valid)
