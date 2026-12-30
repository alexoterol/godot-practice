extends Node2D
## The Pintle as a lance. On the ground it pokes. In the air, next to a wall,
## it sticks in and holds Odd's weight for a while.

const FOOTHOLD = preload("res://scenes/lance_foothold.tscn")
const REACH = 24.0
const POKE_REACH = 32.0
const COOLDOWN = 0.3

var cooldown := 0.0
var foothold: Node2D = null

@onready var player: CharacterBody2D = get_parent()
@onready var sprite: Sprite2D = $Sprite2D
@onready var poke_sound: AudioStreamPlayer2D = $PokeSound
@onready var stick_sound: AudioStreamPlayer2D = $StickSound

func _ready() -> void:
	sprite.hide()

func _physics_process(delta: float) -> void:
	cooldown -= delta
	if cooldown > 0 or not Progress.can_use_lance() or not player.is_physics_processing():
		return
	if Input.is_action_just_pressed("attack") and player.state == "move":
		cooldown = COOLDOWN
		thrust(-1.0 if player.animated_sprite.flip_h else 1.0)

func thrust(facing: float) -> void:
	if not player.is_on_floor() and stick_in_wall(facing):
		return
	poke_sound.play()
	show_thrust(facing)
	for slime in get_tree().get_nodes_in_group("slimes"):
		var gap: Vector2 = slime.global_position - player.global_position
		if gap.x * facing > 0 and absf(gap.x) < POKE_REACH and absf(gap.y) < 14:
			slime.stun()

func stick_in_wall(facing: float) -> bool:
	var from := player.global_position + Vector2(0, -4)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(facing * REACH, 0), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	# Only the ground itself holds the lance, not crates or moving platforms.
	if hit.is_empty() or not hit.collider is TileMapLayer or hit.normal == Vector2.ZERO:
		return false
	if is_instance_valid(foothold):
		foothold.queue_free()
	foothold = FOOTHOLD.instantiate()
	foothold.facing = facing
	get_tree().current_scene.add_child(foothold)
	foothold.global_position = Vector2(hit.position.x, player.global_position.y + 2)
	stick_sound.play()
	return true

func show_thrust(facing: float) -> void:
	sprite.flip_h = facing < 0
	sprite.position = Vector2(facing * 6, -5)
	sprite.show()
	var tween := create_tween()
	tween.tween_property(sprite, "position:x", facing * 18, 0.06)
	tween.tween_property(sprite, "position:x", facing * 6, 0.14)
	tween.tween_callback(sprite.hide)
