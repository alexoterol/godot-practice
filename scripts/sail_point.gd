extends Area2D
## A place on the Perhaps from which to sail on, once the day has turned.

@export_file("*.tscn") var next_scene := ""

var is_open := false

@onready var prompt: Label = $Prompt

func _ready() -> void:
	prompt.hide()

func open() -> void:
	is_open = true

func _process(_delta: float) -> void:
	prompt.visible = is_open and has_overlapping_bodies()
	if prompt.visible and Input.is_action_just_pressed("interact"):
		get_tree().change_scene_to_file.call_deferred(next_scene)
