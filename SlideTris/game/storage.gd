extends RefCounted

var path: String
var data := {
	"version": 1, "run": {}, "scores": {10: [], 12: []}, "finish_order": 0,
	"run_order": 0, "reduced_motion": false, "haptics": false, "sound_effects": true, "music_enabled": true,
	"music_volume": 0.7, "music_track": 0, "effects_volume": 1.0, "direction_buttons": true, "explore_by_touch": false,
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

func reset_scores(side: int) -> Error:
	assert(data.scores.has(side))
	var previous_scores: Dictionary = data.scores
	var previous_run: Dictionary = data.run
	data.scores = previous_scores.duplicate()
	data.scores[side] = []
	if previous_run.get("lost", false) and previous_run.side == side:
		# A finished run remains finalized even after its high-score entry is erased.
		data.run = previous_run.duplicate()
		data.run.rank = 0
		data.run.score_reset = true
	var error := save()
	if error != OK:
		data.scores = previous_scores
		data.run = previous_run
	return error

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
