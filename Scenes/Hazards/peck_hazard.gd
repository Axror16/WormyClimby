
extends Node2D

@onready var player = $"../Player"
@onready var grid = $"../GridManager"

@onready var WarningSprite: Sprite2D = $WarningSprite
@onready var PeckSprite: AnimatedSprite2D = $BirdPeckImpact

enum State {
	WARNING,
	STRIKE
}

var state := State.WARNING
var target_node: Vector2i

var smart := false

var warning_time := 1.5
var strike_time := 0.25

var timer := 0.0


func _ready():
	PeckSprite.hide()

	if smart:
		target_node = player.body.pick_random()
	else:
		target_node = Vector2i(
			randi() % grid.columns,
			randi() % grid.rows
		)

	# Position both sprites on the target node
	var target_position = grid.get_node_position(target_node)

	WarningSprite.global_position = target_position
	PeckSprite.global_position = target_position + Vector2(0, -12)

	timer = warning_time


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

	WarningSprite.hide()

	PeckSprite.show()
	PeckSprite.play("Peck")

	check_hit()


func check_hit():
	player.damage_nodes([target_node])
