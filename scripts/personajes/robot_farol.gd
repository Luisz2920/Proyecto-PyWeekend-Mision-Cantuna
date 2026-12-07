
extends Node2D

@export var jugador: Node2D

# Seguimiento
@export var velocidad: float = 350.0
@export var velocidad_recuperacion: float = 650.0
@export var distancia: float = 45.0
@export var altura: float = 30.0
@export var distancia_recuperacion: float = 100.0
@export var aceleracion: float = 1000.0

# Flotacion
@export var amplitud_flotacion: float = 3.0
@export var velocidad_flotacion: float = 2.5

# Inclinacion e iluminacion
@export var inclinacion_maxima: float = 15.0
@export var suavidad_inclinacion: float = 6.0
@export var suavidad_luz: float = 4.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var luz: PointLight2D = $PointLight2D
@onready var sistema_dialogo = get_node_or_null("../SistemaDialogo")

var tiempo: float = 0.0
var iluminando: bool = false
var velocidad_actual: Vector2 = Vector2.ZERO
var en_movimiento: bool = false
var lado: float = -1.0

# Control cinematico
var modo_cinematico: bool = false
var orientacion_anterior: bool = false


func _ready() -> void:

	sprite.play("idle")
	luz.energy = 1.2

	if not is_instance_valid(jugador):
		jugador = get_node_or_null("../Jugador")


func _physics_process(delta: float) -> void:

	tiempo += delta

	# Flotacion suave
	var flotacion: float = sin(
		tiempo * velocidad_flotacion
	) * amplitud_flotacion

	sprite.position.y = flotacion
	luz.position.y = flotacion

	if not is_instance_valid(jugador):
		return

	# Comportamiento durante la cinematica
	if modo_cinematico:

		velocidad_actual = Vector2.ZERO
		en_movimiento = false

		sprite.rotation = lerp_angle(
			sprite.rotation,
			0.0,
			1.0 - exp(-suavidad_inclinacion * delta)
		)

		sprite.flip_h = jugador.global_position.x < global_position.x

		if sprite.animation != "idle":
			sprite.play("idle")

		actualizar_iluminacion(delta)

		return

	# Posicion que debe seguir el robot
	var objetivo: Vector2 = jugador.global_position + Vector2(
		distancia * lado,
		-altura
	)

	var separacion: float = global_position.distance_to(objetivo)
	var velocidad_objetivo: Vector2 = Vector2.ZERO

	# Aumentar velocidad si el jugador se aleja
	var rapidez_maxima: float = velocidad

	if separacion > distancia_recuperacion:
		rapidez_maxima = velocidad_recuperacion

	# Seguimiento suave
	if separacion > 3.0:

		var direccion: Vector2 = global_position.direction_to(objetivo)

		var rapidez: float = minf(
			rapidez_maxima,
			separacion * 6.0
		)

		velocidad_objetivo = direccion * rapidez

	velocidad_actual = velocidad_actual.move_toward(
		velocidad_objetivo,
		aceleracion * delta
	)

	# Movimiento sin bloqueo por paredes
	var desplazamiento: Vector2 = velocidad_actual * delta

	if desplazamiento.length() >= separacion:

		global_position = objetivo
		velocidad_actual = Vector2.ZERO

	else:

		global_position += desplazamiento

	# Inclinacion suave
	var inclinacion_objetivo: float = deg_to_rad(
		inclinacion_maxima
	) * clampf(
		velocidad_actual.x / maxf(velocidad, 1.0),
		-1.0,
		1.0
	)

	sprite.rotation = lerp_angle(
		sprite.rotation,
		inclinacion_objetivo,
		1.0 - exp(-suavidad_inclinacion * delta)
	)

	# Detectar movimiento
	if velocidad_actual.length() > 25.0:

		en_movimiento = true

	elif velocidad_actual.length() < 8.0:

		en_movimiento = false

	# Animaciones
	var animacion: String = "idle"

	if iluminando:

		animacion = "iluminar"

	elif en_movimiento:

		animacion = "movimiento"

	if sprite.animation != animacion:

		sprite.play(animacion)

	actualizar_iluminacion(delta)


# Iluminacion gradual
func actualizar_iluminacion(delta: float) -> void:

	var energia_objetivo: float = 1.2

	if iluminando:

		energia_objetivo = 2.5

	luz.energy = lerpf(
		luz.energy,
		energia_objetivo,
		1.0 - exp(-suavidad_luz * delta)
	)


# Activar modo cinematico
func activar_modo_cinematico() -> void:

	if modo_cinematico:
		return

	orientacion_anterior = sprite.flip_h

	modo_cinematico = true
	velocidad_actual = Vector2.ZERO
	en_movimiento = false

	sprite.play("idle")


# Recuperar comportamiento normal
func desactivar_modo_cinematico() -> void:

	if not modo_cinematico:
		return

	modo_cinematico = false
	sprite.flip_h = orientacion_anterior
	velocidad_actual = Vector2.ZERO


# Control del farol
func _input(event: InputEvent) -> void:

	if modo_cinematico:
		return

	if sistema_dialogo != null:
		if sistema_dialogo.dialogo_activo:
			return

	if event is InputEventKey:

		if event.pressed and not event.echo:

			if event.keycode == KEY_F:

				iluminando = not iluminando
