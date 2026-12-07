extends OmniLight3D

@export var velocidad_pulso: float = 3.5
@export var intensidad_maxima: float = 5.0

var tiempo: float = 0.0
var material_bulbo: StandardMaterial3D

func _ready() -> void:
	# Buscamos el nodo Bulbo hermano dentro de light_red
	var bulbo := get_parent().get_node_or_null("Bulbo") as MeshInstance3D
	if bulbo:
		var mat := bulbo.get_active_material(0)
		if mat is StandardMaterial3D:
			material_bulbo = mat.duplicate()
			bulbo.set_surface_override_material(0, material_bulbo)

func _process(delta: float) -> void:
	tiempo += delta * velocidad_pulso
	var factor: float = (sin(tiempo) + 1.0) * 0.5
	
	# 1. Luz que ilumina la habitación
	light_energy = lerp(0.2, intensidad_maxima, factor)
	
	# 2. Brillo propio exclusivo del bulbo interno
	if material_bulbo:
		material_bulbo.emission_energy_multiplier = lerp(0.1, 4.0, factor)
