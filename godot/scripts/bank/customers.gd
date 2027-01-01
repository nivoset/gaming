extends Node3D

const Customer := preload("res://scripts/bank/customer.gd")
const DESK := Vector3(-5.69, 0, 5)
const DOOR := Vector2(-0.64, 11)
const START := Vector2(-19.8, 14.65)
const EXIT := Vector2(19.8, 14.65)
const FORMS := 3
const SEAT_X := [-5.425, -4.675, 4.675, 5.425, 6.175]
const WINDOWS := [-4.56, 0.0, 4.56]
const LIMIT := 4
const POOL_SIZE := 25
enum Need { DEPOSIT, CHEQUE, PASSBOOK }
enum State { AWAY, ENTER, WRITE, WAIT, AISLE, LINE, SERVE, LEAVE }

class Visit:
	var body := Customer.new()
	var state := State.AWAY
	var need := Need.CHEQUE
	var path: Array[Vector2] = []
	var timer := 0.0
	var speed := 1.4
	var slot := -1
	var lane := -1
	var blocked := 0.0
	var yaw := 0.0

	func point() -> Vector2:
		return Vector2(body.position.x, body.position.z)

	func place(at: Vector2) -> void:
		body.position = Vector3(at.x, 0.02, at.y)

var people: Array[Visit] = []
var lines := [[], [], []]
var forms: Array[Visit] = []
var seats: Array[Visit] = []
var rng := RandomNumberGenerator.new()
var wave := 0
var remaining := 0
var next_arrival := 0.0
var departures := 0


func build(bank) -> void:
	name = "Bank customers"
	rng.seed = 1972
	forms.resize(FORMS)
	seats.resize(SEAT_X.size())
	bank._counter(DESK, "DEPOSIT SLIPS", 3.31)
	for i in FORMS:
		var p := Vector3(_form(i).x, 1.016, DESK.z + 0.24)
		bank._paper(p, "DEPOSIT")
		bank.round_part(p + Vector3(0.353, 0, -0.149), 0.062, 0.041, bank.BRASS)
		bank.round_part(p + Vector3(0.353, 0.085, -0.149), 0.012, 0.161, bank.INK)
	# The two returns conceal the ends of the pavement route from the steps.
	for side in [-1, 1]:
		var p := Vector3(19.45 * side, 1.21, 15.45)
		bank.box("Arcade return", p, Vector3(2.16, 2.42, 0.22), bank.STONE, true, &"ashlar")
		bank.plaque("TRAM STOP", p + Vector3(0, 0.42, 0.14), 1.93, 0.37)
	var shared := {}
	for i in POOL_SIZE:
		var v := Visit.new()
		add_child(v.body)
		v.body.name = "Customer %02d" % (i + 1)
		v.body.dress(i, shared)
		bank._contact(Vector3.ZERO, Vector2(0.24, 0.17), 0.36, 0.57, v.body)
		v.body.hide()
		people.append(v)
	# Open on a busy branch, part-way through three different transactions.
	for lane in 3:
		for rank in [3, 2, 3][lane]:
			var v := _admit(Need.CHEQUE if rank % 2 else Need.DEPOSIT)
			_join(v, lane)
			v.place(v.path.pop_back())
			v.path.clear()
			if rank == 0:
				_serve(v)
				v.timer = [6.5, 2.7, 9.4][lane]
	for slot in [0, 2]:
		var v := _admit(Need.DEPOSIT)
		_reserve(v, slot)
		v.place(_form(slot))
		v.timer = 5.5 + slot * 3
	for slot in [0, 2, 4]:
		var v := _admit(Need.PASSBOOK)
		_reserve(v, slot)
		v.place(_seat(slot))
		v.yaw = PI
		v.body.rotation.y = PI
		v.timer = 7.5 + slot * 3.2
	for v in people:
		if v.state != State.AWAY:
			_pose(v, 1, 0)
	_arrive(Vector2(-0.64, 12.5), Need.DEPOSIT)
	_arrive(Vector2(-0.64, 15.2), Need.CHEQUE)


func _admit(need: Need) -> Visit:
	for v in people:
		if v.state == State.AWAY:
			v.need = need
			v.blocked = 0
			v.slot = -1
			v.lane = -1
			v.speed = rng.randf_range(1.24, 1.57)
			v.state = State.ENTER
			v.body.show()
			return v
	return null


func _arrive(at: Vector2, need: Need) -> bool:
	var v := _admit(need)
	if v == null:
		return false
	v.place(at)
	if at == START:
		v.path.append_array([Vector2(-17.75, 14.65), Vector2(-16.5, 16.4), Vector2(-2.3, 16.4), Vector2(-0.64, 15.2)])
	v.path.append(DOOR)
	v.yaw = -PI / 2 if at == START else 0.0
	_pose(v, 1, 0)
	return true


func _form(i: int) -> Vector2:
	return Vector2(DESK.x + (i - 1) * 1.04, DESK.z + 0.836)


func _seat(i: int) -> Vector2:
	# Leave the end next to the stair rail free.
	return Vector2(SEAT_X[i], 1.17)


func _reserve(v: Visit, slot: int) -> void:
	v.slot = slot
	if v.need == Need.DEPOSIT:
		forms[slot] = v
		v.state = State.WRITE
		v.timer = rng.randf_range(9, 16)
	else:
		seats[slot] = v
		v.state = State.WAIT
		v.timer = rng.randf_range(12, 24)


func _enter(v: Visit) -> void:
	if v.need != Need.CHEQUE:
		var slots := forms if v.need == Need.DEPOSIT else seats
		var start := rng.randi_range(0, slots.size() - 1)
		for i in slots.size():
			var slot := (start + i) % slots.size()
			if slots[slot] == null:
				_reserve(v, slot)
				break
	if v.state == State.WRITE:
		var x := _form(v.slot).x
		v.path.append_array([Vector2(-3.85, 8.45), Vector2(x, 7.55), _form(v.slot)])
		return
	if v.state == State.ENTER and v.need != Need.CHEQUE:
		# Temporarily hold outside the teller aisles until a station frees up.
		return
	var left := _seat(v.slot).x < 0 if v.state == State.WAIT else rng.randf() < 0.54
	if left:
		v.path.append_array([Vector2(-4.7, 8.7), Vector2(-7.99, 7.68), Vector2(-7.99, 3.31)])
	else:
		v.path.append_array([Vector2(3.65, 8.71), Vector2(4.39, 7.53), Vector2(4.39, 3.23)])
	if v.state == State.WAIT:
		var seat := _seat(v.slot)
		v.path.append_array([Vector2(seat.x, 2.48), seat])
	else:
		_aisle(v, left)


func _aisle(v: Visit, left: bool) -> void:
	v.state = State.AISLE
	var x := -3.53 if left else 2.08
	v.path.append_array([Vector2(x, 2.35 if left else 1.52), Vector2(x, -1.74)])


func _shortest(v: Visit) -> int:
	var best := -1
	var score := INF
	for i in lines.size():
		# Let the previous arrival reach the line before another approaches
		# from the opposite side of the hall.
		if not lines[i].is_empty() and lines[i].back().path.size() > 1:
			continue
		# Each aisle feeds the two nearest windows. Only cross the whole
		# hall when both of those lines are full.
		var cost: float = lines[i].size() + absf(WINDOWS[i] - v.point().x) * 0.095
		if WINDOWS[i] * v.point().x < 0:
			cost += LIMIT
		if cost < score and lines[i].size() < LIMIT:
			score = cost
			best = i
	return best


func _place(lane: int, rank: int) -> Vector2:
	# Window five bends around the lectern.
	return Vector2(WINDOWS[lane] + (rank * 0.47 if lane == 2 else 0.0), -7.075 + rank * 1.01)


func _join(v: Visit, lane: int) -> void:
	v.state = State.LINE
	v.lane = lane
	var rank: int = lines[lane].size()
	lines[lane].append(v)
	if lane == 2:
		v.path.append_array([Vector2(2.34, -2.22), Vector2(6.18, -2.22), _place(lane, 3)])
	else:
		v.path.append(Vector2(WINDOWS[lane], -3.02))
	v.path.append(_place(lane, rank))


func _serve(v: Visit) -> void:
	v.state = State.SERVE
	v.timer = rng.randf_range(10, 15) if v.need != Need.CHEQUE else rng.randf_range(7, 11)


func _leave(v: Visit) -> void:
	var queue: Array = lines[v.lane]
	queue.pop_front()
	for rank in queue.size():
		var next: Visit = queue[rank]
		if next.path.is_empty():
			next.path.append(_place(v.lane, rank))
		else:
			next.path[-1] = _place(v.lane, rank)
	v.state = State.LEAVE
	var x: float = [-2.48, 1.1, 6.74][v.lane]
	v.path.append_array([Vector2(x, -6.89), Vector2(7.45 if v.lane == 2 else x, -2.31),
		Vector2(8.58, -2.23), Vector2(8.58, 5.56), Vector2(9.47, 8.9),
		Vector2(14.88, 9.27), Vector2(16, 11.36), Vector2(16, 14.63), EXIT])


func _advance(v: Visit, delta: float) -> void:
	v.timer -= delta
	match v.state:
		State.ENTER:
			_enter(v)
		State.WRITE:
			if v.timer <= 0:
				forms[v.slot] = null
				v.path.append_array([Vector2(v.point().x, 6.85), Vector2(-8, 6.85), Vector2(-8, 3.3)])
				_aisle(v, true)
		State.WAIT:
			if v.timer <= 0 and _shortest(v) >= 0:
				seats[v.slot] = null
				v.path.append(Vector2(v.point().x, 2.53))
				_aisle(v, _seat(v.slot).x < 0)
		State.AISLE:
			var lane := _shortest(v)
			if lane >= 0:
				_join(v, lane)
		State.LINE:
			if lines[v.lane].front() == v:
				_serve(v)
		State.SERVE:
			if v.timer <= 0:
				_leave(v)
		State.LEAVE:
			v.state = State.AWAY
			v.body.hide()
			departures += 1


func _walk(v: Visit, delta: float, player: Vector2) -> float:
	var at := v.point()
	var dest := v.path[0]
	var direction := at.direction_to(dest)
	if v.body.sit > 0.04 or v.body.write > 0.5 or v.body.reach > 0.45:
		return 0
	v.yaw = atan2(-direction.x, -direction.y)
	# Yield to a crossing or slower walker. Kit can stop in any aisle, so
	# waiting has a bound and the crowd never acts as a physics barrier.
	var ahead := at + direction * 0.48
	var yield_to := ahead.distance_squared_to(player) < 0.39
	for other in people:
		if other == v or other.state == State.AWAY:
			continue
		var offset := other.point() - at
		if offset.length_squared() > 4 or offset.dot(direction) <= 0:
			continue
		var following := offset.distance_squared_to(direction * 0.47) < 0.27
		if other.path.is_empty():
			if following:
				yield_to = true
			continue
		var heading := other.point().direction_to(other.path[0])
		# At the centre crossing, let someone already in the aisle clear it
		# before turning into the approach for window 03.
		if v.state == State.LINE and v.lane == 1 and at.y > -2.0 and other.state == State.LEAVE:
			if other.point().y > -3.25 and offset.x > -1.86 and offset.x < 0.52:
				yield_to = true
			continue
		# Wait for the person at the tray to step aside before advancing.
		if v.state == State.LINE and other.state == State.LEAVE and other.lane == v.lane and other.point().y < -6.55:
			if absf(other.point().x - WINDOWS[v.lane]) < 0.7:
				yield_to = true
			continue
		if v.state == State.LEAVE and other.state == State.LINE and at.y < -6.55:
			continue
		if direction.dot(heading) > 0.76:
			if following:
				yield_to = true
			continue
		# At a crossing the nearer walker goes first. Break ties by pool order.
		var relative := direction * v.speed - heading * other.speed
		var closest := clampf(offset.dot(relative) / maxf(0.01, relative.length_squared()), 0, 0.8)
		if (offset - relative * closest).length_squared() < 0.42:
			var priority := offset.dot(direction + heading)
			if priority > 0.01 or (absf(priority) <= 0.01 and v.body.get_index() > other.body.get_index()):
				yield_to = true
	if yield_to and v.blocked < 2.1:
		v.blocked += delta
		return 0
	if not yield_to:
		v.blocked = 0
	var to := at.move_toward(dest, delta * v.speed)
	v.place(to)
	if to.is_equal_approx(dest):
		v.path.pop_front()
	return at.distance_to(to)


func _pose(v: Visit, delta: float, distance: float) -> void:
	v.body.walking = not v.path.is_empty() and v.body.sit == 0 and v.body.write == 0 and v.body.reach == 0
	var stopped := v.path.is_empty()
	var seated := v.state == State.WAIT and stopped
	if stopped and v.state in [State.WAIT, State.WRITE, State.LINE, State.SERVE]:
		v.yaw = PI if seated else 0.0
	v.body.rotation.y = lerp_angle(v.body.rotation.y, v.yaw, minf(delta * 8, 1))
	v.body.pose(delta, distance, seated, v.state == State.WRITE and stopped,
		v.state == State.SERVE, v.need == Need.PASSBOOK)


func _arrivals(delta: float) -> void:
	next_arrival -= delta
	if next_arrival > 0:
		return
	if remaining == 0:
		wave += 1
		remaining = rng.randi_range(3, 5)
	var needs := [Need.DEPOSIT, Need.CHEQUE, Need.PASSBOOK]
	if not _arrive(START, needs[(remaining + wave) % needs.size()]):
		next_arrival = 0.5
		return
	remaining -= 1
	next_arrival = rng.randf_range(1.47, 2.29) if remaining else rng.randf_range(10, 15)


func step(delta: float, player: Vector3) -> void:
	_arrivals(delta)
	var obstacle := Vector2(player.x, player.z) if absf(player.y) < 1 else Vector2.INF
	for v in people:
		if v.state == State.AWAY:
			continue
		if v.body.coin_target.is_finite() or v.body.coin_bend > 0:
			if v.body.coin_target.is_finite():
				var toward := v.body.coin_target - v.body.global_position
				v.yaw = atan2(-toward.x, -toward.z)
			_pose(v, delta, 0)
			continue
		if v.path.is_empty():
			_advance(v, delta)
		var travel := 0.0 if v.path.is_empty() else _walk(v, delta, obstacle)
		_pose(v, delta, travel)
