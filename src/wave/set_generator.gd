class_name SetGenerator
extends RefCounted
## Turns one seed into the same sequence of waves on every machine.
##
## Waves arrive in sets: a few waves one swell period apart, then a quiet lull.
## Every wave copies the template's shape and varies a little in height, so a
## seed plus a template is all the host ever needs to send for a whole heat.
##
## A longer duration only adds waves at the end: the first N waves are the same
## whatever duration is asked for, so a heat can be extended without reshuffling.

const MIN_WAVES_PER_SET := 3
const MAX_WAVES_PER_SET := 6
## Quiet time between the last wave of one set and the first of the next.
const MIN_LULL_S := 60.0
const MAX_LULL_S := 240.0
## Each wave's height is the template height times 1 +/- this.
const HEIGHT_SPREAD := 0.2
## Waves inside a set arrive one period apart, give or take this fraction.
const PERIOD_JITTER := 0.1

var template: WaveSpec
var seed: int


func _init(p_template: WaveSpec, p_seed: int) -> void:
	template = p_template
	seed = p_seed


## Every wave that starts breaking before duration_s, in time order.
func generate(duration_s: float) -> Array[WaveSpec]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var waves: Array[WaveSpec] = []
	# The first set shows up soon, so nobody waits a full lull at the start.
	var t := rng.randf_range(0.0, template.period_s * 2.0)
	while t < duration_s:
		var waves_in_set := rng.randi_range(MIN_WAVES_PER_SET, MAX_WAVES_PER_SET)
		for i in waves_in_set:
			if t >= duration_s:
				return waves
			waves.append(_wave_at(t, rng))
			t += template.period_s * rng.randf_range(1.0 - PERIOD_JITTER, 1.0 + PERIOD_JITTER)
		t += rng.randf_range(MIN_LULL_S, MAX_LULL_S)
	return waves


func _wave_at(start_time_s: float, rng: RandomNumberGenerator) -> WaveSpec:
	var wave := WaveSpec.new(
			template.direction,
			template.height_m * rng.randf_range(1.0 - HEIGHT_SPREAD, 1.0 + HEIGHT_SPREAD),
			template.period_s,
			template.peel_angle_deg,
			start_time_s,
			rng.randi())
	wave.hollowness = template.hollowness
	return wave
