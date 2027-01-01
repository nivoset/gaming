extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Gazette := preload("res://scripts/gazette.gd")
const UI := preload("res://scripts/field_ui.gd")
const SAMPLES := 64
var failed := false
var count := 0


func _check(ok: bool, detail: String) -> void:
	if not ok:
		failed = true
		push_error(detail)
	else:
		print("PASS ", detail)


# Each required group needs one matching phrase. Test the story, not the
# particular random choices that happened to be made in a single run.
func _sample(m: Mission, label: String, required: Array, forbidden: Array, spanish: Array) -> void:
	var previous := ""
	var previous_es := ""
	var titles := {}
	var openings := {}
	var reports := {}
	for i in SAMPLES:
		var issue := Gazette.new(m, previous, i)
		var translated := Gazette.new(m, previous_es, i, "es_MX")
		count += 2
		var story := " ".join([translated.headline, translated.lead, translated.account]).to_lower()
		if translated.headline == previous_es or translated.lead.is_empty() or translated.account.is_empty() \
				or "#" in story or "{" in story or "}" in story or "  " in story \
				or not spanish.all(func(term): return term in story):
			_check(false, "%s Spanish edition seed %d: %s" % [label, i, story])
			return
		previous_es = translated.headline
		var text := " ".join([issue.headline, issue.lead, issue.account]).to_lower()
		if issue.headline.is_empty() or issue.lead.is_empty() or issue.account.is_empty() or issue.headline == previous:
			_check(false, "%s seed %d empty or repeated edition: %s" % [label, i, text])
			return
		for term in forbidden + ["#", "{", "}", "  ", "ghost eligible", "service route", "skylight route"]:
			if term in text:
				_check(false, "%s seed %d unexpected '%s': %s" % [label, i, term, text])
				return
		for group in required:
			var alternatives: Array = group if group is Array else [group]
			if not alternatives.any(func(term): return term in text):
				_check(false, "%s seed %d missing %s: %s" % [label, i, str(group), text])
				return
		previous = issue.headline
		titles[issue.headline] = true
		openings[issue.lead] = true
		reports[issue.account] = true
	_check(titles.size() >= 3 and openings.size() >= 3 and reports.size() >= 2,
		"%s • %d headlines, %d leads, %d accounts" % [label, titles.size(), openings.size(), reports.size()])


func _initialize() -> void:
	_run.call_deferred()


func _mission(job: Mission.Job) -> Mission:
	var m := Mission.new()
	m.job = job
	root.add_child(m)
	m.set_physics_process(false)
	m.primary_secured = true
	return m


func _catalog_test() -> void:
	var path := "user://gazette_translations_test.csv"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("""scope,key,variant,en,es,es_MX
shared,rule.coin,v02,Second,Segunda,
shared,rule.coin,v01,First,Primera,
gallery,rule.coin,v01,Replacement,Sustituta,Local
gallery,rule.coin,v03,Third,,
""")
	file.close()
	var catalog := Gazette.Copy.read_csv(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var local := Gazette.Copy.new(catalog, "gallery", "es_MX")
	var other := Gazette.Copy.new(catalog, "museum", "es_MX")
	_check(local.rules.coin == ["Local", "Segunda", "Third"], "Map overrides one variant, adds another and falls back per cell")
	_check(other.rules.coin == ["Primera", "Segunda"], "Sorting and map edits preserve the shared alternatives")


func _run() -> void:
	TranslationServer.set_locale("en")
	_catalog_test()
	var m := _mission(Mission.Job.GALLERY)
	var quiet := ["no crossing", "registered nothing", "no reading"]
	var hit := ["registered a crossing", "stepped on", "recorded a footfall"]
	var chase := ["chase", "pursuing", "pursuit"]
	var unseen := ["no one", "no eyewitness"]
	_sample(m, "Quiet gallery", ["glass moth", quiet, unseen], ["coin", "ledger"] + hit + chase, ["polilla de cristal", "alfombrilla de presión"])
	m.sensor_triggered = true
	_sample(m, "Mat alone", [hit, unseen], quiet + chase, ["polilla de cristal", "alfombrilla de presión"])
	m.throw_seen = true
	m.optional_secured = true
	m._confirm_notice("Patrol", "seen")
	m.pursuit_started = true
	for i in 12:
		m._log("routine")
	_sample(m, "Chase after log rotation", ["coin", "ledger", chase, hit], quiet + ["clatter", "sound drew"], ["moneda", "registro", "polilla de cristal"])
	m.sensor_triggered = false
	m.diversion_reported = true
	_sample(m, "Witnessed diversion", ["coin", "ledger", chase, quiet, ["clatter", "sound"]], hit, ["moneda", "registro", "patrulla"])
	m.caught_by = "Gallery patrol"
	_sample(m, "Caught during pursuit", ["museum gallery", "suspect"], ["got away", "without an arrest", "eluded", "vanishes", "missing"], ["galería del museo"])
	m.caught_by = ""

	var first := Gazette.new(m, "", 1972)
	var repeat := Gazette.new(m, "", 1972, "zz")
	_check([first.headline, first.lead, first.account] == [repeat.headline, repeat.lead, repeat.account], "Unknown locale reproduces the English edition for a fixed seed")
	var ui := UI.new()
	root.add_child(ui)
	ui.show_debrief(m)
	var printed := ui._issue
	ui.show_debrief(m)
	_check(ui._issue == printed, "Redrawing the same debrief keeps its issue")
	m.free()
	m = _mission(Mission.Job.GALLERY)
	ui.show_debrief(m)
	_check(ui._issue != printed and ui._issue.headline != printed.headline, "A new run prints a fresh front page")
	var second := ui._issue
	TranslationServer.set_locale("es_MX")
	ui.show_debrief(m)
	_check(ui._issue.copy.text.masthead == "La Gaceta" and "Polilla de Cristal" in ui._issue.lead, "Debrief uses the active Godot locale")
	TranslationServer.set_locale("en")
	ui.show_debrief(m)
	_check(ui._issue.headline == second.headline and ui._issue.lead == second.lead and ui._issue.account == second.account, "Changing languages preserves the edition")
	ui.free()
	m.free()

	m = _mission(Mission.Job.CONSERVATORY)
	m.ballast_swapped = true
	m.valve_used = true
	_sample(m, "Orchid traces", ["moon orchid", "matching weight", "mist", "valve"], ["pressure mat", "coin"], ["orquídea lunar", "válvula"])
	m.free()

	m = _mission(Mission.Job.MAPLEWOOD)
	_sample(m, "Missing pie", ["morning rounds", "cherry pie"], ["trespass", "intruder", "green ledger", "kit mercer"], ["maplewood crescent", "pastel de cereza"])
	m._confirm_notice("Officer Collins", "seen")
	m.route = 1
	_sample(m, "Night sighting", ["after dark", "maplewood crescent", "cherry pie"], ["morning", "coin", "kit mercer"], ["maplewood crescent", "noche"])
	m.free()

	m = _mission(Mission.Job.COLLEGE)
	m.college.last_exam_location = "exam_records"
	_sample(m, "Faculty copy", ["history 204", "upstairs records office"], ["print room", "owl"], ["historia 204", "oficina de archivos"])
	m.college.last_exam_location = "exam_print"
	_sample(m, "Print copy", ["history 204", "print room"], ["records office", "owl"], ["historia 204", "la imprenta"])
	m.route = Mission.College.PRANK
	_sample(m, "Prank", ["owl", "diploma"], ["theft", "history 204"], ["búho", "diploma"])
	m.window_caught = true
	m.caught_window = "residence elm"
	m._confirm_notice("Residence porter", "seen climbing at the residence elm")
	var caught := Gazette.new(m, "", 42, "es")
	_check(caught.notice_text(m) == "Conserje de la residencia / visto trepando por el olmo de la residencia", "Localize observer and climbing location")
	_sample(m, "Interrupted entry", ["residence elm", "climb"], ["owl", "history 204", "theft"], ["olmo de la residencia", "trep"])
	m.free()

	m = _mission(Mission.Job.MUSEUM)
	m.museum.method = "Founders’ Cup • Sculpture court"
	var cup := Gazette.new(m, "", 42, "es")
	_check(cup.museum_result(m) == "Copa de los Fundadores • Patio de esculturas", "Localize both the trophy and the collection point")
	_sample(m, "Cup taken", ["founders’ cup", "teaching copy"], ["vale", "coin"], ["copa de los fundadores", "réplica"])
	m.route = Mission.Museum.OPENING
	m.museum._reader_name = "Alice"
	var evidence := {"Gallery caption": "loan gallery", "Projected signature": "slide", "Public announcement": "announcement"}
	for method in evidence:
		m.museum.method = method
		_sample(m, method, ["alice", "ada vale", evidence[method], "venn studio"], ["theft", "cup"], ["alice", "ada vale", "estudio venn"])
	m.free()
	m = _mission(Mission.Job.BANK)
	_sample(m, "Dividend", ["union mercantile", "dollar", "nell price", "dividend"], ["kit mercer", "interrupted"], ["dólar", "nell price"])
	m.route = Mission.Bank.CUP
	m.bank.interrupted = true
	m._confirm_notice("Bank clerk","interrupted exchange")
	_sample(m, "Dedication", ["workers’ relief fund", "interrupted"], ["kit mercer", "nell price"], ["socorro obrero", "interrumpió"])
	m.free()
	await process_frame
	print("Gazette editions sampled: ", count)
	quit(1 if failed else 0)
