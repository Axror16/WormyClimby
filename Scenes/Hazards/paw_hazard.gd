
extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

@onready var IndicatorPawSprite: Sprite2D = $IndicatorPawSprite
@onready var DamagePawSprite: Sprite2D = $DamagePawSprite

enum State {
	WARNING,
	SWIPE
}

var state := State.WARNING

var warning_time := 2.0
var step_time := 0.40

var timer := 0.0

var start_column: int
var start_row: int
var current_row: int

var max_steps := 5
var current_step := 0


func _ready():

	# Need room for a 2-wide paw and its full movement path.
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

	# Position the indicator at the starting position.
	IndicatorPawSprite.global_position = get_paw_position(start_row)

	# Only show the indicator during the warning.
	IndicatorPawSprite.show()
	DamagePawSprite.hide()

	queue_redraw()


func _process(delta):

	timer -= delta

	match state:

		State.WARNING:

			if timer <= 0:

				state = State.SWIPE

				IndicatorPawSprite.hide()
				DamagePawSprite.show()

				# Start the active paw at the first position.
				DamagePawSprite.global_position = get_paw_position(current_row)

				timer = step_time

				check_hit()

				queue_redraw()


		State.SWIPE:

			if timer <= 0:

				current_row += 1
				current_step += 1

				# Move the active paw to its next position.
				var next_position = get_paw_position(current_row)

				var tween = create_tween()
				tween.tween_property(
					DamagePawSprite,
					"global_position",
					next_position,
					step_time * 0.6
				).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

				check_hit()

				queue_redraw()

				timer = step_time

				if current_step >= max_steps:
					queue_free()


# Returns the centre position of the paw's 2x2 footprint.
func get_paw_position(row: int) -> Vector2:

	var top_left = grid.get_node_position(
		Vector2i(start_column, row)
	)

	var bottom_right = grid.get_node_position(
		Vector2i(start_column + 1, row + 1)
	)

	return (top_left + bottom_right) / 2


# Returns all four nodes occupied by the paw.
func get_affected_nodes() -> Array[Vector2i]:

	var nodes: Array[Vector2i] = []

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

			# Show the future movement path.
			for step in range(max_steps):

				var preview_row = start_row + step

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
							Color(0.5, 0.0, 0.5, 0.2)
						)


		State.SWIPE:

			# Show the remaining future path.
			for step in range(current_step + 1, max_steps):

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
							Color(0.5, 0.0, 0.5, 0.2)
						)
