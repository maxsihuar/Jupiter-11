
extends CharacterBody2D

@export var velocidad: float = 45.0

@onready var sprite = $AnimatedSprite2D

var ultima_direccion = "abajo"

func _physics_process(_delta):
	var direccion = Input.get_vector(
		"mover_izquierda",
		"mover_derecha",
		"mover_arriba",
		"mover_abajo"
	)

	velocity = direccion * velocidad

	if direccion != Vector2.ZERO:
		if abs(direccion.x) > abs(direccion.y):
			if direccion.x > 0:
				ultima_direccion = "derecha"
			else:
				ultima_direccion = "izquierda"
		else:
			if direccion.y > 0:
				ultima_direccion = "abajo"
			else:
				ultima_direccion = "arriba"

		sprite.play("caminar " + ultima_direccion)
	else:
		sprite.play("quieto-" + ultima_direccion)

	move_and_slide()
