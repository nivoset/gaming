extends RefCounted

const Mission := preload("res://scripts/mission.gd")
const Copy := preload("res://scripts/gazette_copy.gd")
const GDTracery := preload("res://third_party/gdtracery/tracery.gd")
const CREDIT := {
	"Gallery caption": "#caption#",
	"Projected signature": "#slide#",
	"Public announcement": "#announcement#",
}

var copy: Copy
var locale: String
var seed_used: int
var omitted_index := -1
var section: String
var headline := ""
var lead := ""
var account := ""
var mission_id: int


# Only the mission chooses reportable facts. Tracery chooses their wording.
# Its own RNG keeps editorial choices independent of patrols and item placement.
func _init(m: Mission, previous_headline := "", edition_seed := -1,
		language := TranslationServer.get_locale(), skip_index := -1) -> void:
	mission_id = m.get_instance_id()
	var seen := not m.notice.is_empty()
	locale = TranslationServer.standardize_locale(language.replace("-", "_"))
	copy = Copy.for_job(m.job, locale)
	section = copy.text.section
	var rules := copy.rules.duplicate()
	if m.reported_item == Mission.Kind.YOYO:
		rules.coin_name = rules.yoyo_name
	elif m.reported_item == Mission.Kind.TIN:
		rules.coin_name = rules.tin_name
	var angle: String
	var opening: String
	var details := PackedStringArray()
	var reports := PackedStringArray()
	if not m.caught_by.is_empty():
		# The pursuit may have ended before Kit even reached the objective.
		angle = "stopped"
		opening = "#stopped#"
		reports.append("#detained#")
	elif m.window_caught:
		angle = "window"
		rules.window_name = copy.source(m.caught_window) if not m.caught_window.is_empty() else copy.text.upper
		opening = "#window#"
		reports.append("#interrupted#")
	elif m.job == Mission.Job.BANK:
		angle = "dollar"
		opening = "#dollar#"
		reports.append("#dividend#" if m.route == Mission.Bank.DIVIDEND else "#dedication#")
		if m.bank.interrupted:
			reports.append("#reprise#")
	elif m.job == Mission.Job.MAPLEWOOD:
		rules.when = copy.text.night if m.route == 1 else copy.text.day
		angle = "trespass" if seen else "pie"
		opening = "#trespass#" if seen else "#pie#"
		reports.append("#rumour#")
	elif m.job == Mission.Job.COLLEGE:
		if m.route == Mission.College.EXAM:
			angle = "exam"
			rules.room = copy.text.records if m.college.last_exam_location == "exam_records" else copy.text.print
			opening = "#exam#"
		else:
			angle = "prank"
			opening = "#owl#"
			if not seen:
				reports.append("#prank#")
	elif m.job == Mission.Job.MUSEUM and m.route == Mission.Museum.OPENING:
		section = copy.text.arts
		angle = "credit"
		rules.correction = CREDIT[m.museum.method]
		rules.reader = m.museum._reader_name
		opening = "#credit#"
		reports.append("#studio#")
	else:
		angle = "missing"
		if seen:
			angle = "pursuit" if m.pursuit_started else "sighting"
		elif m.sensor_triggered:
			angle = "mat"
		match m.job:
			Mission.Job.GALLERY:
				opening = "#gallery#"
				reports.append("#mat_hit#" if m.sensor_triggered else "#mat_quiet#")
			Mission.Job.CONSERVATORY:
				opening = "#orchid#"
				if m.ballast_swapped:
					details.append("#weight#")
				if m.valve_used:
					details.append("#mist#")
			Mission.Job.MUSEUM:
				opening = "#cup#"
		if m.optional_secured:
			details.append("#ledger#")

	if not m.attempt_lost():
		if m.pursuit_started:
			reports.append("#chase#")
		elif seen and m.job != Mission.Job.BANK:
			if m.observers.size() > 1:
				reports.append("#several#")
			elif m.job == Mission.Job.MUSEUM and m.route == Mission.Museum.CUP:
				reports.append("#staff#")
			else:
				reports.append("#single#")
		elif angle in ["missing", "mat", "exam"]:
			reports.append("#unseen#")
	if m.diversion_reported:
		reports.insert(0, "#diversion#")
	elif m.throw_seen:
		reports.append("#coin#")

	var grammar := GDTracery.Grammar.new(rules)
	if edition_seed != -1:
		grammar.rng.seed = edition_seed
	seed_used = grammar.rng.seed
	# The same facts can lead with the missing exhibit or the missing page.
	var titles: Array = copy.headlines[angle].duplicate()
	if "#ledger#" in details:
		titles.append_array(copy.headlines.ledger)
	for i in titles.size():
		titles[i] = grammar.flatten(titles[i])
	# Remember the excluded variant across translations of this edition.
	omitted_index = titles.find(previous_headline) if skip_index < 0 else skip_index
	if titles.size() > 1 and omitted_index >= 0:
		titles.remove_at(omitted_index)
	headline = titles[grammar.rng.randi_range(0, titles.size() - 1)]

	# A witnessed diversion can lead the story. Keep the pursuit with it,
	# and group the physical traces in the opposite column.
	if angle == "pursuit" and m.diversion_reported and grammar.rng.randf() < 0.4:
		lead = grammar.flatten("#coin_lead# #chase#")
		reports.erase("#diversion#")
		reports.erase("#chase#")
		details.insert(0, opening)
		details.append_array(reports)
		account = grammar.flatten(" ".join(details))
		return

	# Keep a reported diversion ahead of the pursuit it preceded.
	if details.size() > 1 and grammar.rng.randf() < 0.5:
		details.reverse()
	if reports.size() > 1 and not m.diversion_reported and grammar.rng.randf() < 0.5:
		reports.reverse()
	details.insert(0, opening)
	lead = grammar.flatten(" ".join(details))
	account = grammar.flatten(" ".join(reports))


func notice_text(m: Mission) -> String:
	var parts := m.notice.split(" / ", true, 1)
	if parts.size() < 2:
		return copy.source(m.notice)
	var reason := copy.source(parts[1])
	if m.window_caught:
		reason = copy.text.climbing.format({"window": copy.source(m.caught_window)})
	return copy.source(parts[0]) + " / " + reason


func museum_result(m: Mission) -> String:
	if m.route == Mission.Museum.OPENING:
		return copy.source(m.museum.method)
	var location := m.museum.method.get_slice(" • ", 1)
	return copy.rules.item + " • " + copy.source(location)
