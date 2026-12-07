
extends CharacterBody2D

@export var velocidad_caminar: float = 150.0
@export var velocidad_correr: float = 280.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_interaccion: Area2D = $AreaInteraccion
@onready var sistema_dialogo = get_node_or_null("../SistemaDialogo")

var npc_cercano: Node2D = null
var movimiento_bloqueado: bool = false


func _ready() -> void:

	# Identificar al jugador para los accesos
	add_to_group("jugador")

	sprite.play("idle")

	area_interaccion.area_entered.connect(_al_entrar_area)
	area_interaccion.area_exited.connect(_al_salir_area)

	# Conectar el diálogo si existe en el escenario
	if sistema_dialogo != null:
		sistema_dialogo.dialogo_iniciado.connect(bloquear_movimiento)
		sistema_dialogo.dialogo_finalizado.connect(desbloquear_movimiento)


func _physics_process(_delta: float) -> void:

	# Bloquear movimiento durante el diálogo
	if movimiento_bloqueado:
		velocity = Vector2.ZERO
		sprite.play("idle")
		return

	var direccion = Vector2.ZERO

	# Controles de movimiento
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		direccion.y -= 1

	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		direccion.y += 1

	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direccion.x -= 1

	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direccion.x += 1

	# Normalizar movimiento diagonal
	direccion = direccion.normalized()

	# Detectar si está corriendo
	var corriendo = Input.is_physical_key_pressed(KEY_SHIFT)

	# Calcular velocidad
	if corriendo:
		velocity = direccion * velocidad_correr
	else:
		velocity = direccion * velocidad_caminar

	# Reproducir animaciones
	if direccion == Vector2.ZERO:
		sprite.play("idle")
	elif corriendo:
		sprite.play("run")
	else:
		sprite.play("walk")

	# Cambiar orientación horizontal
	if direccion.x < 0:
		sprite.flip_h = true
	elif direccion.x > 0:
		sprite.flip_h = false

	# Aplicar movimiento
	move_and_slide()


# Interactuar con un personaje cercano
func _unhandled_input(event: InputEvent) -> void:

	if movimiento_bloqueado:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		if is_instance_valid(npc_cercano):

			if npc_cercano.has_method("interactuar"):

				# Mirar hacia el personaje
				sprite.flip_h = npc_cercano.global_position.x < global_position.x

				get_viewport().set_input_as_handled()

				npc_cercano.interactuar(self)


# Detectar un personaje cercano
func _al_entrar_area(area: Area2D) -> void:

	if area.name == "AreaDialogo":
		npc_cercano = area.get_parent()
		print("Personaje cercano: ", npc_cercano.name)


# Detectar cuando nos alejamos
func _al_salir_area(area: Area2D) -> void:

	if area.get_parent() == npc_cercano:
		npc_cercano = null
		print("Personaje fuera de alcance")


# Bloquear movimiento
func bloquear_movimiento() -> void:

	movimiento_bloqueado = true
	velocity = Vector2.ZERO
	sprite.play("idle")


# Recuperar movimiento
func desbloquear_movimiento() -> void:

	movimiento_bloqueado = false
