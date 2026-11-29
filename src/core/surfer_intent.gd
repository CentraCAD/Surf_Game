class_name SurferIntent
extends RefCounted
## What the player is asking the surfer to do on one simulation tick.
##
## Five body controls cover every phase (John's scheme, 2026-11-28):
## while paddling, turn_left / turn_right are the left and right arm strokes;
## while riding, they are the left and right turns. Drive is front-foot
## pressure, back is back-foot pressure, spring is the pop-up or a launch.
## Maneuvers are recognized from combinations of these, never bound to keys.

var turn_left: bool = false    ## D by default.
var turn_right: bool = false   ## F by default.
var drive: bool = false        ## E by default.
var back: bool = false         ## C by default.
var spring: bool = false       ## Space by default.


func is_idle() -> bool:
	return not (turn_left or turn_right or drive or back or spring)
