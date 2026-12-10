extends CanvasLayer

@onready var boton_cerrar: Button = $PanelPista/BotonCerrar
@onready var jugador = $"../Jugador"

var abierta: bool = false


func _ready() -> void:
	layer = 20
	hide()
	boton_cerrar.pressed.connect(cerrar_pista)


func abrir_pista() -> void:
	if abierta:
		return

	abierta = true
	show()

	jugador.bloquear_movimiento()


func cerrar_pista() -> void:
	if not abierta:
		return

	abierta = false
	hide()

	jugador.desbloquear_movimiento()


func _input(event: InputEvent) -> void:
	if not abierta:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():
		get_viewport().set_input_as_handled()
		cerrar_pista()
