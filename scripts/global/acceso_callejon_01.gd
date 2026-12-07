
extends Area2D

@export var numero_callejon: int = 1
@export var desplazamiento_regreso: Vector2 = Vector2(80, 0)

var entrando: bool = false


func _ready() -> void:
	body_entered.connect(_al_entrar)


func _al_entrar(body: Node2D) -> void:

	if entrando:
		return

	if not body.is_in_group("jugador"):
		return

	if not GestorEscenas.mision_iniciada:
		return

	var ruta = "res://scenes/levels/callejones/callejon_%02d.tscn" % numero_callejon

	if not ResourceLoader.exists(ruta):
		return

	entrando = true

	GestorEscenas.entrar_callejon(
		numero_callejon,
		global_position + desplazamiento_regreso
	)
