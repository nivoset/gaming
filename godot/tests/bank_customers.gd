extends SceneTree

const Bank := preload("res://scripts/bank/bank.gd")
const Crowd := Bank.Customers
const State := Crowd.State
const Need := Crowd.Need
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		if failures < 6:
			push_error(message)
		failures += 1


func _run() -> void:
	var bank := Bank.new()
	root.add_child(bank)
	bank.shell()
	bank.furnish()
	var crowd := bank.customers
	var pool := crowd.people.size()
	var served := [0, 0, 0]
	var entered := {}
	var prepared := {}
	var completed := [0, 0, 0]
	var first_waiter: Crowd.Visit = crowd.lines[1][1]
	var writer: Crowd.Visit = crowd.forms[0]
	var reader: Crowd.Visit = crowd.seats[0]
	var pen_start := writer.body.pen.position
	var chair_height := reader.body.chest.position.y
	_check(writer.body.pen.visible and reader.body.book.visible, "Opening customers have pens and books")
	_check(chair_height < 0.73 and reader.body.sit == 1, "Seated on the bench")
	for i in 2400:
		# Stand in the entrance for a while to check that the door recovers.
		var player := Vector3(-0.64, 0, 12) if i < 200 else Bank.START
		crowd.step(0.1, player)
		if i == 4:
			_check(writer.body.pen.position.distance_to(pen_start) > 0.008, "Pen moves across the form")
		if i == 59:
			_check(first_waiter.state == State.SERVE, "The next customer takes window 03")
		if i == 110:
			_check(reader.body.chest.position.y > chair_height + 0.15, "Reader stands to join a line")
		for v in crowd.people:
			match v.state:
				State.ENTER:
					if v.point().y > 14 and v.point().x < -10:
						entered[v] = true
				State.WRITE:
					_check(crowd.forms[v.slot] == v and v.need == Need.DEPOSIT, "One writer per station")
					if v.body.pen.visible:
						prepared[v] = v.need
				State.WAIT:
					_check(crowd.seats[v.slot] == v and v.need == Need.PASSBOOK, "One reader per seat")
					if v.body.sit > 0.9:
						prepared[v] = v.need
				State.LINE, State.SERVE:
					_check(v in crowd.lines[v.lane], "Customer has a place in line")
					if v.state == State.SERVE:
						_check(crowd.lines[v.lane].front() == v, "Only the front customer is served")
						_check(v.point().distance_to(Vector2(Crowd.WINDOWS[v.lane], -7.075)) < 0.02, "Serve at an open window")
						served[v.lane] += 1
				State.LEAVE:
					if entered.has(v) and v.point().y > 13.5:
						_check(v.point().x > 14 and v.point().x < 18, "Leave through the arcade")
						_check(v.need == Need.CHEQUE or prepared.get(v) == v.need, "Stop at the correct station before service")
						completed[v.need] += 1
						entered.erase(v)
						prepared.erase(v)
	_check(crowd.people.size() == pool and crowd.get_child_count() == pool, "Reuse a bounded crowd")
	_check(crowd.wave >= 8 and crowd.departures >= 30, "Sustained arrivals and departures")
	_check(completed.min() >= 3 and served.min() > 300, "All needs and windows remain active")
	print("Bank customers • ", crowd.wave, " waves, ", crowd.departures, " departures, complete visits ", completed, ", ", failures, " failures")
	quit(1 if failures else 0)
