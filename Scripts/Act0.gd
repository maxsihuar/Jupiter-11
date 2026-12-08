extends Node3D

@onready var gameplay: Node3D = $Gameplay
@onready var blackCanva: ColorRect = $CanvaAct0/BlackCanva
@onready var act0Text: RichTextLabel = $CanvaAct0/TextCanva
@onready var video: VideoStreamPlayer = $CanvaAct0/VideoStreamPlayer
@onready var audio: AudioStreamPlayer = $CanvaAct0/AudioStreamPlayer

@export var marge_audio: float = 1.4
@export_multiline var texto_pausa: String = "ACTO 0\nCabina de control"
@export var help: String = "[center][shake rate=45.0 level=30 connected=0]Help[/shake][/center]"
@export var text_rest: String = "[center][shake rate=45.0 level=30 connected=0]The kies are Chasing me[/shake][/center]"

var intro_terminada: bool = false

func _ready() -> void:
	gameplay.process_mode = Node.PROCESS_MODE_DISABLED

	blackCanva.visible = true
	blackCanva.modulate.a = 1.0
	act0Text.modulate.a = 1.0
	act0Text.bbcode_enabled = true # Asegura que interprete [center] y [shake]
	act0Text.text = ""
	act0Text.visible_ratio = 0.0
	
	video.finished.connect(_on_video_finished)

	begin_act()

func _input(event: InputEvent) -> void:
	# Si la intro no ha terminado y se presiona Espacio (ui_accept)
	if not intro_terminada and event.is_action_pressed("ui_accept"):
		saltar_intro()

func saltar_intro() -> void:
	audio.stop()
	video.stop()
	_on_video_finished()

func begin_act() -> void:
	var retraso_inicial: float = 1.2

	audio.play()
	await get_tree().create_timer(retraso_inicial).timeout
	if intro_terminada: return

	# --- FRASE 1: "Help" ---
	act0Text.text = help
	act0Text.visible_ratio = 0.0
	var tween1 = create_tween()
	tween1.tween_property(act0Text, "visible_ratio", 1.0, 0.35)
	await tween1.finished
	if intro_terminada: return
	
	# Breve pausa dramática antes de la segunda frase
	await get_tree().create_timer(0.35).timeout
	if intro_terminada: return

	# --- FRASE 2: "The kies are Chasing me" ---
	act0Text.text = text_rest
	act0Text.visible_ratio = 0.0
	var duracion_frase_2: float = 0.75
	var tween2 = create_tween()
	tween2.tween_property(act0Text, "visible_ratio", 1.0, duracion_frase_2)
	
	# Esperamos a que termine el audio
	await audio.finished
	if intro_terminada: return

	# Pausa final y desvanecimiento SOLO DEL TEXTO
	await get_tree().create_timer(1.0).timeout
	if intro_terminada: return
	var tween_fade = create_tween()
	tween_fade.tween_property(act0Text, "modulate:a", 0.0, 0.8)
	await tween_fade.finished
	if intro_terminada: return

	# Arrancamos el video primero (por debajo del telón negro)
	video.play()
	# Esperamos 1 frame para que el video ya tenga su primer fotograma dibujado
	await get_tree().process_frame
	if intro_terminada: return

	# Ahora quitamos el telón negro sin que se vea nada blanco detrás
	blackCanva.visible = false
	act0Text.visible = false

func _on_video_finished() -> void:
	if intro_terminada:
		return
	intro_terminada = true

	blackCanva.visible = false
	act0Text.visible = false
	video.visible = false
	$CanvaAct0.visible = false

	gameplay.process_mode = Node.PROCESS_MODE_INHERIT

	var camara := get_viewport().get_camera_3d()
	if camara:
		camara.make_current()
