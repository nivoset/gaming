extends Control

const Prefs := preload("res://scripts/indicators/preferences.gd")
const Symbols := preload("res://scripts/indicators/symbols.gd")
const Badge := preload("res://scripts/indicators/badge.gd")
const Reaction := preload("res://scripts/indicators/reaction.gd")
const Kind := Reaction.Kind

var preferences: Prefs
var mission: Node3D
var panels: Array[Control] = []
var markers: Array[Dictionary] = []
var _in_range := {}
var _badges: Array[Badge] = []


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	# Read physics after the mission, the player and the moving scenery.
	process_physics_priority = 100
	process_mode = PROCESS_MODE_PAUSABLE


func _physics_process(_delta: float) -> void:
	if is_instance_valid(mission):
		refresh(mission.player.camera, mission.indicator_actors())


func refresh(camera: Camera3D, actors: Array) -> void:
	markers.clear()
	queue_redraw()
	if preferences.values.mode == Prefs.Mode.OFF:
		for badge in _badges:
			badge.hide()
		_in_range.clear()
		return
	var candidates: Array[Dictionary] = []
	var active := {}
	for actor: Node3D in actors:
		var reaction: Reaction = actor.reaction
		var kind := reaction.kind
		if kind == Kind.NONE or (preferences.values.mode == Prefs.Mode.ALERTS and kind < Kind.CURIOUS):
			continue
		var alpha := reaction.opacity(preferences.factor("duration"))
		if alpha <= 0.0 or not actor.is_visible_in_tree():
			continue
		var eye: Vector3 = actor.eye_position()
		var distance := camera.global_position.distance_to(eye)
		var reach: float = Reaction.METRES[kind] * preferences.factor("distance")
		var id := actor.get_instance_id()
		# Only an already active cue gets an exit buffer, never a new state.
		if _in_range.get(id) == kind:
			reach += minf(0.55, reach * 0.06)
		if distance > reach or camera.is_position_behind(eye):
			continue
		var screen_eye := camera.unproject_position(eye)
		if not Rect2(Vector2.ZERO, size).has_point(screen_eye):
			continue
		# Only opaque world collision blocks sight. Glazing is on layer 8.
		var query := PhysicsRayQueryParameters3D.create(camera.global_position, eye, 1)
		query.hit_from_inside = true
		if not camera.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
			continue
		active[id] = kind
		var head := eye + Vector3.UP * 0.36
		var top := screen_eye if camera.is_position_behind(head) else camera.unproject_position(head)
		top.y = maxf(top.y, 0.0)
		var focus := screen_eye.distance_to(size * 0.5)
		var diameter := lerpf(46, 34, smoothstep(6, 18, distance)) * preferences.factor("size")
		var priority := 1000 * int(kind) - distance - focus * 0.015
		if focus < 72:
			priority += 30
		candidates.append({"kind": kind, "actor": actor, "count": 1, "distance": distance,
			"top": top, "point": eye, "focus": focus, "diameter": diameter,
			"priority": priority, "alpha": alpha, "incident": reaction.incident})
	_in_range = active
	candidates.sort_custom(func(a, b):
		if is_equal_approx(a.priority, b.priority):
			return a.actor.get_instance_id() < b.actor.get_instance_id()
		return a.priority > b.priority
	)
	_layout(candidates)
	for i in range(markers.size(), _badges.size()):
		_badges[i].hide()
	for i in markers.size():
		if i == _badges.size():
			var badge := Badge.new()
			add_child(badge)
			_badges.append(badge)
		_badges[i].present(markers[i])


func _mergeable(a: Dictionary, b: Dictionary) -> bool:
	if a.kind != b.kind or a.kind == Kind.CONFIRMED or minf(a.distance, b.distance) <= 6.0:
		return false
	if a.point.distance_to(b.point) > 4.0 or a.top.distance_to(b.top) > 115.0:
		return false
	# Two investigations at different sound sources are different incidents.
	return a.kind != Kind.SEARCHING or a.incident.distance_to(b.incident) < 1.5


func _layout(candidates: Array[Dictionary]) -> void:
	var groups: Array[Dictionary] = []
	for candidate in candidates:
		var merged := false
		if preferences.values.group:
			for group in groups:
				if _mergeable(group, candidate):
					group.count += 1
					merged = true
					break
		if not merged:
			groups.append(candidate)
	var occupied: Array[Rect2] = []
	for panel in panels:
		if is_instance_valid(panel) and panel.visible:
			occupied.append(panel.get_rect().grow(4))
	for item in groups:
		if markers.size() >= Prefs.LIMITS[preferences.values.limit]:
			break
		var words := PackedStringArray()
		if preferences.values.names and item.count == 1:
			words.append(item.actor.patrol_name)
		if preferences.values.labels:
			words.append(Reaction.TITLES[item.kind])
		if item.count > 1:
			words.append("×%d" % item.count)
		item.text = "  ".join(words)
		item.font_size = roundi(16 * preferences.factor("size"))
		var d: float = item.diameter
		var width := d
		if not item.text.is_empty():
			width += get_theme_default_font().get_string_size(item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, item.font_size).x + 18
		var box := _place(item.top, Vector2(width, d), occupied)
		if box.has_area():
			item.box = box
			markers.append(item)
			occupied.append(box)


func _place(top: Vector2, extent: Vector2, occupied: Array[Rect2]) -> Rect2:
	var d := extent.y
	var origin := Vector2(top.x - d/2, top.y - d - 5)
	var bounds := Rect2(Vector2.ZERO, size).grow(-5)
	origin = origin.clamp(bounds.position, bounds.end - extent)
	# Prefer above the head. If a panel or another witness blocks that
	# space, try beside it before dropping the cue.
	# Stack flush against the actual obstruction. Fixed steps leave gaps
	# when the people in a crowd are at different depths.
	var slots: Array[Vector2] = [origin]
	for other in occupied:
		if origin.x + extent.x + 2 < other.position.x or origin.x > other.end.x + 2:
			continue
		if other.position.y <= origin.y + d + 2:
			slots.append(Vector2(origin.x, other.position.y - d - 4))
		if Rect2(origin, extent).grow(2).intersects(other):
			for x in [other.end.x + 4, other.position.x - extent.x - 4]:
				var side := Vector2(x, origin.y)
				if absf(side.x - origin.x) <= extent.x:
					slots.append(side)
			if origin.y <= 120 and other.position.y < 100:
				slots.append(Vector2(origin.x, other.end.y + 4))
	# Favour a vertical leader over crossing a different character's face.
	slots.sort_custom(func(a, b):
		return (a - origin).length_squared() + absf(a.x - origin.x) * 180.0 < (b - origin).length_squared() + absf(b.x - origin.x) * 180.0
	)
	for slot in slots:
		var box := Rect2(slot, extent)
		if bounds.encloses(box) and not occupied.any(func(other): return box.grow(2).intersects(other)):
			return box
	return Rect2()


func _draw() -> void:
	# Leaders sit behind every badge, even when several witnesses overlap.
	for item in markers:
		var box: Rect2 = item.box
		var end := Vector2(item.top).clamp(box.position + Vector2.ONE*6, box.end - Vector2.ONE*6)
		if end.distance_to(item.top) > 15:
			draw_line(end, item.top, Symbols.INK, 3.5, true)
			draw_line(end, item.top, Symbols.PAPER, 1.5, true)
