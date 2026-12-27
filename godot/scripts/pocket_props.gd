extends RefCounted

# All models are centered on their resting height. The same piece is shown
# on the furniture, tumbling in flight and waiting to be recovered.
enum Kind { COIN, YOYO, TIN, PAPER }
const NAMES := ["Coin", "Yo-yo", "Mint tin", "Gazette"]
const REACH := [14.0, 7.0, 18.0, 0.0]
const LIFT := [0.009, 0.025, 0.019, 0.012]
const RADIUS := [0.07, 0.067, 0.08, 0.20]
const INK := Color("#242928")
const CREAM := Color("#fff0bd")
const RED := Color("#bd3521")
const TEAL := Color("#086961")
const GOLD := Color("#eaaa46")
const TYPE := preload("res://assets/den/courierprime.ttf")
const HEAD := preload("res://assets/den/unifrakturmaguntia.ttf")


static func _part(parent: Node3D, shape: PrimitiveMesh, at: Vector3, color: Color, metal := 0.0) -> void:
	var part := MeshInstance3D.new()
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.metallic = metal
	finish.roughness = 0.38 if metal else 0.57
	part.mesh = shape
	part.material_override = finish
	part.position = at
	parent.add_child(part)


static func _block(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	_part(parent, box, at, color)


static func _disc(parent: Node3D, y: float, radius: float, h: float, color: Color, metal := 0.0) -> void:
	var disk := CylinderMesh.new()
	disk.top_radius = radius
	disk.bottom_radius = radius
	disk.height = h
	disk.radial_segments = 32
	_part(parent, disk, Vector3.UP * y, color, metal)


static func _print(parent: Node3D, title: String, y: float, z: float, scale_px: float, color: Color, font := TYPE) -> void:
	var line := Label3D.new()
	line.font = font
	line.font_size = 56
	line.pixel_size = scale_px
	line.modulate = color
	line.outline_size = 0
	line.text = title
	line.position = Vector3(0, y, z)
	line.rotation.x = -PI / 2
	parent.add_child(line)


static func dress(item: Node3D, kind: int) -> void:
	match kind:
		Kind.YOYO:
			_disc(item, 0, 0.032, 0.016, CREAM)
			for side in [-1, 1]:
				_disc(item, side * 0.014, 0.046, 0.017, RED)
				_disc(item, side * 0.023, 0.036, 0.002, GOLD)
				_disc(item, side * 0.024, 0.031, 0.001, RED)
			_print(item, "★", 0.025, 0, 0.00071, CREAM)
		Kind.TIN:
			_disc(item, 0, 0.056, 0.035, Color("#b7c2b7"), 0.74)
			_disc(item, 0, 0.057, 0.025, TEAL, 0.18)
			_disc(item, 0.017, 0.055, 0.003, CREAM)
			_disc(item, 0.019, 0.050, 0.002, TEAL)
			_print(item, "MINTS", 0.021, 0, 0.00049, CREAM)
			for side in [-1, 1]:
				_block(item, Vector3(0, 0.021, side * 0.023), Vector3(0.058, 0.001, 0.003), GOLD)
		Kind.PAPER:
			_block(item, Vector3.ZERO, Vector3(0.365, 0.021, 0.256), Color("#d2b991"))
			_block(item, Vector3.UP * 0.011, Vector3(0.36, 0.003, 0.25), CREAM)
			_print(item, "Linden Gazette", 0.014, -0.081, 0.00089, INK, HEAD)
			_block(item, Vector3(0, 0.014, -0.043), Vector3(0.33, 0.001, 0.005), RED)
			_block(item, Vector3(-0.099, 0.014, 0.027), Vector3(0.131, 0.001, 0.104), TEAL)
			for column in 2:
				for row in 9:
					_block(item, Vector3(column * 0.092 + 0.028, 0.014, row * 0.014 - 0.019),
						Vector3(0.075 if row != 8 else 0.041, 0.001, 0.004), INK)


# The rattle and wooden knock are short non-musical contact sounds.
static func impact(kind: int) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var pcm := PackedByteArray()
	pcm.resize(2 * int(sound.mix_rate * 0.42))
	var wood := kind == Kind.YOYO
	var strikes := [0.0, 0.11] if wood else [0.0, 0.036, 0.064, 0.128, 0.192, 0.232]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1967
	for i in range(0, pcm.size(), 2):
		var t := i * 0.5 / sound.mix_rate
		var sample := 0.0
		for start: float in strikes:
			var dt := t - start
			if dt < 0 or dt > 0.15:
				continue
			var tone := sin(TAU * dt * (416 if wood else 1581)) + 0.55 * sin(TAU * dt * (723 if wood else 3189))
			var click := rng.randf_range(-1, 1) * exp(-dt * 145) * (0.32 if wood else 1.25)
			sample += (tone * exp(-dt * (52 if wood else 38)) + click) * exp(-start * 7)
		pcm.encode_s16(i, clampi(roundi(sample * (7500 if wood else 12100)), -32767, 32767))
	sound.data = pcm
	return sound
