class_name LedgerMission
extends Node3D

const MissionAudio := preload("res://scripts/mission_audio.gd")
const ThrowArc := preload("res://scripts/throw_arc.gd")
const Pocket := preload("res://scripts/pocket_props.gd")
const Kind := Pocket.Kind
const Props := preload("res://scripts/collection_props.gd")
const SocialGroups := preload("res://scripts/social_groups.gd")
const SocialCast := preload("res://scripts/social_cast.gd")
const Gallery := preload("res://scripts/gallery/gallery.gd")
const Player := preload("res://scripts/player.gd")
const Guard := preload("res://scripts/guard.gd")
const ConservatoryGrounds := preload("res://scripts/conservatory_grounds.gd")
const Maplewood := preload("res://scripts/maplewood/maplewood.gd")
const MaplewoodCast := preload("res://scripts/maplewood/cast.gd")
const Bank := preload("res://scripts/bank/bank.gd")
const Museum := preload("res://scripts/museum/museum.gd")
const College := preload("res://scripts/college/college.gd")
const CollegeCast := preload("res://scripts/college/cast.gd")

signal extracted
signal attempt_failed

enum Job { GALLERY, CONSERVATORY, MAPLEWOOD, COLLEGE, MUSEUM, BANK }
enum Interaction {
	PRIMARY, EXIT, VALVE, OPTIONAL, RECEPTION, FOYER_DOOR,
	INVITATION, SHIFT_TAG, DELIVERY_DOOR, EXHIBIT_KEY, CASE_RELEASE,
	SHOW_ORDERS, CASE_BALLAST, TRAY_RELAY, KEY_SIGN_OUT, TRAY_INSPECTION_REQUEST
}

const TITLES := ["The Museum Gallery", "The Conservatory", "Maplewood Crescent", "Bellwether College", "Linden City Museum", "Union Mercantile Bank"]
const TARGETS := ["Glass Moth", "Moon Orchid", "Cherry pie, comic and ledger", "Campus job", "Museum job", "The first dollar"]
const ROUTES := [["Service route", "Skylight route"], ["Arrival drive", "Garden road"], ["Morning", "After dark"], ["Final Papers", "Dean for a Day"], ["The Second Casting", "Opening Night"], ["The Last Dividend", "The Founders’ Cup"]]
const BRIEFINGS := [
	"“I want to see what Collins makes of a jewel thief.” Take the Glass Moth and leave by the south gate. Stop at the brass line to avoid the pressure mat.",
	"“Ruth made me promise I wouldn’t touch the orchids. I lasted until July.” Take the Moon Orchid to the south gate. The case has a latch and a pressure tray. Look for the show orders.",
	"“I only went out for a comic.” Take the comic from Bennett’s tea table, the cherry pie from Whitmore’s breakfast table and the green ledger upstairs at No. 05. Return to Arthur’s Market.",
	"“I want the dean to have to explain this.” Start at the south bus stop. The residence is west, the auditorium east and Academic Hall north. A witnessed climb ends the job. Leave by the bus stop or service lane.",
	"“Ruth wants her aunt’s name in the paper. I know the feeling.” From the fountain, head west for the galleries or east for the lecture wing. The north stairs lead to the workshops.",
	"“I’ve known that dollar since I was ten.” Start at Arthur’s kiosk. Earn a place at the anniversary table, swap your dollar for the bank’s first and leave by either exit. Hold Tab for directions."
]
const ROUTE_NOTES := [
	["Enter from the west service side.", "Enter at the north landing using one silk line."],
	["Walk through the South Gate to the public terrace.", "Follow the garden service entrance to the delivery court."],
	["The garage at No. 02 is open. Look for the pie at No. 03. Follow the house hunters to No. 05.", "Collins changes his rounds. Try the side lanes at No. 02 and No. 03, and the rear stair at No. 05."],
	["Find the History 204 final in the print room or upstairs in Academic Hall.", "Carry the owl and diploma from the residence to the podium. The prop table frees your hands for a change of clothes in the dressing rooms."],
	["Tell two cups apart and leave with the original. Watch the porter and avoid witnesses.", "Return Ada Vale’s name to the exhibition. A visitor must learn who painted the picture."],
	["Help Nell claim her shares. Take the west stairs down to her viewing or make her case at the hearing upstairs.", "Match the cup to its makers in the east arcade. Rehearse upstairs or take the engraver straight to the lectern."]
]
const WALKWAY := Rect2(-1.5, -5.5, 5.0, 11.0)
const MIST_REACH := Rect2(-1.5, -4.5, 7.0, 9.0)
const SOLID_WORLD := 1
const ADMISSION_HOLD := 4.5
const CASE_RELEASE_WINDOW := 18.0
const TRAY_HOLD_WINDOW := 12.0
const KEY_AUDIT_POINT := Vector3(-2.0, 0.0, -5.0)
const KEY_AUDIT_WINDOW := 8.0
const TRAY_INSPECTION_POINT := Vector3(1.0, 0.0, 2.0)
const TRAY_INSPECTION_RADIUS_SQUARED := 0.9 * 0.9
const TRAY_GUARD_PAUSE := 2.2
const TRAY_CALIBRATION_WINDOW := 16.0
const EXIT_BLOCKED := "Lose security before leaving."

var groups := SocialGroups.new()
var job: Job
var route: int
var player: Player
var coins := 3
var pocket_counts := [0, 0, 0, 0]
var selected := Kind.COIN
var reported_item := Kind.COIN
var reading := false
var _placing := false
var _item_message := ""
var _item_until := 0.0
var silk_lines := 1
var elapsed := 0.0
const CleanExit := preload("res://scripts/clean_exit.gd")
var clean: CleanExit
var primary_secured := false
var window_caught := false
var caught_by := ""
var _in_pursuit := false
var _escaped_until := 0.0
var optional_secured := false
var sensor_triggered := false
var valve_used := false
var has_invitation := false
var knows_society := false
var visitor_pass := false
var foyer_open := false
var has_shift_tag := false
var delivery_open := false
var has_exhibit_key := false
var has_key_authorization := false
var knows_release_code := false
var has_case_ballast := false
var case_key_unlatched := false
var case_release_until := 0.0
var tray_hold_until := 0.0
var tray_inspection_requested := false
# Keep reportable facts beyond the eight-line debug log and the life of a throw.
var observers: Array[String] = []
var pursuit_started := false
var throw_seen := false
var diversion_reported := false
var ballast_swapped := false
var caught_window := ""
var notice := ""
var events: Array[String] = []
var prompt := ""
var maplewood: Maplewood
var college: College
var bank: Bank
var museum: Museum

var _guards: Array[Guard] = []
var _visitors: Array[Guard] = []
var _interactables: Array[StaticBody3D] = []
var _message := ""
var _message_station: StaticBody3D
var _message_until := 0.0
var _interact_requested := false
var sounds := MissionAudio.new()
var throw_arc := ThrowArc.new()
var _aiming_coin := false
var _coin_requested := false
var _throw_witnesses: Array[Guard] = []
var _mist: MeshInstance3D
var _walkway: MeshInstance3D
var gallery_display: StaticBody3D
var _target_display: Node3D
var _case_cover: Node3D
var _key_lid: Node3D
var _tray_indicator: MeshInstance3D
var gallery_gate: StaticBody3D
var _foyer_door: StaticBody3D
var _delivery_door: StaticBody3D
var _usher: Guard
var _groundskeeper: Guard
var _collection_guard: Guard
var _society_member: Guard
var _maplewood_margaret: Guard
var trespass_witness: Guard
var _margaret_at_balcony := false
var _listening_time := 0.0
var _admission_until := 0.0
var _delivery_until := 0.0
var _usher_at_foyer := false
var _groundskeeper_at_potting := false
var _key_audit_until := 0.0
var _guard_at_tray := false

var _floor := _material(Color("#293740"))
var _wall := _material(Color("#536067"))
var _trim := _material(Color("#8e704c"))
var _gold := _material(Color("#dbad53"))
var _cool := _material(Color("#4d9095"))
var _danger := _material(Color("#934f43"))
var _plant := _material(Color("#537356"))
var _secured := _material(Color("#70a87a"))


func _ready() -> void:
	_build_world()
	SocialCast.build(self, groups)
	player = Player.new()
	player.name = "Burglar"
	if job == Job.BANK:
		player.position = Bank.START
	elif job == Job.MUSEUM:
		player.position = Museum.START
	elif job == Job.COLLEGE:
		player.position = College.Campus.START
	elif job == Job.MAPLEWOOD:
		player.standing_height = 1.42
		player.position = Maplewood.START
		player.rotation.y = -PI * 0.5
	elif job == Job.CONSERVATORY:
		player.position = ConservatoryGrounds.SERVICE_START if route == 1 else ConservatoryGrounds.ARRIVAL_START
	elif route == 1:
		player.position = Vector3(1.0, 0.04, -13.0)
		player.rotation.y = PI
	else:
		player.position = Vector3(-11, 0.04, 13.0)
		player.rotation_degrees.y = -24.0
	player.footstep.connect(_hear_footstep)
	add_child(player)
	add_child(throw_arc)
	throw_arc.item_found.connect(_npc_found_item)
	_furnish_pockets()
	if job in [Job.MAPLEWOOD, Job.GALLERY]:
		clean = CleanExit.new(self)
	add_child(sounds)
	player.footstep.connect(sounds.footstep)
	if job == Job.GALLERY:
		sounds.gallery_air()
	elif maplewood:
		sounds.street(maplewood.after_dark)
	for venue in [maplewood, college, museum]:
		if venue:
			venue.door_moved.connect(sounds.door_moved)
	if job in [Job.MAPLEWOOD, Job.COLLEGE, Job.MUSEUM, Job.BANK]:
		player.collision_mask |= College.GLASS

	_log("Attempt started • " + ROUTES[job][route])
	if job == Job.GALLERY and route == 1:
		silk_lines -= 1
		_log("Silk line used to reach the skylight landing")


# Positions are on the finished furniture, independent of which job is active.
func _furnish_pockets() -> void:
	match job:
		Job.MAPLEWOOD:
			throw_arc.furnish(Kind.PAPER, Vector3(2.08, 0.44, -9.94))
			# The tea table is private. Read by the public market listing instead.
			throw_arc.reading_spot = Vector3(-45.15, 1.38, -6.04)
			throw_arc.furnish(Kind.YOYO, Vector3(8.98, 1.04, -12.24))
			throw_arc.furnish(Kind.TIN, Vector3(19.99, 0.94, -13.81))
		Job.COLLEGE:
			throw_arc.furnish(Kind.PAPER, Vector3(-20.70, 0.42, 12.13))
			throw_arc.furnish(Kind.YOYO, Vector3(-22.17, 0.74, 10.53))
			throw_arc.furnish(Kind.TIN, Vector3(18.96, 0.40, -11.05))
		Job.GALLERY:
			throw_arc.furnish(Kind.PAPER, Vector3(-15.6, 0.50, 13.54))
			throw_arc.furnish(Kind.YOYO, Vector3(-15.54, 0.50, 12.34))
			throw_arc.furnish(Kind.TIN, Vector3(8.49, 1.30, 4.72))
		Job.CONSERVATORY:
			throw_arc.furnish(Kind.PAPER, Vector3(8.05, 0.60, 39.11))
			throw_arc.furnish(Kind.YOYO, Vector3(-8.06, 0.60, 39.13))
			throw_arc.furnish(Kind.TIN, Vector3(8.99, 1.10, 22.54))
			throw_arc.furnish(Kind.TIN, Vector3(-19.0, 1.10, -0.77))
		Job.MUSEUM:
			throw_arc.furnish(Kind.PAPER, Vector3(19.64, 0.91, 38.18))
			throw_arc.furnish(Kind.YOYO, Vector3(72.66, 0.91, 38.25))
			throw_arc.furnish(Kind.TIN, Vector3(46.05, 0.91, 4.51))
		Job.BANK:
			throw_arc.furnish(Kind.PAPER, Vector3(-2.01, 1.0, 19.05))
			throw_arc.furnish(Kind.YOYO, Vector3(-4.01, 1.0, 19.12))
			throw_arc.furnish(Kind.TIN, Vector3(-6.28, 1.0, 5.29))


func _item_note(message: String) -> void:
	_item_message = message
	_item_until = elapsed + 1.25


func restricted_here() -> bool:
	if job == Job.CONSERVATORY:
		return is_staff_area()
	for venue in [maplewood, bank, museum, college]:
		if venue:
			return venue.restricted(player.position)
	return false


func _count(kind: int) -> int:
	return coins if kind == Kind.COIN else pocket_counts[kind]


func _cycle() -> void:
	for step in Kind.size():
		var candidate := (selected + step + 1) % Kind.size()
		if _count(candidate) > 0:
			selected = candidate
			return
	selected = Kind.COIN


func _spend(kind: int) -> void:
	if kind == Kind.COIN:
		coins -= 1
	else:
		pocket_counts[kind] -= 1
	if _count(kind) == 0:
		_cycle()


func _pocket(item: ThrowArc.LooseItem) -> void:
	var kind := item.kind
	throw_arc.collect(item)
	selected = kind
	if kind == Kind.COIN:
		coins += 1
		_item_note("Coin recovered.")
	else:
		pocket_counts[kind] += 1
		_item_note("Gazette   ·   Hold Q to read" if kind == Kind.PAPER else Pocket.NAMES[kind] + " pocketed.")
		_log("Picked up " + Pocket.NAMES[kind])
	sounds.pocket()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_item"):
		cancel_aim()
		_cycle()
		_item_note(Pocket.NAMES[selected] + " selected." if _count(selected) else "Pockets empty.")
	elif event.is_action_pressed("place_item") and not throw_arc.flying:
		cancel_aim()
		_placing = true
	elif event.is_action_pressed("interact"):
		cancel_aim()
		_interact_requested = true
	elif event.is_action_pressed("throw_coin") and not throw_arc.flying:
		_aiming_coin = true
		_placing = false
	elif event.is_action_released("throw_coin") and _aiming_coin:
		if selected == Kind.PAPER:
			cancel_aim()
		else:
			_coin_requested = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		cancel_aim()


func cancel_aim() -> void:
	_placing = false
	reading = false
	if player:
		player.blending = false
	_aiming_coin = false
	_coin_requested = false
	throw_arc.hide_preview()


func _physics_process(delta: float) -> void:
	if attempt_lost():
		return
	elapsed += delta
	sounds.update(delta, player.sprinting, maplewood != null and maplewood.indoors(player.position))
	var climbing := job == Job.COLLEGE and college.windows.is_active()
	var conspicuous := _interact_requested or _coin_requested or _placing or climbing
	groups.update(delta, player, conspicuous)
	if job == Job.COLLEGE and conspicuous:
		college.wardrobe.conspicuous_until = elapsed + 1.5
	_update_throw(delta, climbing)
	# A deliberately aimed pickup consumes this press before venue actions.
	throw_arc.update_drops(delta)
	var pickup: ThrowArc.LooseItem
	if not (_aiming_coin or climbing or player.carrying_bulky or (bank and bank.exchanging())):
		pickup = throw_arc.pickup_target(player.camera, player.global_position)
	var taken := pickup != null and _interact_requested
	if taken:
		_interact_requested = false
		_pocket(pickup)
	if not throw_arc.dropped.is_empty():
		var people := []
		people.append_array(_guards)
		people.append_array(_visitors)
		if bank:
			people.append_array(bank.customers.get_children())
		throw_arc.update_finders(delta, people)
		if pickup and pickup.is_queued_for_deletion():
			pickup = null
	var special := clean.update(delta, pickup == null and not taken and not _aiming_coin) if clean else ""
	_update_job(delta)
	if attempt_lost() or get_tree().paused:
		return
	_update_pursuit()
	if attempt_lost():
		return
	sounds.watch(trespass_witness != null or _guards.any(func(g): return g.observing))
	if taken:
		prompt = _item_message
	elif reading:
		prompt = "Release Q, then hold F to find a reading spot" if not player.blending else "Blending in   ·   Close looks still count"
	elif _aiming_coin:
		prompt = "Release Q to throw %s   ·   Right-click to cancel" % Pocket.NAMES[selected].to_lower() if throw_arc.has_preview() else "Aim at a reachable surface"
	elif pickup:
		prompt = "E   Pick up " + Pocket.NAMES[pickup.kind].to_lower()
		if pickup.kind == Kind.COIN and coins == 0:
			prompt = "No coins left   ·   " + prompt
	elif not special.is_empty():
		prompt = special
	elif elapsed < _item_until and prompt.is_empty():
		prompt = _item_message


func _update_job(delta: float) -> void:
	if job in [Job.MUSEUM, Job.BANK]:
		var staff_only := bank.restricted(player.position) if bank else museum.restricted(player.position) or player.carrying_bulky
		for guard in _guards:
			guard.tick(delta, player, false, staff_only or guard.pursuing(), groups.screen)
		for visitor in _visitors:
			visitor.tick(delta, player, false, false)
		if bank:
			bank.tick(delta, self)
		else:
			museum.tick(delta, self)
		if prompt.is_empty():
			prompt = groups.dialogue
		return
	if job == Job.MAPLEWOOD:
		_update_maplewood(delta)
		return
	if job == Job.COLLEGE:
		_update_college(delta)
		return
	var floor_position := Vector2(player.position.x, player.position.z)
	player.on_wet_walkway = valve_used and WALKWAY.has_point(floor_position)
	var mist := in_mist()
	var restricted := job == Job.GALLERY or is_staff_area()
	for guard in _guards:
		var before := guard.global_position
		guard.tick(delta, player, mist, restricted or guard.pursuing(), groups.screen)
		if job == Job.GALLERY:
			sounds.patrol(guard, guard.global_position - before)
	for visitor in _visitors:
		visitor.tick(delta, player, false, false)
	if job == Job.CONSERVATORY:
		_update_venue_access(delta)

	var target := _interaction_target()
	if _interact_requested:
		_interact_requested = false
		_interact(target)
	var at_exit := target and primary_secured and int(target.get_meta(&"interaction")) == Interaction.EXIT
	if at_exit or (target and target == gallery_display and not primary_secured):
		prompt = _context_prompt(target)
	elif elapsed < _message_until:
		prompt = _message
	else:
		prompt = _context_prompt(target) if target != null else _nearby_cue()


func _update_maplewood(delta: float) -> void:
	var at := player.position
	var restricted := maplewood.restricted(at)
	var margaret_outside := _maplewood_margaret.position.z > -10.1
	if margaret_outside and not _margaret_at_balcony:
		_maplewood_margaret.pause_for_inspection(Vector3(26, 0, -5.0), 4.0 if maplewood.after_dark else 8.0)
	_margaret_at_balcony = margaret_outside
	trespass_witness = null
	for person: Guard in _guards + _visitors:
		var before := person.global_position
		person.tick(delta, player, false, restricted or person.pursuing(), groups.screen)
		if not person.visitor:
			sounds.patrol(person, person.global_position - before, maplewood.indoors(person.position))
		if restricted and person.observing and (not trespass_witness or person.suspicion > trespass_witness.suspicion):
			trespass_witness = person
	var at_market := primary_secured and at.distance_squared_to(Maplewood.START) < 9.0
	var target := maplewood.keepsakes.target(player)
	var listing := target == null and maplewood.aiming_at_listing(player)
	var door := maplewood.door_target(player) if not listing and target == null else null
	var call_option := maplewood.calls.option(self, door)
	var calling := not call_option.is_empty() and Input.is_action_pressed("focus_view")
	if _interact_requested:
		_interact_requested = false
		if at_market:
			if not try_extract():
				prompt = EXIT_BLOCKED
			return
		if target != null:
			var item := maplewood.keepsakes.take(target)
			sounds.pocket()
			_log("Took the " + item)
			var index := maplewood.keepsakes.items.find(target)
			clean.taken(index)
			var line := "Took the " + item + "."
			if item == "green ledger":
				line = "There’s a picture of the bank’s first dollar inside."
			if clean.items[index].covered:
				line += " Stand-in placed."
			if primary_secured:
				line += " Back to Arthur’s Market."
			_say(line, 3.0)
		elif listing:
			maplewood.collect_listing()
			sounds.pocket()
			_log("Collected the property listing at Arthur’s Market")
			_say("Property listing pocketed. Hold Tab for entrances and calls.")
		elif calling:
			maplewood.calls.call_out(self, door)
		elif door != null:
			_say(maplewood.operate(door))
	if at_market:
		prompt = EXIT_BLOCKED if exit_blocked() else "E   Listen to the gossip at Arthur’s"
	elif target != null and target.visible:
		var item := clean.items[maplewood.keepsakes.items.find(target)]
		prompt = clean.action_prompt("E   Take the " + target.name, item.spot())
	elif elapsed < _message_until:
		prompt = _message
	elif listing:
		prompt = "E   Take the folded property listing"
	elif calling:
		prompt = "F + E   " + call_option
	else:
		prompt = maplewood.door_prompt(door) if door != null else _nearby_cue()


func _update_college(delta: float) -> void:
	if window_caught:
		return
	if college.update_schedule(elapsed):
		_log("The print-room collection has ended. A faculty copy is still in Records.")
	var restricted := college.restricted(player.position)
	var in_role := college.wardrobe.fits_role(player, elapsed)
	for guard in _guards:
		guard.tick(delta, player, false, restricted or guard.pursuing(), groups.screen, in_role)
	for visitor in _visitors:
		visitor.tick(delta, player, false, false)
	if college.windows.is_active():
		_update_window_climb(delta)
		return
	var exit_ready := primary_secured and college.at_exit(player.position)
	var light_switch := college.light_controls.target(player)
	var station := college.station_target(player) if light_switch == null else null
	var door := college.door_target(player) if light_switch == null and station == null else null
	var window := college.windows.nearby(player)
	var window_aimed := not window.is_empty() and college.windows.is_looking_at(window, player)
	if _interact_requested:
		_interact_requested = false
		if exit_ready:
			if not try_extract("Left college grounds"):
				prompt = EXIT_BLOCKED
			return
		if window_aimed:
			_start_window_climb(window)
		elif light_switch != null:
			_say(college.light_controls.operate(light_switch), 0.85)
		elif station != null:
			var prior := college.wardrobe.worn
			_say(college.use_station(station, player), 3.1, station)
			if prior != college.wardrobe.worn:
				_log("Changed into " + ("street clothes" if college.wardrobe.worn.is_empty() else College.Wardrobe.NAMES[college.wardrobe.worn]))
			if college.solved and not primary_secured:
				primary_secured = true
				_log("Final secured" if route == College.EXAM else "Prank set on stage")
		elif door != null:
			_say(college.operate(door))
	# Keep the confirmation until the player aims at a different usable item.
	if _message_station != null and station != null and station != _message_station:
		_message_until = 0.0
	if exit_ready:
		prompt = EXIT_BLOCKED if exit_blocked() else "E   Leave college grounds"
	elif elapsed < _message_until and not _message.is_empty():
		prompt = _message
	elif window_aimed:
		prompt = "E   Climb %s • Stay unseen" % window.to_lower()
	elif light_switch != null:
		prompt = college.light_controls.prompt(light_switch)
	elif station != null:
		prompt = college.station_prompt(station)
	elif door != null:
		prompt = college.door_prompt(door)
	elif not window.is_empty():
		prompt = "Look up at the open window" if college.windows.approaches[window].uses_line else "Look up at the elm’s low bough"
	else:
		prompt = _nearby_cue()


func _start_window_climb(window: String) -> void:
	var uses_line := college.windows.approaches[window].uses_line
	if uses_line and silk_lines == 0:
		_say("You have already used your silk line.")
	elif player.carrying_bulky:
		_say("You need both hands to climb. Stage the owl before making a window entry.")
	elif player.crouched:
		_say("Stand up to climb.")
	elif college.windows.begin(window, player):
		if uses_line:
			silk_lines -= 1
			_log("Silk line used at the %s" % window.to_lower())
		else:
			_log("Climbed the residence elm toward the bedroom window")
		_say("Climbing • Keep out of sight")
	else:
		_say("The approach is blocked. Move closer to the climb.")


func _update_window_climb(delta: float) -> void:
	_interact_requested = false
	var window := college.windows.active_label
	var result := college.windows.advance(player, delta)
	var observer := college.windows.witness(player, _guards + _visitors)
	if observer != null:
		window_caught = true
		caught_window = window.to_lower()
		_confirm_notice(observer.patrol_name, "seen climbing at the " + window.to_lower())
		attempt_failed.emit()
		return
	if not result.is_empty():
		_say(result)
		prompt = result
	else:
		prompt = "Climbing • Keep out of sight"


func tools_text() -> String:
	var coin_text := "1 coin" if coins == 1 else "%d coins" % coins
	for kind in [Kind.YOYO, Kind.TIN, Kind.PAPER]:
		if pocket_counts[kind]:
			coin_text += "   /   " + Pocket.NAMES[kind]
			if pocket_counts[kind] > 1:
				coin_text += " × %d" % pocket_counts[kind]
	var line_text := "1 silk line" if silk_lines == 1 else "0 silk lines"
	if bank:
		return coin_text + "   /   " + bank.inventory_text()
	if job == Job.MUSEUM:
		return coin_text + "   /   " + museum.inventory_text()
	if job == Job.COLLEGE:
		var carried_items := college.inventory_text()
		var tools := "%s   /   %s" % [coin_text, line_text]
		return tools if carried_items.is_empty() else tools + "   /   " + carried_items
	if job == Job.MAPLEWOOD:
		return coin_text + "   /   Property listing" if maplewood.listing_collected else coin_text
	if job == Job.CONSERVATORY:
		var carried := PackedStringArray([coin_text])
		if optional_secured:
			carried.append("Ledger page")
		if primary_secured:
			carried.append("Moon Orchid")
		if visitor_pass:
			carried.append("Visitor pass")
		elif has_invitation:
			carried.append("Invitation")
		if has_shift_tag:
			carried.append("Shift tag")
		if has_exhibit_key:
			carried.append("Exhibit key")
		if knows_release_code:
			carried.append("Release code")
		if has_case_ballast:
			carried.append("Tray ballast")
		return "   /   ".join(carried)
	var gallery_items := PackedStringArray([coin_text])
	if optional_secured:
		gallery_items.append("Ledger page")
	if primary_secured:
		gallery_items.append("Glass Moth")
	return "   /   ".join(gallery_items)


func evidence_recorded() -> bool:
	return not notice.is_empty() or sensor_triggered or throw_seen or (clean != null and not clean.evidence.is_empty())


func ghost_eligible() -> bool:
	return not attempt_lost() and primary_secured and notice.is_empty() and not sensor_triggered


func attempt_lost() -> bool:
	return window_caught or not caught_by.is_empty()


func exit_blocked() -> bool:
	# Check live guards. A sighting and an exit press can land on the same tick.
	return attempt_lost() or _guards.any(func(g): return g.pursuing())


func try_extract(event := "") -> bool:
	if exit_blocked():
		return false
	if not event.is_empty():
		_log(event)
	extracted.emit()
	return true


func _update_pursuit() -> void:
	var active := false
	for guard in _guards:
		if not guard.pursuing():
			continue
		active = true
		if guard.close_time >= Guard.CATCH_SECONDS:
			caught_by = guard.patrol_name
			_log(caught_by + " caught Kit")
			attempt_failed.emit()
			return
	if _in_pursuit and not active:
		_log("Lost security")
		_escaped_until = elapsed + 2.0
	_in_pursuit = active


func pursuit_status() -> String:
	# Show the most urgent threat, and the longest remaining search.
	var closest: Guard
	var approaching: Guard
	var search := 0.0
	var alerted: Guard
	for guard in _guards:
		if guard.pursuing():
			if guard.observing and (not closest or guard.close_time > closest.close_time):
				closest = guard
			if guard.approaching_sighting():
				approaching = guard
			search = maxf(search, guard.search_remaining())
		elif guard.lookout_left > 0.0 and (not alerted or guard.lookout_left > alerted.lookout_left):
			alerted = guard
	if closest:
		if closest.close_time > 0.0:
			var left := ceilf((Guard.CATCH_SECONDS - closest.close_time) * 10.0) / 10.0
			return "Caught in %.1f s   •   Break sight now!" % left
		return closest.patrol_name + " in pursuit   •   Get behind cover"
	if approaching:
		return approaching.patrol_name + " checking last sighting   •   Stay hidden"
	if search > 0.0:
		return "Searching   •   Stay out of sight for %d s" % ceili(search)
	if trespass_witness and trespass_witness.challenge_left > 0.0:
		var left := ceilf(trespass_witness.challenge_left * 10.0) / 10.0
		return "%s   •   Leave or break sight in %.1f s" % [trespass_witness.patrol_name, left]
	if alerted:
		return "%s alerted   •   Avoid being seen for %d s" % [alerted.patrol_name, ceili(alerted.lookout_left)]
	if trespass_witness and trespass_witness.suspicion >= 100.0:
		return trespass_witness.patrol_name + " reported you   •   Get out of sight"
	return "Search over   •   You lost security" if elapsed < _escaped_until else ""


func in_mist() -> bool:
	return job == Job.CONSERVATORY and MIST_REACH.has_point(Vector2(player.position.x, player.position.z))


func is_staff_area() -> bool:
	var at := player.position
	return at.z < (16.2 if at.x < -17.0 else 9.0)


func case_release_remaining() -> int:
	return ceili(maxf(0.0, case_release_until - elapsed))


func tray_hold_remaining() -> int:
	return ceili(maxf(0.0, tray_hold_until - elapsed))


func _case_open() -> bool:
	return case_key_unlatched or elapsed < case_release_until


func _key_cabinet_open() -> bool:
	return has_key_authorization or elapsed < _key_audit_until


func _update_venue_access(delta: float) -> void:
	var at_foyer := _usher.position.distance_squared_to(_foyer_door.position - Vector3.UP * 1.55) < 1.9 * 1.9
	if at_foyer:
		_admission_until = elapsed + ADMISSION_HOLD
		if not _usher_at_foyer:
			_usher.pause_for_inspection(Vector3(0.0, 0.0, 20.1), 1.15)
	_usher_at_foyer = at_foyer
	var at_potting := _groundskeeper.position.distance_squared_to(_delivery_door.position - Vector3.UP * 1.38) < 1.85 * 1.85
	if at_potting:
		_delivery_until = elapsed + ADMISSION_HOLD
		if not _groundskeeper_at_potting:
			_groundskeeper.pause_for_inspection(_delivery_door.position, 1.35)
	_groundskeeper_at_potting = at_potting
	_set_door_open(_foyer_door, foyer_open or elapsed < _admission_until)
	_set_door_open(_delivery_door, delivery_open or elapsed < _delivery_until)
	if _collection_guard.position.distance_squared_to(KEY_AUDIT_POINT) < 1.15 * 1.15:
		_key_audit_until = elapsed + KEY_AUDIT_WINDOW
	_update_tray_inspection()
	_key_lid.rotation.x = -1.8 if _key_cabinet_open() else 0.0
	_case_cover.visible = not primary_secured and not _case_open()
	_tray_indicator.visible = not primary_secured
	_tray_indicator.material_override = _secured if elapsed < tray_hold_until else _danger

	if not knows_society and not visitor_pass:
		if _society_member.position.distance_squared_to(player.position) < 3.2 * 3.2:
			_listening_time += delta
			if _listening_time >= 1.2:
				knows_society = true
				_log("Overheard the Briar Society check-in name")
				_say("Reception can look you up under the Briar Society.")
		else:
			_listening_time = 0.0


func _update_tray_inspection() -> void:
	var at_tray := _collection_guard.position.distance_squared_to(TRAY_INSPECTION_POINT) < TRAY_INSPECTION_RADIUS_SQUARED
	if tray_inspection_requested and at_tray and not _guard_at_tray and elapsed >= tray_hold_until:
		if _collection_guard.pause_for_inspection(_target_display.global_position, TRAY_GUARD_PAUSE):
			tray_inspection_requested = false
			tray_hold_until = elapsed + TRAY_CALIBRATION_WINDOW
			_log("Collection guard started the requested tray calibration")
			_say("The collection guard is calibrating the tray. The indicator is green.")
	_guard_at_tray = at_tray


func _set_door_open(door: StaticBody3D, open: bool) -> void:
	if (door.collision_layer == 0) == open:
		return
	if not open:
		var shape := door.get_child(0) as CollisionShape3D
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape.shape
		query.transform = shape.global_transform
		query.collision_mask = 2 | 4
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return
	door.collision_layer = 0 if open else SOLID_WORLD
	door.visible = not open
	sounds.door_moved(door)


func _share_attention(source: Guard, point: Vector3) -> void:
	for person in _guards + _visitors:
		person.follow_attention(source, point)


func group_status() -> String:
	if not groups.screen.is_empty():
		var covered := false
		for guard in _guards:
			if guard.observing:
				return "In group • still visible"
			covered = covered or guard.screened
		if covered:
			return "Screened by the group"
	return groups.status


func indicator_actors() -> Array:
	var actors: Array = []
	actors.append_array(_guards)
	actors.append_array(_visitors)
	if museum and museum.trolley and not museum.solved:
		actors.append(museum.trolley)
	return actors


func _nearby_cue() -> String:
	if maplewood:
		for person: Guard in _guards + _visitors:
			if person.listening_at_door() and person.position.distance_squared_to(player.position) < 25.0:
				return person.patrol_name + "   “Who’s there?”"
	if job == Job.CONSERVATORY:
		if not foyer_open and _foyer_door.collision_layer == 0 and _foyer_door.position.distance_squared_to(player.position) < 20.0:
			return "The usher is holding the foyer door."
		if not delivery_open and _delivery_door.collision_layer == 0 and _delivery_door.position.distance_squared_to(player.position) < 20.0:
			return "The groundskeeper’s round has opened the potting door."
	if not groups.dialogue.is_empty():
		return groups.dialogue
	for visitor in _visitors:
		if visitor.remark.is_empty() or visitor.observing:
			continue
		if visitor.position.distance_squared_to(player.position) < 10.24 or visitor.reaction.kind == Guard.Cue.FRIENDLY:
			return visitor.patrol_name + "   “" + visitor.remark + "”"
	return ""


func _interaction_target() -> StaticBody3D:
	var eye := player.camera.global_position
	var query := PhysicsRayQueryParameters3D.create(eye, eye - player.camera.global_basis.z * 2.7, SOLID_WORLD)
	query.hit_from_inside = true
	var space := get_world_3d().direct_space_state
	# The wings sit above the solid base. Allow aiming at them with the
	# same reach limit and an unobstructed eye-to-specimen ray.
	if gallery_display and _target_display.visible and _target_distance(gallery_display) <= 3.0:
		var moth := _target_display.global_position + Vector3.UP * 0.56
		if (-player.camera.global_basis.z).dot(eye.direction_to(moth)) > 0.95:
			var focus := PhysicsRayQueryParameters3D.create(eye, moth, SOLID_WORLD)
			focus.hit_from_inside = true
			if space.intersect_ray(focus).is_empty():
				return gallery_display
	var hit := space.intersect_ray(query)
	var target := hit.get("collider") as StaticBody3D
	if target in _interactables and _target_distance(target) <= 3.0:
		return target

	# Preserve the old extraction approach after recessing the south doors.
	if gallery_gate and _target_distance(gallery_gate) <= 3.5:
		query.to = eye - player.camera.global_basis.z * 3.6
		if space.intersect_ray(query).get("collider") == gallery_gate:
			return gallery_gate

	var nearest: StaticBody3D
	var closest := 2.2
	for item in _interactables:
		var distance := _target_distance(item)
		if distance < closest and _aims_at(item, eye):
			query.to = item.global_position
			if space.intersect_ray(query).get("collider") == item:
				closest = distance
				nearest = item
	return nearest


func _aims_at(item: StaticBody3D, eye: Vector3) -> bool:
	# Check the top of low stands as well as their centre. A player looking
	# over a clipboard can be nearly a metre above its supporting collider.
	var forward := -player.camera.global_basis.z
	var center := item.global_position
	var top := center + Vector3.UP * minf(0.5, maxf(0.0, eye.y - center.y))
	return forward.dot(eye.direction_to(center)) >= 0.7 or forward.dot(eye.direction_to(top)) >= 0.7


func _target_distance(item: StaticBody3D) -> float:
	return (player.global_position + Vector3.UP * 0.8).distance_to(item.global_position)


func _context_prompt(target: StaticBody3D) -> String:
	if target == null:
		return ""
	match int(target.get_meta(&"interaction")):
		Interaction.PRIMARY:
			if clean and not clean.cached_goal().is_empty():
				return clean.cached_goal()
			if primary_secured:
				return TARGETS[job] + " secured"
			if job == Job.CONSERVATORY:
				if not _case_open():
					return "E   Unlock the case with the exhibit key" if has_exhibit_key else "E   Inspect the sealed case"
				if has_case_ballast:
					return "E   Swap the ballast for the Moon Orchid"
				if tray_hold_remaining() == 0:
					return "E   Check the orchid case · Tray armed"
			if job == Job.GALLERY:
				var field := "" if sensor_triggered else "  ·  Outside pressure field"
				return clean.action_prompt("E   Take Glass Moth" + field, clean.items[0].spot())
			return "E   Secure " + TARGETS[job]
		Interaction.EXIT:
			if exit_blocked():
				return EXIT_BLOCKED
			if job == Job.CONSERVATORY:
				return "E   Call for the taxi" if primary_secured else "E   Check the taxi call box"
			return "E   Commit extraction" if primary_secured else "E   Check extraction gate"
		Interaction.VALVE:
			return "Valve already turned" if valve_used else "E   Turn irrigation valve"
		Interaction.OPTIONAL:
			return "Ledger page collected" if optional_secured else "E   Take optional ledger page"
		Interaction.RECEPTION:
			return "Visitor pass issued" if visitor_pass else "E   Check in for the autumn preview"
		Interaction.FOYER_DOOR:
			return "E   Present visitor pass" if visitor_pass else "E   Check the foyer door"
		Interaction.INVITATION:
			return "" if has_invitation or visitor_pass else "E   Take a spare invitation"
		Interaction.SHIFT_TAG:
			return "" if has_shift_tag else "E   Take the shift tag"
		Interaction.DELIVERY_DOOR:
			return "E   Unlatch the potting door" if has_shift_tag or player.position.x > target.position.x else "E   Check the locked potting door"
		Interaction.EXHIBIT_KEY:
			if not has_exhibit_key:
				return "E   Take the exhibit key" if _key_cabinet_open() else "E   Inspect the locked key cabinet"
		Interaction.CASE_RELEASE:
			return "E   Run the timed case release" if knows_release_code else "E   Inspect the coded case release"
		Interaction.SHOW_ORDERS:
			return "E   Read the show orders"
		Interaction.CASE_BALLAST:
			return "E   Take the tray ballast" if not has_case_ballast and not primary_secured else ""
		Interaction.TRAY_RELAY:
			return "E   Put the pressure tray on inspection hold"
		Interaction.KEY_SIGN_OUT:
			return "E   Sign out the keeper’s key" if not has_key_authorization and not has_exhibit_key else ""
		Interaction.TRAY_INSPECTION_REQUEST:
			if tray_inspection_requested:
				return "Tray calibration requested"
			return "E   Request a tray calibration" if not primary_secured else ""
	return ""


func _interact(target: StaticBody3D) -> void:
	if target == null:
		_say("Nothing usable is within reach.")
		return
	match int(target.get_meta(&"interaction")):
		Interaction.PRIMARY:
			if clean and not clean.cached_goal().is_empty():
				_say(clean.cached_goal())
				return
			if primary_secured:
				_say(TARGETS[job] + " is already secured.")
				return
			if job == Job.CONSERVATORY and not _prepare_orchid_pickup():
				return
			primary_secured = true
			tray_inspection_requested = false
			_target_display.hide()
			if clean:
				clean.taken(0)
			sounds.pocket()
			_mark_secured(target)
			_log(TARGETS[job] + " secured")
			var result: String = "Replica in place." if clean and clean.items[0].covered else TARGETS[job] + " secured."
			_say(result + (" Lose security." if exit_blocked() else " Reach the south gate."))
		Interaction.EXIT:
			if job == Job.GALLERY:
				sounds.gate(primary_secured and not exit_blocked())
			if not primary_secured:
				_log("Extraction attempted before objective secured")
				_say(clean.cached_goal() if clean and not clean.cached_goal().is_empty() else "Secure the primary objective to unlock extraction.")
				return
			if not try_extract("Extraction committed"):
				_say(EXIT_BLOCKED, 0.5)
		Interaction.VALVE:
			if valve_used:
				_say("The valve is already set.")
				return
			valve_used = true
			_walkway.material_override = _cool
			var mist_material := _mist.material_override as StandardMaterial3D
			mist_material.albedo_color.a = 0.18
			_mark_secured(target)
			_log("Irrigation valve turned • walkway wet")
			_say("Mist thickened. Walking on the wet path carries more sound.")
		Interaction.OPTIONAL:
			if optional_secured:
				_say("Ledger page already collected.")
				return
			optional_secured = true
			_mark_secured(target)
			_log("Optional objective secured • Ledger page")
			_say("Ledger page secured.")
		Interaction.RECEPTION:
			if visitor_pass:
				_say("Your visitor pass is ready. Use it at the foyer door.")
				return
			if not has_invitation and not knows_society:
				_say("For check-in, bring an invitation from the terrace or learn a group’s name from the guests.")
				return
			visitor_pass = true
			# Leave unused invitations on the terrace for other guests.
			_interactables.erase(get_node("Spare invitation"))
			_log("Visitor pass issued • " + ("invitation" if has_invitation else "Briar Society"))
			_say("Visitor pass issued. Show it at the foyer door.")
		Interaction.FOYER_DOOR:
			if not visitor_pass and player.position.z > target.position.z:
				_say("Check in at reception, or watch for the usher to admit guests.")
				return
			foyer_open = true
			_log("Foyer door opened with visitor pass" if visitor_pass else "Foyer exit unlatched from inside")
			_say("Foyer open. The collection beyond is staff only.")
		Interaction.INVITATION:
			if not has_invitation and not visitor_pass:
				has_invitation = true
				_mark_secured(target)
				_log("Spare invitation picked up on the terrace")
				_say("Take the invitation to reception.")
		Interaction.SHIFT_TAG:
			if not has_shift_tag:
				has_shift_tag = true
				_mark_secured(target)
				_log("Potting shift tag taken in the delivery court")
				_say("Use the shift tag at the potting door.")
		Interaction.DELIVERY_DOOR:
			if not has_shift_tag and player.position.x < target.position.x:
				_say("Find the shift tag at the sign-in bench or watch the groundskeeper’s rounds.")
				return
			delivery_open = true
			_log("Potting door unlatched")
			_say("Potting door open. The collection lies beyond the workroom.")
		Interaction.EXHIBIT_KEY:
			if not has_exhibit_key:
				if not _key_cabinet_open():
					_say("Sign out the key with a shift tag at the foyer custody desk, or wait for the guard’s west-bay inspection.", 6.0)
					return
				has_exhibit_key = true
				_mark_secured(target)
				_log("Exhibit key taken from the keeper’s station")
				_say("Exhibit key secured. It opens the latch. The tray is wired separately.")
		Interaction.CASE_RELEASE:
			if not primary_secured:
				if not knows_release_code:
					_say("A release code is required. Copies of the show orders are in the foyer and the delivery court.")
					return
				if _case_open():
					_say("The latch is already open.")
					return
				case_release_until = elapsed + CASE_RELEASE_WINDOW
				_log("Timed exhibit release activated")
				_say("Latch open for %d seconds. The pressure tray is on a separate circuit." % int(CASE_RELEASE_WINDOW))
		Interaction.SHOW_ORDERS:
			if not knows_release_code:
				knows_release_code = true
				_log("Learned the show release code")
			_say("Orders: use the east release for the latch. For the tray, use ballast, the rear relay, or a calibration request at the foyer handover desk.", 7.0)
		Interaction.CASE_BALLAST:
			if not has_case_ballast and not primary_secured:
				has_case_ballast = true
				_mark_secured(target)
				_log("Picked up the Moon Orchid tray ballast")
				_say("Matched ballast. Swap it into the pressure tray when the latch is open.")
		Interaction.TRAY_RELAY:
			if not primary_secured:
				if tray_hold_remaining() > 0:
					_say("Inspection hold already running.")
					return
				tray_hold_until = elapsed + TRAY_HOLD_WINDOW
				_log("Pressure tray placed on inspection hold")
				_say("Tray isolated for %d seconds. Open the latch while the hold is active." % int(TRAY_HOLD_WINDOW))
		Interaction.KEY_SIGN_OUT:
			if has_key_authorization or has_exhibit_key:
				return
			if not has_shift_tag:
				_say("The keeper’s sign-out requires a potting shift tag from the delivery court.")
				return
			has_key_authorization = true
			_log("Signed out the keeper’s key at the custody desk")
			_say("Sign-out accepted. Collect the key at the keeper’s station.")
		Interaction.TRAY_INSPECTION_REQUEST:
			if primary_secured or tray_inspection_requested:
				return
			if not knows_release_code:
				_say("Use the show order to request a calibration. Copies are in the foyer and delivery court.")
				return
			tray_inspection_requested = true
			_log("Filed a tray calibration request at the foyer handover desk")
			_say("The collection guard will isolate the tray when he next reaches the case. Watch his patrol.", 5.0)


func _prepare_orchid_pickup() -> bool:
	if not _case_open():
		if not has_exhibit_key:
			_say("The latch needs the keeper’s key or the east release. The red lamp marks a separate pressure tray.")
			return false
		case_key_unlatched = true
		_log("Moon Orchid latch opened with the exhibit key")
		_say("Latch open. Check the tray before lifting the orchid.")
		return false
	if has_case_ballast:
		has_case_ballast = false
		ballast_swapped = true
		_log("Ballast swapped into the pressure tray")
		return true
	if tray_hold_remaining() > 0:
		return true
	_say("The tray is armed. Bring the matched ballast, use the rear inspection relay, or request a guard calibration.", 5.0)
	return false


func _mark_secured(target: StaticBody3D) -> void:
	for child in ["Pickup", "Ledger"]:
		if target.has_node(child):
			var model := target.get_node(child) as Node3D
			Props.pocket(model, player.camera)
			model.hide()
			_interactables.erase(target)
			return
	if job == Job.GALLERY:
		return
	var surface := target.get_node("Surface") as MeshInstance3D
	surface.material_override = _secured


func _update_throw(delta: float, climbing: bool) -> void:
	if throw_arc.flying:
		var impact := throw_arc.advance(delta)
		if impact.is_finite():
			_land_coin(impact)
	if not _aiming_coin and not _placing:
		return
	if climbing or _interact_requested or (bank and bank.exchanging()):
		cancel_aim()
		return
	if player.carrying_bulky or _count(selected) == 0:
		cancel_aim()
		if player.carrying_bulky:
			_say("You need both hands for the case." if job == Job.MUSEUM else "Set down the owl to free your hands.")
		else:
			_say("No coins remaining.")
		return
	if selected == Kind.PAPER:
		if _placing:
			cancel_aim()
			_item_note("Hold Q to read the Gazette.")
			return
		reading = true
		player.blending = not restricted_here() and throw_arc.can_blend(player) and not _guards.any(func(g): return g.pursuing())
		return
	if _placing:
		_placing = false
		if throw_arc.place(player.camera, selected):
			_log(Pocket.NAMES[selected] + " placed quietly")
			_spend(selected)
			sounds.pocket()
		else:
			_item_note("Look at a nearby flat surface.")
		return
	var valid := throw_arc.predict(player.camera)
	if not _coin_requested:
		if valid:
			throw_arc.preview(player.camera)
		else:
			throw_arc.hide_preview()
		return
	cancel_aim()
	if not valid:
		_say("No room to throw. %s kept." % Pocket.NAMES[selected])
		return
	var at := throw_arc.path[-1]
	if selected == Kind.COIN and _nearest_guard(at, Pocket.REACH[selected], true) == null:
		_say("Nobody can investigate there. Coin kept.")
		return

	# Remember who saw the release, before anyone moves or turns to the sound.
	_throw_witnesses.clear()
	for person in _guards + _visitors:
		if person.sees_throw(player, in_mist()):
			_throw_witnesses.append(person)
			if not diversion_reported:
				reported_item = selected
			throw_seen = true
			person.watch_thrower(player.camera.global_position)
	var title: String = Pocket.NAMES[selected]
	sounds.toss()
	throw_arc.launch(selected)
	_spend(selected)
	_log(title + " thrown")
	_say(title + " thrown.", 0.55)


func _npc_found_item(person: Node3D, at: Vector3, kind: int) -> void:
	var who := "A customer"
	if person is Guard:
		who = person.patrol_name
		person.found_coin(at)
	if clean and clean.evidence.is_empty():
		clean.evidence = who + " found a distraction"
	var note: String = who + " pocketed the " + Pocket.NAMES[kind].to_lower() + "."
	_log(note)
	sounds.found(at)
	if player.global_position.distance_to(at) < 8.0 and elapsed >= _message_until:
		_say(note, 1.65)


func _land_coin(at: Vector3) -> void:
	var listener := _nearest_guard(at, Pocket.REACH[throw_arc.flight_kind], true, _throw_witnesses)
	if listener != null:
		var via := maplewood.lure_threshold(listener.position, at, Guard.BODY_RADIUS) if maplewood else Vector3.INF
		listener.investigate(at, Guard.LURE_SOUNDS[throw_arc.flight_kind], via)
		if not _throw_witnesses.is_empty():
			diversion_reported = true
	if not _throw_witnesses.is_empty():
		sounds.alarm()
		_say("Someone saw you throw it.", 1.6)
	elif listener == null:
		_say("No one followed the sound.", 1.4)
	_throw_witnesses.clear()


func _hear_footstep(at: Vector3, crouched: bool) -> void:
	if crouched or (job == Job.CONSERVATORY and not is_staff_area()) or (job == Job.MAPLEWOOD and not maplewood.restricted(at)):
		return
	if bank and not bank.restricted(at):
		return
	if job == Job.MUSEUM and not museum.restricted(at):
		return
	if job == Job.COLLEGE and not college.restricted(at):
		return
	var listener := _nearest_guard(at, 7.0 if player.on_wet_walkway else 4.2)
	if listener != null:
		listener.investigate(at, "footsteps")


func _nearest_guard(at: Vector3, hearing_range: float, coin := false, excluded: Array[Guard] = []) -> Guard:
	var closest := hearing_range
	var nearest: Guard
	# A coin or a step travels from the floor, independently of the player's
	# visibility. A solid barrier halves the range. Keep alerts on this storey.
	var source := at + Vector3.UP * 0.15
	var space := get_world_3d().direct_space_state
	for guard in _guards:
		if coin and (guard in excluded or not guard.can_investigate_coin()):
			continue
		var distance := guard.global_position.distance_to(at)
		if distance >= closest or absf(at.y - guard.global_position.y) > 2.0:
			continue
		if distance >= hearing_range * 0.5:
			var query := PhysicsRayQueryParameters3D.create(source, guard.eye_position(), SOLID_WORLD | College.GLASS)
			query.hit_from_inside = true
			if not space.intersect_ray(query).is_empty():
				continue
		nearest = guard
		closest = distance
	return nearest


func _pressure_crossed(body: Node3D) -> void:
	if body != player or sensor_triggered:
		return
	sensor_triggered = true
	sounds.alarm()
	_log("Pressure sensor registered a crossing")
	_say("Pressure sensor registered the display boundary crossing.")


func _confirm_notice(patrol_name: String, stimulus: String, witness: Guard = null) -> void:
	sounds.alarm()
	for guard in _guards:
		if guard.pursuing():
			pursuit_started = true
		elif witness and not witness.security and guard.hear_identification(witness.global_position):
			_log(patrol_name + " alerted " + guard.patrol_name)
	if patrol_name not in observers:
		observers.append(patrol_name)
	notice = patrol_name + " / " + stimulus
	if maplewood and stimulus == Guard.TRESPASS:
		_say(patrol_name + " reported you for trespassing. Ghost rating lost.")
	_log("Confirmed notice • " + notice)


func _log(message: String) -> void:
	var seconds := int(elapsed)
	events.append("%02d:%02d   %s" % [seconds / 60, seconds % 60, message])
	if events.size() > 8:
		events.pop_front()


func _say(message: String, duration := 3.1, station: StaticBody3D = null) -> void:
	_message_station = station
	_message = message
	_message_until = elapsed + duration


func _build_world() -> void:
	if job == Job.BANK:
		bank = Bank.new()
		bank.name = "UnionMercantile"
		add_child(bank)
		bank.build(self)
		return
	if job == Job.MUSEUM:
		museum = Museum.new()
		museum.name = "Linden"
		museum.scenario = route
		add_child(museum)
		museum.build(self)
		for person in _guards + _visitors:
			person.collision_mask |= Museum.GLASS
			person.use_baked_navigation = false
		return
	if job == Job.COLLEGE:
		college = College.new()
		college.name = "College"
		college.scenario = route
		add_child(college)
		college.build()
		CollegeCast.build(self, route == College.PRANK)
		for person in _guards + _visitors:
			person.collision_mask |= College.GLASS
		return
	if job == Job.MAPLEWOOD:
		maplewood = Maplewood.new()
		maplewood.name = "Maplewood"
		maplewood.after_dark = route == 1
		add_child(maplewood)
		maplewood.build()
		_maplewood_margaret = MaplewoodCast.build(self, maplewood.after_dark)
		for person in _guards + _visitors:
			person.collision_mask |= Maplewood.GLASS
		return
	if job == Job.GALLERY:
		Gallery.new().build(self)
		_build_navigation()
		_add_guard("Gallery patrol", [Vector3(-2, 0, 2), Vector3(8, 0, 2), Vector3(8, 0, -5), Vector3(-2, 0, -5)]).security = true
		_add_guard("Night guard", [Vector3(10, 0, -10), Vector3(-9, 0, -10), Vector3(-9, 0, 9), Vector3(10, 0, 9)]).security = true
		return
	var accent := _plant
	_build_lighting()
	ConservatoryGrounds.new(self).build()
	for side in [-1, 1]:
		_solid("Room divider", Vector3(side * 10, 1.5, -7), Vector3(14, 3, 0.4), _wall)
		_box("Divider trim", Vector3(side * 10, 3.05, -7), Vector3(14, 0.12, 0.48), accent)
		_box("Perimeter trim", Vector3(side * 16.65, 0.15, 0), Vector3(0.12, 0.3, 33), accent)
	for i in range(-3, 4):
		var joint_height := 0.032
		_box("Floor joint", Vector3(0, joint_height, i * 4), Vector3(33, 0.004, 0.022), _wall)

	_solid("Low plinth", Vector3(-5, 0.55, -1), Vector3(4, 1.1, 1.1), accent)
	_solid("Tall display wall", Vector3(5, 1.65, -2.5), Vector3(0.5, 3.3, 7), _wall)
	_solid("Crate cover", Vector3(9, 0.65, 4), Vector3(2, 1.3, 2), _trim)
	_solid("Service corridor", Vector3(-11, 1.4, -1), Vector3(1.8, 2.8, 11), accent)

	_build_conservatory()
	_add_interactable("Primary display", Vector3(1, 0.65, 0), Vector3(1.4, 1.3, 1.4), _gold, Interaction.PRIMARY)
	_build_orchid_display()
	_add_interactable("South gate call box", Vector3(10, 0.91, 51.9), Vector3(0.7, 1.82, 0.56), _cool, Interaction.EXIT)
	var ledger := _add_interactable("Ledger page", Vector3(-8, 0.5, 3), Vector3(0.7, 1, 0.4), _trim, Interaction.OPTIONAL)
	Props.build(ledger, ledger.name, 0.5)
	_build_navigation()

	_add_conservatory_cast()


func _build_navigation() -> void:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = SOLID_WORLD
	mesh.agent_height = 2.0
	mesh.agent_radius = 0.5
	mesh.agent_max_climb = 0.0
	var geometry := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, geometry, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, geometry)
	var region := NavigationRegion3D.new()
	region.name = "GuardNavigation"
	region.navigation_mesh = mesh
	add_child(region)


func _build_conservatory() -> void:
	var desk := _add_interactable("Reception desk", Vector3(-6.1, 0.55, 23.8), Vector3(3.4, 1.1, 1.05), _trim, Interaction.RECEPTION)
	_box("Reception countertop", Vector3(0, 0.58, 0), Vector3(3.6, 0.12, 1.2), _gold, desk)
	for i in range(3):
		var card := _box("Invitation stock", Vector3(0.48 + i * 0.09, 0.655 + i * 0.012, -0.1), Vector3(0.28, 0.015, 0.39), _secured, desk)
		card.rotation.y = (i - 1) * 0.22
	var paper := _material(Color("#eddfbd"))
	_box("Visitor register cover", Vector3(-0.6, 0.66, 0.12), Vector3(0.76, 0.05, 0.53), _floor, desk)
	for x in [-0.78, -0.42]:
		_box("Open register page", Vector3(x, 0.701, 0.12), Vector3(0.35, 0.024, 0.48), paper, desk)
		for i in range(5):
			_box("Register ruled line", Vector3(x, 0.715, -0.025 + i * 0.07), Vector3(0.28, 0.003, 0.006), _trim, desk)
	_oval(Vector3(1.12, 0.70, 0.30), Vector3(0.29, 0.17, 0.29), _gold, desk)
	_box("Service bell button", Vector3(1.12, 0.75, 0.30), Vector3(0.045, 0.06, 0.045), _gold, desk)
	_box("Arrival pen", Vector3(-0.55, 0.73, 0.02), Vector3(0.021, 0.021, 0.23), _floor, desk).rotation.y = 0.45
	for i in range(3):
		var x := -6.29 + i * 1.18
		_box("Specimen tray", Vector3(x, 1.125, -1.0), Vector3(0.86, 0.05, 0.76), _trim)
		var specimen := _oval(Vector3(x, 1.30, -1.08), Vector3(0.54, 0.61 + 0.12 * i, 0.48), _plant, self)
		specimen.rotation.z = 0.17 * (i - 1)
		_box("Specimen accession card", Vector3(x, 1.17, -0.66), Vector3(0.35, 0.025, 0.15), paper).rotation.x = -0.28
	_foyer_door = _add_interactable("Foyer door", Vector3(0, 1.55, 17.02), Vector3(5.02, 3.1, 0.06), _cool, Interaction.FOYER_DOOR)
	for i in range(-2, 3):
		_box("Bronze door mullion", Vector3(i * 0.96, 0, 0.047), Vector3(0.075, 3.1, 0.075), _trim, _foyer_door)
	_box("Brass pull", Vector3(0.23, -0.46, 0.072), Vector3(0.058, 0.55, 0.09), _gold, _foyer_door)
	_box("Brass pull", Vector3(-0.23, -0.46, 0.072), Vector3(0.058, 0.55, 0.09), _gold, _foyer_door)
	_delivery_door = _add_interactable("Potting door", Vector3(-17.0, 1.38, 2.8), Vector3(0.06, 2.76, 5.28), _plant, Interaction.DELIVERY_DOOR)
	for i in range(-2, 3):
		_box("Potting door slat", Vector3(-0.047, 0, i * 0.95), Vector3(0.08, 2.74, 0.12), _trim, _delivery_door)
	_sign("POTTING DOOR", Vector3(-17.1, 1.98, 2.8), Color("#f0e3bf"))
	_add_venue_station("Spare invitation", "INVITATIONS", Vector3(6.4, 0.5, 25.6), Interaction.INVITATION)
	_add_venue_station("Shift tag", "DELIVERY SIGN-IN", Vector3(-26.3, 0.5, 7.0), Interaction.SHIFT_TAG)
	_add_venue_station("Exhibit key", "KEEPER’S STATION", Vector3(-4.9, 0.5, -4.4), Interaction.EXHIBIT_KEY)
	_add_venue_station("Case release", "EXHIBIT RELEASE", Vector3(8.3, 0.5, 6.15), Interaction.CASE_RELEASE)
	_add_venue_station("Foyer show orders", "SHOW ORDERS", Vector3(-7.5, 0.5, 12.1), Interaction.SHOW_ORDERS)
	_add_venue_station("Delivery show orders", "DELIVERY RECORDS", Vector3(-27.3, 0.5, 6.2), Interaction.SHOW_ORDERS)
	_add_venue_station("Tray ballast", "MATCHED BALLAST", Vector3(-14.7, 0.5, -2.35), Interaction.CASE_BALLAST)
	_add_venue_station("Inspection relay", "INSPECTION RELAY", Vector3(11.65, 0.5, -2.8), Interaction.TRAY_RELAY)
	_add_venue_station("Key custody desk", "KEY SIGN-OUT", Vector3(6.7, 0.5, 15.9), Interaction.KEY_SIGN_OUT)
	_add_venue_station("Exhibit handover desk", "EXHIBIT HANDOVER", Vector3(13.05, 0.5, 14.7), Interaction.TRAY_INSPECTION_REQUEST)
	_tray_indicator = _box("Pressure tray lamp", Vector3(1.48, 1.06, 0.714), Vector3(0.15, 0.11, 0.035), _danger)
	for i in range(8):
		var at := Vector3(-13.0 + (i % 4) * 8.5, 0.45, 7.0 - (i / 4) * 8.0)
		_solid("Fern planter", at, Vector3(2.1, 0.9, 2.1), _trim)
		for leaf in range(5):
			var direction := Vector3(cos(leaf * TAU / 5.0), 0.0, sin(leaf * TAU / 5.0))
			var foliage := _oval(at + Vector3.UP * (0.94 + 0.11 * leaf) + direction * 0.48, Vector3(1.17, 0.97, 0.45), _plant, self)
			foliage.rotation.y = -leaf * TAU / 5.0
			foliage.rotation.z = 0.3
	var haze := _material(Color(0.67, 0.84, 0.82, 0.10))
	haze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mist = _box("Irrigation mist", Vector3(2, 1.3, 0), Vector3(7, 2.6, 9), haze)
	_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_walkway = _box("Irrigation walkway", Vector3(1, 0.036, 0), Vector3(5, 0.01, 11), _material(Color("#556758")))
	_add_interactable("Irrigation valve", Vector3(-8, 0.9, -4), Vector3(0.75, 1.8, 0.75), _cool, Interaction.VALVE)
	_box("Valve handle", Vector3(-8, 1.65, -3.5), Vector3(0.83, 0.18, 0.36), _gold)
	_sign("IRRIGATION", Vector3(-8, 2.08, -4), Color("#bfd5cb"))
	_sign("MOON ORCHID", Vector3(1, 2.42, 0), Color("#f8dfab"))


func _add_venue_station(label: String, sign_text: String, at: Vector3, use: Interaction) -> void:
	var stand := _add_interactable(label, at, Vector3(0.92, 1.0, 0.69), _trim, use)
	_box("Station cap", Vector3(0, 0.52, 0), Vector3(1.03, 0.07, 0.77), _cool, stand)
	match use:
		Interaction.EXHIBIT_KEY:
			_key_lid = Props.key_box(stand)
			Props.build(stand, label, 0.567)
		Interaction.INVITATION, Interaction.SHIFT_TAG, Interaction.CASE_BALLAST:
			Props.build(stand, label, 0.555)
		Interaction.SHOW_ORDERS, Interaction.KEY_SIGN_OUT, Interaction.TRAY_INSPECTION_REQUEST:
			Props.clipboard(stand)
		_:
			Props.controls(stand)
	# A two-sided screwed-on plate stays with the furniture.
	for side: float in [-1.0, 1.0]:
		_box("Station plaque", Vector3(0, 0.34, side * 0.352), Vector3(0.83, 0.17, 0.016), _floor, stand)
		var lettering := Label3D.new()
		lettering.text = sign_text
		lettering.font_size = 42
		lettering.pixel_size = minf(0.0021, 0.77 / (sign_text.length() * 31.0))
		lettering.position = Vector3(0,0.34,side * 0.363)
		lettering.rotation.y = PI if side < 0 else 0.0
		lettering.modulate = Color("#fff0ca")
		lettering.outline_size = 0
		stand.add_child(lettering)
		for x: float in [-0.39,0.39]:
			_oval(Vector3(x,0.34,side * 0.361), Vector3(0.017,0.017,0.008), _gold, stand)


func _build_orchid_display() -> void:
	_target_display = Node3D.new()
	_target_display.name = "Exhibit"
	_target_display.position = Vector3(1, 1.3, 0)
	add_child(_target_display)
	var exhibit := _material(Color("#ffcd72"))
	_box("Orchid stem", Vector3(0, 0.25, 0), Vector3(0.06, 0.50, 0.06), _plant, _target_display)
	var petal_material := _material(Color("#dfc4eb"))
	for i in range(5):
		var angle := i * TAU / 5.0
		var petal := _oval(Vector3(cos(angle) * 0.14, 0.56 + sin(angle) * 0.14, 0), Vector3(0.18, 0.10, 0.10), petal_material, _target_display)
		petal.rotation.z = angle
	_oval(Vector3(0, 0.56, 0.05), Vector3(0.09, 0.09, 0.09), exhibit, _target_display)
	_case_cover = Node3D.new()
	_case_cover.name = "Sealed orchid case"
	_case_cover.position = Vector3(1, 1.3, 0)
	add_child(_case_cover)
	var glass := _material(Color(0.65, 0.82, 0.77, 0.19))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.21
	var pane := _box("Exhibit glass", Vector3(0, 0.48, 0), Vector3(1.2, 0.96, 1.2), glass, _case_cover)
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-0.61, 0.61]:
		for z in [-0.61, 0.61]:
			_box("Case upright", Vector3(x, 0.48, z), Vector3(0.06, 0.96, 0.06), _trim, _case_cover)
		_box("Roof rail", Vector3(x, 0.96, 0), Vector3(0.065, 0.06, 1.28), _trim, _case_cover)
		_box("Roof rail", Vector3(0, 0.96, x), Vector3(1.28, 0.06, 0.065), _trim, _case_cover)


func _build_lighting() -> void:
	var world := WorldEnvironment.new()
	var atmosphere := Environment.new()
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	var sky := Sky.new()
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color("#5b8393")
	gradient.sky_horizon_color = Color("#d8c1a4")
	gradient.ground_horizon_color = Color("#c0ab88")
	gradient.ground_bottom_color = Color("#5c6053")
	sky.sky_material = gradient
	atmosphere.sky = sky
	atmosphere.background_mode = Environment.BG_SKY
	atmosphere.ambient_light_color = Color("#d1d9c1")
	atmosphere.ambient_light_energy = 0.42
	world.environment = atmosphere
	add_child(world)
	var light := DirectionalLight3D.new()
	light.shadow_enabled = true
	light.rotation_degrees = Vector3(-34, -132, 0)
	light.light_color = Color("#ffe9d1")
	light.light_energy = 0.90
	light.light_specular = 0.34
	light.directional_shadow_max_distance = 100.0
	add_child(light)


func _add_conservatory_cast() -> void:
	_collection_guard = _add_guard("Collection guard", [Vector3(-2, 0, 2), Vector3(8, 0, 2), Vector3(8, 0, -5), KEY_AUDIT_POINT], Color("#344d55"))
	_collection_guard.security = true
	_add_guard("Foyer security", [Vector3(3.6, 0, 12.3), Vector3(-6.1, 0, 12.2), Vector3(-1.5, 0, 8.25), Vector3(2, 0, 11.2)], Color("#344d55")).security = true
	_groundskeeper = _add_guard("Groundskeeper", [Vector3(-22.5, 0, 12.7), Vector3(-25.7, 0, 10.0), Vector3(-23.1, 0, 3.5), Vector3(-18.2, 0, 2.65), Vector3(-19.4, 0, 6.8)], Color("#6b6147"), Guard.Model.HAROLD)
	_add_visitor("Reception host", [Vector3(-6.1, 0, 22.7)], Color("#80594f"), "May I see your invitation?", Guard.Model.MARGARET)
	_usher = _add_visitor("Preview usher", [Vector3(3.2, 0, 20.8), Vector3(0, 0, 18.3), Vector3(0.9, 0, 19.8), Vector3(4.9, 0, 23.9), Vector3(5.4, 0, 27.5)], Color("#80594f"), "I’ll hold the foyer door on my next round.", Guard.Model.HAROLD)
	_society_member = _add_visitor("Garden club member", [Vector3(-3.85, 0, 44), Vector3(-4.35, 0, 37.6), Vector3(-4.8, 0, 29.9), Vector3(-7.65, 0, 33.55)], Color("#ba784d"), "Tell reception you’re with the Briar Society.", Guard.Model.MARGARET)
	_add_visitor("Guest in green", [Vector3(4.7, 0, 40.9), Vector3(4.5, 0, 33), Vector3(5.7, 0, 28.4), Vector3(8.1, 0, 37.1)], Color("#69846a"))
	_add_visitor("Guest in blue", [Vector3(7.6, 0, 42.7), Vector3(9.6, 0, 36.0), Vector3(6.7, 0, 32.1)], Color("#667d96"), "", Guard.Model.HAROLD)
	_add_visitor("Committee member", [Vector3(-8.6, 0, 26.1), Vector3(-11.0, 0, 28.3), Vector3(-11.1, 0, 35.0), Vector3(-7.1, 0, 30.0)], Color("#d0ba89"), "The orchid is staying in the collection tonight.", Guard.Model.MARGARET)
	_add_visitor("Catering attendant", [Vector3(10.4, 0, 22.5), Vector3(8.2, 0, 23.7), Vector3(11.1, 0, 27.2), Vector3(8.8, 0, 30.5)], Color("#d8cebe"), "I’ll bring another tray out before the next group arrives.")
	_add_visitor("Preview guest", [Vector3(5.4, 0, 24.65), Vector3(4.4, 0, 23.6), Vector3(4.3, 0, 19.4)], Color("#a45d69"), "We’re early. Let’s wait on the terrace.")
	_add_visitor("Arriving guest", [Vector3(4.8, 0, 49.7), Vector3(3, 0, 44.7), Vector3(5.5, 0, 40.0), Vector3(2.7, 0, 46.4)], Color("#d5a252"))
	_add_visitor("Guest by the fountain", [Vector3(-2, 0, 37.55), Vector3(-0.4, 0, 37.7), Vector3(-3.7, 0, 36.4)], Color("#887285"), "", Guard.Model.MARGARET)
	_add_visitor("Guest in the foyer", [Vector3(-3.9, 0, 15.2), Vector3(0, 0, 13.4), Vector3(4.4, 0, 15.2)], Color("#b29169"), "The far doors lead to the staff collection.", Guard.Model.HAROLD)


func _add_guard(patrol_name: String, points: PackedVector3Array, skin_color := Color.TRANSPARENT, model := Guard.Model.COLLINS) -> Guard:
	var guard := Guard.new()
	guard.name = patrol_name
	guard.patrol_name = patrol_name
	guard.patrol = points
	guard.character_model = model
	guard.skin_color = skin_color
	guard.position = points[0]
	guard.event_logged.connect(_log)
	guard.notice_confirmed.connect(_confirm_notice.bind(guard))
	guard.attention_drawn.connect(_share_attention)
	add_child(guard)
	_guards.append(guard)
	return guard


func _add_visitor(guest_name: String, points: PackedVector3Array, skin_color: Color, remark := "", model := Guard.Model.CONNIE) -> Guard:
	var guest := Guard.new()
	guest.name = guest_name
	guest.patrol_name = guest_name
	guest.patrol = points
	guest.position = points[0]
	if points.size() == 1:
		guest.rotation.y = PI
	guest.character_model = model
	guest.skin_color = skin_color
	guest.visitor = true
	guest.remark = remark
	add_child(guest)
	_visitors.append(guest)
	return guest


func _add_interactable(label: String, at: Vector3, size: Vector3, material: Material, use: Interaction) -> StaticBody3D:
	var body := _solid(label, at, size, material)
	body.set_meta(&"interaction", use)
	_interactables.append(body)
	return body


func _solid(label: String, at: Vector3, size: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	body.collision_layer = SOLID_WORLD
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	_box("Surface", Vector3.ZERO, size, material, body)
	add_child(body)
	return body


func _box(label: String, at: Vector3, size: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.name = label
	var box := BoxMesh.new()
	box.size = size
	surface.mesh = box
	surface.material_override = material
	surface.position = at
	if parent == null:
		parent = self
	parent.add_child(surface)
	return surface


func _oval(at: Vector3, size: Vector3, material: Material, parent: Node3D) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.mesh = SphereMesh.new()
	surface.scale = size / Vector3(1, 2, 1)
	surface.position = at
	surface.material_override = material
	parent.add_child(surface)
	return surface


func _sign(label: String, at: Vector3, color: Color) -> void:
	var sign := Label3D.new()
	sign.position = at
	sign.text = label
	sign.modulate = color
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 42
	sign.pixel_size = 0.0045
	sign.outline_size = 10
	add_child(sign)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material
