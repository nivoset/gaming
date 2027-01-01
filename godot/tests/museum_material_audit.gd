extends SceneTree

# Read-only inventory of instantiated surface slots. Do not infer screen area
# or draw calls from these numbers. The walking cast lives outside the venue.
const Mission := preload("res://scripts/mission.gd")


var failures := 0


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for route in [Mission.Museum.CUP, Mission.Museum.OPENING]:
		var mission := Mission.new()
		mission.job = Mission.Job.MUSEUM
		mission.route = route
		root.add_child(mission)
		await physics_frame
		await physics_frame
		await process_frame
		var stats := _inventory(mission.museum)
		print(Mission.ROUTES[mission.job][route], " ", JSON.stringify(stats))
		for tile: String in ["stone", "parquet", "plaster", "terrazzo", "concrete", "cloth"]:
			var key := "linden_" + tile + "_albedo.png"
			_check(stats.normal_sources.get(key, 0) > 0, "Missing relief for " + tile)
		_check(stats.moving_world.is_empty(), "World projection on trolley")
		_check(stats.height_maps == 0, "Authoring height loaded in game")
		_check(stats.parquet_ceilings == 0, "Wood finish on a ceiling or slab edge")
		if route == Mission.Museum.CUP:
			var cart = mission.museum.trolley
			for i in 2:
				var cup: Node3D = cart._cups[i]
				_check(cup.has_node("Lining") and cup.has_node("Punched bowl"), "Incomplete casting")
				_check(cup.has_node("Crescent solder") == (i == cart.original), "Repair on wrong foot")
			_check(mission.museum.has_node("Loan condition drawing"), "Missing repair drawing")
		root.remove_child(mission)
		mission.queue_free()
		await process_frame
	quit(1 if failures else 0)


func _inventory(venue: Mission.Museum) -> Dictionary:
	var stats := {"parquet_ceilings": 0, "slots": 0, "normals": 0, "roughness_maps": 0, "height_maps": 0,
		"other_slots": 0, "world_triplanar": 0, "moving_world": [], "base": {}, "normal_sources": {}}
	for node in venue.find_children("*", "MeshInstance3D", true, false):
		var instance := node as MeshInstance3D
		if not instance.mesh:
			continue
		for index in instance.mesh.get_surface_count():
			var material := instance.material_override
			if not material:
				material = instance.get_surface_override_material(index)
			if not material:
				material = instance.mesh.surface_get_material(index)
			var mat := material as StandardMaterial3D
			if not mat:
				stats.other_slots += 1
				continue
			stats.slots += 1
			var key := "solid"
			if mat.albedo_texture:
				key = mat.albedo_texture.resource_path.get_file().split("::")[0]
			if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				key = "transparent"
			if mat.emission_enabled:
				key = "emissive"
			stats.base[key] = stats.base.get(key, 0) + 1
			if mat.normal_enabled and mat.normal_texture:
				stats.normals += 1
				stats.normal_sources[key] = stats.normal_sources.get(key, 0) + 1
			if key.begins_with("linden_"):
				_check(mat.roughness_texture != null and mat.normal_enabled, "Incomplete tile " + key)
				if key == "linden_parquet_albedo.png":
					var arrays := instance.mesh.surface_get_arrays(index)
					for vertex in arrays[Mesh.ARRAY_INDEX]:
						if arrays[Mesh.ARRAY_NORMAL][vertex].y < 0.99:
							stats.parquet_ceilings += 1
			if mat.roughness_texture:
				stats.roughness_maps += 1
			if mat.heightmap_enabled and mat.heightmap_texture:
				stats.height_maps += 1
			if mat.uv1_triplanar and mat.uv1_world_triplanar:
				stats.world_triplanar += 1
				if venue.trolley and venue.trolley.is_ancestor_of(instance):
					stats.moving_world.append(str(venue.trolley.get_path_to(instance)))
	return stats
