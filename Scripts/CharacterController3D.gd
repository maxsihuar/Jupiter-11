extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var sensibilidad_mouse: float = 0.003
@export var radio_maximo_camara: float = 0.32
@export var adelanto_salto: float = 0.14

## Límite en grados al mirar hacia arriba (cielo)
@export_range(0.0, 89.0) var limite_mirar_arriba: float = 75.0
## Límite en grados al mirar hacia abajo (suelo/pecho) para no atravesar el cuello
@export_range(0.0, 89.0) var limite_mirar_abajo: float = 50.0

const ANIM_WALK := "Walk"
const ANIM_JUMP := "Jump"
const ANIM_IDLE := "Idle"

@onready var pivote_camara: Node3D = $CameraPivot
@onready var camara: Camera3D = $CameraPivot/Camera3D
@onready var anim_player: AnimationPlayer = $Astronaut/AnimationPlayer
@onready var anclaje_cabeza: BoneAttachment3D = $Astronaut/Armature/Skeleton3D/BoneAttachment3D

var distancia_inicial: Vector3
var rotacion_vertical: float = 0.0

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camara.near = 0.05
	
	# Oculta la malla Head (Capa 2) en la cámara principal sin afectar las sombras ni CameraDebug
	camara.set_cull_mask_value(1, true)
	camara.set_cull_mask_value(2, false)
	
	limpiar_desplazamiento_animaciones()

	await get_tree().process_frame
	distancia_inicial = pivote_camara.position - to_local(anclaje_cabeza.global_position)

func limpiar_desplazamiento_animaciones() -> void:
	for anim_nombre in anim_player.get_animation_list():
		var anim := anim_player.get_animation(anim_nombre)
		for i in range(anim.get_track_count() - 1, -1, -1):
			var tipo := anim.track_get_type(i)
			if tipo == Animation.TYPE_SCALE_3D:
				anim.remove_track(i)
			elif tipo == Animation.TYPE_POSITION_3D and not String(anim.track_get_path(i)).ends_with("Hips"):
				anim.remove_track(i)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		# Giro horizontal limpio en el cuerpo del personaje
		rotate_y(-event.relative.x * sensibilidad_mouse)
		
		# Giro vertical acumulado y estrictamente acotado, respetando la rotación Y original del pivote
		rotacion_vertical += event.relative.y * sensibilidad_mouse
		rotacion_vertical = clampf(
			rotacion_vertical,
			-deg_to_rad(limite_mirar_arriba),
			deg_to_rad(limite_mirar_abajo)
		)
		pivote_camara.rotation.x = -rotacion_vertical
		pivote_camara.rotation.z = 0.0

func _physics_process(delta: float) -> void:
	var en_suelo := is_on_floor()

	if not en_suelo:
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(-input_dir.x, 0.0, -input_dir.y)).normalized()
	
	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	actualizar_animacion(en_suelo, direction != Vector3.ZERO)
	move_and_slide()

func actualizar_animacion(en_suelo: bool, moviendose: bool) -> void:
	var anim_objetivo := ANIM_JUMP if not en_suelo else (ANIM_WALK if moviendose else ANIM_IDLE)
	if anim_player.current_animation != anim_objetivo:
		anim_player.play(anim_objetivo, 0.15)

func _process(delta: float) -> void:
	var pos_objetivo := to_local(anclaje_cabeza.global_position) + distancia_inicial
	
	if not is_on_floor():
		pos_objetivo.z += adelanto_salto
	
	# Permite un margen ligeramente mayor en el aire para que el clamp no frene la cámara antes que el cuello
	var limite_actual := radio_maximo_camara + (adelanto_salto if not is_on_floor() else 0.0)
	var desplazamiento_xz := Vector2(pos_objetivo.x, pos_objetivo.z)
	if desplazamiento_xz.length() > limite_actual:
		desplazamiento_xz = desplazamiento_xz.normalized() * limite_actual
		pos_objetivo.x = desplazamiento_xz.x
		pos_objetivo.z = desplazamiento_xz.y
		
	# Suavizado rápido para evitar un tirón brusco al despegar o aterrizar
	pivote_camara.position = pivote_camara.position.lerp(pos_objetivo, 20.0 * delta)
