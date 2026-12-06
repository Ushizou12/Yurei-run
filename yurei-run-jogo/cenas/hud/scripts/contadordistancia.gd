extends Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_distancia_mudou(metros) -> void:
	text = str(metros) + " m"
	pass


func _on_ema_stamina_mudou(atual: Variant, maximo: Variant) -> void:
	pass # Replace with function body.


func _on_ema_distancia_mudou(metros: Variant) -> void:
	pass # Replace with function body.
