
extends CanvasLayer

signal reintentar_solicitado
signal regresar_solicitado

@onready var fondo: ColorRect = $FondoOscuro
@onready var panel: Panel = $PanelDerrota

@onready var boton_reintentar: Button = $PanelDerrota/BotonReintentar
@onready var boton_regresar: Button = $PanelDerrota/BotonRegresar

var activo: bool = false


func _ready() -> void:

	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS

	hide()

	boton_reintentar.pressed.connect(_reintentar)
	boton_regresar.pressed.connect(_regresar)

	reintentar_solicitado.connect(
		GestorEscenas.reintentar_callejon
	)

	regresar_solicitado.connect(
		GestorEscenas.regresar_por_derrota
	)


# MOSTRAR PANTALLA DE DERROTA

func mostrar_derrota() -> void:

	if activo:
		return

	activo = true

	boton_reintentar.disabled = true
	boton_regresar.disabled = true

	fondo.modulate.a = 0.0
	panel.modulate.a = 0.0

	show()

	get_tree().paused = true

	var animacion = create_tween()

	animacion.set_parallel(true)

	animacion.tween_property(
		fondo, "modulate:a", 1.0, 0.4
	)

	animacion.tween_property(
		panel, "modulate:a", 1.0, 0.5
	)

	await animacion.finished

	boton_reintentar.disabled = false
	boton_regresar.disabled = false


# REINTENTAR

func _reintentar() -> void:

	if not activo:
		return

	activo = false

	boton_reintentar.disabled = true
	boton_regresar.disabled = true

	reintentar_solicitado.emit()


# REGRESAR A LA PLAZA

func _regresar() -> void:

	if not activo:
		return

	activo = false

	boton_reintentar.disabled = true
	boton_regresar.disabled = true

	regresar_solicitado.emit()
