extends Control

const FONTE = preload("uid://dlqrlt2gq4ad5")   # upheavtt.ttf, a mesma fonte da tela
const TAMANHO_FONTE := 22

@onready var nickname_input: LineEdit = $MarginContainer/VBoxContainer/nickname
@onready var http_request: HTTPRequest = $HTTPRequest
@onready var status_label: Label = $MarginContainer/VBoxContainer/status

@onready var botao_ranking: Button = $MarginContainer/VBoxContainer/ranking
@onready var painel_ranking: PanelContainer = $PainelRanking
@onready var lista_ranking: GridContainer = $PainelRanking/MarginContainer/VBoxContainer/ListaRanking
@onready var status_ranking: Label = $PainelRanking/MarginContainer/VBoxContainer/StatusRanking
@onready var botao_voltar: Button = $PainelRanking/MarginContainer/VBoxContainer/voltar

var http_ranking: HTTPRequest


func _ready() -> void:
	# HTTPRequest só do ranking, criado por código (o da cena é o do login)
	http_ranking = HTTPRequest.new()
	add_child(http_ranking)
	http_ranking.request_completed.connect(_on_ranking_completed)

	botao_ranking.pressed.connect(_on_ranking_pressed)
	botao_voltar.pressed.connect(_on_voltar_pressed)


# ---------------- LOGIN ----------------

func _on_entrar_pressed() -> void:
	var nickname = nickname_input.text.strip_edges()

	if nickname.is_empty():
		status_label.text = "Digite um nickname!"
		return

	var dados = {
		"nickname": nickname
	}

	var json = JSON.stringify(dados)
	var headers = ["Content-Type: application/json"]

	print("URL DA REQUISIÇÃO: ", Global.url_api + "/api/jogadores")

	var erro = http_request.request(
		Global.url_api + "/api/jogadores",
		headers,
		HTTPClient.METHOD_POST,
		json
	)

	if erro != OK:
		status_label.text = "Erro ao enviar requisição!"
		print("Erro HTTPRequest: ", erro)


func _on_http_request_completed(
	result: int,
	response_code: int,
	headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	print("Resultado: ", result)
	print("Código HTTP: ", response_code)
	print("Resposta completa: ", body.get_string_from_utf8())

	if result != HTTPRequest.RESULT_SUCCESS:
		status_label.text = "Falha na conexão!"
		return

	if response_code != 200:
		status_label.text = "Erro na resposta do servidor."
		print(body.get_string_from_utf8())
		return

	var resposta = JSON.parse_string(body.get_string_from_utf8())

	if typeof(resposta) != TYPE_DICTIONARY:
		status_label.text = "Resposta inválida!"
		return

	var jogador_id = resposta.get("id", 0)
	print("ID recebido pelo jogo: ", jogador_id)
	var nickname = resposta.get("nickname", "")

	print("ID do jogador: ", jogador_id)
	print("Nickname: ", nickname)

	Global.jogador_id = int(jogador_id)
	Global.nickname = nickname

	status_label.text = "Bem-vindo, " + nickname + "!"

	status_label.text = "Bem-vindo, " + nickname + "!"

	await get_tree().create_timer(0.8).timeout

	print("Tentando abrir a cena principal...")

	var erro_cena = get_tree().change_scene_to_file(
    	"res://cenas/main/main.tscn"
	)

	print("Resultado da mudança de cena: ", erro_cena)


# ---------------- RANKING ----------------

func _on_ranking_pressed() -> void:
	painel_ranking.show()
	_limpar_lista()
	status_ranking.text = "Carregando..."
	botao_ranking.disabled = true   # evita pedir duas vezes ao mesmo tempo

	var erro := http_ranking.request(Global.url_api + "/api/rankings")
	if erro != OK:
		status_ranking.text = "Erro ao pedir o ranking!"
		botao_ranking.disabled = false


func _on_voltar_pressed() -> void:
	painel_ranking.hide()


func _on_ranking_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	botao_ranking.disabled = false

	if result != HTTPRequest.RESULT_SUCCESS:
		status_ranking.text = "Falha na conexão!"
		return

	if response_code != 200:
		status_ranking.text = "Erro na resposta do servidor."
		return

	var itens = JSON.parse_string(body.get_string_from_utf8())
	if typeof(itens) != TYPE_ARRAY:
		status_ranking.text = "Resposta inválida!"
		return

	if itens.is_empty():
		status_ranking.text = "Ninguém jogou ainda."
		return

	status_ranking.text = ""
	_limpar_lista()

	var posicao := 1
	for item in itens:
		var nome := str(item.get("nickname", "?")).left(14)
		var pontos := int(item.get("melhorScore", 0))
		_novo_label(str(posicao) + ".")
		_novo_label(nome)
		_novo_label(str(pontos) + " m", true)
		posicao += 1


func _novo_label(texto: String, direita := false) -> void:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_override("font", FONTE)
	rotulo.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	if direita:
		rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lista_ranking.add_child(rotulo)


func _limpar_lista() -> void:
	for filho in lista_ranking.get_children():
		lista_ranking.remove_child(filho)
		filho.queue_free()
