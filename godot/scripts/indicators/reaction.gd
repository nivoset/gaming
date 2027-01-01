extends RefCounted

# Ordered by importance. Distances are display limits, never detection rules.
enum Kind { NONE, HAPPY, FRIENDLY, RELIEVED, CURIOUS, SEARCHING, SUSPICIOUS, ALARMED, CONFIRMED }
const TITLES := ["", "Happy", "Friendly", "Relieved", "Curious", "Searching", "Suspicious", "Alarmed", "Confirmed"]
const METRES := [0.0, 3.0, 4.0, 6.0, 10.0, 25.0, 18.0, 20.0, 30.0]
const SECONDS := {Kind.HAPPY: 2.0, Kind.RELIEVED: 1.5}

var kind := Kind.NONE
var age := 0.0
var incident := Vector3.INF


func set_kind(next: Kind, delta: float, point := Vector3.INF) -> void:
	age = age + delta if kind == next else 0.0
	kind = next
	incident = point


func opacity(duration: float) -> float:
	if kind == Kind.NONE:
		return 0.0
	if not SECONDS.has(kind):
		return 1.0
	var remaining: float = SECONDS[kind] * duration - age
	return smoothstep(0.0, 0.32, remaining)
