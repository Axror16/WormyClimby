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
var invulnerable_duration := 0.25


func _ready():

	var spawn_x = randi_range(
		4,
		grid.columns - 1
	)

	var spawn_y = randi_range(
		2,
		grid.rows - 3
	)

	body = [
		Vector2i(spawn_x, spawn_y),
		Vector2i(spawn_x - 1, spawn_y),
		Vector2i(spawn_x - 2, spawn_y),
		Vector2i(spawn_x - 3, spawn_y),
		Vector2i(spawn_x - 4, spawn_y)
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
		queue_redraw()

		if invulnerable_timer <= 0:
			invulnerable = false
			queue_redraw()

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
	
	## Track time alive
	GameStats.survival_time += delta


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
	
	GameStats.max_length = max(
		GameStats.max_length,
		body.size() + pending_growth
	)


func occupies_node(
	node : Vector2i
) -> bool:

	return body.has(node)


func damage(amount := 1, source := "null"):

	if invulnerable:
		return

	invulnerable = true
	invulnerable_timer = invulnerable_duration

	for i in range(amount):
		
		if body.size() > 1:
			body.pop_back()

		if body.size() <= 1:
			die()
			return

	print(
		"Damage Taken: ",
		amount,
		" by: ",
		source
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

		damage(hits, "node finding")


func die():

	get_tree().change_scene_to_file(
		"res://Scenes/game_over.tscn"
	)


func _draw():

	var body_color := Color.HOT_PINK

	if invulnerable:

		var flash := sin(Time.get_ticks_msec() * 0.03)

		body_color.a = lerp(
			0.3,
			1.0,
			(flash + 1.0) / 2.0
		)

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
