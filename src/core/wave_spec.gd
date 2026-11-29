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
## Swell period in seconds. Longer period carries more power.
@export_range(6.0, 22.0, 0.5, "suffix:s") var period_s: float = 12.0
## Angle between the breaking line and the wave crest. Small = fast and
## hard to make; large = slow and forgiving. Pros make waves down to ~30 deg.
@export_range(15.0, 80.0, 0.5, "suffix:deg") var peel_angle_deg: float = 45.0
## 0 = fat and crumbly, 1 = hollow and throwing. Shapes the face, not the timing.
@export_range(0.0, 1.0, 0.01) var hollowness: float = 0.5
## When the wave starts to break, in heat seconds.
@export var start_time_s: float = 0.0
## Seed for anything random inside this wave (sections, spray), so it repeats.
@export var seed: int = 0


func _init(
		p_direction: Direction = Direction.RIGHT,
		p_height_m: float = 1.5,
		p_period_s: float = 12.0,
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
