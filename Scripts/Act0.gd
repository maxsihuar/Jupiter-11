extends Node3D

@onready var gameplay: Node3D = $Gameplay
@onready var canva_act0: CanvasLayer = $CanvaAct0
@onready var blackCanva: ColorRect = $CanvaAct0/BlackCanva
@onready var act0Text: RichTextLabel = $CanvaAct0/TextCanva
@onready var video: VideoStreamPlayer = $CanvaAct0/VideoStreamPlayer
@onready var audio: AudioStreamPlayer = $CanvaAct0/AudioStreamPlayer

@onready var dialogos_act0: DialogSystem = $DialogSystem

# Arrastra aquí tu nodo Sanity_bar desde el Inspector
@export var sanity_bar: Sanity_bar


@export_group("Configuración Acto 0")
@export var tiempo_juego_segundos: float = 120.0 # 2 minutos
@export var velocidad_crisis_sanidad: float = 28.0 # Qué tan rápido sube al 100% en la crisis
@export var help: String = "[center][shake rate=45.0 level=30 connected=0]Help[/shake][/center]"
@export var text_rest: String = "[center][shake rate=45.0 level=30 connected=0]The kies are Chasing me[/shake][/center]"

enum FaseActo0 { INTRO_TEXTO, JUGANDO, CRISIS_SANIDAD, VIDEO_FINAL, TERMINADO }
var fase_actual: FaseActo0 = FaseActo0.INTRO_TEXTO

func _ready() -> void:
	gameplay.process_mode = Node.PROCESS_MODE_DISABLED

	canva_act0.visible = true
	blackCanva.visible = true
	blackCanva.modulate.a = 1.0
	act0Text.visible = true
	act0Text.modulate.a = 1.0
	act0Text.bbcode_enabled = true
	act0Text.text = ""
	act0Text.visible_ratio = 0.0
	video.visible = false
	
	video.finished.connect(_on_video_finished)
	
	if sanity_bar:
		sanity_bar.llego_al_maximo.connect(_on_sanidad_al_maximo)

	begin_act()

func _input(event: InputEvent) -> void:
	# Permite saltar solo la intro inicial de texto con Espacio (ui_accept)
	if fase_actual == FaseActo0.INTRO_TEXTO and event.is_action_pressed("ui_accept"):
		saltar_intro()

func saltar_intro() -> void:
	audio.stop()
	iniciar_fase_juego()

func begin_act() -> void:
	var retraso_inicial: float = 1.2

	audio.play()
	await get_tree().create_timer(retraso_inicial).timeout
	if fase_actual != FaseActo0.INTRO_TEXTO: return

	# --- FRASE 1: "Help" ---
	act0Text.text = help
	act0Text.visible_ratio = 0.0
	var tween1 = create_tween()
	tween1.tween_property(act0Text, "visible_ratio", 1.0, 0.35)
	await tween1.finished
	if fase_actual != FaseActo0.INTRO_TEXTO: return
	
	await get_tree().create_timer(0.35).timeout
	if fase_actual != FaseActo0.INTRO_TEXTO: return

	# --- FRASE 2: "The kies are Chasing me" ---
	act0Text.text = text_rest
	act0Text.visible_ratio = 0.0
	var tween2 = create_tween()
	tween2.tween_property(act0Text, "visible_ratio", 1.0, 0.75)
	
	await audio.finished
	if fase_actual != FaseActo0.INTRO_TEXTO: return

	# Desvanecimiento del texto y del telón negro
	await get_tree().create_timer(1.0).timeout
	if fase_actual != FaseActo0.INTRO_TEXTO: return
	
	var tween_fade = create_tween().set_parallel(true)
	tween_fade.tween_property(act0Text, "modulate:a", 0.0, 0.8)
	tween_fade.tween_property(blackCanva, "modulate:a", 0.0, 0.8)
	await tween_fade.finished
	if fase_actual != FaseActo0.INTRO_TEXTO: return

	iniciar_fase_juego()

func iniciar_fase_juego() -> void:
	if fase_actual != FaseActo0.INTRO_TEXTO:
		return
	fase_actual = FaseActo0.JUGANDO

	# Ocultamos el canvas del Acto 0 y activamos el juego
	blackCanva.visible = false
	act0Text.visible = false
	canva_act0.visible = false
	gameplay.process_mode = Node.PROCESS_MODE_INHERIT

	var camara := get_viewport().get_camera_3d()
	if camara:
		camara.make_current()

	dialogos_act0.dialogo_Inicio()
	dialogos_act0.dialogo_Tutorial()

	# Esperamos los 2 minutos (120 segundos) de juego
	await get_tree().create_timer(tiempo_juego_segundos, false).timeout
	iniciar_crisis_sanidad()

func iniciar_crisis_sanidad() -> void:
	if fase_actual != FaseActo0.JUGANDO:
		return
	fase_actual = FaseActo0.CRISIS_SANIDAD

	if sanity_bar:
		# Dispara la subida descontrolada hasta llegar al 100%
		sanity_bar.velocidad_subida = velocidad_crisis_sanidad
	else:
		# Respaldo por si olvidaste conectar el nodo en el Inspector
		_on_sanidad_al_maximo()

func _on_sanidad_al_maximo() -> void:
	# Solo dispara el video si ya pasamos los 2 minutos y estamos en crisis
	if fase_actual != FaseActo0.CRISIS_SANIDAD:
		return
	fase_actual = FaseActo0.VIDEO_FINAL

	# Pausamos el gameplay para que el jugador no muera ni se mueva durante el video
	gameplay.process_mode = Node.PROCESS_MODE_DISABLED

	# Preparamos el telón negro detrás del video para evitar parpadeos blancos
	canva_act0.visible = true
	blackCanva.visible = true
	blackCanva.modulate.a = 1.0
	act0Text.visible = false
	
	video.visible = true
	video.play()
	await get_tree().process_frame
	blackCanva.visible = false

func _on_video_finished() -> void:
	fase_actual = FaseActo0.TERMINADO
	video.visible = false
	canva_act0.visible = false
	
	# Aquí puedes cambiar al Acto 1 o reactivar el gameplay:
<<<<<<< Updated upstream

	await Transicion.cambiar_escena("res://Scenes/act_1.tscn")
=======
	# get_tree().change_scene_to_file("res://escenas/act_1.tscn")
	gameplay.process_mode = Node.PROCESS_MODE_INHERIT
>>>>>>> Stashed changes
