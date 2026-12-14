
extends Area2D

@export var id_objeto: String = ""
@export var nombre_objeto: String = ""
@export_multiline var descripcion: String = ""

var jugador_cerca: bool = false
var recogido: bool = false


func _ready() -> void:

	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)

	if Inventario.tiene_objeto(id_objeto):
		queue_free()
		return

	# Persistencia de los objetos del segundo callejón

	if id_objeto in ["campana", "cuerda"]:

		if (
			GestorEscenas.campana_instalada
			or GestorEscenas.callejon_completado(2)
			or Inventario.tiene_objeto("campana_con_cuerda")
		):
			queue_free()
			return


func _al_entrar(body: Node2D) -> void:

	if body.is_in_group("jugador"):
		jugador_cerca = true


func _al_salir(body: Node2D) -> void:

	if body.is_in_group("jugador"):
		jugador_cerca = false


func _unhandled_input(event: InputEvent) -> void:

	if not jugador_cerca or recogido:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		get_viewport().set_input_as_handled()
		recoger()


func recoger() -> void:

	recogido = true

	Inventario.agregar_objeto(
		id_objeto,
		nombre_objeto,
		Inventario.Categoria.ACERTIJO,
		1,
		descripcion
	)

	queue_free()
