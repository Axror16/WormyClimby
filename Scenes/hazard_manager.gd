extends Node2D

@export var peck_scene : PackedScene
@export var trowel_scene : PackedScene
@export var spade_scene : PackedScene
@export var paw_scene : PackedScene

var spawn_timer := 0.0
var spawn_interval := 3.0


func _ready():

	spawn_timer = spawn_interval


func _process(delta):

	spawn_timer -= delta

	if spawn_timer <= 0:

		spawn_peck()
		spawn_trowel()
		spawn_spade()
		spawn_paw()

		spawn_timer = spawn_interval


func spawn_peck():

	var peck = peck_scene.instantiate()

	get_parent().add_child(peck)

func spawn_trowel():
	var trowel = trowel_scene.instantiate()
	
	get_parent().add_child(trowel)
	
func spawn_spade():
	var spade = spade_scene.instantiate()
	
	get_parent().add_child(spade)

func spawn_paw():
	var paw = paw_scene.instantiate()
	
	get_parent().add_child(paw)
