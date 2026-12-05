extends CharacterBody2D

signal stamina_mudou(atual, maximo)

signal distancia_mudou(metros)

const PIXELS_POR_METRO := 30.0
var x_inicial: float

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const TETO_Y = -280.0

const STAMINA_MAX = 100.0
const GASTO_POR_SEGUNDO = 40.0
const RECARGA_POR_SEGUNDO = 60.0

var stamina = STAMINA_MAX

func _ready() -> void:
	x_inicial = global_position.x # guardar a posição X inicial de global_position
	pass

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_pressed("voar") and stamina > 0:
		velocity.y = JUMP_VELOCITY
		stamina -= GASTO_POR_SEGUNDO * delta
	elif is_on_floor():
		stamina += RECARGA_POR_SEGUNDO * delta

	stamina = clampf(stamina, 0.0, STAMINA_MAX)

	stamina_mudou.emit(stamina, STAMINA_MAX)

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	velocity.x = SPEED

	move_and_slide()
	
	var metros = (global_position.x - x_inicial) / PIXELS_POR_METRO
	
	distancia_mudou.emit(int(metros))
	
	if global_position.y < TETO_Y:
		global_position.y = TETO_Y
		velocity.y = 0
