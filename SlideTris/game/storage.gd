extends RefCounted

var path: String
var data := {
	"version": 1, "run": {}, "scores": {10: [], 12: []}, "finish_order": 0,
	"run_order": 0, "reduced_motion": false, "haptics": false, "taught": false,
}

func _init(save_path := "user://slidetris.dat") -> void:
	path = save_path
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var saved = file.get_var()
	if saved is Dictionary and saved.get("version") == data.version:
		data.merge(saved, true)

func save() -> Error:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var stored := file.store_var(data)
	file.flush()
	var error := file.get_error()
	file.close()
	if not stored or error != OK:
		return ERR_FILE_CANT_WRITE
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))

func record(run: Dictionary) -> void:
	if run.has("rank"):
		return
	data.finish_order += 1
	var ranked: Array = data.scores[run.side]
	ranked.append({
		"id": run.id, "side": run.side, "score": run.score, "turns": run.turns,
		"finish": data.finish_order,
	})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.score > b.score if a.score != b.score else a.finish < b.finish
	)
	run.rank = 0
	for index in mini(10, ranked.size()):
		if ranked[index].id == run.id:
			run.rank = index + 1
			break
	if ranked.size() > 10:
		ranked.resize(10)
