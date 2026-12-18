extends Node2D

const SIZE := Vector2i(41, 25)
const TILE := 20
var maze: Array[Array]

func _ready() -> void:
	maze = _kruskal_map(SIZE)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE * TILE)), Color("#263646"))
	for y in SIZE.y:
		for x in SIZE.x:
			if maze[y][x] == 1:
				draw_rect(Rect2(x * TILE, y * TILE, TILE, TILE), Color("#f4dfac"))
func _empty_map(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = []
	for y in size.y:
		map.append([])
		map[y].resize(size.x)
		for x in size.x:
			map[y][x] = 0
	
	return map
		

func _kruskal_map(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)

	var cells: Array[Vector2i] = []

	for y in range(1, size.y - 1, 2):
		for x in range(1, size.x - 1, 2):
			cells.append(Vector2i(x, y))
			map[y][x] = 1

	if cells.is_empty():
		return map

	var parent: Array[int] = []
	var rank: Array[int] = []

	for i in range(cells.size()):
		parent.append(i)
		rank.append(0)




	var edges: Array[Vector3i] = []

	var cell_cols := int((size.x - 1) / 2)

	for i in range(cells.size()):
		var cell := cells[i]

		if cell.x + 2 < size.x - 1:
			var wall_index := cell.y * size.x + cell.x + 1
			edges.append(Vector3i(i, i + 1, wall_index))

		if cell.y + 2 < size.y - 1:
			var wall_index := (cell.y + 1) * size.x + cell.x
			edges.append(Vector3i(i, i + cell_cols, wall_index))

	edges.shuffle()

	var connected := 0

	for edge in edges:
		var root_a := _kruskal_find(parent, edge.x)
		var root_b := _kruskal_find(parent, edge.y)

		if root_a != root_b:

			if rank[root_a] < rank[root_b]:
				var temp := root_a
				root_a = root_b
				root_b = temp

			parent[root_b] = root_a

			if rank[root_a] == rank[root_b]:
				rank[root_a] += 1

			var wall_index: int = edge.z
			var wall_x := wall_index % size.x
			var wall_y := int(wall_index / size.x)

			map[wall_y][wall_x] = 1

			connected += 1

			if connected == cells.size() - 1:
				break

	return map


func _kruskal_find(parent: Array[int], node: int) -> int:

	var root := node

	while parent[root] != root:
		root = parent[root]

	while parent[node] != node:
		var next_node: int = parent[node]
		parent[node] = root
		node = next_node

	return root
