extends Node3D

@onready var gameplay: Node3D = $Gameplay
@onready var blackCanva: ColorRect = $CanvaAct0/BlackCanva
@onready var act0Text: RichTextLabel = $CanvaAct0/TextCanva
@onready var video: VideoStreamPlayer = $CanvaAct0/VideoStreamPlayer
@onready var audio: AudioStreamPlayer = $CanvaAct0/AudioStreamPlayer

@export var marge_audio: float = 1.4

@export var help: String = "[center][shake rate=45.0 level=30 connected=0]Help[/shake][/center]"
@export var text_rest: String = "[center][shake rate=45.0 level=30 connected=0]The kies are Chasing me[/shake][/center]"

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

func begin_act() -> void:
	var retraso_inicial: float = 1.2

	audio.play()
	await get_tree().create_timer(retraso_inicial).timeout

	# --- FRASE 1: "Help" ---
	act0Text.text = help
	act0Text.visible_ratio = 0.0
	var tween1 = create_tween()
	tween1.tween_property(act0Text, "visible_ratio", 1.0, 0.35)
	await tween1.finished
	
	# Breve pausa dramática antes de la segunda frase
	await get_tree().create_timer(0.35).timeout

	# --- FRASE 2: "The kies are Chasing me" ---
	act0Text.text = text_rest
	act0Text.visible_ratio = 0.0
	var duracion_frase_2: float = 0.75
	var tween2 = create_tween()
	tween2.tween_property(act0Text, "visible_ratio", 1.0, duracion_frase_2)
	
	# Esperamos a que termine el audio
	await audio.finished

	# Pausa final y desvanecimiento
# Pausa final y desvanecimiento SOLO DEL TEXTO
	await get_tree().create_timer(1.0).timeout
	var tween_fade = create_tween()
	tween_fade.tween_property(act0Text, "modulate:a", 0.0, 0.8)
	await tween_fade.finished

	# Arrancamos el video primero (por debajo del telón negro)
	video.play()
	# Esperamos 1 frame para que el video ya tenga su primer fotograma dibujado
	await get_tree().process_frame

	# Ahora quitamos el telón negro sin que se vea nada blanco detrás
	blackCanva.visible = false
	act0Text.visible = false

func _on_video_finished() -> void:
	gameplay.process_mode = Node.PROCESS_MODE_INHERIT
