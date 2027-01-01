extends Node3D

# Reuse the game's portrait meshes. The original walks are whole-body morphs,
# so the people who sit, write and pass papers need separate jointed limbs.
const Guard := preload("res://scripts/guard.gd")
const COATS := ["#844332", "#28716a", "#c88939", "#526681", "#773d55", "#497059",
	"#bd6041", "#3d4658", "#a17757", "#7d8343", "#844f3b", "#38778b"]
const SKIN := ["#da925e", "#a75d39", "#efaf7c", "#8b492f", "#cb7d51"]
const HAIR := ["#45271e", "#261c1a", "#b3a394", "#773c22", "#cc9148"]
const INK := Color("#32232a")
const CREAM := Color("#ffedbd")
const GOLD := Color("#eeb95b")
const PIVOT := 1.39

var chest := Node3D.new()
var head := Node3D.new()
var arms: Array[MeshInstance3D] = []
var legs: Array[MeshInstance3D] = []
var pen: MeshInstance3D
var paper: MeshInstance3D
var book: MeshInstance3D
var phase := 0.0
var stride := 0.0
var gait := 0.0
var sit := 0.0
var write := 0.0
var reach := 0.0
var assets: Dictionary
var coin_target := Vector3.INF
var coin_bend := 0.0
var walking := false


func coin_range() -> float:
	# A customer can stop for change on their path without losing a place.
	return 0.62 if walking or coin_target.is_finite() else 0.0


func eye_position() -> Vector3:
	return global_position + Vector3.UP * 1.51


func _portrait(model: int) -> ArrayMesh:
	if assets.has(model):
		return assets[model]
	var actor: Node3D = Guard.MODELS[model].instantiate()
	var original: ArrayMesh = actor.get_node("Body").mesh
	actor.free()
	var portrait := ArrayMesh.new()
	for i in original.get_surface_count():
		var mat := original.surface_get_material(i)
		var surface := mat.resource_name
		if surface.begins_with("Outfit") and surface != "OutfitHighlightBlouse":
			continue
		if surface == "Connie_FFF4CA":
			continue
		var data := original.surface_get_arrays(i)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		var faces := PackedInt32Array()
		var cut := 1.49 if surface == "OutfitHighlightBlouse" else PIVOT
		for j in range(0, indices.size(), 3):
			if minf(points[indices[j]].y, minf(points[indices[j+1]].y, points[indices[j+2]].y)) > cut:
				faces.append(indices[j])
				faces.append(indices[j+1])
				faces.append(indices[j+2])
		if faces.is_empty():
			continue
		data[Mesh.ARRAY_INDEX] = faces
		portrait.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
		portrait.surface_set_material(portrait.get_surface_count() - 1, mat)
	assets[model] = portrait
	return portrait


func _material(tint: Color) -> StandardMaterial3D:
	if not assets.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.76
		assets[tint] = mat
	return assets[tint]


func _part(parent: Node3D, at: Vector3, size: Vector3, color: Color, shape := "round") -> MeshInstance3D:
	if not assets.has(shape):
		if shape == "box":
			assets[shape] = BoxMesh.new()
		elif shape == "round":
			var ball := SphereMesh.new()
			ball.radial_segments = 12
			ball.rings = 6
			assets[shape] = ball
		else:
			var tube := CylinderMesh.new()
			tube.height = 1
			tube.radial_segments = 12
			tube.bottom_radius = 0.41 if shape == "sleeve" else 0.5
			assets[shape] = tube
	var part := MeshInstance3D.new()
	part.mesh = assets[shape]
	part.material_override = _material(color)
	parent.add_child(part)
	part.position = at
	part.scale = size
	return part


func dress(index: int, shared: Dictionary) -> void:
	assets = shared
	phase = 1.73 * index
	var model: int = [1, 3, 2, 1, 3, 1, 2][index % 7]
	var coat := Color(COATS[index % COATS.size()])
	var skin := Color(SKIN[(index * 3) % SKIN.size()])
	var hair := Color(HAIR[(index + index / 3) % HAIR.size()])
	var pants := coat.darkened(0.46) if index % 3 else Color("#493830")
	scale = Vector3(0.95 + 0.039 * (index % 5), 0.93 + 0.019 * ((index * 3) % 7), 1)
	add_child(chest)
	chest.add_child(head)
	var portrait := MeshInstance3D.new()
	portrait.mesh = _portrait(model)
	portrait.position.y = -PIVOT
	head.add_child(portrait)
	portrait.set_surface_override_material(0, _material(skin))
	for i in portrait.mesh.get_surface_count():
		var surface := portrait.mesh.surface_get_material(i).resource_name
		if surface in ["Harold_6F5B4B", "Margaret_B9B3B0", "Margaret_C4BFB8", "Margaret_C0BBB7", "Connie_A44220"]:
			portrait.set_surface_override_material(i, _material(hair))
	if model == Guard.Model.HAROLD and index % 3 != 0:
		_part(head, Vector3(0, 0.377, -0.05), Vector3(0.49, 0.026, 0.51), pants, "tube")
		_part(head, Vector3(0, 0.445, -0.05), Vector3(0.348, 0.141, 0.387), pants, "sleeve")
		_part(head, Vector3(0, 0.403, -0.05), Vector3(0.359, 0.042, 0.39), INK, "tube")
	elif model == Guard.Model.CONNIE and index % 2:
		_part(head, Vector3(0, 0.396, 0.018), Vector3(0.365, 0.124, 0.385), coat, "tube")
		_part(head, Vector3(0, 0.352, 0.018), Vector3(0.37, 0.021, 0.39), GOLD, "tube")
	_part(chest, Vector3(0, 0.475, 0), Vector3(0.165, 0.19, 0.163), skin, "tube")
	_part(chest, Vector3(0, 0.23, 0), Vector3(0.457, 0.46, 0.302), coat, "sleeve")
	_part(chest, Vector3(0, 0.415, 0), Vector3(0.523, 0.163, 0.308), coat)
	_part(chest, Vector3(0, 0.047, 0), Vector3(0.418, 0.222, 0.311), coat)
	_part(chest, Vector3(0, 0.111, 0), Vector3(0.409, 0.037, 0.306), pants, "tube")
	_part(chest, Vector3(0, 0.475, 0), Vector3(0.25, 0.052, 0.257), CREAM, "tube")
	if model == Guard.Model.HAROLD:
		_part(chest, Vector3(0, 0.359, -0.155), Vector3(0.052, 0.215, 0.017), pants, "box")
		_part(chest, Vector3(-0.143, 0.344, -0.111), Vector3(0.073, 0.026, 0.023), CREAM, "box")
	else:
		_part(chest, Vector3(0.118, 0.396, -0.131), Vector3(0.052, 0.052, 0.028), GOLD)
	for i in 3:
		_part(chest, Vector3(0, 0.148 + i * 0.053, -0.146), Vector3.ONE * 0.024, GOLD)
	for side in [-1, 1]:
		_part(chest, Vector3(side * 0.069, 0.398, -0.135), Vector3(0.057, 0.177, 0.029), CREAM, "box").rotation.z = -side * 0.5
		for palette in [[arms, coat, skin], [legs, pants, INK]]:
			var parts: Array = palette[0]
			for kind in ["sleeve", "round", "sleeve", "round"]:
				parts.append(_part(self, Vector3.ZERO, Vector3.ONE, palette[2] if parts.size() % 4 == 3 else palette[1], kind))
	pen = _part(self, Vector3.ZERO, Vector3(0.015, 0.19, 0.015), INK, "tube")
	pen.rotation.z = -0.53
	paper = _part(self, Vector3.ZERO, Vector3(0.24, 0.009, 0.125), CREAM, "box")
	_part(paper, Vector3(0, 0.6, -0.31), Vector3(0.92, 0.3, 0.083), coat, "box")
	book = _part(self, Vector3.ZERO, Vector3(0.19, 0.032, 0.14), Color("#255046"), "box")
	_part(book, Vector3(0, 0.5, 0), Vector3(0.53, 0.04, 0.23), GOLD, "box")


func _bone(part: MeshInstance3D, a: Vector3, b: Vector3, width: float) -> void:
	var axis := a - b
	var align := Basis(Quaternion(Vector3.UP, axis.normalized()))
	part.transform = Transform3D(align * Basis.from_scale(Vector3(width, axis.length() + 0.045, width)), (a + b) * 0.5)


func _limb(parts: Array[MeshInstance3D], i: int, start: Vector3, joint: Vector3, end: Vector3, width: float) -> void:
	_bone(parts[i], start, joint, width)
	parts[i+1].position = joint
	parts[i+1].scale = Vector3.ONE * width
	_bone(parts[i+2], joint, end, width * 0.92)
	parts[i+3].position = end


func pose(delta: float, travel: float, seated: bool, writing: bool, serving: bool, passbook: bool) -> void:
	phase += delta
	stride += travel * TAU / 1.38
	gait = move_toward(gait, float(travel > 0.0001), delta * 6)
	sit = move_toward(sit, float(seated), delta * 1.6)
	write = move_toward(write, float(writing), delta * 2)
	reach = move_toward(reach, float(serving), delta * 1.6)
	var bend := smoothstep(0, 1, sit)
	var lean := write + reach * (0.55 + 0.12 * cos(phase * 1.7))
	var breath := sin(phase * 2.5) * 0.008
	var sway := sin(stride) * gait
	chest.position = Vector3(cos(phase) * 0.012, lerpf(0.918 + 0.03 * (gait - absf(sway)), 0.645 / scale.y, bend) + breath, -0.04 * lean)
	coin_bend = move_toward(coin_bend, float(coin_target.is_finite()), 2.0 * delta)
	var stoop := smoothstep(0, 1, coin_bend)
	chest.position += Vector3(0, -0.35, 0.065) * stoop
	chest.rotation.y = -sway * 0.11 + (1 - gait) * sin(phase * 1.1) * 0.035
	chest.rotation.x = -0.32 * lean - sin(sit * PI) * 0.39 - stoop * 1.13
	head.position = Vector3(0, 0.465, -0.017)
	head.rotation.x = -0.39 * write - 0.13 * bend + sin(phase * 1.9) * (0.046 + reach * 0.061)
	head.rotation.y = sin(phase * 0.92) * (0.35 - 0.24 * gait) * (1 - lean)
	for i in [0, 4]:
		var side := -1.0 if i == 0 else 1.0
		var swing := side * sway
		var lift := maxf(0, side * cos(stride)) * gait
		var hip := chest.position + Vector3(side * 0.105, 0, 0)
		var foot := Vector3(side * 0.123, 0.083 + 0.132 * lift, -0.318 * swing - 0.041)
		foot.z = lerpf(foot.z, -0.486 + side * 0.042, bend)
		var knee := (hip + foot) * 0.5 + Vector3(0, 0.042 * lift, -0.035 - lift * 0.156)
		knee = knee.lerp(Vector3(side * 0.114, 0.584 / scale.y, -0.436), bend)
		knee.z -= stoop * 0.28
		_limb(legs, i, hip, knee, foot, 0.187)
		legs[i+3].scale = Vector3(0.162, 0.161, 0.317)
		legs[i+3].position.z -= 0.058
		var shoulder := chest.transform * Vector3(side * 0.221, 0.41, 0)
		var hand := chest.position + Vector3(0.265 * side, -0.173 + 0.058 * absf(swing), swing * 0.212 - 0.066)
		if side < 0:
			hand = hand.lerp(chest.position + Vector3(-0.134, 0.171 + breath, -0.348), (1 - gait) * (0.5 + 0.5 * sin(phase * 0.7)))
		hand = hand.lerp(chest.position + Vector3(side * 0.112, 0.124, -0.34), bend)
		var stroke := 0.068 * sin(phase * 2.1) + 0.018 * sin(phase * 22)
		var target := Vector3(-0.169, 1.075 / scale.y, -0.505)
		if side > 0:
			target = Vector3(0.071 + stroke, 1.109 / scale.y, -0.58 + 0.024 * cos(phase * 16))
		hand = hand.lerp(target, write)
		target = Vector3(side * 0.151, 1.104 / scale.y + breath, -0.594 + 0.054 * sin(phase * 1.7))
		hand = hand.lerp(target, reach)
		if side > 0:
			hand = hand.lerp(Vector3(0.085, 0.085, -0.456), stoop)
		var elbow := (hand + shoulder) * 0.5 + Vector3(side * 0.055, -0.122 * (bend + write + reach), 0.117)
		_limb(arms, i, shoulder, elbow, hand, 0.14)
		arms[i+3].scale = Vector3(0.114, 0.139, 0.13)
	pen.visible = write > 0.93
	pen.position = arms[7].position
	paper.visible = not passbook and write < 0.12
	book.visible = passbook
	var prop := book if passbook else paper
	prop.position = arms[3].position + Vector3(0.068 * (bend + reach), 0.025, -0.086)
	prop.rotation.z = 1.35 * (1 - reach - bend)
	prop.rotation.x = 0.21 * bend
