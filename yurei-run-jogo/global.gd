extends Node

var jogador_id: int = 0
var nickname: String = ""
var moedas: int = 0
var melhor_score: int = 0

# Endereço usado ao rodar pelo editor
var url_api: String = "http://localhost:8080"


func _ready() -> void:
	# No navegador, usa o mesmo endereço de onde o jogo foi carregado
	if OS.has_feature("web"):
		url_api = JavaScriptBridge.eval("window.location.origin")
		print("ENDEREÇO DA API: ", url_api)
	#if OS.has_feature("web"):
		#url_api = "https://ENDERECO-DO-SEU-BACKEND"
