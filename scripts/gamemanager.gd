extends Node

@onready var score_label: Label = $ScoreLabel

var score = 0
var death_count = 0
var known_names: Array[String] = []

func add_point(knight_name := ""):
	score += 1
	if knight_name != "" and not known_names.has(knight_name):
		known_names.append(knight_name)
	score_label.text = "You collected " + str(score) + " coins."

func knows(knight_name: String) -> bool:
	return known_names.has(knight_name)
