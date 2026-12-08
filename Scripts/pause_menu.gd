extends CanvasLayer

@onready var label_escena: Label = $LabelAct

@onready var button_exit : Button = $VBoxContainer/Exit
@onready var button_reanudar : Button = $VBoxContainer/Continue	

func _ready() -> void:
	# Asegura que el menú empiece oculto y funcione estando pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	button_reanudar.pressed.connect(_on_boton_reanudar_pressed)
	button_exit.pressed.connect(_on_boton_exit_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"): # Tecla Escape por defecto
		alternar_pausa()

func _on_boton_exit_pressed() -> void:
	get_tree().quit()

func alternar_pausa() -> void:
	var nuevo_estado = not get_tree().paused
	get_tree().paused = nuevo_estado
	visible = nuevo_estado

	if nuevo_estado:
		actualizar_texto_escena()
	
	# Como tu juego es en primera persona 3D, libera o captura el ratón
	if nuevo_estado:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# Conecta la señal pressed() de tu botón "Reanudar" a esta función
func _on_boton_reanudar_pressed() -> void:
	alternar_pausa()	

func actualizar_texto_escena() -> void:
	var escena_actual = get_tree().current_scene
	if escena_actual and "texto_pausa" in escena_actual:
		label_escena.text = escena_actual.texto_pausa
	else:
		label_escena.text = ""