class_name Chunk
extends Node3D

const SIZE_X := 16
const SIZE_Y := 64
const SIZE_Z := 16

const BLOCK_COLORS := {
	1: Color(0.36, 0.62, 0.28),
	2: Color(0.47, 0.33, 0.20),
	3: Color(0.55, 0.55, 0.55),
}

var coords := Vector2i.ZERO
var world: Node3D = null
var blocks := PackedInt32Array()

var _mesh_instance: MeshInstance3D
var _shape: CollisionShape3D
var _meshed := false

func _init() -> void:
	blocks.resize(SIZE_X * SIZE_Y * SIZE_Z)

func is_meshed() -> bool:
	return _meshed

static func index_of(x: int, y: int, z: int) -> int:
	return x + SIZE_X * (z + SIZE_Z * y)

func get_block(x: int, y: int, z: int) -> int:
	if x < 0 or y < 0 or z < 0 or x >= SIZE_X or y >= SIZE_Y or z >= SIZE_Z:
		return 0
	return blocks[index_of(x, y, z)]

func fill_column(x: int, z: int, height: int) -> void:
	for y in height:
		if y == height - 1:
			blocks[index_of(x, y, z)] = 1
		elif y >= height - 4:
			blocks[index_of(x, y, z)] = 2
		else:
			blocks[index_of(x, y, z)] = 3

func update_mesh(mat: Material) -> void:
	var mesh := _build_mesh()
	if _mesh_instance == null:
		_mesh_instance = MeshInstance3D.new()
		add_child(_mesh_instance)
		var body := StaticBody3D.new()
		_shape = CollisionShape3D.new()
		body.add_child(_shape)
		add_child(body)
	_mesh_instance.mesh = mesh
	_mesh_instance.material_override = mat
	if mesh.get_surface_count() > 0:
		_shape.shape = mesh.create_trimesh_shape()
	_meshed = true

func _block_at(x: int, y: int, z: int) -> int:
	if y < 0:
		return 3
	if y >= SIZE_Y:
		return 0
	if x >= 0 and x < SIZE_X and z >= 0 and z < SIZE_Z:
		return blocks[index_of(x, y, z)]
	if world == null:
		return 0
	return world.get_block_global(coords.x * SIZE_X + x, y, coords.y * SIZE_Z + z)

func _build_mesh() -> ArrayMesh:
	var dims := [SIZE_X, SIZE_Y, SIZE_Z]
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	for d in 3:
		var u := (d + 1) % 3
		var v := (d + 2) % 3
		var q := [0, 0, 0]
		q[d] = 1
		var x := [0, 0, 0]
		var mask := []
		mask.resize(dims[u] * dims[v])

		for xd in range(-1, dims[d]):
			x[d] = xd
			var n := 0
			for j in dims[v]:
				x[v] = j
				for i in dims[u]:
					x[u] = i
					var a := 0
					if xd >= 0:
						a = _block_at(x[0], x[1], x[2])
					var b := 0
					if xd < dims[d] - 1:
						b = _block_at(x[0] + q[0], x[1] + q[1], x[2] + q[2])
					if (a != 0) == (b != 0):
						mask[n] = 0
					elif a != 0:
						mask[n] = a if xd >= 0 else 0
					else:
						mask[n] = -b if xd < dims[d] - 1 else 0
					n += 1

			n = 0
			for j2 in dims[v]:
				var i2 := 0
				while i2 < dims[u]:
					var c: int = mask[n]
					if c != 0:
						var w := 1
						while i2 + w < dims[u] and mask[n + w] == c:
							w += 1
						var h := 1
						var stop := false
						while j2 + h < dims[v] and not stop:
							var row_ok := true
							for k in w:
								if mask[n + k + h * dims[u]] != c:
									row_ok = false
									break
							if row_ok:
								h += 1
							else:
								stop = true
						x[u] = i2
						x[v] = j2
						x[d] = xd + 1
						var du := [0, 0, 0]
						du[u] = w
						var dv := [0, 0, 0]
						dv[v] = h
						_emit_quad(x, du, dv, c, q, verts, normals, colors, indices)
						for l in h:
							for k in w:
								mask[n + k + l * dims[u]] = 0
						i2 += w
						n += w
					else:
						i2 += 1
						n += 1

	var mesh := ArrayMesh.new()
	if verts.size() == 0:
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func _emit_quad(x: Array, du: Array, dv: Array, c: int, q: Array, verts: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var color: Color = BLOCK_COLORS.get(absi(c), Color(1, 0, 1))
	var base := verts.size()
	var p0 := Vector3(x[0], x[1], x[2])
	var p1 := p0 + Vector3(du[0], du[1], du[2])
	var p2 := p1 + Vector3(dv[0], dv[1], dv[2])
	var p3 := p0 + Vector3(dv[0], dv[1], dv[2])
	verts.append(p0)
	verts.append(p1)
	verts.append(p2)
	verts.append(p3)
	var normal := Vector3(q[0], q[1], q[2])
	if c < 0:
		normal = -normal
	for _i in 4:
		normals.append(normal)
		colors.append(color)
	if c < 0:
		indices.append(base)
		indices.append(base + 1)
		indices.append(base + 2)
		indices.append(base)
		indices.append(base + 2)
		indices.append(base + 3)
	else:
		indices.append(base)
		indices.append(base + 2)
		indices.append(base + 1)
		indices.append(base)
		indices.append(base + 3)
		indices.append(base + 2)
