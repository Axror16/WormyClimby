extends Node2D

@export var columns := 22
@export var rows := 13

@export var horizontal_spacing := 64
@export var vertical_spacing := 63

var nodes := {}

func _ready():
	generate_grid()
	queue_redraw()


func generate_grid():

	nodes.clear()

	for row in range(rows):

		# Staggered rows need one extra node
		var row_columns = columns

		if row % 2 == 1:
			row_columns += 1

		for col in range(row_columns):


			var pos := Vector2(
				col * horizontal_spacing,
				row * vertical_spacing
			)

			nodes[Vector2i(col, row)] = pos


func get_neighbours(coord: Vector2i) -> Array:

	var neighbours := []

	# LEFT
	var left := coord + Vector2i(-1, 0)

	if nodes.has(left):
		neighbours.append(left)

	# RIGHT
	var right := coord + Vector2i(1, 0)

	if nodes.has(right):
		neighbours.append(right)

	# Alternate vertical connections
	#
	# Creates:
	#
	#   |
	# ●─●─●─●
	#     |
	#
	# ●─●─●─●
	#   |
	#

	var parity := (coord.x + coord.y) % 2

	if parity == 1:

		var up := coord + Vector2i(0, -1)

		if nodes.has(up):
			neighbours.append(up)

	else:

		var down := coord + Vector2i(0, 1)

		if nodes.has(down):
			neighbours.append(down)

	return neighbours


func _draw():

	for coord in nodes:

		var pos: Vector2 = nodes[coord]

		# Draw links first

		for neighbour in get_neighbours(coord):

			if nodes.has(neighbour):

				var neighbour_pos: Vector2 = nodes[neighbour]

				# Horizontal links
				if neighbour.y == coord.y:

					draw_line(
						pos,
						neighbour_pos,
						Color.ORANGE,
						3.0
					)

				# Vertical links
				else:

					draw_line(
						pos,
						neighbour_pos,
						Color.LIME_GREEN,
						3.0
					)

	# Draw nodes on top

	for coord in nodes:

		draw_circle(
			nodes[coord],
			8.0,
			Color.YELLOW
		)
