
extends Area2D

@export_range(1, 4) var numero_callejon: int = 1
@export var desplazamiento_regreso: Vector2 = Vector2(80, 0)


func _ready() -> void:

	body_entered.connect(_al_entrar)


func _al_entrar(body: Node2D) -> void:

	if not body.is_in_group("jugador"):
		return

	if GestorEscenas.cambiando_escena:
		return

	GestorEscenas.entrar_callejon(
		numero_callejon,
		global_position + desplazamiento_regreso
	)
