extends Control

@onready var label = $GameStats


func _ready():

	label.text = (
		"You got squished :(\n\n"
		+ "Wriggled around for: "
		+ str(round(GameStats.survival_time))
		+ "s\n\n"
		+ "Max Length: "
		+ str(GameStats.max_length)
	)
	print(label)
