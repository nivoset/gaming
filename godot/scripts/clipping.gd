extends RefCounted

const Gazette := preload("res://scripts/gazette.gd")
const PATH := "user://framed-gazette.json"
const FIELDS := ["masthead", "section", "edition", "headline", "lead", "account"]


# A physical copy keeps its original wording even if the catalogue changes.
# Never save the player record, the seed or mission state in the clipping.
static func printed(issue: Gazette) -> Dictionary:
	return {"masthead": issue.copy.text.masthead, "section": issue.section,
		"edition": issue.copy.text.edition, "headline": issue.headline,
		"lead": issue.lead, "account": issue.account}


static func preview(locale: String) -> Dictionary:
	var copy: Dictionary = Gazette.Copy.for_job(Gazette.Mission.Job.MAPLEWOOD, locale).text
	return {"masthead": copy.masthead, "section": copy.section, "edition": copy.edition,
		"headline": copy.preview_title, "lead": copy.preview_lead, "account": ""}


static func save(article: Dictionary, path := PATH) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(article))
	file.flush()
	return file.get_error()


static func load_saved(path := PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() > 65536:
		return {}
	var data = JSON.parse_string(file.get_as_text())
	if data is not Dictionary:
		return {}
	for field in FIELDS:
		if data.get(field) is not String or data[field].strip_edges().is_empty():
			return {}
	return data
