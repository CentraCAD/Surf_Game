class_name SurferIntent
extends RefCounted
## What the player is asking the surfer to do on one simulation tick.
##
## Five body controls cover every phase (John's scheme, 2026-11-28):
## while paddling, turn_left / turn_right are the left and right arm strokes;
## while riding, they are the left and right turns. Drive is front-foot
## pressure, back is back-foot pressure.
##
## Compress is the legs bending (John, 2026-11-28). Holding it sinks the
## surfer lower; letting go is the extension, the spring upward. Every big move
## lives on that rhythm: the pop-up (push up, then jump), a perfect bottom turn
## (turn away, compress, then turn hard into the wave), airs (compress into the
## ramp, extend off the lip) and landings back into the foam. How long it was
## held and when it was let go are read over time by the maneuver recognizer,
## not stored here.
##
## Maneuvers are recognized from combinations of these, never bound to keys.

var turn_left: bool = false    ## D by default.
var turn_right: bool = false   ## F by default.
var drive: bool = false        ## E by default.
var back: bool = false         ## C by default.
var compress: bool = false     ## Space by default: hold to compress, release to extend.


func is_idle() -> bool:
	return not (turn_left or turn_right or drive or back or compress)
