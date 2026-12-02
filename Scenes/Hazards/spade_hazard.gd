extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

enum State {
	WARNING,
	STRIKE
}

var state := State.WARNING

var warning_time := 2.0
var strike_time := 0.20

var timer := 0.0

var brick_column : int
var brick_row : int

var affected_nodes : Array[Vector2i] = []


func _ready():

	# Pick a brick.
	# We avoid the very edges to ensure
	# all corner nodes exist.

	brick_column = randi_range(
		0,
		grid.columns - 2
	)

	brick_row = randi_range(
		0,
		grid.rows - 2
	)

	affected_nodes = [
	# Top
	Vector2i(brick_column, brick_row),
	Vector2i(brick_column + 1, brick_row),
	Vector2i(brick_column + 2, brick_row),
	# Bottom 
	Vector2i(brick_column, brick_row + 1),
	Vector2i(brick_column + 1, brick_row + 1),
	Vector2i(brick_column + 2, brick_row + 1)

]

	timer = warning_time

	queue_redraw()


func _process(delta):

	timer -= delta

	match state:

		State.WARNING:

			if timer <= 0:

				strike()

		State.STRIKE:

			if timer <= 0:

				queue_free()


func strike():

	state = State.STRIKE

	timer = strike_time

	check_hit()

	queue_redraw()


func check_hit():

	for node in affected_nodes:

		if player.occupies_node(node):

			print("SHOVEL HIT")

			#
			# Later:
			# player.damage()
			#

			player.queue_free()

			return


func _draw():

	match state:

		State.WARNING:

			draw_warning()

		State.STRIKE:

			draw_strike()


func draw_warning():

	for node in affected_nodes:

		if !grid.nodes.has(node):
			continue

		var pos = grid.get_node_position(node)

		draw_circle(
			pos,
			12.0,
			Color.YELLOW
		)


func draw_strike():

	for node in affected_nodes:

		if !grid.nodes.has(node):
			continue

		var pos = grid.get_node_position(node)

		draw_circle(
			pos,
			24.0,
			Color.WHITE
		)
