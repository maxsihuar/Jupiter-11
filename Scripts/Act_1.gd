extends Node2D

@onready var Escena_psiquiatrico: Node2D = $Psiquiatria
@onready var Player: CharacterBody2D = $Psiquiatria/Prota
@onready var SistemaDialogos: DialogSystemAct1 = $Psiquiatria/DialogSystemPsi



@export var texto_pausa: String = "Acto 1:\nPsiquiatrico"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(4).timeout

	await SistemaDialogos.dialogo_Inicio();
	
