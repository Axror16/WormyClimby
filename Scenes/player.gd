extends Node2D

@onready var grid = $"../GridManager"

var body : Array[Vector2i] = []

var held_direction : Vector2i = Vector2i.ZERO
var queued_direction : Vector2i = Vector2i.ZERO

var last_move_direction : Vector2i = Vector2i.RIGHT

var move_cooldown := 0.0
var move_interval := 0.16

var pending_growth := 0

var invulnerable := false
var invulnerable_timer := 0.0
var invulnerable_duration := 0.75


func _ready():

	body = [
		Vector2i(10, 10),
		Vector2i(9, 10),
		Vector2i(8, 10)
	]

	queue_redraw()


func get_head() -> Vector2i:

	return body[0]


func _input(event):

	if event.is_action_pressed("ui_left"):

		if last_move_direction != Vector2i.RIGHT:
			held_direction = Vector2i.LEFT

	elif event.is_action_pressed("ui_right"):

		if last_move_direction != Vector2i.LEFT:
			held_direction = Vector2i.RIGHT

	if event.is_action_released("ui_left"):

		if held_direction == Vector2i.LEFT:
			held_direction = Vector2i.ZERO

	if event.is_action_released("ui_right"):

		if held_direction == Vector2i.RIGHT:
			held_direction = Vector2i.ZERO

	if event.is_action_pressed("ui_up"):

		if last_move_direction != Vector2i.DOWN:
			queued_direction = Vector2i.UP

	elif event.is_action_pressed("ui_down"):

		if last_move_direction != Vector2i.UP:
			queued_direction = Vector2i.DOWN


func _process(delta):

	move_cooldown -= delta

	if invulnerable:

		invulnerable_timer -= delta

		if invulnerable_timer <= 0:

			invulnerable = false

	if move_cooldown > 0:
		return

	if queued_direction != Vector2i.ZERO:

		var moved := move_direction(
			queued_direction
		)

		if moved:

			queued_direction = Vector2i.ZERO
			move_cooldown = move_interval

			return

	if held_direction != Vector2i.ZERO:

		if move_direction(held_direction):

			move_cooldown = move_interval


func move_direction(
	direction : Vector2i
) -> bool:

	var neighbours = grid.get_neighbours(
		get_head()
	)

	for neighbour in neighbours:

		var delta = neighbour - get_head()

		match direction:

			Vector2i.LEFT:

				if delta.x < 0:

					move_to_node(
						neighbour,
						Vector2i.LEFT
					)

					return true

			Vector2i.RIGHT:

				if delta.x > 0:

					move_to_node(
						neighbour,
						Vector2i.RIGHT
					)

					return true

			Vector2i.UP:

				if delta.y < 0:

					move_to_node(
						neighbour,
						Vector2i.UP
					)

					return true

			Vector2i.DOWN:

				if delta.y > 0:

					move_to_node(
						neighbour,
						Vector2i.DOWN
					)

					return true

	return false


func move_to_node(
	node : Vector2i,
	direction : Vector2i
):

	last_move_direction = direction

	body.push_front(node)

	if pending_growth > 0:

		pending_growth -= 1

	else:

		body.pop_back()

	queue_redraw()


func grow():

	pending_growth += 1


func occupies_node(
	node : Vector2i
) -> bool:

	return body.has(node)


func damage(amount := 1):

	if invulnerable:
		return

	invulnerable = true
	invulnerable_timer = invulnerable_duration

	for i in range(amount):

		if body.size() > 1:

			body.pop_back()

		else:

			die()
			return

	print(
		"Damage Taken: ",
		amount
	)

	print(
		"Length: ",
		body.size()
	)

	queue_redraw()


func damage_nodes(
	nodes : Array
):

	var hits := 0

	for node in nodes:

		if body.has(node):

			hits += 1

	if hits > 0:

		damage(hits)


func die():

	print("GAME OVER")

	queue_free()


func _draw():

	var body_color := Color.HOT_PINK

	if invulnerable:

		body_color = Color.RED

	for i in range(body.size() - 1):

		draw_line(
			grid.get_node_position(
				body[i]
			),
			grid.get_node_position(
				body[i + 1]
			),
			body_color,
			16.0
		)

	for segment in body:

		draw_circle(
			grid.get_node_position(
				segment
			),
			10.0,
			body_color
		)
