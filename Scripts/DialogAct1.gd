class_name DialogSystemAct1
extends Node


func dialogo_Inicio() -> void:
	var dialog1 = [
		{
			"nombre": "Psicologo",
			"texto": "Hey que taL Case, como te sientes"
		},
		{
			"nombre": "Psicologo",
			"texto": "Emocionado por la mision a Jupiter?"
		},
		{
			"nombre": "Case Baker",
			"texto": "Si, estoy muy emocionado por la mision"
		}

	]

	SistemaDialogos.iniciar_dialogo(dialog1);
	await SistemaDialogos.dialogo_terminado

