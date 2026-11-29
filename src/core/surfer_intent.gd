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
## surfer lower; letting go is the extension, the spring upward. You can't
## extend without compressing first, so the release is a timing skill of its own:
## - Pop-up: press = the cobra (arms push, head and chest lift); release = the
##   feet swing under and the surfer stands.
## - Bottom turn: a quick turn away, Space pressed right after it, then the hard
##   turn into the wave makes a much stronger, more vertical bottom turn; releasing at the
##   right moment powers a stronger top turn.
## - Airs: compress into the ramp, extend off the lip.
## - Saves: compressing after a hard move can keep a wobbling surfer on their
##   feet in the foam.
## How long it was held and when it was let go are read over time by the
## maneuver recognizer, not stored here.
##
## Tuck (T) while compressed is the tube tuck: the surfer folds under the lip.
##
## Maneuvers are recognized from combinations of these, never bound to keys.

var turn_left: bool = false    ## D by default.
var turn_right: bool = false   ## F by default.
var drive: bool = false        ## E by default.
var back: bool = false         ## C by default.
var compress: bool = false     ## Space by default: hold to compress, release to extend.
var tuck: bool = false         ## T by default; Space + T is the tube tuck.


func is_idle() -> bool:
	return not (turn_left or turn_right or drive or back or compress or tuck)
