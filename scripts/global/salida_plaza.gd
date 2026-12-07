
extends Area2D

var saliendo: bool = false


func _ready() -> void:
	body_entered.connect(_al_salir)


func _al_salir(body: Node2D) -> void:

	if saliendo:
		return

	if not body.is_in_group("jugador"):
		return

	saliendo = true

	GestorEscenas.regresar_plaza()
