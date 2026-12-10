
extends Node2D

@export var anomalia: Node2D
@export var secuencia_correcta: Array[int] = [1, 3, 2]

@onready var simbolos = [
	$Simbolo01,
	$Simbolo02,
	$Simbolo03
]

var secuencia_actual: Array[int] = []
var resuelto: bool = false


func _ready() -> void:

	for simbolo in simbolos:
		simbolo.simbolo_activado.connect(_al_activar_simbolo)

	if GestorEscenas.callejon_completado(1):
		resuelto = true

		for simbolo in simbolos:
			simbolo.activado = true
			simbolo.sprite.texture = simbolo.textura_activada


func _al_activar_simbolo(numero: int) -> void:

	if resuelto:
		return

	if not GestorEscenas.mision_iniciada:
		reiniciar_acertijo()
		return

	secuencia_actual.append(numero)

	var indice = secuencia_actual.size() - 1

	if secuencia_actual[indice] != secuencia_correcta[indice]:
		print("Secuencia incorrecta")
		reiniciar_acertijo()
		return

	print("Secuencia actual: ", secuencia_actual)

	if secuencia_actual.size() == secuencia_correcta.size():
		resolver_acertijo()


func reiniciar_acertijo() -> void:

	secuencia_actual.clear()

	for simbolo in simbolos:
		simbolo.reiniciar()


func resolver_acertijo() -> void:

	if not is_instance_valid(anomalia):
		push_warning("Anomalía no asignada")
		reiniciar_acertijo()
		return

	resuelto = true

	print("¡Acertijo espectral resuelto!")

	anomalia.resolver_anomalia()
