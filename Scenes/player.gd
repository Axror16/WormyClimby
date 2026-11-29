extends Node2D

@onready var grid = $"../GridManager"

var current_node : Vector2i

var held_direction : Vector2i = Vector2i.ZERO
var queued_direction : Vector2i = Vector2i.ZERO

var move_cooldown := 0.0
var move_interval := 0.16


func _ready():

	current_node = Vector2i(10, 10)

	global_position = grid.get_node_position(current_node)


func _input(event):

	# Horizontal Hold

	if event.is_action_pressed("ui_left"):
		held_direction = Vector2i.LEFT

	elif event.is_action_pressed("ui_right"):
		held_direction = Vector2i.RIGHT

	if event.is_action_released("ui_left"):

		if held_direction == Vector2i.LEFT:
			held_direction = Vector2i.ZERO

	if event.is_action_released("ui_right"):

		if held_direction == Vector2i.RIGHT:
			held_direction = Vector2i.ZERO

	# Vertical Queue

	if event.is_action_pressed("ui_up"):
		queued_direction = Vector2i.UP

	elif event.is_action_pressed("ui_down"):
		queued_direction = Vector2i.DOWN


func _process(delta):

	move_cooldown -= delta

	if move_cooldown > 0:
		return

	#
	# Try queued move first
	#

	if queued_direction != Vector2i.ZERO:

		var moved := move_direction(
			queued_direction
		)

		if moved:

			queued_direction = Vector2i.ZERO

			move_cooldown = move_interval

			return

	#
	# Queue failed
	# Continue horizontal movement
	#

	if held_direction != Vector2i.ZERO:

		if move_direction(held_direction):

			move_cooldown = move_interval


func move_direction(
	direction : Vector2i
) -> bool:

	var neighbours = grid.get_neighbours(
		current_node
	)

	for neighbour in neighbours:

		var delta = neighbour - current_node

		match direction:

			Vector2i.LEFT:

				if delta.x < 0:

					move_to_node(neighbour)
					return true

			Vector2i.RIGHT:

				if delta.x > 0:

					move_to_node(neighbour)
					return true

			Vector2i.UP:

				if delta.y < 0:

					move_to_node(neighbour)
					return true

			Vector2i.DOWN:

				if delta.y > 0:

					move_to_node(neighbour)
					return true

	return false


func move_to_node(node : Vector2i):

	current_node = node

	print(
		"Moved to ",
		current_node
	)

	global_position = grid.get_node_position(node)
