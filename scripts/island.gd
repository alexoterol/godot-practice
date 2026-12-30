extends Node2D
## What every month-island shares: one day that repeats until its fruit is eaten.

@export var month := ""
## Shown on the day label once tomorrow has come.
@export var tomorrow_text := ""

@onready var player: CharacterBody2D = $Player
@onready var fruit: Area2D = $Fruit
@onready var dream: CanvasLayer = $Dream
@onready var bell: AudioStreamPlayer = $Bell
@onready var day_label: Label = $DayLabel

func _ready() -> void:
	fruit.eaten.connect(_on_fruit_eaten)
	if Progress.has_eaten(month):
		fruit.queue_free()
		turn_the_day()

func _on_fruit_eaten() -> void:
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.animated_sprite.play("idle")
	dream.play()
	await dream.finished
	Progress.eat(month)
	turn_the_day()
	bell.play()
	player.set_physics_process(true)

# Islands add their own changes on top of this.
func turn_the_day() -> void:
	$SkyStuck.hide()
	$SkyTomorrow.show()
	day_label.text = tomorrow_text
	get_tree().call_group("villagers", "set_tomorrow")
	get_tree().call_group("sail_points", "open")
