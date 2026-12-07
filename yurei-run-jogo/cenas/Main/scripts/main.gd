extends Node2D

@onready var ema = $ema
@onready var musica_partida: AudioStreamPlayer = $MusicaPartida

var http: HTTPRequest
var distancia_atual: int = 0
var partida_encerrada: bool = false


func _ready() -> void:
	# cria o HTTPRequest por código (não precisa mexer na cena)
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_registro_completo)

	ema.distancia_mudou.connect(_on_distancia_mudou)
	ema.morreu.connect(encerrar_partida)
	
	# Inicia a música da partida
	musica_partida.play()
	
func _on_distancia_mudou(metros: int) -> void:
	distancia_atual = metros


# TEMPORÁRIO: Esc encerra a partida, só para testar o envio.
# Remova quando os inimigos chamarem ema.morreu.emit()
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		encerrar_partida()


func encerrar_partida(_distancia: int = 0) -> void:
	if partida_encerrada:
		return # evita enviar a mesma partida duas vezes
	musica_partida.stop() # para a musica
	partida_encerrada = true
	ema.set_physics_process(false) # para a personagem
	$GeradorInimigos.ativo = false # para o gerador de inimigos

	var dados = {
		"jogadorId": Global.jogador_id,
		"distancia": distancia_atual
	}

	var erro = http.request(
		Global.url_api + "/api/partidas",
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		JSON.stringify(dados)
	)

	if erro != OK:
		print("Erro ao enviar partida: ", erro)
		voltar_para_titulo()


func _on_registro_completo(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		print("Falha na conexão ao registrar partida.")
		voltar_para_titulo()
		return

	# o backend responde 201 (Created) em caso de sucesso
	if response_code != 201:
		print("Erro ", response_code, ": ", body.get_string_from_utf8())
		voltar_para_titulo()
		return

	var r = JSON.parse_string(body.get_string_from_utf8())
	if typeof(r) != TYPE_DICTIONARY:
		voltar_para_titulo()
		return

	Global.moedas = int(r.get("moedasTotais", 0))
	Global.melhor_score = int(r.get("melhorScore", 0))

	print("Distância: ", int(r.get("distancia", 0)))
	print("Moedas ganhas: ", int(r.get("moedasGanhas", 0)))
	print("Moedas totais: ", Global.moedas)
	print("Novo recorde? ", r.get("novoRecorde", false))
	
	voltar_para_titulo()

func voltar_para_titulo():
	await get_tree().create_timer(0.8).timeout
	get_tree().change_scene_to_file("uid://burgjdfbdpd4c")
	
 
