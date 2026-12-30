extends Node2D

signal woken

const SPEED = 60
const AWAKE_SPEED = 25
const WAKE_DISTANCE = 56.0
const LINE_TIME = 2.6
const STUN_TIME = 1.5

## Who this slime was. Carrying the coin with the same name wakes them.
@export var knight_name := ""
## What they say when they wake, one line at a time.
@export var lines: PackedStringArray = []

var direction = 1
var awake = false
var talking = false
var stun_left = 0.0

@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var kill_zone: Area2D = $KillZone
@onready var speech: Label = $Speech
@onready var wake_sound: AudioStreamPlayer2D = $WakeSound
@onready var game_manager: Node = %GameManager

func _ready() -> void:
	add_to_group("slimes")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not awake and should_wake():
		wake()
	if talking:
		return
	if stun_left > 0:
		stun_left -= delta
		if stun_left <= 0:
			animated_sprite.play("idle")
			kill_zone.set_deferred("monitoring", not awake)
		return

	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false

	var speed = AWAKE_SPEED if awake else SPEED
	position.x += direction * speed * delta

# A poke from the lance stops them for a moment. It never hurts them.
func stun() -> void:
	if awake:
		return
	stun_left = STUN_TIME
	animated_sprite.play("hit")
	kill_zone.set_deferred("monitoring", false)

func should_wake() -> bool:
	if knight_name == "" or not game_manager.knows(knight_name):
		return false
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player != null and global_position.distance_to(player.global_position) < WAKE_DISTANCE

# A name wakes them, but only relief frees them: they talk, become harmless,
# and then go back to walking their watch.
func wake() -> void:
	awake = true
	stun_left = 0.0
	animated_sprite.play("idle")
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
