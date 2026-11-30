extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

enum State {
	WARNING,
	SWEEP
}

var state := State.WARNING

var target_row : int

var timer := 0.0

var warning_time := 2.0
var step_time := 0.10

var current_column := -1


func _ready():

	target_row = randi() % grid.rows

	timer = warning_time

	queue_redraw()

func _process(delta):

	timer -= delta

	match state:

		State.WARNING:

			if timer <= 0:

				state = State.SWEEP

				current_column = 0

				timer = step_time

				queue_redraw()

		State.SWEEP:

			if timer <= 0:

				check_hit()

				current_column += 1

				timer = step_time

				queue_redraw()

				if current_column >= grid.columns:

					queue_free()
					
func check_hit():

	var node = Vector2i(
		current_column,
		target_row
	)

	if player.occupies_node(node):

		print("TROWEL HIT")

		# later:
		# player.damage()
		
		
func _draw():

	match state:

		State.WARNING:

			for col in range(grid.columns):

				var node = Vector2i(
					col,
					target_row
				)

				var pos = grid.get_node_position(node)

				draw_circle(
					pos,
					8,
					Color.ORANGE
				)

		State.SWEEP:

			var node = Vector2i(
				current_column,
				target_row
			)

			if grid.nodes.has(node):

				var pos = grid.get_node_position(node)

				draw_circle(
					pos,
					18,
					Color.BROWN
				)
