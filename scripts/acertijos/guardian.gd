
extends CharacterBody2D

signal distraccion_completada
signal jugador_capturado

enum Estado {
	VIGILANDO,
	SOSPECHANDO,
	PERSIGUIENDO,
	REGRESANDO,
	DISTRAIDO,
	INVESTIGANDO,
	CAPTURADO
}

@export var velocidad: float = 65.0
@export var punto_distraccion: Marker2D

@export_group("Detección")
@export var tiempo_sospecha: float = 1.0
@export var velocidad_persecucion: float = 190.0
@export var distancia_captura: float = 25.0
@export var distancia_escape: float = 350.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_deteccion: Area2D = $AreaDeteccion
@onready var indicador: Label = $IndicadorAlerta

var estado: Estado = Estado.VIGILANDO
var jugador: Node2D = null
var posicion_inicial: Vector2
var contador_sospecha: float = 0.0


func _ready() -> void:
	posicion_inicial = global_position

	sprite.play("idle")
	indicador.hide()

	area_deteccion.body_entered.connect(_al_detectar)
	area_deteccion.body_exited.connect(_al_perder)
	var game_over = get_tree().current_scene.get_node_or_null("GameOver")

	if game_over != null:
		jugador_capturado.connect(game_over.mostrar_derrota)

func _physics_process(delta: float) -> void:

	match estado:

		Estado.VIGILANDO:
			velocity = Vector2.ZERO

		Estado.SOSPECHANDO:
			contador_sospecha += delta

			if contador_sospecha >= tiempo_sospecha:
				iniciar_persecucion()

		Estado.PERSIGUIENDO:
			perseguir_jugador()

		Estado.REGRESANDO:
			regresar_puesto()

		Estado.DISTRAIDO:
			ir_a_campana()

		Estado.INVESTIGANDO:
			velocity = Vector2.ZERO

		Estado.CAPTURADO:
			velocity = Vector2.ZERO


# DETECCIÓN DEL JUGADOR

func _al_detectar(body: Node2D) -> void:

	if not body.is_in_group("jugador"):
		return

	if estado != Estado.VIGILANDO:
		return

	jugador = body
	contador_sospecha = 0.0
	estado = Estado.SOSPECHANDO

	indicador.text = "?"
	indicador.modulate = Color("#F4D35E")
	indicador.show()

	print("El guardián sospecha")


func _al_perder(body: Node2D) -> void:

	if body != jugador:
		return

	if estado == Estado.SOSPECHANDO:
		estado = Estado.VIGILANDO
		contador_sospecha = 0.0
		indicador.hide()
		jugador = null


# PERSECUCIÓN

func iniciar_persecucion() -> void:

	estado = Estado.PERSIGUIENDO

	indicador.text = "!"
	indicador.modulate = Color("#FF4848")
	indicador.show()

	print("¡El guardián te ha descubierto!")


func perseguir_jugador() -> void:

	if not is_instance_valid(jugador):
		estado = Estado.REGRESANDO
		return

	var distancia = global_position.distance_to(
		jugador.global_position
	)

	if distancia <= distancia_captura:
		capturar_jugador()
		return

	if distancia >= distancia_escape:
		estado = Estado.REGRESANDO
		indicador.hide()
		return

	mover_hacia(
		jugador.global_position,
		velocidad_persecucion
	)


# REGRESAR AL PUESTO

func regresar_puesto() -> void:

	if global_position.distance_to(posicion_inicial) <= 8.0:

		velocity = Vector2.ZERO
		estado = Estado.VIGILANDO

		sprite.play("idle")
		indicador.hide()

		jugador = null
		contador_sospecha = 0.0

		for body in area_deteccion.get_overlapping_bodies():
			if body.is_in_group("jugador"):
				_al_detectar(body)
				break

		return

	mover_hacia(posicion_inicial, velocidad)


# DISTRACCIÓN CON LA CAMPANA

func distraer() -> void:

	if estado in [
		Estado.DISTRAIDO,
		Estado.INVESTIGANDO,
		Estado.CAPTURADO
	]:
		return

	if not is_instance_valid(punto_distraccion):
		return

	estado = Estado.DISTRAIDO

	indicador.hide()
	jugador = null

	print("El guardián escuchó la campana")


func ir_a_campana() -> void:

	var destino = punto_distraccion.global_position

	if global_position.distance_to(destino) <= 8.0:

		velocity = Vector2.ZERO
		estado = Estado.INVESTIGANDO

		sprite.play("idle")

		distraccion_completada.emit()
		return

	mover_hacia(destino, velocidad)


# MOVIMIENTO GENERAL

func mover_hacia(destino: Vector2, rapidez: float) -> void:

	var direccion = global_position.direction_to(destino)

	velocity = direccion * rapidez

	if abs(direccion.x) > 0.01:
		sprite.flip_h = direccion.x < 0

	sprite.play("walk")

	move_and_slide()


# CAPTURA DEL JUGADOR

func capturar_jugador() -> void:

	estado = Estado.CAPTURADO

	velocity = Vector2.ZERO
	sprite.play("idle")

	indicador.hide()

	if is_instance_valid(jugador):
		if jugador.has_method("bloquear_movimiento"):
			jugador.bloquear_movimiento()

	print("GAME OVER: El guardián te ha capturado")

	jugador_capturado.emit()
