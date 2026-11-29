class_name WaveModel
extends RefCounted
## Pure, deterministic wave math: the same WaveSpec and time give the same
## answer on every machine. No nodes, no rendering, no randomness.
##
## Coordinates: x runs along the wave's breaking line (down the line is the
## direction the wave peels), in meters, with x = 0 where the wave first breaks.
##
## The timing model comes from surf science (Hutt, Black and Mead, 2001):
##   celerity        c       = sqrt(g * h_b)        (shallow-water wave speed)
##   peel speed      v_peel  = c / tan(alpha)       (how fast the lip runs down the line)
##   surfer speed    v_surf  = c / sin(alpha)       (speed needed to stay in the pocket)
## where h_b is the depth the wave breaks in and alpha is the peel angle.

const GRAVITY := 9.81
## Breaker index: waves break when height reaches about 0.78 of the depth.
const BREAKER_INDEX := 0.78
## The pocket extends this many wave heights ahead of the peel point.
const POCKET_LENGTH_IN_HEIGHTS := 1.5
## Beyond this many wave heights ahead, the surfer is out on the shoulder.
const SHOULDER_START_IN_HEIGHTS := 5.0

var spec: WaveSpec


func _init(p_spec: WaveSpec) -> void:
	spec = p_spec


## Water depth at the break, in meters.
func breaking_depth_m() -> float:
	return spec.height_m / BREAKER_INDEX


## Speed of the wave toward the beach, in m/s.
func celerity() -> float:
	return sqrt(GRAVITY * breaking_depth_m())


## Speed of the breaking point down the line, in m/s. This is John's "timing".
## A high peel speed is what surfers call a quick wave (not a fast one: in
## surfing, "fast" means the next wave comes soon after the last).
func peel_speed() -> float:
	return celerity() / tan(deg_to_rad(spec.peel_angle_deg))


## Speed a surfer needs to hold the pocket, in m/s.
func pocket_speed() -> float:
	return celerity() / sin(deg_to_rad(spec.peel_angle_deg))


## Seconds since the wave started breaking; negative before it breaks.
func age(t: float) -> float:
	return t - spec.start_time_s


## Where the lip is breaking along the line at heat time t, in meters.
## Before the wave breaks it stays at the peak.
func peel_x(t: float) -> float:
	return spec.line_sign() * peel_speed() * maxf(age(t), 0.0)


## How far the surfer is ahead of the breaking point, measured down the line.
## Positive = ahead (toward the shoulder), negative = behind (too deep).
## Works the same for rights and lefts.
func timing_offset(surfer_x: float, t: float) -> float:
	return (surfer_x - peel_x(t)) * spec.line_sign()


func pocket_length() -> float:
	return POCKET_LENGTH_IN_HEIGHTS * spec.height_m


func shoulder_start() -> float:
	return SHOULDER_START_IN_HEIGHTS * spec.height_m


## Which timing zone a surfer at surfer_x is in at time t.
func zone_at(surfer_x: float, t: float) -> TimingZone.Zone:
	var offset := timing_offset(surfer_x, t)
	if offset < 0.0:
		return TimingZone.Zone.TOO_DEEP
	if offset <= pocket_length():
		return TimingZone.Zone.POCKET
	if offset < shoulder_start():
		return TimingZone.Zone.EARLY
	return TimingZone.Zone.SHOULDER


## Timing error for the on-screen graph and for scoring maneuvers:
## 0 at the heart of the pocket, -1 at the curl (too deep) and below,
## +1 at the shoulder and beyond.
func timing_error(surfer_x: float, t: float) -> float:
	var offset := timing_offset(surfer_x, t)
	var heart := pocket_length() * 0.5
	if offset < heart:
		return clampf((offset - heart) / heart, -1.0, 0.0)
	return clampf((offset - heart) / (shoulder_start() - heart), 0.0, 1.0)
