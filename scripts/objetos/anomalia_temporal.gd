extends Node2D

@export_range(1, 4) var numero_callejon: int = 1

@export var fragmento: Area2D

@onready var energia = $EnergiaTemporal
@onready var luz = $LuzAnomalia
@onready var barrera = $BarreraTemporal/CollisionShape2D
@onready var area = $AreaInteraccion

var jugador_cerca: bool = false
var resuelta: bool = false


func _ready() -> void:

	area.body_entered.connect(_al_entrar)
	area.body_exited.connect(_al_salir)

	if GestorEscenas.callejon_completado(numero_callejon):
		queue_free()


func _al_entrar(body: Node2D) -> void:

	if body.is_in_group("jugador"):
		jugador_cerca = true
		print("Anomalía dentro del alcance")


func _al_salir(body: Node2D) -> void:

	if body.is_in_group("jugador"):
		jugador_cerca = false
		print("Anomalía fuera del alcance")


func _unhandled_input(event: InputEvent) -> void:

	if resuelta or not jugador_cerca:
		return

	if not GestorEscenas.mision_iniciada:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		get_viewport().set_input_as_handled()

		resolver_anomalia()


func resolver_anomalia() -> void:

	if not is_instance_valid(fragmento):
		push_warning("Fragmento no asignado")
		return

	resuelta = true

	barrera.set_deferred("disabled", true)

	energia.hide()
	luz.enabled = false

	fragmento.liberar_fragmento()

	print("Anomalía temporal resuelta")

	queue_free()
