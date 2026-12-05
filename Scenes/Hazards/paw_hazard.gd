extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

enum State {
	WARNING,
	SWIPE
}

var state := State.WARNING

var warning_time := 2.0
var step_time := 0.40

var timer := 0.0

var start_column : int

var start_row : int
var current_row : int

var max_steps := 5
var current_step := 0


func _ready():

	# Need room for a 2-wide paw

	start_column = randi_range(
		0,
		grid.columns - 2
	)

	start_row = randi_range(
		0,
		max(
			0,
			grid.rows - max_steps - 2
		)
	)

	current_row = start_row

	timer = warning_time

	queue_redraw()


func _process(delta):

	timer -= delta

	match state:

		State.WARNING:

			if timer <= 0:

				state = State.SWIPE

				timer = step_time

				check_hit()

				queue_redraw()

		State.SWIPE:

			if timer <= 0:

				current_row += 1
				current_step += 1

				check_hit()

				queue_redraw()

				timer = step_time

				if current_step >= max_steps:
					queue_free()


func get_affected_nodes() -> Array[Vector2i]:

	var nodes : Array[Vector2i] = []

	for row_offset in range(2):

		for col_offset in range(2):

			nodes.append(
				Vector2i(
					start_column + col_offset,
					current_row + row_offset
				)
			)

	return nodes


func check_hit():

	for node in get_affected_nodes():

		if player.occupies_node(node):
			player.damage(1, "paw")
			return


func _draw():

	match state:

		State.WARNING:

			# Show every future position

			for step in range(max_steps):

				var preview_row = current_row + step

				for row_offset in range(2):

					for col_offset in range(2):

						var node = Vector2i(
							start_column + col_offset,
							preview_row + row_offset
						)

						if !grid.nodes.has(node):
							continue

						draw_circle(
							grid.get_node_position(node),
							6.0,
							Color(
								0.5,
								0.0,
								0.5,
								0.3
							)
						)

			# Current target brighter

			for node in get_affected_nodes():

				if !grid.nodes.has(node):
					continue

				draw_circle(
					grid.get_node_position(node),
					10.0,
					Color.PURPLE
				)

		State.SWIPE:

			# Future path

			for step in range(
				current_step + 1,
				max_steps
			):

				var preview_row = current_row + (step - current_step)

				for row_offset in range(2):

					for col_offset in range(2):

						var node = Vector2i(
							start_column + col_offset,
							preview_row + row_offset
						)

						if !grid.nodes.has(node):
							continue

						draw_circle(
							grid.get_node_position(node),
							6.0,
							Color(
								0.5,
								0.0,
								0.5,
								0.2
							)
						)

			# Active danger

			for node in get_affected_nodes():

				if !grid.nodes.has(node):
					continue

				draw_circle(
					grid.get_node_position(node),
					18.0,
					Color.WHITE
				)
