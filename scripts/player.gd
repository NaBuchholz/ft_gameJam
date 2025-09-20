extends CharacterBody2D

@onready var jump_sound: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var game: Node2D = $".."
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@export var arrow_scene: PackedScene = preload("res://scenes/arrow.tscn")

const SPEED = 100.0
const JUMP_VELOCITY = -230.0

var is_alive := true
var bank: int = 60
var quiver: int = 5
var can_double_jump = true

func _physics_process(delta: float) -> void:
	var direction = 0
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_alive:
		jump_sound.play()
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			can_double_jump = true  # Reset on ground
		elif can_double_jump:
			velocity.y = JUMP_VELOCITY
			can_double_jump = false  # Use double jump

	# Get the input direction
	if is_alive:
		direction = Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()

var facing_right = true

func _ready() -> void:
	global_position = game.player_start_position
	pass

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("move_right"):
		facing_right = true
	if Input.is_action_just_pressed("move_left"):
		facing_right = false

func die():
	if not is_alive:
		return
	is_alive = false
	
func spawn():
	global_position = game.player_start_position
	is_alive = true
	velocity = Vector2.ZERO
	pass
	

func spaw_arrow():
	var arrow = arrow_scene.instantiate()
	arrow.global_position = global_position + Vector2(3, -8)
	if facing_right:
		arrow.direction = Vector2.RIGHT
	else:
		arrow.direction = Vector2.LEFT
	arrow.rotation = rotation
	get_tree().current_scene.add_child(arrow)
	pass
