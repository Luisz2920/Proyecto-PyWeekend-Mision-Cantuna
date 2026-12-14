extends Node

signal progreso_actualizado


# CONFIGURACIÓN DE ESCENAS

var escena_plaza: String = "res://scenes/levels/plaza_san_francisco.tscn"

var escena_batalla_final: String = "res://scenes/levels/batalla_final.tscn"

var posicion_regreso: Vector2 = Vector2.ZERO

var regresando_plaza: bool = false
var callejon_actual: int = 0
var cambiando_escena: bool = false

var batalla_final_iniciada: bool = false


# PROGRESO DE LA MISIÓN

var mision_iniciada: bool = false
var mision_terminada: bool = false

var fragmentos_recogidos: int = 0
var fragmentos_necesarios: int = 4

var callejones_completados: Array[int] = []


# ESTADO DEL SEGUNDO CALLEJÓN

var campana_instalada: bool = false
var guardian_distraido: bool = false


# OBJETOS DE CADA ACERTIJO

const OBJETOS_CALLEJONES = {
	2: [
		"campana",
		"cuerda",
		"campana_con_cuerda"
	]
}

const NUMEROS_ROMANOS = ["I", "II", "III", "IV"]


# SISTEMA DE NOTIFICACIONES

func mostrar_notificacion(
	texto: String,
	emisor: String = "Robot asistente"
) -> void:

	var escena = get_tree().current_scene

	if escena == null:
		return

	var notificaciones = escena.get_node_or_null(
		"SistemaNotificaciones"
	)

	if is_instance_valid(notificaciones):

		if notificaciones.has_method("mostrar_notificacion"):

			notificaciones.mostrar_notificacion(
				texto,
				emisor
			)


# INICIAR MISIÓN

func iniciar_mision() -> void:

	if mision_iniciada:
		return

	mision_iniciada = true

	progreso_actualizado.emit()


# OBTENER SIGUIENTE CALLEJÓN

func obtener_siguiente_callejon() -> int:

	for numero in range(1, 5):

		if not callejon_completado(numero):

			return numero

	return 0


# COMPROBAR SI UN CALLEJÓN ESTÁ DESBLOQUEADO

func callejon_desbloqueado(numero: int) -> bool:

	if not mision_iniciada:
		return false

	if numero < 1 or numero > 4:
		return false

	for anterior in range(1, numero):

		if not callejon_completado(anterior):

			return false

	return true


# ENTRAR A UN CALLEJÓN

func entrar_callejon(numero: int, posicion: Vector2) -> void:

	if cambiando_escena:
		return

	if numero < 1 or numero > 4:
		return

	if not mision_iniciada:

		mostrar_notificacion(
			"Primero debemos hablar con Cantuña."
		)

		return

	if not callejon_desbloqueado(numero):

		var siguiente: int = obtener_siguiente_callejon()

		if siguiente >= 1 and siguiente <= 4:

			var romano: String = NUMEROS_ROMANOS[
				siguiente - 1
			]

			mostrar_notificacion(
				"Primero debemos recuperar el fragmento del callejón " + romano + "."
			)

		print("Acceso bloqueado: completa el callejón anterior")

		return

	var ruta = "res://scenes/levels/callejones/callejon_%02d.tscn" % numero

	if not ResourceLoader.exists(ruta):

		mostrar_notificacion(
			"Esta zona todavía no está disponible."
		)

		push_warning("El callejón todavía no existe.")

		return

	posicion_regreso = posicion

	callejon_actual = numero

	regresando_plaza = false

	cambiando_escena = true

	call_deferred("_cambiar_escena", ruta)


# REGRESAR A LA PLAZA

func regresar_plaza() -> void:

	if cambiando_escena:
		return

	# Si tenemos los cuatro fragmentos,
	# comenzamos la batalla final.

	if mision_terminada and not batalla_final_iniciada:

		iniciar_batalla_final()

		return

	regresando_plaza = true

	cambiando_escena = true

	call_deferred("_cambiar_escena", escena_plaza)


# INICIAR BATALLA FINAL

func iniciar_batalla_final() -> void:

	if cambiando_escena:
		return

	if batalla_final_iniciada:
		return

	if not mision_terminada:
		return

	if fragmentos_recogidos < fragmentos_necesarios:
		return

	if not ResourceLoader.exists(escena_batalla_final):

		push_error("No se encontró la escena de batalla final.")

		mostrar_notificacion(
			"No se pudo iniciar la batalla final."
		)

		return

	batalla_final_iniciada = true

	regresando_plaza = false

	callejon_actual = 0

	cambiando_escena = true

	get_tree().paused = false

	call_deferred(
		"_cambiar_escena",
		escena_batalla_final
	)


# REINICIAR ACERTIJO ACTUAL

func reiniciar_acertijo_actual() -> void:

	if callejon_completado(callejon_actual):
		return

	var ids: Array = OBJETOS_CALLEJONES.get(
		callejon_actual, []
	)

	for id in ids:

		var cantidad: int = Inventario.obtener_cantidad(id)

		if cantidad > 0:

			Inventario.quitar_objeto(id, cantidad)

	if callejon_actual == 2:

		campana_instalada = false

		guardian_distraido = false

	print("Acertijo reiniciado: Callejón ", callejon_actual)


# REINTENTAR DESPUÉS DE UNA DERROTA

func reintentar_callejon() -> void:

	if cambiando_escena:
		return

	if callejon_actual < 1 or callejon_actual > 4:
		return

	var ruta = "res://scenes/levels/callejones/callejon_%02d.tscn" % callejon_actual

	if not ResourceLoader.exists(ruta):

		push_warning("No se encontró el callejón.")

		return

	cambiando_escena = true

	regresando_plaza = false

	reiniciar_acertijo_actual()

	get_tree().paused = false

	call_deferred("_cambiar_escena", ruta)


# REGRESAR A LA PLAZA POR DERROTA

func regresar_por_derrota() -> void:

	if cambiando_escena:
		return

	reiniciar_acertijo_actual()

	get_tree().paused = false

	regresar_plaza()


# CAMBIAR DE ESCENA

func _cambiar_escena(ruta: String) -> void:

	var error = get_tree().change_scene_to_file(ruta)

	if error != OK:

		cambiando_escena = false

		if ruta == escena_batalla_final:

			batalla_final_iniciada = false

		push_error("No se pudo cargar la escena.")

		return

	await get_tree().scene_changed

	var escena = get_tree().current_scene

	if escena == null:

		cambiando_escena = false

		return

	# En la batalla final conservamos
	# la posición original del jugador.

	if ruta == escena_batalla_final:

		regresando_plaza = false

		cambiando_escena = false

		return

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


# RECOGER FRAGMENTO DEL CINCEL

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


# COMPROBAR CALLEJONES COMPLETADOS

func callejon_completado(numero: int) -> bool:

	return numero in callejones_completados
