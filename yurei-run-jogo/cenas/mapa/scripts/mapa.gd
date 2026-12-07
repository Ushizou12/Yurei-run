extends TileMapLayer

const FONTE := 1               # id da fonte no TileSet (sources/1)
const LINHA_TOPO := 4          # linha onde fica a grama
const COLUNAS_A_FRENTE := 25   # quantas colunas manter prontas à frente
const COLUNAS_ATRAS := 20      # quantas manter atrás antes de apagar
const COLUNAS_INICIAIS := 40   # chão inicial, desenhado logo ao começar

var proxima_coluna := -2       # próxima coluna a desenhar
var coluna_limpa := -2         # próxima coluna a apagar
var avisou_sem_camera := false


func _ready() -> void:
	clear() # apaga o que foi pintado à mão no editor

	# chão inicial
	while proxima_coluna < COLUNAS_INICIAIS:
		_desenhar_coluna(proxima_coluna)
		proxima_coluna += 1


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		if not avisou_sem_camera:
			print("mapa.gd: nenhuma Camera2D ativa encontrada")
			avisou_sem_camera = true
		return
	_gerar(camera.get_screen_center_position())


func _gerar(centro: Vector2) -> void:
	# coluna do mapa no centro da tela
	var coluna_centro := local_to_map(to_local(centro)).x

	# desenha chão à frente
	while proxima_coluna <= coluna_centro + COLUNAS_A_FRENTE:
		print("mapa.gd: desenhando coluna ", proxima_coluna, " (centro da tela na coluna ", coluna_centro, ")")
		_desenhar_coluna(proxima_coluna)
		proxima_coluna += 1

	# apaga chão que ficou para trás
	while coluna_limpa < coluna_centro - COLUNAS_ATRAS:
		_apagar_coluna(coluna_limpa)
		coluna_limpa += 1


func _desenhar_coluna(x: int) -> void:
	set_cell(Vector2i(x, LINHA_TOPO), FONTE, Vector2i(1, 0))      # grama
	set_cell(Vector2i(x, LINHA_TOPO + 1), FONTE, Vector2i(1, 1))  # terra
	set_cell(Vector2i(x, LINHA_TOPO + 2), FONTE, Vector2i(1, 1))  # terra
	set_cell(Vector2i(x, LINHA_TOPO + 3), FONTE, Vector2i(1, 2))  # base


func _apagar_coluna(x: int) -> void:
	for i in range(4):
		erase_cell(Vector2i(x, LINHA_TOPO + i))
