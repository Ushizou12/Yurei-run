extends Node2D

# Altura do chão no mundo (topo do tile de grama): 141 + 4 linhas * 64 px = 397
@export var y_chao := 397.0
# Se o PNG tiver espaço vazio embaixo dos pés, ponha aqui quantos pixels (na tela)
# o shinigami deve DESCER para encostar no chão. Se estiver afundado, use negativo.
@export var espaco_vazio_embaixo := -2.0
# Marque se o desenho do shinigami olha para a DIREITA (ele deve olhar para a esquerda)
@export var espelhar := false
# Quadros (contando a partir de 0) em que a foice machuca
@export var quadro_inicio_corte := 4
@export var quadro_fim_corte := 8

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var zona_deteccao: Area2D = $ZonaDeteccao
@onready var zona_corte: Area2D = $ZonaCorte

var ja_atacou := false


func _ready() -> void:
	# O gerador define o Y do wanyudo; o shinigami usa a própria altura de chão
	global_position.y = y_chao
	sprite.flip_h = espelhar
	zona_corte.monitoring = false   # a foice só machuca durante o golpe
	sprite.play("idle")
	_alinhar_pes()

	zona_deteccao.body_entered.connect(_on_deteccao_body_entered)
	zona_corte.body_entered.connect(_on_corte_body_entered)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)


func _alinhar_pes() -> void:
	# apoia a borda de baixo do desenho no ponto de origem (o chão)
	var textura := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if textura == null:
		return
	var altura := textura.get_height() * sprite.scale.y
	sprite.position.y = -altura / 2.0 + espaco_vazio_embaixo


func _on_deteccao_body_entered(body: Node2D) -> void:
	# ataca uma vez só, e só se quem chegou perto for a Ema
	if ja_atacou or not body.is_in_group("jogador"):
		return
	ja_atacou = true
	sprite.play("ataque")


func _on_frame_changed() -> void:
	_alinhar_pes()
	if sprite.animation != &"ataque":
		return
	# liga a zona de corte só nos quadros em que a foice está descendo
	var machuca := sprite.frame >= quadro_inicio_corte and sprite.frame <= quadro_fim_corte
	zona_corte.set_deferred("monitoring", machuca)


func _on_corte_body_entered(body: Node2D) -> void:
	if body.is_in_group("jogador"):
		body.morrer()


func _on_animation_finished() -> void:
	if sprite.animation == &"ataque":
		zona_corte.set_deferred("monitoring", false)
		sprite.play("idle")
