extends TestCase
## Same seed, same waves, on every machine and every run.


func _template() -> WaveSpec:
	return WaveSpec.new(WaveSpec.Direction.LEFT, 2.0, 12.0, 40.0)


func _fingerprint(waves: Array[WaveSpec]) -> Array:
	var out := []
	for wave in waves:
		out.append([wave.start_time_s, wave.height_m, wave.seed])
	return out


func test_same_seed_gives_the_same_waves() -> void:
	var a := SetGenerator.new(_template(), 42).generate(1200.0)
	var b := SetGenerator.new(_template(), 42).generate(1200.0)
	expect_true(a.size() > 0, "a 20 minute heat has waves")
	expect_equal(_fingerprint(a), _fingerprint(b), "fingerprints match")


func test_different_seeds_give_different_waves() -> void:
	var a := SetGenerator.new(_template(), 1).generate(1200.0)
	var b := SetGenerator.new(_template(), 2).generate(1200.0)
	expect_true(_fingerprint(a) != _fingerprint(b), "seeds 1 and 2 differ")


func test_a_longer_heat_only_adds_waves_at_the_end() -> void:
	var short := SetGenerator.new(_template(), 7).generate(600.0)
	var long := SetGenerator.new(_template(), 7).generate(1200.0)
	expect_true(long.size() >= short.size(), "longer heat has at least as many waves")
	expect_equal(_fingerprint(long.slice(0, short.size())), _fingerprint(short), "shared waves match")


func test_waves_are_in_order_inside_the_heat_and_close_to_the_template() -> void:
	var template := _template()
	var waves := SetGenerator.new(template, 99).generate(1800.0)
	var last := -1.0
	for wave in waves:
		expect_true(wave.start_time_s > last, "start times increase")
		expect_true(wave.start_time_s < 1800.0, "starts inside the heat")
		expect_true(absf(wave.height_m - template.height_m) <= template.height_m * SetGenerator.HEIGHT_SPREAD + 0.0001,
				"height within spread")
		expect_equal(wave.direction, template.direction, "direction copied")
		expect_equal(wave.peel_angle_deg, template.peel_angle_deg, "peel angle copied")
		last = wave.start_time_s
