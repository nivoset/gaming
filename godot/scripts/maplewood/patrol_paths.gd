extends NavigationRegion3D

## Collins uses a finer ground-floor mesh than the open galleries. Keep its
## raster settings local to this region, including across mission retries.
static var _layouts: Dictionary[bool, NavigationMesh] = {}
var _streets: RID
var _corners := PackedVector3Array()
var _destination := Vector3.INF
var _next := 0


func build(venue) -> void:
	if not _layouts.has(venue.after_dark):
		_layouts[venue.after_dark] = _bake_layout(venue)
	var mesh := _layouts[venue.after_dark]
	_streets = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(_streets, mesh.cell_size)
	NavigationServer3D.map_set_cell_height(_streets, mesh.cell_height)
	NavigationServer3D.map_set_active(_streets, true)
	set_navigation_map(_streets)
	navigation_mesh = mesh


func _exit_tree() -> void:
	if _streets.is_valid():
		NavigationServer3D.free_rid(_streets)
		_streets = RID()


static func _bake_layout(venue) -> NavigationMesh:
	var mesh := NavigationMesh.new()
	mesh.cell_size = 0.1
	mesh.cell_height = 0.05
	mesh.agent_radius = 0.4
	mesh.agent_height = 1.8
	mesh.agent_max_climb = 0.10
	mesh.agent_max_slope = 20.0
	mesh.edge_max_error = 0.6
	mesh.filter_baking_aabb = AABB(Vector3(-55, -0.65, -29), Vector3(110, 3, 58))
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = venue.GEOMETRY | venue.GLASS
	# An unlocked door costs time at its threshold. Keep locked doors and
	# glazing in the bake, even though a window can pass a sight ray.
	var group := StringName("CollinsGround%d" % venue.get_instance_id())
	mesh.geometry_source_group_name = group
	mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_EXPLICIT
	var solids: Array[Node] = venue.find_children("*", "StaticBody3D", true, false)
	for body in solids:
		if body.get_meta("locked", true):
			body.add_to_group(group)
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, venue)
	for body in solids:
		if body.is_in_group(group):
			body.remove_from_group(group)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	return mesh


func at_route_end(at: Vector3, target: Vector3, radius: float) -> bool:
	# Replan from a standstill. A blocked or disconnected sighting has a
	# reachable endpoint on this side of the obstruction.
	_corners.clear()
	next_corner(at, target)
	if _corners.is_empty():
		return false
	var end := _corners[-1]
	end.y = at.y
	return at.distance_to(end) <= radius


func next_corner(at: Vector3, target: Vector3) -> Vector3:
	if NavigationServer3D.map_get_iteration_id(_streets) == 0:
		return target
	if _corners.is_empty() or _destination.distance_to(target) > 0.6:
		var path := NavigationServer3D.map_get_path(_streets, at, target, true)
		_corners = NavigationServer3D.simplify_path(path, 0.075)
		_next = 0
		_destination = target
	# The navmesh sits slightly above the walkable grade.
	while _next < _corners.size() - 1:
		var corner := _corners[_next]
		corner.y = at.y
		# Keep the first point when a sharp turn has carried the capsule off
		# the mesh. Turning early here cuts across the end of the office rail.
		if at.distance_to(corner) > 0.11:
			return corner
		_next += 1
	return target
