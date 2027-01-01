extends Control

# Kit's eye uses the same opaque world and glass as an interaction ray.
const Mission := preload("res://scripts/mission.gd")
const Bindings := preload("res://scripts/input_bindings.gd")
const Paper := preload("res://scripts/den_paper.gd")
const Pocket := preload("res://scripts/pocket_props.gd")
const Kind := Pocket.Kind
const GOLD := Color("#ffcf70")
const MINT := Color("#a6e1cc")
const RED := Color("#ff9877")
const INK := Color("#122925")
var mission: Mission
var bindings: Bindings
var marks: Array[Dictionary] = []
var _camera: Camera3D
var _active := false
var _stance := ""
var _equipped := ""
var _reading := false
var _blend := false
var _pad := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	process_physics_priority = 100
	process_mode = PROCESS_MODE_PAUSABLE


func _physics_process(_delta: float) -> void:
	var p := mission.player
	var stance := "CROUCHED" if p.crouched else ("SPRINTING" if p.sprinting else "")
	var held := Input.is_action_pressed("focus_view") and not Input.is_action_pressed("inventory")
	held = held and p.camera.current and not mission._aiming_coin and not (mission.bank and mission.bank.exchanging())
	var equipped := ""
	if not Input.is_action_pressed("inventory") and not (mission.bank and mission.bank.exchanging()) and not p.carrying_bulky:
		if mission.pocket_counts.max() > 0 or (mission._aiming_coin and not mission.reading):
			var kind := mission.selected
			equipped = Pocket.NAMES[kind].to_upper()
			if kind != Kind.PAPER:
				equipped += "  ×%d" % mission._count(kind)
	if not held and not _active and stance == _stance and _equipped == equipped and _reading == mission.reading and _blend == p.blending and _pad == bindings.using_pad:
		return
	_pad = bindings.using_pad
	_equipped = equipped
	_reading = mission.reading
	_blend = p.blending
	_stance = stance
	_active = held
	marks.clear()
	if held:
		_camera = p.camera
		_scan()
	queue_redraw()


func _mark(at: Vector3, title: String, radius: float, body: Node = null, color := GOLD) -> void:
	var eye := _camera.global_position
	var distance := eye.distance_to(at)
	if distance > 12 or not _camera.is_position_in_frustum(at):
		return
	var ray := PhysicsRayQueryParameters3D.create(eye, at, Mission.SOLID_WORLD | Mission.College.GLASS)
	ray.hit_from_inside = true
	var hit := _camera.get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and hit.collider != body:
		return
	marks.append({"at": at, "radius": radius, "title": title.to_upper(), "color": color, "distance": distance})


func _scan() -> void:
	var m := mission
	if m.clean:
		m.clean.markers(self)
	for item in m.throw_arc.stock + m.throw_arc.dropped:
		if item.settled:
			_mark(item.global_position, Pocket.NAMES[item.kind], Pocket.RADIUS[item.kind])
	if m.pocket_counts[Kind.PAPER]:
		_mark(m.throw_arc.reading_spot, "Read here", 0.18, null, MINT)
	if m.maplewood:
		for item in m.maplewood.keepsakes.items:
			if item.visible:
				_mark(item.global_position + Vector3.UP * 0.06, item.name, 0.22, item)
		if not m.maplewood.listing_collected:
			var listing := m.maplewood._listing
			_mark(listing.global_position, "Property listing", 0.22, listing)
		if m.primary_secured:
			_mark(m.Maplewood.START + Vector3.UP, "Return to market", 0.5, null, MINT)
	elif m.college:
		for station in m.college.stations.values():
			if station.visible:
				_mark(station.global_position, station.name, 0.3, station)
	elif m.museum:
		for id: String in m.museum.stations:
			_mark(m.museum.stations[id], id.capitalize(), 0.3)
	elif m.bank:
		for key: String in m.bank.DESKS:
			_mark(m.bank.DESKS[key] + Vector3.UP * 1.16, key.capitalize(), 0.42)
	else:
		for item in m._interactables:
			if not item.visible:
				continue
			var use: int = item.get_meta("interaction")
			if use == m.Interaction.PRIMARY:
				if m._target_display.visible:
					_mark(m._target_display.global_position + Vector3.UP * 0.46, m.TARGETS[m.job], 0.38, item)
			elif use == m.Interaction.EXIT:
				_mark(item.global_position, "South gate", 0.68, item, MINT)
			else:
				_mark(item.global_position, item.name, 0.26, item)
	for venue in [m.maplewood, m.college, m.museum]:
		if not venue:
			continue
		for door: StaticBody3D in venue.doors.values():
			var locked: bool = door.get_meta("locked")
			var title := "Locked" if locked else ("Door" if door.visible else "Open doorway")
			if venue == m.maplewood:
				var call_option := m.maplewood.calls.option(m, door)
				if not call_option.is_empty():
					title = call_option
			_mark(door.global_position, title, 0.42, door, RED if locked else MINT)


func _ticket(center: Vector2, title: String, color: Color) -> void:
	var width := Paper.TYPE.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 26
	var at := Vector2(clampf(center.x - width / 2, 6, size.x - width - 6), clampf(center.y - 14, 6, size.y - 34))
	draw_rect(Rect2(at, Vector2(width, 28)), INK)
	draw_rect(Rect2(at, Vector2(4, 28)), color)
	draw_string(Paper.TYPE, at + Vector2(14, 19), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)


func _draw() -> void:
	if not _equipped.is_empty() and not _reading and not _active:
		_pocket_card()
	if _reading and not _equipped.is_empty():
		_newspaper()
	if not _stance.is_empty():
		_ticket(Vector2(size.x - 84, 99), _stance, Paper.STOCK)
	if not _active:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.028, 0.104, 0.112, 0.33))
	_ticket(Vector2(114, 42), "KIT’S EYE   /   " + bindings.hint("focus_view"), Paper.STOCK)
	var used: Array[Vector2] = []
	for mark in marks:
		# Project at draw time so a moving camera never leaves a marker behind.
		var pos := _camera.unproject_position(mark.at)
		var edge := _camera.unproject_position(mark.at + _camera.global_basis.x * mark.radius)
		var radius := clampf(pos.distance_to(edge), 17, 78)
		if used.any(func(point): return absf(point.x - pos.x) < 130 and absf(point.y - pos.y) < 78):
			continue
		used.append(pos)
		for dx in [-1, 1]:
			for dy in [-1, 1]:
				var corner: Vector2 = pos + Vector2(dx, dy) * radius
				var bracket := PackedVector2Array([corner - Vector2(10 * dx, 0), corner, corner - Vector2(0, 10 * dy)])
				draw_polyline(bracket, INK, 5)
				draw_polyline(bracket, mark.color, 2.5)
		_ticket(pos - Vector2(0, radius + 24), "%s  %.1f m" % [mark.title, mark.distance], mark.color)
		if used.size() == 5:
			break

func _pocket_card() -> void:
	var kind := mission.selected
	var cycle := bindings.hint("cycle_item") + " NEXT"
	var use := "%s Aim    %s Place quietly" % [bindings.hint("throw_coin"), bindings.hint("place_item")]
	if kind == Kind.PAPER:
		use = bindings.hint("focus_view") + " Find a reading spot"
	var width := maxf(253, Paper.TYPE.get_string_size(use, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 32)
	width = maxf(width, Paper.TYPE.get_string_size(cycle, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 180)
	var at := Vector2(size.x - width - 23, size.y - 110)
	var tint := GOLD if kind != Kind.PAPER else MINT
	draw_rect(Rect2(at, Vector2(width, 72)), Color("#122925f5"))
	draw_rect(Rect2(at, Vector2(4, 72)), tint)
	draw_string(Paper.TYPE, at + Vector2(16, 23), _equipped, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Paper.STOCK)
	draw_string(Paper.TYPE, at + Vector2(160, 23), cycle, HORIZONTAL_ALIGNMENT_RIGHT, width - 176, 15, tint)
	var label: String = ["Clink", "Soft knock", "Loud rattle", "Hold " + bindings.hint("throw_coin") + " to read"][kind]
	if kind != Kind.PAPER:
		label += "   ·   %d m" % Pocket.REACH[kind]
	draw_string(Paper.TYPE, at + Vector2(16, 43), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, tint)
	draw_string(Paper.TYPE, at + Vector2(16, 62), use, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Paper.STOCK)


func _newspaper() -> void:
	# Keep the view above the masthead clear to watch a patrol.
	var headline: String = ["Glass Moth on display", "Orchid show opens", "Open house on the Crescent",
		"Finals week at Bellwether", "Vale exhibition opens", "Union marks fifty years"][mission.job]
	var at := Vector2(size.x * 0.5 - 245, size.y - 204)
	draw_set_transform(at, -0.024)
	draw_rect(Rect2(6, 6, 490, 250), Color("#241d1699"))
	draw_rect(Rect2(0, 0, 490, 250), Paper.STOCK)
	draw_string(Paper.BLACKLETTER, Vector2(0, 48), "The Linden Gazette", HORIZONTAL_ALIGNMENT_CENTER, 490, 46, Paper.INK)
	draw_rect(Rect2(19, 58, 452, 3), Paper.INK)
	draw_string(Paper.TYPE, Vector2(21, 79), "EVENING EDITION                           10¢", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Paper.RED)
	draw_rect(Rect2(19, 86, 452, 1), Paper.INK)
	draw_string(Paper.ROMAN, Vector2(0, 119), headline, HORIZONTAL_ALIGNMENT_CENTER, 490, 29, Paper.INK)
	for col in 3:
		for row in 13:
			draw_rect(Rect2(20 + col * 154, 132 + row * 7, 143 - (row * 13 + col * 8) % 19, 2), Color("#796950"))
	draw_set_transform(Vector2.ZERO)
