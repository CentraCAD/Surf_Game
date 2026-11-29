class_name TimingZone
extends RefCounted
## Where the surfer sits relative to the breaking part of the wave.
##
## This is the heart of the game: the timing graph on screen shows it, and
## every maneuver's outcome depends on it.

enum Zone {
	TOO_DEEP,   ## Behind the peel point: in the foam or the curl.
	POCKET,     ## Right beside the curl: fastest, most critical, best scores.
	EARLY,      ## Out ahead on the face: still workable, losing power.
	SHOULDER,   ## Far ahead on the flat shoulder: needs a cutback to get back.
}


static func name_of(zone: Zone) -> String:
	match zone:
		Zone.TOO_DEEP:
			return "Too deep"
		Zone.POCKET:
			return "Pocket"
		Zone.EARLY:
			return "Early"
		Zone.SHOULDER:
			return "Shoulder"
	return "Unknown"
