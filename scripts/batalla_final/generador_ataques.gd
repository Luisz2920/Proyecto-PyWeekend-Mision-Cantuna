extends Timer

signal jugador_golpeado

@export var escena_pilar: PackedScene
@export var jugador: Node2D
@export var contenedor_ataques: Node2D

var batalla_activa: bool = false


func _ready() -> void:
	timeout.connect(_generar_ataque)


func iniciar_ataques() -> void:
	batalla_activa = true
	start()


func detener_ataques() -> void:
	batalla_activa = false
	stop()

	for ataque in contenedor_ataques.get_children():
		ataque.queue_free()


func _generar_ataque() -> void:
	if not batalla_activa:
		return

	if escena_pilar == null or jugador == null:
		return

	if contenedor_ataques == null:
		return

	var pilar = escena_pilar.instantiate()

	contenedor_ataques.add_child(pilar)

	pilar.global_position = jugador.global_position

	pilar.jugador_golpeado.connect(_jugador_golpeado)


func _jugador_golpeado() -> void:
	jugador_golpeado.emit()
