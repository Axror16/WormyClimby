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
	)

	print(label)
