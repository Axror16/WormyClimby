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
var smartPeckNeeded := false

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

## difficulty
var difficulty_timer := 0.0


func _process(delta):

	update_difficulty()

	ambient_timer -= delta
	major_timer -= delta
	critical_timer -= delta
	difficulty_timer += delta


	if ambient_timer <= 0:
		smartPeckNeeded = !smartPeckNeeded
		spawn_ambient(smartPeckNeeded)

		ambient_timer = ambient_interval

	if major_timer <= 0:

		spawn_major()

		major_timer = major_interval

	if critical_timer <= 0:

		spawn_critical()

		critical_timer = critical_interval


#
# Ambient
#

func spawn_ambient(spawnSmartPeck):

	#
	# One guaranteed smart peck
	#
	if spawnSmartPeck:
		spawn_delayed_smart_peck(
			0.0,
			ambient_interval
		)

	#
	# Plus some random noise
	#
	spawn_delayed_peck(
		randi_range(1, 3),
		ambient_interval
	)


#
# Major
#

func spawn_major():
	spawn_delayed_hazard(
		randi_range(1, 2),
		peck_scene,
		major_interval * 0.5)

	spawn_delayed_hazard(
		randi_range(1, 2),
		trowel_scene,
		major_interval * 0.75
	)

	spawn_delayed_hazard(
		1,
		spade_scene,
		major_interval
	)


#
# Critical
#

func spawn_critical():

	var pattern = randi_range(0, 4)
	match pattern:

		#
		# Area Denial
		#

		0:
			spawn_delayed_hazard(
				2,
				spade_scene,
				critical_interval * 0.5
			)
			spawn_delayed_hazard(
				1,
				paw_scene,
				critical_interval * 0.5
			)

		#
		# Sweeper
		#

		1:

			spawn_delayed_hazard(
				randi_range(2, 4),
				trowel_scene,
				critical_interval
			)

		#
		# Cross Pressure
		#

		2:
			spawn_delayed_hazard(
				2,
				paw_scene,
				critical_interval * 0.75
			)

			spawn_delayed_hazard(
				2,
				trowel_scene,
				critical_interval * 0.75
			)

		#
		# BirdMania
		#

		3:
			spawn_delayed_hazard(
				randi_range(15, 25),
				peck_scene,
				2
			)
			
		#
		# CatsCatsCats!
		#

		4:
			spawn_delayed_hazard(
				randi_range(1, 4),
				paw_scene,
				2
			)

func spawn_delayed_peck(
	min_delay : float,
	max_delay : float
):

	_spawn_peck(
		randf_range(
			min_delay,
			max_delay
		),
		false
	)
	
func spawn_delayed_smart_peck(
	min_delay : float,
	max_delay : float
):

	_spawn_peck(
		randf_range(
			min_delay,
			max_delay
		),
		true
	)
	
func _spawn_peck(
	delay : float,
	smart : bool
):

	await get_tree().create_timer(
		delay
	).timeout

	var peck = peck_scene.instantiate()

	peck.smart = smart

	get_parent().add_child(peck)




#
# Generic delayed spawner
#

func spawn_delayed_hazard(
	amount : int,
	scene : PackedScene,
	max_delay : float
):
	if amount == 0:
		return
	for i in range(amount):
		_spawn_hazard(
			scene,
			randf_range(
				0,
				max_delay
			)
	)


func _spawn_hazard(
	scene : PackedScene,
	delay : float
) -> void:

	await get_tree().create_timer(
		delay
	).timeout

	var hazard = scene.instantiate()

	get_parent().add_child(hazard)
	
func update_difficulty():

	if difficulty_timer < 30:
		return

	var difficulty = (difficulty_timer - 30.0)

	ambient_interval = max(
		0.6,
		1.0 - difficulty * 0.002
	)

	major_interval = max(
		3.0,
		5.0 - difficulty * 0.01
	)

	critical_interval = max(
		6.0,
		10.0 - difficulty * 0.02
	)
