class_name VoxelWorld
extends Node3D

const RADIUS := 5
const MAX_CHUNKS_PER_FRAME := 2

var player: Node3D = null
var chunks := {}

var _noise := FastNoiseLite.new()
var _material := StandardMaterial3D.new()

func _ready() -> void:
	_noise.seed = 1337
	_noise.frequency = 0.02
	_material.vertex_color_use_as_albedo = true
	_material.roughness = 1.0

func _process(_delta: float) -> void:
	if player == null:
		return
	var center := Vector2i(
		floori(player.position.x / Chunk.SIZE_X),
		floori(player.position.z / Chunk.SIZE_Z)
	)
	var generated := 0
	for r in RADIUS + 1:
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var c := center + Vector2i(dx, dz)
				if not chunks.has(c):
					_generate_chunk(c)
					generated += 1
					if generated >= MAX_CHUNKS_PER_FRAME:
						return
	var to_remove: Array = []
	for c: Vector2i in chunks.keys():
		if maxi(absi(c.x - center.x), absi(c.y - center.y)) > RADIUS + 1:
			to_remove.append(c)
	for c: Vector2i in to_remove:
		chunks[c].queue_free()
		chunks.erase(c)

func get_block_global(wx: int, wy: int, wz: int) -> int:
	if wy < 0:
		return 3
	if wy >= Chunk.SIZE_Y:
		return 0
	var cx := floori(float(wx) / Chunk.SIZE_X)
	var cz := floori(float(wz) / Chunk.SIZE_Z)
	var chunk: Chunk = chunks.get(Vector2i(cx, cz))
	if chunk == null:
		return 0
	return chunk.get_block(wx - cx * Chunk.SIZE_X, wy, wz - cz * Chunk.SIZE_Z)

func _generate_chunk(c: Vector2i) -> void:
	var chunk := Chunk.new()
	chunk.coords = c
	chunk.world = self
	chunk.position = Vector3(c.x * Chunk.SIZE_X, 0, c.y * Chunk.SIZE_Z)
	chunks[c] = chunk
	for x in Chunk.SIZE_X:
		for z in Chunk.SIZE_Z:
			var wx := c.x * Chunk.SIZE_X + x
			var wz := c.y * Chunk.SIZE_Z + z
			var h := int(_noise.get_noise_2d(wx, wz) * 16.0) + 24
			chunk.fill_column(x, z, h)
	add_child(chunk)
	chunk.update_mesh(_material)
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var neighbor: Chunk = chunks.get(c + offset)
		if neighbor != null and neighbor.is_meshed():
			neighbor.update_mesh(_material)
