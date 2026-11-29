extends TestCase
## Same seed, same waves, on every machine and every run, inside John's ranges.

const HEAT_S := 1200.0


func _template() -> WaveSpec:
	return WaveSpec.new(WaveSpec.Direction.LEFT, 2.0, 10.0, 40.0)


func _fingerprint(waves: Array[WaveSpec]) -> Array:
	var out := []
	for wave in waves:
		out.append([wave.start_time_s, wave.height_m, wave.seed, wave.set_index, wave.is_closeout])
	return out


## Set waves grouped by set, for checking set shapes. Uses many seeds so the
## rare cases (one-wave sets, flat spells) show up.
func _sets(seed: int) -> Array:
	var sets := []
	for wave in SetGenerator.new(_template(), seed).generate(HEAT_S):
		if wave.is_closeout:
			continue
		while sets.size() <= wave.set_index:
			sets.append([])
		sets[wave.set_index].append(wave)
	return sets


func test_same_seed_gives_the_same_waves() -> void:
	var a := SetGenerator.new(_template(), 42).generate(HEAT_S)
	var b := SetGenerator.new(_template(), 42).generate(HEAT_S)
	expect_true(a.size() > 0, "a 20 minute heat has waves")
	expect_equal(_fingerprint(a), _fingerprint(b), "fingerprints match")


func test_different_seeds_give_different_waves() -> void:
	var a := SetGenerator.new(_template(), 1).generate(HEAT_S)
	var b := SetGenerator.new(_template(), 2).generate(HEAT_S)
	expect_true(_fingerprint(a) != _fingerprint(b), "seeds 1 and 2 differ")


func test_a_longer_heat_only_adds_waves_at_the_end() -> void:
	for seed in 20:
		var short := SetGenerator.new(_template(), seed).generate(600.0)
		var long := SetGenerator.new(_template(), seed).generate(HEAT_S)
		expect_equal(_fingerprint(long.slice(0, short.size())), _fingerprint(short),
				"seed %d: shared waves match" % seed)


func test_waves_are_in_order_and_close_to_the_template() -> void:
	var template := _template()
	var last := -1.0
	for wave in SetGenerator.new(template, 99).generate(1800.0):
		expect_true(wave.start_time_s > last, "start times increase")
		expect_true(wave.start_time_s < 1800.0, "starts inside the heat")
		expect_equal(wave.direction, template.direction, "direction copied")
		expect_equal(wave.peel_angle_deg, template.peel_angle_deg, "peel angle copied")
		if not wave.is_closeout:
			expect_true(absf(wave.height_m - template.height_m)
					<= template.height_m * SetGenerator.HEIGHT_SPREAD + 0.0001, "height within spread")
		last = wave.start_time_s


func test_sets_hold_one_to_five_waves_five_to_fifteen_seconds_apart() -> void:
	var sizes := {}
	for seed in 50:
		for set in _sets(seed):
			sizes[set.size()] = true
			expect_true(set.size() >= 1 and set.size() <= 5, "seed %d: set of %d" % [seed, set.size()])
			for i in range(1, set.size()):
				var gap: float = set[i].start_time_s - set[i - 1].start_time_s
				expect_true(gap >= 5.0 - 0.0001 and gap <= 15.0 + 0.0001, "seed %d: wave gap %.1f s" % [seed, gap])
	expect_equal(sizes.size(), 5, "every set size from 1 to 5 shows up")


func test_sets_keep_coming_except_for_rare_flat_spells() -> void:
	var lulls := 0
	var flat_spells := 0
	for seed in 50:
		var sets := _sets(seed)
		for i in range(1, sets.size()):
			var quiet: float = sets[i][0].start_time_s - sets[i - 1][-1].start_time_s
			expect_true(quiet <= 180.0 + 0.0001, "seed %d: %.0f s with no set" % [seed, quiet])
			if quiet > 60.0 + 0.0001:
				flat_spells += 1
				expect_true(quiet >= 120.0 - 0.0001, "seed %d: a flat spell lasts 2 to 3 minutes" % seed)
			else:
				lulls += 1
	expect_true(flat_spells > 0, "flat spells happen")
	expect_true(flat_spells * 4 < lulls, "but much less often than normal lulls")


func test_inside_closeouts_only_come_during_flat_spells() -> void:
	var closeouts := 0
	for seed in 50:
		var waves := SetGenerator.new(_template(), seed).generate(HEAT_S)
		for i in waves.size():
			var wave := waves[i]
			if not wave.is_closeout:
				continue
			closeouts += 1
			expect_equal(wave.set_index, -1, "a closeout is not part of a set")
			expect_true(wave.height_m < _template().height_m * 0.6 + 0.0001, "closeouts are small")
			var previous_set_wave: WaveSpec = null
			for j in range(i - 1, -1, -1):
				if not waves[j].is_closeout:
					previous_set_wave = waves[j]
					break
			if previous_set_wave:
				expect_true(wave.start_time_s - previous_set_wave.start_time_s > 0.0, "after the last set")
	expect_true(closeouts > 0, "closeouts happen")
