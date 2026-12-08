extends CharacterBody2D

@export var velocidad: float = 45.0

@onready var sprite = $AnimatedSprite2D
@onready var entrada = $"../Entrada"
@onready var fin_entrada = $"../FinEntrada"

var ultima_direccion = "arriba"
var entrando = true
var esperando_transicion = true

func _ready():
	global_position = entrada.global_position
	sprite.play("quieto-arriba")

	if Transicion.en_transicion:
		while Transicion.en_transicion:
			await get_tree().process_frame
	else:
		await Transicion.descubrir()

	esperando_transicion = false
	sprite.play("caminar arriba")

func _physics_process(delta):
	if esperando_transicion:
		velocity = Vector2.ZERO
		return
		
	if entrando:
		var distancia = global_position.distance_to(
			fin_entrada.global_position
		)

		if distancia <= 0.5:
			velocity = Vector2.ZERO
			entrando = false
			sprite.play("quieto-arriba")
		else:
			var sentido = global_position.direction_to(
				fin_entrada.global_position
			)

			velocity = sentido * minf(velocidad/2, distancia / delta)
			sprite.play("caminar arriba")
			move_and_slide()

		return

	# Movimiento controlado por el jugador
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
