extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const ROLL_SPEED = 230.0
const ROLL_DURATION = 0.35

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var air_jump_sound: AudioStreamPlayer2D = $AirJumpSound

var death_count = 0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var state = "move" # States: 'move', 'roll'
var roll_timer = 0.0
var roll_direction = 0.0
var direction = 0.0
var air_jump_used = false

func _physics_process(delta):
	handle_jump(delta)
	match state:
		"move":
			move_state(delta)
		"roll":
			roll_state(delta)

func handle_jump(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		air_jump_used = false

	# Handle jump
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif Progress.can_double_jump() and not air_jump_used:
			air_jump_used = true
			velocity.y = JUMP_VELOCITY
			air_jump_sound.play()
	
	# Handle Animation
	if not is_on_floor():
		if state != 'roll':
			animated_sprite.play("jump")

func move_state(delta):
	# Get the input direction and handle the movement.
	direction = Input.get_axis("move_left", "move_right")
	
	# Change the sprite direction while movement occurs
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
	
	# Play animations
	if direction == 0:
		animated_sprite.play("idle")
	else:
		animated_sprite.play("run")
	
	# Movement of character
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	# Iniciar roll
	if Input.is_action_just_pressed("roll") and is_on_floor() and direction != 0:
		state = "roll"
		roll_timer = ROLL_DURATION
		roll_direction = direction # Dirección fija al rodar
	move_and_slide()

func roll_state(delta):
	velocity.x = roll_direction * ROLL_SPEED
	animated_sprite.play("roll")
	roll_timer -= delta
	if roll_timer <= 0:
		state = "move" # Volver a movimiento normal
	move_and_slide()

		
	
