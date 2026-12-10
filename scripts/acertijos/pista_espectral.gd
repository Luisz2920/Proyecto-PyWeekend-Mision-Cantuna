extends Area2D

@export var interfaz_pista: CanvasLayer

var jugador_cerca: bool = false


func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)


func _al_entrar(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = true


func _al_salir(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false


func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():
		get_viewport().set_input_as_handled()
		examinar_pista()


func examinar_pista() -> void:
	if is_instance_valid(interfaz_pista):
		interfaz_pista.abrir_pista()
	else:
		push_warning("Interfaz de pista no asignada")
