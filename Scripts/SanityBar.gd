class_name Sanity_bar
extends Node

signal valor_cambiado(actual: float, maximo: float)
signal llego_a_cero
signal llego_al_maximo
signal estado_alucinacion_cambiado(activo: bool)

@export var valor_maximo: float = 100.0
@export var valor_inicial: float = 0.0 # Empieza en 0 para ir subiendo
@export var velocidad_subida: float = 5.0 # Puntos que sube por segundo
@export var barra_visual: TextureProgressBar
@export var duracion_animacion: float = 0.25

@export_group("Efectos de Alucinación")
@export var textura_alucinacion: TextureRect
@export_range(0.0, 0.99) var umbral_alucinacion: float = 0.70 # 70%
@export_range(0.0, 1.0) var opacidad_maxima: float = 0.65

var valor_actual: float
var _alucinacion_activa: bool = false
var _intensidad_base: float = 0.0
var _tiempo: float = 0.0

func _ready() -> void:
	valor_actual = clamp(valor_inicial, 0.0, valor_maximo)
	if barra_visual:
		barra_visual.max_value = valor_maximo
		barra_visual.value = valor_actual
	
	if textura_alucinacion:
		textura_alucinacion.visible = false
		textura_alucinacion.modulate.a = 0.0
	
	_actualizar_alucinaciones()

func _process(delta: float) -> void:

	# Genera un pulso/parpadeo sutil en el visor mientras hay alucinaciones
	if _alucinacion_activa and textura_alucinacion:
		_tiempo += delta * 4.0
		var pulso = sin(_tiempo) * 0.08 * _intensidad_base
		textura_alucinacion.modulate.a = clamp(_intensidad_base + pulso, 0.0, 1.0)

# Usa esta función para cambios bruscos (ej. un susto +15 o una medicina -20)
func modificar(cantidad: float) -> void:
	establecer(valor_actual + cantidad, true)

func establecer(nuevo_valor: float, animar: bool = true) -> void:
	valor_actual = clamp(nuevo_valor, 0.0, valor_maximo)
	valor_cambiado.emit(valor_actual, valor_maximo)
	
	if barra_visual:
		if animar:
			var tween = create_tween()
			tween.tween_property(barra_visual, "value", valor_actual, duracion_animacion).set_trans(Tween.TRANS_SINE)
		else:
			# Actualización directa para movimiento continuo por frame
			barra_visual.value = valor_actual
	
	_actualizar_alucinaciones()
	
	if valor_actual <= 0.0:
		llego_a_cero.emit()
	elif valor_actual >= valor_maximo:
		llego_al_maximo.emit()

func _actualizar_alucinaciones() -> void:
	if not textura_alucinacion or valor_maximo <= 0.0:
		return
	
	var porcentaje: float = valor_actual / valor_maximo
	
	if porcentaje >= umbral_alucinacion:
		# Calcula el progreso desde el 70% (0.0) hasta el 100% (1.0)
		var factor_gravedad: float = (porcentaje - umbral_alucinacion) / (1.0 - umbral_alucinacion)
		_intensidad_base = clamp(factor_gravedad, 0.0, 1.0) * opacidad_maxima
		
		if not _alucinacion_activa:
			_alucinacion_activa = true
			textura_alucinacion.visible = true
			estado_alucinacion_cambiado.emit(true)
	else:
		if _alucinacion_activa:
			_alucinacion_activa = false
			_intensidad_base = 0.0
			estado_alucinacion_cambiado.emit(false)
			
			# Desvanece suavemente la alucinación al bajar del 70%
			var tween = create_tween()
			tween.tween_property(textura_alucinacion, "modulate:a", 0.0, duracion_animacion)
			tween.tween_callback(func(): textura_alucinacion.visible = false);