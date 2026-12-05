extends Marker2D


func _ready():

	var anchor = position

	$ColorRect.position = anchor - $ColorRect.size / 2
	$ColorRect/RichTextLabel.position = $ColorRect.position
