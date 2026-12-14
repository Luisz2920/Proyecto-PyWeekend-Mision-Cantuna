
extends Node2D

@export_range(1, 4) var numero_callejon: int = 1
@export var fragmento: Area2D

@onready var energia = $EnergiaTemporal
@onready var luz = $LuzAnomalia
@onready var barrera = $BarreraTemporal/CollisionShape2D

var resuelta: bool = false


func _ready() -> void:

	if GestorEscenas.callejon_completado(numero_callejon):

		queue_free()
		return

	# Restaurar el segundo acertijo

	if numero_callejon == 2:

		if GestorEscenas.guardian_distraido:

			call_deferred("resolver_anomalia")


func resolver_anomalia() -> void:

	if resuelta:
		return

	if not GestorEscenas.mision_iniciada:
		return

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
