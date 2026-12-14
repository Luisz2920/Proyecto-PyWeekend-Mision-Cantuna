
extends CanvasLayer

@export var duracion_notificacion: float = 4.0
@export var duracion_animacion: float = 0.3
@export var desplazamiento: float = 25.0

@onready var panel: Panel = $PanelNotificacion
@onready var icono: TextureRect = $PanelNotificacion/IconoRobot
@onready var nombre: Label = $PanelNotificacion/NombreEmisor
@onready var mensaje: Label = $PanelNotificacion/Mensaje
@onready var temporizador: Timer = $Temporizador

var posicion_original: Vector2
var animacion: Tween
var activa: bool = false


func _ready() -> void:

	layer = 5

	posicion_original = panel.position

	panel.hide()

	panel.modulate.a = 0.0

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mensaje.mouse_filter = Control.MOUSE_FILTER_IGNORE

	temporizador.one_shot = true

	temporizador.timeout.connect(
		ocultar_notificacion
	)


# MOSTRAR NOTIFICACIÓN

func mostrar_notificacion(
	texto: String,
	emisor: String = "Robot asistente"
) -> void:

	temporizador.stop()

	if animacion != null and animacion.is_valid():

		animacion.kill()

	nombre.text = emisor

	mensaje.text = texto

	activa = true

	panel.position = posicion_original + Vector2(
		0, desplazamiento
	)

	panel.modulate.a = 0.0

	panel.show()

	# ANIMACIÓN DE ENTRADA

	animacion = create_tween()

	animacion.set_parallel(true)

	animacion.set_trans(Tween.TRANS_QUAD)

	animacion.set_ease(Tween.EASE_OUT)

	animacion.tween_property(
		panel,
		"position",
		posicion_original,
		duracion_animacion
	)

	animacion.tween_property(
		panel,
		"modulate:a",
		1.0,
		duracion_animacion
	)

	temporizador.start(duracion_notificacion)


# OCULTAR NOTIFICACIÓN

func ocultar_notificacion() -> void:

	if not activa:
		return

	activa = false

	temporizador.stop()

	if animacion != null and animacion.is_valid():

		animacion.kill()

	# ANIMACIÓN DE SALIDA

	animacion = create_tween()

	animacion.set_parallel(true)

	animacion.set_trans(Tween.TRANS_QUAD)

	animacion.set_ease(Tween.EASE_IN)

	animacion.tween_property(
		panel,
		"modulate:a",
		0.0,
		duracion_animacion
	)

	animacion.tween_property(
		panel,
		"position",
		posicion_original + Vector2(0, desplazamiento),
		duracion_animacion
	)

	await animacion.finished

	panel.hide()

	panel.position = posicion_original
