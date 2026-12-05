extends Control

@onready var label = $GameStats


func _ready():
	var survival_time = round(GameStats.survival_time)

	var message := ""

	if survival_time < 60:
		message = "Maybe try and live a little longer yeah?"

	elif survival_time < 150:
		message = "Okay, just okay."

	elif survival_time < 300:
		message = "Very good wriggling."

	else:
		message = "impeckable!"


	label.text = (
		"You got squished :(\n\n"
		+ "Wriggled around for: "
		+ str(survival_time)
		+ "s\n\n"
		+ message
		+"\n\n Press SPACE to play again :D"
	)

	print(label)

func _input(event):

	if event.is_action_pressed("ui_accept"):

		GameStats.reset()

		get_tree().change_scene_to_file(
			"res://Scenes/start_menu.tscn"
		)
