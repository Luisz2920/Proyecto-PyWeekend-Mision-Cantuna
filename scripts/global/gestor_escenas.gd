
extends Node

signal progreso_actualizado

var escena_plaza: String = "res://scenes/levels/plaza_san_francisco.tscn"

var posicion_regreso: Vector2 = Vector2.ZERO
var regresando_plaza: bool = false
var callejon_actual: int = 0
var cambiando_escena: bool = false

var mision_iniciada: bool = false
var mision_terminada: bool = false

var fragmentos_recogidos: int = 0
var fragmentos_necesarios: int = 4

var callejones_completados: Array[int] = []


func iniciar_mision() -> void:

	if mision_iniciada:
		return

	mision_iniciada = true
	progreso_actualizado.emit()


func entrar_callejon(numero: int, posicion: Vector2) -> void:

	if cambiando_escena:
		return

	if not mision_iniciada:
		return

	var ruta = "res://scenes/levels/callejones/callejon_%02d.tscn" % numero

	if not ResourceLoader.exists(ruta):
		push_warning("El callejón todavía no existe.")
		return

	posicion_regreso = posicion
	callejon_actual = numero
	regresando_plaza = false

	cambiando_escena = true

	call_deferred("_cambiar_escena", ruta)


func regresar_plaza() -> void:

	if cambiando_escena:
		return

	regresando_plaza = true
	cambiando_escena = true

	call_deferred("_cambiar_escena", escena_plaza)


func _cambiar_escena(ruta: String) -> void:

	var error = get_tree().change_scene_to_file(ruta)

	if error != OK:
		cambiando_escena = false
		push_error("No se pudo cargar la escena.")
		return

	await get_tree().scene_changed

	var escena = get_tree().current_scene
	var jugador = escena.get_node_or_null("Jugador")

	if jugador != null:

		if regresando_plaza:
			jugador.global_position = posicion_regreso

		else:
			var entrada = escena.get_node_or_null("PuntoEntrada")

			if entrada != null:
				jugador.global_position = entrada.global_position

		var camara = jugador.get_node_or_null("Camera2D")

		if camara != null:
			camara.reset_smoothing()

	if regresando_plaza:
		callejon_actual = 0

	regresando_plaza = false
	cambiando_escena = false


func recoger_fragmento() -> void:

	if not mision_iniciada or mision_terminada:
		return

	if callejon_actual < 1 or callejon_actual > 4:
		return

	if callejon_actual in callejones_completados:
		return

	callejones_completados.append(callejon_actual)

	fragmentos_recogidos += 1

	if fragmentos_recogidos >= fragmentos_necesarios:
		mision_terminada = true

	progreso_actualizado.emit()


func callejon_completado(numero: int) -> bool:

	return numero in callejones_completados
