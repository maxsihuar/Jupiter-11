class_name DialogSystem
extends Node


func dialogo_Inicio() -> void:
	var dialog1 = [
		{
			"nombre": "SISTEMA",
			"texto": "Conexión neural establecida. Monitoreando signos vitales..."
		},
		{
			"nombre": "SISTEMA",
			"texto": "Mantén la calma y revisa los controles de la consola."
		}

	]

	SistemaDialogos.iniciar_dialogo(dialog1);
	await SistemaDialogos.dialogo_terminado


func dialogo_Tutorial() -> void:
	var dialog1 = [
		{
			"nombre": "SISTEMA",
			"texto": "Signos vitales estables. Analizando estado mental..."
		},
		{
			"nombre": "SISTEMA",
			"texto": "Leve perdida de memoria detectada. Se recomienda revisar el manual de usuario."
		},
		{
			"nombre": "SISTEMA",
			"texto": "Recordatorio al triupulante.\n Puedes moverte con las teclas WASD y mirar alrededor con el ratón. Pulsa ESC para abrir el menú de pausa."
		},
		{
			"nombre": "SISTEMA",
			"texto": "El tripulante posee un problema de locura. \n La barra de sanidad en la esquina superior izquierda indica el nivel de locura. \n Mantén la calma y evita que llegue al 100%."
		}

	]

	SistemaDialogos.iniciar_dialogo(dialog1);
	await SistemaDialogos.dialogo_terminado