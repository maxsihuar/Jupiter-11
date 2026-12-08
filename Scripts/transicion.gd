extends CanvasLayer

@export var duracion: float = 1.5

@onready var rect = $ColorRect
@onready var material_shader = rect.material

var en_transicion = false

func _ready():
	cambiar_progreso(0.0)
	rect.hide()

func cambiar_progreso(valor: float):
	material_shader.set_shader_parameter("progreso", valor)

func cubrir():
	rect.show()
	cambiar_progreso(0.0)

	var tween = create_tween()
	tween.tween_method(cambiar_progreso, 0.0, 1.0, duracion)
	await tween.finished

func descubrir():
	rect.show()
	cambiar_progreso(1.0)

	var tween = create_tween()
	tween.tween_method(cambiar_progreso, 1.0, 0.0, duracion)
	await tween.finished

	cambiar_progreso(0.0)
	rect.hide()

func cambiar_escena(ruta: String):
	if en_transicion:
		return

	en_transicion = true

	await cubrir()

	var error = get_tree().change_scene_to_file(ruta)

	if error == OK:
		await get_tree().scene_changed

	await descubrir()

	en_transicion = false
