
extends Node2D

@export var sopa_de_letras: CanvasLayer

@onready var area: Area2D = $AreaInteraccion
@onready var indicador: Label = $Indicador

var jugador_cerca: bool = false
var resuelta: bool = false


func _ready() -> void:

	indicador.hide()

	area.body_entered.connect(_al_entrar)
	area.body_exited.connect(_al_salir)

	if GestorEscenas.callejon_completado(3):

		resuelta = true

	if is_instance_valid(sopa_de_letras):

		sopa_de_letras.acertijo_resuelto.connect(
			_al_resolver
		)


func _al_entrar(body: Node2D) -> void:

	if not body.is_in_group("jugador"):
		return

	jugador_cerca = true

	if resuelta:
		return

	indicador.show()


func _al_salir(body: Node2D) -> void:

	if not body.is_in_group("jugador"):
		return

	jugador_cerca = false

	indicador.hide()


func _process(_delta: float) -> void:

	if not is_instance_valid(sopa_de_letras):
		return

	indicador.visible = (
		jugador_cerca
		and not resuelta
		and not sopa_de_letras.abierto
		and not sopa_de_letras.resuelto
	)


func _unhandled_input(event: InputEvent) -> void:

	if not jugador_cerca or resuelta:
		return

	if not GestorEscenas.mision_iniciada:
		return

	if not is_instance_valid(sopa_de_letras):
		return

	if sopa_de_letras.abierto:
		return

	if sopa_de_letras.resuelto:
		return

	if event.is_action_pressed("interactuar"):

		var inventario = get_tree().current_scene.get_node_or_null(
			"SistemaInventario"
		)

		if is_instance_valid(inventario):

			if inventario.abierto:
				return

		sopa_de_letras.abrir_acertijo()

		indicador.hide()

		get_viewport().set_input_as_handled()


func _al_resolver() -> void:

	resuelta = true

	indicador.hide()
