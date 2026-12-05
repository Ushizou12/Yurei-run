extends Control

@onready var nickname_input: LineEdit = $MarginContainer/VBoxContainer/nickname
@onready var http_request: HTTPRequest = $HTTPRequest
@onready var status_label: Label = $MarginContainer/VBoxContainer/status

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

	var erro = http_request.request(
		"http://localhost:8080/api/jogadores",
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
	var nickname = resposta.get("nickname", "")

	print("ID do jogador: ", jogador_id)
	print("Nickname: ", nickname)
	
	Global.jogador_id = int(jogador_id)
	Global.nickname = nickname

	status_label.text = "Bem-vindo, " + nickname + "!"
	
	await get_tree().create_timer(0.8).timeout
	get_tree().change_scene_to_file("uid://dqc7rl10rtkr")
