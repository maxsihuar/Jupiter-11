extends Node3D

@onready var gameplay: Node3D = $Gameplay
@onready var canva_act0: CanvasLayer = $CanvaAct0
@onready var blackCanva: ColorRect = $CanvaAct0/BlackCanva
@onready var act0Text: RichTextLabel = $CanvaAct0/TextCanva
@onready var video: VideoStreamPlayer = $CanvaAct0/VideoStreamPlayer
@onready var audio: AudioStreamPlayer = $CanvaAct0/AudioStreamPlayer
@onready var dialogos_act0: DialogSystem = $DialogSystem

@export var sanity_bar: Sanity_bar

@export_group("Configuración Acto 0")
@export var tiempo_juego_segundos: float = 120.0 # 2 minutos
@export var velocidad_normal_sanidad: float = 0.0 # Subida durante los 2 min (0 = quieta)
@export var velocidad_crisis_sanidad: float = 28.0 # Subida descontrolada al final
@export var help: String = "[center][shake rate=45.0 level=30 connected=0]Help[/shake][/center]"
@export var text_rest: String = "[center][shake rate=45.0 level=30 connected=0]The kies are Chasing me[/shake][/center]"

@export var texto_pausa: String = "Acto 0:\nIntro"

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
		sanity_bar.velocidad_subida = velocidad_normal_sanidad
		sanity_bar.llego_al_maximo.connect(_on_sanidad_al_maximo)

	begin_act()

func _input(event: InputEvent) -> void:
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

	blackCanva.visible = false
	act0Text.visible = false
	canva_act0.visible = false
	gameplay.process_mode = Node.PROCESS_MODE_INHERIT

	var camara := get_viewport().get_camera_3d()
	if camara:
		camara.make_current()

	# Encadena los diálogos sin pisarse (si tus funciones en DialogSystem tienen 'await SistemaDialogos.dialogo_terminado')
	await dialogos_act0.dialogo_Inicio()
	await dialogos_act0.dialogo_Tutorial()

	# Esperamos los 2 minutos (120 segundos) de juego
	await get_tree().create_timer(tiempo_juego_segundos, false).timeout
	iniciar_crisis_sanidad()

func iniciar_crisis_sanidad() -> void:
	if fase_actual != FaseActo0.JUGANDO:
		return
	fase_actual = FaseActo0.CRISIS_SANIDAD

	if sanity_bar:
		if sanity_bar.valor_actual >= sanity_bar.valor_maximo:
			sanity_bar.establecer(sanity_bar.valor_maximo * 0.65, false)
		sanity_bar.velocidad_subida = velocidad_crisis_sanidad
	else:
		_on_sanidad_al_maximo()

func _on_sanidad_al_maximo() -> void:
	if fase_actual != FaseActo0.CRISIS_SANIDAD:
		return
	fase_actual = FaseActo0.VIDEO_FINAL

	gameplay.process_mode = Node.PROCESS_MODE_DISABLED

	canva_act0.visible = true
	blackCanva.visible = true
	blackCanva.modulate.a = 1.0
	act0Text.visible = false
	
	video.visible = true
	video.play()
	await get_tree().process_frame
	blackCanva.visible = true

func _on_video_finished() -> void:
	if fase_actual == FaseActo0.TERMINADO:
		return
	fase_actual = FaseActo0.TERMINADO
	video.visible = false
	canva_act0.visible = true
	
	await Transicion.cambiar_escena("res://Scenes/act_1.tscn")
