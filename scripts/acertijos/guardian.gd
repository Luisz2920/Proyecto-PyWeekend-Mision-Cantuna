
extends CharacterBody2D

signal distraccion_completada
signal jugador_capturado

enum Estado {
	VIGILANDO,
	PATRULLANDO,
	DESCANSANDO,
	SOSPECHANDO,
	PERSIGUIENDO,
	REGRESANDO,
	DISTRAIDO,
	INVESTIGANDO,
	CAPTURADO
}

@export_group("Distracción")
@export var velocidad: float = 65.0
@export var punto_distraccion: Marker2D

@export_group("Patrulla")
@export var punto_patrulla_a: Marker2D
@export var punto_patrulla_b: Marker2D
@export var velocidad_patrulla: float = 35.0
@export var tiempo_descanso: float = 2.0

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
var destino_patrulla: Vector2

var contador_sospecha: float = 0.0
var contador_descanso: float = 0.0

var hacia_punto_b: bool = true


func _ready() -> void:

	posicion_inicial = global_position

	sprite.play("idle")
	indicador.hide()

	area_deteccion.body_entered.connect(_al_detectar)
	area_deteccion.body_exited.connect(_al_perder)

	call_deferred("_conectar_game_over")

	# RESTAURAR PROGRESO ANTERIOR

	if GestorEscenas.guardian_distraido or GestorEscenas.callejon_completado(2):

		if is_instance_valid(punto_distraccion):

			global_position = punto_distraccion.global_position

		estado = Estado.INVESTIGANDO

		area_deteccion.set_deferred("monitoring", false)

		return

	# INICIAR PATRULLA

	if is_instance_valid(punto_patrulla_a) and is_instance_valid(punto_patrulla_b):

		global_position = punto_patrulla_a.global_position

		destino_patrulla = punto_patrulla_b.global_position

		estado = Estado.PATRULLANDO


func _conectar_game_over() -> void:

	var escena = get_tree().current_scene

	if escena == null:
		return

	var game_over = escena.get_node_or_null("GameOver")

	if game_over != null:

		jugador_capturado.connect(game_over.mostrar_derrota)


func _physics_process(delta: float) -> void:

	# REVISAR CAMPO DE VISIÓN

	if estado in [
		Estado.VIGILANDO,
		Estado.PATRULLANDO,
		Estado.DESCANSANDO
	]:

		for body in area_deteccion.get_overlapping_bodies():

			if body.is_in_group("jugador"):

				_al_detectar(body)
				break

	match estado:

		Estado.VIGILANDO:

			velocity = Vector2.ZERO

		Estado.PATRULLANDO:

			patrullar()

		Estado.DESCANSANDO:

			descansar(delta)

		Estado.SOSPECHANDO:

			velocity = Vector2.ZERO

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


# SISTEMA DE PATRULLA

func patrullar() -> void:

	if global_position.distance_to(destino_patrulla) <= 5.0:

		velocity = Vector2.ZERO

		sprite.play("idle")

		contador_descanso = 0.0

		estado = Estado.DESCANSANDO

		return

	mover_hacia(destino_patrulla, velocidad_patrulla)


func descansar(delta: float) -> void:

	velocity = Vector2.ZERO

	contador_descanso += delta

	if contador_descanso < tiempo_descanso:
		return

	hacia_punto_b = not hacia_punto_b

	if hacia_punto_b:

		destino_patrulla = punto_patrulla_b.global_position

	else:

		destino_patrulla = punto_patrulla_a.global_position

	estado = Estado.PATRULLANDO


# DETECCIÓN DEL JUGADOR

func _al_detectar(body: Node2D) -> void:

	if not body.is_in_group("jugador"):
		return

	if not estado in [
		Estado.VIGILANDO,
		Estado.PATRULLANDO,
		Estado.DESCANSANDO
	]:
		return

	jugador = body

	contador_sospecha = 0.0

	estado = Estado.SOSPECHANDO

	velocity = Vector2.ZERO

	sprite.play("idle")

	indicador.text = "?"
	indicador.modulate = Color("#F4D35E")
	indicador.show()

	print("El guardián sospecha")


func _al_perder(body: Node2D) -> void:

	if body != jugador:
		return

	if estado == Estado.SOSPECHANDO:

		contador_sospecha = 0.0

		indicador.hide()

		jugador = null

		reanudar_patrulla()


func reanudar_patrulla() -> void:

	if is_instance_valid(punto_patrulla_a) and is_instance_valid(punto_patrulla_b):

		estado = Estado.PATRULLANDO

	else:

		estado = Estado.VIGILANDO

		sprite.play("idle")


# SISTEMA DE PERSECUCIÓN

func iniciar_persecucion() -> void:

	estado = Estado.PERSIGUIENDO

	indicador.text = "!"
	indicador.modulate = Color("#FF4848")
	indicador.show()

	print("¡El guardián te ha descubierto!")


func perseguir_jugador() -> void:

	if not is_instance_valid(jugador):

		estado = Estado.REGRESANDO

		indicador.hide()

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


# REGRESAR A LA PATRULLA

func regresar_puesto() -> void:

	var destino = posicion_inicial

	if is_instance_valid(punto_patrulla_a):

		destino = punto_patrulla_a.global_position

	if global_position.distance_to(destino) <= 8.0:

		velocity = Vector2.ZERO

		sprite.play("idle")

		indicador.hide()

		jugador = null

		contador_sospecha = 0.0

		if is_instance_valid(punto_patrulla_b):

			hacia_punto_b = true

			destino_patrulla = punto_patrulla_b.global_position

		reanudar_patrulla()

		return

	mover_hacia(destino, velocidad)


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

	area_deteccion.set_deferred("monitoring", false)

	print("El guardián escuchó la campana")


func ir_a_campana() -> void:

	var destino = punto_distraccion.global_position

	if global_position.distance_to(destino) <= 8.0:

		velocity = Vector2.ZERO

		estado = Estado.INVESTIGANDO

		sprite.play("idle")

		# GUARDAR ESTADO DEL GUARDIÁN

		GestorEscenas.guardian_distraido = true

		# MENSAJES DE DEPURACIÓN

		print("DEBUG: El guardián llegó a la campana")

		distraccion_completada.emit()

		print("DEBUG: Señal de distracción emitida")

		return

	mover_hacia(destino, velocidad)


# MOVIMIENTO GENERAL

func mover_hacia(destino: Vector2, rapidez: float) -> void:

	var direccion = global_position.direction_to(destino)

	velocity = direccion * rapidez

	if abs(direccion.x) > 0.01:

		sprite.flip_h = direccion.x < 0

	# ORIENTAR CAMPO DE VISIÓN

	if estado != Estado.DISTRAIDO:

		area_deteccion.global_rotation = (
			direccion.angle() - PI / 2.0
		)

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
