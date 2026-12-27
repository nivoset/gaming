extends RefCounted

const Guard := preload("res://scripts/guard.gd")
# Each resident's first scheduled stop faces away from the prize.
const DOORS := [&"bennett_rear", &"whitmore_garden", &"viewing_rear_kitchen"]
const RESIDENTS := ["Bennett reader", "Whitmore baker", "Estate agent"]
const CALLS := ["Paper delivery!", "Flour delivery!", "Here for the viewing!"]
const ANSWERS := ["I'll check the back hall.", "I'll check the garden gate.", "I'll check the landing."]
const CONTACTS := [
	["Harold Bennett", "Bennett resident"],
	["Margaret Whitmore", "Margaret Whitmore"],
	["Viewing host", "Viewing house caretaker"],
]
var used := {}
var reports := {}


func option(m, door: StaticBody3D) -> String:
	if door == null or not m.maplewood.listing_collected:
		return ""
	var i := DOORS.find(door.name)
	if i < 0 or m.clean.items[i].location != m.CleanExit.Location.ORIGINAL:
		return ""
	return "Already called" if used.has(i) else CALLS[i]


func call_out(m, door: StaticBody3D) -> void:
	var i := DOORS.find(door.name)
	var resident := m.get_node(RESIDENTS[i]) as Guard
	if used.has(i):
		m._say("They won’t fall for that again.")
		return
	if not resident.is_visible_in_tree() or resident.position.distance_to(door.position) > 16.0 \
			or not resident.answer_call():
		m._say("No answer. Try again when things settle.")
		return
	used[i] = true
	m._log("Kit called out: " + CALLS[i])
	m._say(resident.patrol_name + "   “" + ANSWERS[i] + "”")


func report(m, i: int, finder: Guard) -> void:
	if reports.has(i):
		return
	var contact := m.get_node(CONTACTS[i][m.route]) as Guard
	if contact == finder:
		contact = m.get_node(RESIDENTS[i]) as Guard
	# A shout carries between floors in one household. It conveys a loss,
	# never Kit's identity or position, and never alerts the whole street.
	if not contact.is_visible_in_tree() or finder.position.distance_to(contact.position) > 16.0:
		return
	var title: String = m.clean.items[i].title
	reports[i] = contact
	finder.remark = "The %s is gone! Have you seen it?" % title
	contact.remark = "I'm keeping an eye out for the %s." % title
	contact.hear_report(finder.global_position)
	var line := finder.patrol_name + " called to " + contact.patrol_name + " about the missing " + title + "."
	m._log(line)
	m._say(line, 3.5)
