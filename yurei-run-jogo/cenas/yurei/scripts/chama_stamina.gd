extends Sprite2D

func _on_stamina_mudou(atual, maximo):
	var vazio = 1.0 - (atual / maximo)
	frame = roundi(vazio * (hframes - 1))
