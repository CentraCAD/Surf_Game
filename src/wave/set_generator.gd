class_name SetGenerator
extends RefCounted
## Turns one seed into the same sequence of waves on every machine.
##
## Real sets can't be predicted, so the game doesn't pretend: it draws each set
## from the ranges John knows from the water, keeps the sets coming, and every
## so often lets the ocean go flat for a couple of minutes with a few inside
## closeouts to keep people honest. Every wave copies the template's shape and
## varies a little in height, so a seed plus a template is all the host ever
## needs to send for a whole heat.
##
## A longer duration only adds waves at the end: the first N waves are the same
## whatever duration is asked for, so a heat can be extended without reshuffling.
##
## Later, tide, swell build and wind will move the template over the heat; the
## ranges here stay the same.

const MIN_WAVES_PER_SET := 1
const MAX_WAVES_PER_SET := 5
## Seconds between waves inside a set: the swell period, give or take, but
## never outside what John sees in the water.
const MIN_WAVE_GAP_S := 5.0
const MAX_WAVE_GAP_S := 15.0
const WAVE_GAP_JITTER := 0.3
## Time from the last wave of one set to the first of the next. Capped at a
## minute: in the game, the sets keep coming. Never shorter than a wave gap,
## or the two sets would merge into one.
const MIN_LULL_S := MIN_WAVE_GAP_S
const MAX_LULL_S := 60.0
## Now and then the lull becomes a flat spell instead.
const FLAT_SPELL_CHANCE := 0.12
const MIN_FLAT_SPELL_S := 120.0
const MAX_FLAT_SPELL_S := 180.0
const MAX_CLOSEOUTS_PER_FLAT_SPELL := 3
## Inside closeouts are this fraction of the template height.
const MIN_CLOSEOUT_SCALE := 0.3
const MAX_CLOSEOUT_SCALE := 0.6
## Each set wave's height is the template height times 1 +/- this.
const HEIGHT_SPREAD := 0.2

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
	# The first set shows up soon, so nobody waits at the start of a heat.
	var t := rng.randf_range(0.0, template.period_s)
	var set_index := 0
	while t < duration_s:
		var waves_in_set := rng.randi_range(MIN_WAVES_PER_SET, MAX_WAVES_PER_SET)
		for i in waves_in_set:
			if t >= duration_s:
				return waves
			waves.append(_set_wave(t, set_index, rng))
			if i < waves_in_set - 1:
				t += _wave_gap(rng)
		set_index += 1
		if rng.randf() < FLAT_SPELL_CHANCE:
			t = _flat_spell(t, duration_s, waves, rng)
		else:
			t += rng.randf_range(MIN_LULL_S, MAX_LULL_S)
	return waves


## Seconds from one wave of a set to the next.
func _wave_gap(rng: RandomNumberGenerator) -> float:
	var gap := template.period_s * rng.randf_range(1.0 - WAVE_GAP_JITTER, 1.0 + WAVE_GAP_JITTER)
	return clampf(gap, MIN_WAVE_GAP_S, MAX_WAVE_GAP_S)


## Fills a flat spell after time t with a few inside closeouts and returns when
## the next set arrives.
func _flat_spell(t: float, duration_s: float, waves: Array[WaveSpec], rng: RandomNumberGenerator) -> float:
	var length := rng.randf_range(MIN_FLAT_SPELL_S, MAX_FLAT_SPELL_S)
	var closeouts := rng.randi_range(1, MAX_CLOSEOUTS_PER_FLAT_SPELL)
	var times: Array[float] = []
	for i in closeouts:
		times.append(t + rng.randf_range(MIN_WAVE_GAP_S, length - MIN_WAVE_GAP_S))
	times.sort()
	for time in times:
		if time < duration_s:
			waves.append(_closeout(time, rng))
	return t + length


func _set_wave(start_time_s: float, set_index: int, rng: RandomNumberGenerator) -> WaveSpec:
	var wave := _copy_template(start_time_s,
			template.height_m * rng.randf_range(1.0 - HEIGHT_SPREAD, 1.0 + HEIGHT_SPREAD), rng)
	wave.set_index = set_index
	return wave


func _closeout(start_time_s: float, rng: RandomNumberGenerator) -> WaveSpec:
	var wave := _copy_template(start_time_s,
			template.height_m * rng.randf_range(MIN_CLOSEOUT_SCALE, MAX_CLOSEOUT_SCALE), rng)
	wave.is_closeout = true
	return wave


func _copy_template(start_time_s: float, height_m: float, rng: RandomNumberGenerator) -> WaveSpec:
	var wave := WaveSpec.new(
			template.direction,
			height_m,
			template.period_s,
			template.peel_angle_deg,
			start_time_s,
			rng.randi())
	wave.hollowness = template.hollowness
	return wave
