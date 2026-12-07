extends Node

# Cenas de inimigos que podem aparecer. Para novos inimigos, é só
# acrescentar a cena aqui, separada por vírgula.
var cenas_inimigos: Array[PackedScene] = [
	preload("res://cenas/inimigos/wanyudo/wanyudo.tscn"),
	preload("res://cenas/inimigos/shinigami/shinigami.tscn"),
]

# Altura (Y) em que o inimigo nasce: a mesma do wanyudo que estava no main
@export var y_chao := 361.0
# Quanto além da borda direita da tela o inimigo nasce
@export var margem_spawn := 150.0
# Quanto além da borda esquerda da tela o inimigo é apagado
@export var margem_descarte := 300.0
# Tempo (segundos) sem inimigos no começo da partida
@export var espera_inicial := 3.0

# Intervalo sorteado entre dois inimigos: x = mínimo, y = máximo (segundos)
const INTERVALO_INICIAL := Vector2(3.0, 5.0)  # começo da partida
const INTERVALO_FINAL := Vector2(1.5, 2.5)    # depois de SEGUNDOS_ATE_DIFICIL
const SEGUNDOS_ATE_DIFICIL := 90.0

var ativo := true          # main.gd pode desligar ao fim da partida
var tempo_de_jogo := 0.0
var contagem := 0.0        # tempo restante até o próximo inimigo


func _ready() -> void:
	contagem = espera_inicial


func _process(delta: float) -> void:
	if not ativo:
		return

	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return

	tempo_de_jogo += delta

	var centro := camera.get_screen_center_position()
	var meia_largura := get_viewport().get_visible_rect().size.x / 2.0

	contagem -= delta
	if contagem <= 0.0:
		_gerar_inimigo(centro.x + meia_largura + margem_spawn)
		contagem = _sortear_intervalo()

	_descartar_antigos(centro.x - meia_largura - margem_descarte)


func _gerar_inimigo(x: float) -> void:
	var cena: PackedScene = cenas_inimigos.pick_random()
	var inimigo := cena.instantiate() as Node2D
	# A posição precisa ser definida ANTES do add_child, porque o wanyudo
	# guarda a altura em que nasceu (y_chao) no _ready.
	inimigo.position = Vector2(x, y_chao)
	add_child(inimigo)


func _sortear_intervalo() -> float:
	# t vai de 0 (começo) até 1 (dificuldade máxima)
	var t := clampf(tempo_de_jogo / SEGUNDOS_ATE_DIFICIL, 0.0, 1.0)
	var minimo := lerpf(INTERVALO_INICIAL.x, INTERVALO_FINAL.x, t)
	var maximo := lerpf(INTERVALO_INICIAL.y, INTERVALO_FINAL.y, t)
	return randf_range(minimo, maximo)


func _descartar_antigos(limite_x: float) -> void:
	for filho in get_children():
		var inimigo := filho as Node2D
		if inimigo != null and inimigo.global_position.x < limite_x:
			inimigo.queue_free()
