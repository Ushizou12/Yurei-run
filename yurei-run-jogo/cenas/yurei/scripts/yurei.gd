extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const TETO_Y = -170.0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_pressed("voar"):
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	velocity.x = SPEED

	move_and_slide()
	
	if global_position.y < TETO_Y:
		global_position.y = TETO_Y
		velocity.y = 0
