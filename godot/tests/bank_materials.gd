extends SceneTree

const Bank := preload("res://scripts/bank/bank.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _lighting(bank: Bank) -> void:
	var lights := bank.find_children("*", "Light3D", true, false)
	var limit: int = ProjectSettings.get_setting("rendering/limits/opengl/max_renderable_lights")
	var peak := 0
	# Both floors, the stairs and a return to the original customer position.
	for height in [0.0, Bank.TOP, -1.6, -2.4, Bank.LOW, 0.0]:
		for x in range(-20, 21, 2):
			for z in range(-12, 14, 2):
				bank._light_floor(height, Vector3(x, height + 1.64, z))
				var active := 0
				for lamp in lights:
					if lamp.visible:
						active += 1
				peak = maxi(peak, active)
	_check(peak <= limit, "Active lights exceed the Compatibility renderer budget")
	bank._light_floor(0, Vector3(0, 1.64, -6.3))
	var trays := 0
	var grille_shadows := 0
	for lamp in lights:
		if lamp is SpotLight3D and lamp.visible:
			if absf(lamp.position.z + 7.38) < 0.02 and lamp.position.y > 3.3:
				trays += 1
			if lamp.position.z < -9 and absf(lamp.position.x) < 5 and lamp.shadow_enabled:
				grille_shadows += 1
	_check(trays == 5 and grille_shadows == 2, "All five teller bays and both grille lights return after the stairs")
	_check(is_equal_approx(bank.bank_environment.ambient_light_energy, Bank.HALL_ENERGY), "Restore the hall fill")
	print("Lighting sweep • peak ", peak, " of ", limit, " lights")


func _run() -> void:
	var bank := Bank.new()
	root.add_child(bank)
	bank.shell()
	bank.furnish()
	_lighting(bank)
	# Inspect real material assignments. A map in the assets directory alone
	# does not ensure that a slab, rail or runner actually uses it.
	var drawers := 0
	for faces in bank.find_children("Drawer faces", "MultiMeshInstance3D", true, false):
		drawers += faces.multimesh.instance_count
		var steel := faces.material_override as StandardMaterial3D
		_check(steel and steel.normal_enabled and steel.roughness_texture != null, "Drawer steel must retain its grain")
	_check(drawers == 360, "The three cabinet walls have 360 numbered boxes")
	var mapped := {}
	var slabs := 0
	for part: MeshInstance3D in bank.find_children("*", "MeshInstance3D", true, false):
		var mat := part.material_override as StandardMaterial3D
		if not mat or not Bank.Finishes.SURFACES.has(mat.resource_name):
			continue
		var key := StringName(mat.resource_name)
		if not mapped.has(key):
			var tile: Array = Bank.Finishes.SURFACES[key]
			_check(mat.normal_enabled and mat.normal_texture == tile[3], "Missing relief on " + key)
			_check(mat.albedo_texture == tile[2] and mat.roughness_texture == tile[4], "Mismatched surface on " + key)
			_check(mat.uv1_triplanar and mat.uv1_world_triplanar, "Lost world scale on " + key)
			mapped[key] = true
		if key == &"brass":
			_check(mat.metallic > 0.8, "Brass has lost its metallic response")
		if part.name.begins_with("Verde slab"):
			var bounds := part.global_transform * part.get_aabb()
			_check(bounds.size.y >= 0.16 and key == &"marble", "Worktop depth or finish")
			_check(part.mesh is ArrayMesh and part.mesh.surface_get_array_len(0) > 24, "Missing edge profile")
			var level := roundf(part.position.y / Bank.TOP) * Bank.TOP
			_check(is_equal_approx(bounds.end.y - level, 1.0), "Worktop no longer meets the paper and book")
			slabs += 1
	_check(slabs >= Bank.DESKS.size(), "Missing service counters")
	_check(mapped.size() == Bank.Finishes.SURFACES.size(), "Some bank surface sets went unused")
	for mount in bank.mounts:
		var foot := mount.get_child(1) as MeshInstance3D
		var bounds := foot.global_transform * foot.get_aabb()
		_check(is_equal_approx(bounds.position.y, 1.0), "Stand must meet the stone after tilting")
	print("Union Mercantile • ", slabs, " worktops, ", mapped.size(), " mapped finishes, ", failures, " failures")
	bank.free()
	quit(failures)
