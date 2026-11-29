class_name WaveSpec
extends Resource
## Everything needed to rebuild one wave, identically, on every PC.
##
## A wave is never simulated as water. It is a small record: given the same
## WaveSpec, every machine evaluates the same wave at the same moment. The host
## only ever has to send this record, never the ocean.

enum Direction { RIGHT = 1, LEFT = -1 }

## Which way the wave peels, from the surfer's point of view riding it.
@export var direction: Direction = Direction.RIGHT
## Breaking wave height, trough to crest, in meters.
@export_range(0.3, 15.0, 0.1, "suffix:m") var height_m: float = 1.5
## Swell period in seconds, as forecast sites show it: the time between one
## crest and the next. Longer period carries more power. Waves inside a set
## arrive roughly this far apart.
@export_range(5.0, 22.0, 0.5, "suffix:s") var period_s: float = 10.0
## Angle between the breaking line and the wave crest. Small = a quick wave,
## where the lip races down the line and the surfer has to pump hard to keep
## up; large = a lip that runs slowly and forgives. Pros make waves down to ~30 deg.
@export_range(15.0, 80.0, 0.5, "suffix:deg") var peel_angle_deg: float = 45.0
## 0 = fat and crumbly, 1 = hollow and throwing. Shapes the face, not the timing.
@export_range(0.0, 1.0, 0.01) var hollowness: float = 0.5
## When the wave starts to break, in heat seconds.
@export var start_time_s: float = 0.0
## Seed for anything random inside this wave (sections, spray), so it repeats.
@export var seed: int = 0
## Which set this wave belongs to, counting from 0. -1 when it is not in a set.
@export var set_index: int = -1
## An inside closeout: a small wave that breaks all at once during a flat
## spell. Nothing to ride, but it can catch a surfer sitting too far inside.
@export var is_closeout: bool = false


func _init(
		p_direction: Direction = Direction.RIGHT,
		p_height_m: float = 1.5,
		p_period_s: float = 10.0,
		p_peel_angle_deg: float = 45.0,
		p_start_time_s: float = 0.0,
		p_seed: int = 0) -> void:
	direction = p_direction
	height_m = p_height_m
	period_s = p_period_s
	peel_angle_deg = p_peel_angle_deg
	start_time_s = p_start_time_s
	seed = p_seed


## +1 for a right-hander, -1 for a left-hander: the sign of "down the line".
func line_sign() -> float:
	return float(direction)
