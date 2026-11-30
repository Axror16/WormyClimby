extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

enum State {
	WARNING,
	STRIKE
}

var state := State.WARNING

var target_node : Vector2i

var warning_time := 2.0
var strike_time := 0.15

var timer := 0.0


func _ready():

	target_node = Vector2i(
		randi() % grid.columns,
		randi() % grid.rows
	)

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

	if player.occupies_node(target_node):

		print("PECK HIT")

		#
		# Replace later with:
		# player.damage()
		#

		# Temporary test:
		player.queue_free()


func _draw():

	var pos = grid.get_node_position(
		target_node
	)

	match state:

		State.WARNING:

			# Red warning circle

			draw_circle(
				pos,
				8.0,
				Color.RED
			)

			# White outline

			draw_arc(
				pos,
				8.0,
				0,
				TAU,
				16,
				Color.WHITE,
				2.0
			)

		State.STRIKE:

			# Big flash

			draw_circle(
				pos,
				16.0,
				Color.WHITE
			)
