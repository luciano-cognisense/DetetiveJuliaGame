extends Spatial
# Monta o terreno de uma fase com 5 peças de massinha (dual grid): cada peça cobre o
# encontro de 4 células e é escolhida e girada conforme quais delas são platô.


const HEIGHT = 0.62
# Cantos na ordem horária: NO, NE, SE, SO
const CORNERS = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
const SHAPES = {
	"Corner": [true, false, false, false],
	"Edge": [true, true, false, false],
	"Inner": [true, true, false, true],
	"Diagonal": [true, false, true, false],
}


# is_plateau: Dictionary Vector2 -> bool; fora do retângulo, repete a célula da borda
func build(cells, size, margin, clay):
	var transforms = {"Corner": [], "Edge": [], "Inner": [], "Diagonal": [], "Low": [], "High": []}
	for y in range(-margin, int(size.y) + margin):
		for x in range(-margin, int(size.x) + margin):
			var bits = []
			for corner in CORNERS:
				var c = Vector2(x, y) + corner
				c.x = clamp(c.x, 0, size.x - 1)
				c.y = clamp(c.y, 0, size.y - 1)
				bits.append(cells[c])
			var found = _match(bits)
			transforms[found[0]].append(Transform(Basis(Vector3.UP, -found[1] * PI / 2), Vector3(x + 1, 0, y + 1)))
	for shape in transforms:
		if transforms[shape].empty():
			continue
		var multimesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = _flat(shape == "High") if shape in ["Low", "High"] else ClayKit.mesh("terrain", shape)
		multimesh.instance_count = transforms[shape].size()
		for i in transforms[shape].size():
			multimesh.set_instance_transform(i, transforms[shape][i])
		var instance = MultiMeshInstance.new()
		instance.multimesh = multimesh
		instance.material_override = clay
		if shape in ["Low", "High"]:
			instance.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(instance)


func _match(bits):
	if not (bits[0] or bits[1] or bits[2] or bits[3]):
		return ["Low", 0]
	if bits[0] and bits[1] and bits[2] and bits[3]:
		return ["High", 0]
	for shape in SHAPES:
		for turn in range(4):
			var equal = true
			for i in range(4):
				if bits[(i + turn) % 4] != SHAPES[shape][i]:
					equal = false
			if equal:
				return [shape, turn]


func _flat(high):
	var arrays = []
	arrays.resize(ArrayMesh.ARRAY_MAX)
	var y = HEIGHT if high else 0.0
	var color = Color(1, 0, 1, 1) if high else Color(0, 0, 1, 1)
	arrays[ArrayMesh.ARRAY_VERTEX] = PoolVector3Array([Vector3(-.5, y, -.5), Vector3(.5, y, -.5), Vector3(.5, y, .5), Vector3(-.5, y, .5)])
	arrays[ArrayMesh.ARRAY_NORMAL] = PoolVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[ArrayMesh.ARRAY_COLOR] = PoolColorArray([color, color, color, color])
	arrays[ArrayMesh.ARRAY_INDEX] = PoolIntArray([0, 1, 2, 0, 2, 3])
	var result = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result
