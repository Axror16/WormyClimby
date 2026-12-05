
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

	start_column = randi_range(0, grid.columns - 2)

	start_row = randi_range(
		0,
		grid.rows - max_steps - 1
	)

	current_row = start_row
	timer = warning_time

	IndicatorPawSprite.show()
	DamagePawSprite.hide()

	update_indicator_position()


func _process(delta):

	timer -= delta

	match state:
		State.WARNING:
			if timer <= 0:

				state = State.SWIPE

				current_step = 0
				current_row = start_row

				IndicatorPawSprite.hide()
				DamagePawSprite.show()

				update_damage_position()
				check_hit()

				timer = step_time


		State.SWIPE:

			if timer <= 0:
				if current_step + 1 >= max_steps:
					queue_free()
					return

				current_step += 1
				current_row = start_row + current_step

				update_damage_position()
				check_hit()

				timer = step_time


func get_paw_center(row: int) -> Vector2:
	var top_left = grid.get_node_position(
		Vector2i(start_column, row)
	)
	var bottom_right = grid.get_node_position(
		Vector2i(start_column + 1, row + 1)
	)

	return (top_left + bottom_right) / 2


func update_indicator_position():
	IndicatorPawSprite.global_position = get_paw_center(start_row)


func update_damage_position():
	DamagePawSprite.global_position = get_paw_center(current_row)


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
