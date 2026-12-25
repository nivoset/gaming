extends RefCounted

const Casework := preload("res://scripts/college/casework.gd")


static func build(map) -> void:
	# Parked against the east partition, clear of the service door and the
	# working table/job sheet at the room's west and south side.
	var base := Vector3(10.62, 0.53, -30.72)
	var metal := Color("#707774")
	var dark_metal := Color("#3f4746")
	var warm_white := Color("#d7d2c4")
	var paper := Color("#eee9d9")

	# A compact 1970s office duplicator: enclosed motor cabinet and broad platen.
	map.box("Duplicator lower cabinet", base, Vector3(1.02, 0.86, 0.82), metal, true, &"painted_metal")
	map.box("Duplicator front access panel", base + Vector3(0, -0.04, -0.417), Vector3(0.76, 0.56, 0.025), dark_metal, false, &"painted_metal")
	map.box("Duplicator platen deck", base + Vector3(0, 0.49, 0), Vector3(1.16, 0.12, 0.96), warm_white, true, &"painted_metal")
	map.box("Duplicator glass platen", base + Vector3(0, 0.56, 0.03), Vector3(0.62, 0.035, 0.68), Color("#657674"), false, &"painted_metal")
	map.box("Duplicator raised lid", base + Vector3(0, 0.72, 0.03), Vector3(0.72, 0.08, 0.78), warm_white, false, &"painted_metal")
	map.box("Duplicator control strip", base + Vector3(0, 0.40, -0.497), Vector3(0.68, 0.14, 0.025), dark_metal, false, &"painted_metal")
	# Simple period controls: selector knobs and a red stop button.
	map.box("Duplicator speed selector", base + Vector3(-0.22, 0.42, -0.52), Vector3(0.075, 0.075, 0.035), Color("#b9ad89"), false, &"painted_metal")
	map.box("Duplicator start button", base + Vector3(0.08, 0.42, -0.52), Vector3(0.085, 0.055, 0.035), Color("#6f8b73"), false, &"painted_metal")
	map.box("Duplicator stop button", base + Vector3(0.23, 0.42, -0.52), Vector3(0.065, 0.055, 0.035), Color("#a24a3e"), false, &"painted_metal")
	# Short feed and receiving trays, both kept within the machine footprint.
	map.box("Duplicator feed tray", base + Vector3(0, 0.67, 0.53), Vector3(0.66, 0.06, 0.24), dark_metal, false, &"painted_metal")
	map.box("Duplicator output tray", base + Vector3(0, 0.59, -0.57), Vector3(0.74, 0.055, 0.20), dark_metal, false, &"painted_metal")
	map.box("Duplicator output paper", base + Vector3(0, 0.63, -0.57), Vector3(0.51, 0.025, 0.16), paper, false)

	# The stock shelf faces west into the room, on the operator's machine side.
	Casework.shelf(map, "Print stock shelf", Vector3(10.75, 0, -29.62), Vector3(0.68, 1.53, 0.46), metal,
		[paper, Color("#bfb490"), warm_white], -PI / 2.0, true)
