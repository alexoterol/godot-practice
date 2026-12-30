extends Node2D

signal woken

const SPEED = 60
const AWAKE_SPEED = 25
const WAKE_DISTANCE = 56.0
const LINE_TIME = 2.6

## Who this slime was. Carrying the coin with the same name wakes them.
@export var knight_name := ""
## What they say when they wake, one line at a time.
@export var lines: PackedStringArray = []

var direction = 1
var awake = false
var talking = false

@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var kill_zone: Area2D = $KillZone
@onready var speech: Label = $Speech
@onready var wake_sound: AudioStreamPlayer2D = $WakeSound
@onready var game_manager: Node = %GameManager

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not awake and should_wake():
		wake()
	if talking:
		return

	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false

	var speed = AWAKE_SPEED if awake else SPEED
	position.x += direction * speed * delta

func should_wake() -> bool:
	if knight_name == "" or not game_manager.knows(knight_name):
		return false
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player != null and global_position.distance_to(player.global_position) < WAKE_DISTANCE

# A name wakes them, but only relief frees them: they talk, become harmless,
# and then go back to walking their watch.
func wake() -> void:
	awake = true
	talking = true
	kill_zone.set_deferred("monitoring", false)
	wake_sound.play()
	woken.emit()
	create_tween().tween_property(animated_sprite, "modulate", Color(1.3, 1.3, 1.3, 0.75), 0.5)

	for line in lines:
		speech.text = line
		await get_tree().create_timer(LINE_TIME, false).timeout
	speech.text = ""
	talking = false
