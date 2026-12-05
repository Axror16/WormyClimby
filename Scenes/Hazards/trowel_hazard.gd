extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

enum State {
	WARNING,
	SWEEP
}

@onready var TrowelSprite : Sprite2D = $TrowelSprite

static var active_rows : Array[int] = []

var state := State.WARNING

var target_row : int

var timer := 0.0

var warning_time := 2.0
var step_time := 0.10

var current_column := -1

var moving_right := true


func _ready():
	TrowelSprite.hide()
	var available_rows : Array[int] = []

	for row in range(grid.rows):

		if !active_rows.has(row):

			available_rows.append(row)

	if available_rows.is_empty():

		queue_free()
		return

	target_row = available_rows.pick_random()

	active_rows.append(target_row)

	moving_right = randf() < 0.5

	timer = warning_time

	queue_redraw()


func _exit_tree():

	active_rows.erase(target_row)



func _process(delta):

	timer -= delta

	match state:

		State.WARNING:

			# Required for flashing arrow
			queue_redraw()

			if timer <= 0:

				state = State.SWEEP

				if moving_right:
					current_column = 0
				else:
					current_column = grid.columns - 1

				TrowelSprite.show()
				position_trowel(current_column)

				timer = step_time

		State.SWEEP:

			if timer <= 0:
				check_hit()

				if moving_right:
					current_column += 1
				else:
					current_column -= 1

				if current_column < 0 or current_column >= grid.columns:
					queue_free()
					return

				var next_node = grid.get_node_position(
					Vector2i(current_column, target_row)
				)

				var direction = 1 if moving_right else -1

				var half_width = (
					TrowelSprite.texture.get_width()
					* TrowelSprite.scale.x / 2
				)

				var next_position = next_node - Vector2(direction * half_width,	63)

				var tween = create_tween()
				tween.tween_property(
					TrowelSprite,
					"global_position",
					next_position,
					step_time
				)

				timer = step_time



func check_hit():

	var node = Vector2i(
		current_column,
		target_row
	)

	if player.occupies_node(node):

		player.damage(1, "trowel")


func position_trowel(column : int):

	var node_pos = grid.get_node_position(
		Vector2i(column, target_row)
	)

	var direction = 1 if moving_right else -1

	var half_width = TrowelSprite.texture.get_width() * TrowelSprite.scale.x / 2

	TrowelSprite.global_position = node_pos - Vector2(direction * half_width, 63)

	TrowelSprite.flip_h = !moving_right


func _draw():

	match state:

		State.WARNING:

			var edge_node : Vector2i

			if moving_right:

				edge_node = Vector2i(
					0,
					target_row
				)

			else:

				edge_node = Vector2i(
					grid.columns - 1,
					target_row
				)

			var pos = grid.get_node_position(edge_node)

			var flash =(sin(Time.get_ticks_msec()* 0.01) + 1.0) * 0.5

			var colour = Color.WHITE

			colour.a = lerp(
				0.25,
				1.0,
				flash
			)

			var size := 40.0

			if moving_right:

				# Main arrow shaft

				draw_line(
					pos + Vector2(-size, 0),
					pos + Vector2(size, 0),
					colour,
					6.0
				)

				# Arrow head

				draw_line(
					pos + Vector2(size, 0),
					pos + Vector2(size - 15, -15),
					colour,
					6.0
				)

				draw_line(
					pos + Vector2(size, 0),
					pos + Vector2(size - 15, 15),
					colour,
					6.0
				)

			else:

				# Main arrow shaft

				draw_line(
					pos + Vector2(size, 0),
					pos + Vector2(-size, 0),
					colour,
					6.0
				)

				# Arrow head

				draw_line(
					pos + Vector2(-size, 0),
					pos + Vector2(-size + 15, -15),
					colour,
					6.0
				)

				draw_line(
					pos + Vector2(-size, 0),
					pos + Vector2(-size + 15, 15),
					colour,
					6.0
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
					18.0,
					Color.BROWN
				)
