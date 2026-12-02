extends Node2D

@export var peck_scene : PackedScene
@export var trowel_scene : PackedScene
@export var spade_scene : PackedScene
@export var paw_scene : PackedScene


#
# Ambient Pressure
#

var ambient_timer := 1.0
var ambient_interval := 1.0


#
# Major Events
#

var major_timer := 5.0
var major_interval := 5.0


#
# Critical Events
#

var critical_timer := 10.0
var critical_interval := 10.0


func _process(delta):

	ambient_timer -= delta
	major_timer -= delta
	critical_timer -= delta

	if ambient_timer <= 0:

		spawn_ambient()

		ambient_timer = ambient_interval

	if major_timer <= 0:

		spawn_major()

		major_timer = major_interval

	if critical_timer <= 0:

		spawn_critical()

		critical_timer = critical_interval


func spawn_ambient():

	#
	# Constant peck pressure
	#

	var peck_count = randi_range(
		1,
		4
	)

	for i in range(peck_count):

		spawn_peck()


func spawn_major():

	#
	# Larger events
	#

	for i in range(
		randi_range(1, 2)
	):

		spawn_peck()

	for i in range(
		randi_range(1, 2)
	):

		spawn_trowel()

	#
	# Optional spade
	#

	if randf() < 0.6:

		spawn_spade()


func spawn_critical():

	spawn_trowel()
	spawn_trowel()

	spawn_spade()

	spawn_paw()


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
