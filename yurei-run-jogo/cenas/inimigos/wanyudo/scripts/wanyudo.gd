extends Area2D

@export var velocidade := 200.0       # quão rápido vem para a esquerda
@export var forca_quique := 450.0     # impulso para cima a cada quique
@export var raio := 50.0   # mesmo raio do CircleShape2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var colisao: CollisionShape2D = $CollisionShape2D

var velocidade_y := 0.0
var y_chao := 0.0
var gravidade: float = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	# TODO 1: guardar em y_chao a posição Y em que a roda nasceu (global_position.y)
	y_chao = global_position.y
	# TODO 2: começar já subindo (velocidade_y recebe o impulso, para cima é NEGATIVO)
	velocidade_y = -forca_quique
	# TODO 3: tocar a animação "girar" no AnimatedSprite2D
	sprite.play("girar")
	# TODO 4: conectar o sinal body_entered a _on_body_entered
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	# TODO 5: mover global_position.x para a esquerda (velocidade * delta)
	global_position.x -= velocidade * delta
	# TODO 6: somar gravidade * delta em velocidade_y
	velocidade_y += gravidade * delta
	# TODO 7: mover global_position.y de acordo com velocidade_y * delta
	global_position.y += velocidade_y * delta
	# TODO 8: se global_position.y passou de y_chao, "grudar" em y_chao
	#         e reaplicar o impulso para cima (isso é o quique)
	if(global_position.y > y_chao):
		global_position.y = y_chao
		velocidade_y = -forca_quique
		
	sprite.rotation -= (velocidade / raio) * delta

func _on_body_entered(body: Node2D) -> void:
	# TODO 9: se body está no grupo "jogador", chamar body.morrer()
	if(body.is_in_group("jogador")):
		body.morrer()
	
