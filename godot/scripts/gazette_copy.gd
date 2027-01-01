extends RefCounted

# Keep raw CSV in the export. Godot's normal translation importer treats
# the scope and variant columns as languages and loses the rule grouping.
const PATH := "res://localization/gazette.csv"
const MAPS := ["gallery", "conservatory", "maplewood", "college", "museum", "bank"]
static var _catalog: Dictionary = {}
static var _cache: Dictionary = {}

var headlines := {}
var rules := {}
var text := {}
var sources := {}


static func for_job(job: int, locale: String):
	if _catalog.is_empty():
		_catalog = read_csv(PATH)
	var scope: String = MAPS[job]
	var key := scope + "/" + locale
	if not _cache.has(key):
		_cache[key] = new(_catalog, scope, locale)
	return _cache[key]


# A map replaces only the matching key + variant. Sorting also makes a fixed
# seed independent of the order a translator last sorted their spreadsheet.
func _init(catalog: Dictionary, scope: String, locale: String) -> void:
	var rows: Dictionary = catalog.shared.duplicate()
	rows.merge(catalog.get(scope, {}), true)
	var ids := rows.keys()
	ids.sort()
	var language := locale.get_slice("_", 0)
	for id: String in ids:
		var row: Dictionary = rows[id]
		var value: String = row.get(locale, row.get(language, row.en))
		var name := id.get_slice(".", 1)
		match id.get_slice(".", 0):
			"headline": headlines.get_or_add(name, []).append(value)
			"rule": rules.get_or_add(name, []).append(value)
			"term": rules[name] = value
			"text": text[name] = value
			"source": sources[row.en] = value


# Some existing missions store a display name (e.g. a witness or window).
# Preserve proper names that have no translation.
func source(original: String) -> String:
	return sources.get(original, original)


static func read_csv(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open Gazette catalogue " + path)
		return {}
	var header := file.get_csv_line()
	if header.size() < 4 or header.slice(0, 4) != PackedStringArray(["scope", "key", "variant", "en"]):
		push_error("Expected scope,key,variant,en in " + path)
		return {}
	for i in range(3, header.size()):
		header[i] = TranslationServer.standardize_locale(header[i].strip_edges().replace("-", "_"))
		if header[i].is_empty() or header.find(header[i]) != i:
			push_error("Empty or duplicate Gazette locale in " + path)
			return {}
	var catalog := {"shared": {}}
	var token := RegEx.create_from_string("#[a-z_0-9]+#|[{][a-z_0-9]+[}]")
	while not file.eof_reached():
		var fields := file.get_csv_line()
		if fields.size() == 1 and fields[0].strip_edges().is_empty():
			continue
		if fields.size() < 4 or fields.size() > header.size() or fields[3].strip_edges().is_empty():
			push_error("Invalid Gazette row " + str(fields))
			continue
		var scope := fields[0].strip_edges()
		var key := fields[1].strip_edges()
		var variant := fields[2].strip_edges()
		var kind := key.get_slice(".", 0)
		var has_variant := not variant.is_empty()
		if (scope != "shared" and scope not in MAPS) or key.get_slice_count(".") != 2 \
				or kind not in ["headline", "rule", "term", "text", "source"] \
				or has_variant != (kind in ["headline", "rule"]):
			push_error("Invalid Gazette identifier " + str(fields.slice(0, 3)))
			continue
		var rows: Dictionary = catalog.get_or_add(scope, {})
		var id := key + "." + variant
		if rows.has(id):
			push_error("Duplicate Gazette row " + scope + "/" + id)
			continue
		var row := {"en": fields[3].strip_edges()}
		var expected := _tokens(token, row.en)
		for i in range(4, fields.size()):
			var value := fields[i].strip_edges()
			if value.is_empty():
				continue
			if _tokens(token, value) != expected or value.count("#") != row.en.count("#"):
				push_warning("Skipping mismatched Gazette tokens in %s/%s (%s)" % [scope, id, header[i]])
				continue
			row[header[i]] = value
		rows[id] = row
	return catalog


static func _tokens(pattern: RegEx, value: String) -> PackedStringArray:
	var tokens := PackedStringArray()
	for found in pattern.search_all(value):
		tokens.append(found.get_string())
	tokens.sort()
	return tokens
