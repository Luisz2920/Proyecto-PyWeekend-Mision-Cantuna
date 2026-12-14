extends Node2D

signal combate_completado

@export var vida_maxima: int = 3
@export var velocidad_proyectil: float = 650.0
@export var intervalo_disparo: float = 0.35
@export var tiempo_invulnerabilidad: float = 1.5
@export var numero_callejon: int = 4

@export var anomalia: Node2D
@export var contenedor_enemigos: Node2D

var jugador: Node2D
var robot: Node2D
var game_over: CanvasLayer

var vida: int = 3
var enemigos_restantes: int = 0

var combate_activo: bool = false
var invulnerable: bool = false
var puede_disparar: bool = true

var proyectiles: Array[Dictionary] = []

var interfaz: CanvasLayer
var corazones: Label
var contador_enemigos: Label
var instrucciones: Label

const DORADO = Color("#E5C37B")
const ROJO = Color("#FF6262")
const ENERGIA = Color("#58E7EE")


func _ready() -> void:

	add_to_group("sistema_combate")

	vida = vida_maxima

	call_deferred("iniciar_combate")


# INICIAR COMBATE

func iniciar_combate() -> void:

	var escena = get_tree().current_scene

	jugador = escena.get_node_or_null("Jugador")
	robot = escena.get_node_or_null("RobotFarol")
	game_over = escena.get_node_or_null("GameOver")

	if not is_instance_valid(jugador):
		return

	if not is_instance_valid(robot):
		return

	if not is_instance_valid(contenedor_enemigos):

		push_warning("Contenedor de enemigos no asignado.")

		return

	if GestorEscenas.callejon_completado(numero_callejon):

		contenedor_enemigos.queue_free()

		return

	if not GestorEscenas.mision_iniciada:
		return

	for enemigo in contenedor_enemigos.get_children():

		if enemigo.has_signal("derrotado"):

			enemigos_restantes += 1

			enemigo.derrotado.connect(
				_al_derrotar_enemigo
			)

	crear_interfaz()

	combate_activo = enemigos_restantes > 0

	actualizar_interfaz()


# DETECTAR DISPARO

func _unhandled_input(event: InputEvent) -> void:

	if not combate_activo:
		return

	if not puede_disparar:
		return

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT:

			if event.pressed:

				var inventario = get_tree().current_scene.get_node_or_null(
					"SistemaInventario"
				)

				if is_instance_valid(inventario):

					if inventario.abierto:
						return

				disparar()

				get_viewport().set_input_as_handled()


# CREAR PROYECTIL

func disparar() -> void:

	if not combate_activo:
		return

	if not is_instance_valid(robot):
		return

	puede_disparar = false

	var origen: Vector2 = robot.global_position

	var direccion: Vector2 = origen.direction_to(
		get_global_mouse_position()
	)

	if direccion == Vector2.ZERO:

		direccion = Vector2.RIGHT

	var proyectil = Node2D.new()

	add_child(proyectil)

	proyectil.global_position = origen

	proyectil.z_index = 15

	# RESPLANDOR EXTERIOR

	var resplandor = Polygon2D.new()

	resplandor.polygon = crear_circulo(13.0)

	resplandor.color = Color(
		0.34, 0.91, 0.93, 0.25
	)

	proyectil.add_child(resplandor)

	# CUERPO DE ENERGÍA

	var energia = Polygon2D.new()

	energia.polygon = crear_circulo(7.0)

	energia.color = ENERGIA

	proyectil.add_child(energia)

	# CENTRO BRILLANTE

	var centro = Polygon2D.new()

	centro.polygon = crear_circulo(3.0)

	centro.color = Color.WHITE

	proyectil.add_child(centro)

	proyectiles.append({
		"nodo": proyectil,
		"direccion": direccion,
		"tiempo": 1.5
	})

	await get_tree().create_timer(
		intervalo_disparo
	).timeout

	if combate_activo:

		puede_disparar = true


func crear_circulo(radio: float) -> PackedVector2Array:

	var puntos = PackedVector2Array()

	for i in range(16):

		var angulo = TAU * float(i) / 16.0

		puntos.append(
			Vector2(
				cos(angulo),
				sin(angulo)
			) * radio
		)

	return puntos


# MOVER PROYECTILES

func _physics_process(delta: float) -> void:

	if not combate_activo:
		return

	if not is_instance_valid(jugador):
		return

	for i in range(proyectiles.size() - 1, -1, -1):

		# EVITAR ERRORES SI TERMINA EL COMBATE

		if not combate_activo:
			return

		# COMPROBAR QUE EL ÍNDICE SIGA EXISTIENDO

		if i < 0 or i >= proyectiles.size():
			continue

		var datos: Dictionary = proyectiles[i]

		var proyectil = datos["nodo"]

		if not is_instance_valid(proyectil):

			proyectiles.remove_at(i)

			continue

		var origen: Vector2 = proyectil.global_position

		var destino: Vector2 = origen + (
			datos["direccion"]
			* velocidad_proyectil
			* delta
		)

		# DETECTAR PAREDES

		var consulta = PhysicsRayQueryParameters2D.create(
			origen,
			destino,
			1
		)

		consulta.exclude = [jugador.get_rid()]

		var impacto = get_world_2d().direct_space_state.intersect_ray(
			consulta
		)

		if not impacto.is_empty():

			eliminar_proyectil(i)

			continue

		proyectil.global_position = destino

		datos["tiempo"] -= delta

		if datos["tiempo"] <= 0:

			eliminar_proyectil(i)

			continue

		# DETECTAR ENEMIGOS

		for enemigo in get_tree().get_nodes_in_group(
			"enemigos_combate"
		):

			if not is_instance_valid(enemigo):
				continue

			if enemigo.is_queued_for_deletion():
				continue

			if enemigo.muerto:
				continue

			var punto_cercano = Geometry2D.get_closest_point_to_segment(
				enemigo.global_position,
				origen,
				destino
			)

			if punto_cercano.distance_to(
				enemigo.global_position
			) <= 30.0:

				# ELIMINAR EL PROYECTIL ANTES
				# DE APLICAR DAÑO AL ENEMIGO

				eliminar_proyectil(i)

				enemigo.recibir_dano(1)

				# SI EL ÚLTIMO ENEMIGO MUERE,
				# DETENER INMEDIATAMENTE EL BUCLE

				if not combate_activo:
					return

				break


# ELIMINAR PROYECTIL

func eliminar_proyectil(indice: int) -> void:

	if indice < 0 or indice >= proyectiles.size():
		return

	var nodo = proyectiles[indice]["nodo"]

	if is_instance_valid(nodo):

		nodo.queue_free()

	proyectiles.remove_at(indice)


# LIMPIAR TODOS LOS PROYECTILES

func limpiar_proyectiles() -> void:

	for datos in proyectiles:

		var nodo = datos["nodo"]

		if is_instance_valid(nodo):

			nodo.queue_free()

	proyectiles.clear()


# RECIBIR DAÑO

func recibir_dano(cantidad: int = 1) -> void:

	if not combate_activo or invulnerable:
		return

	invulnerable = true

	vida = maxi(vida - cantidad, 0)

	actualizar_interfaz()

	if vida <= 0:

		derrota()

		return

	if not is_instance_valid(jugador):
		return

	var sprite = jugador.get_node_or_null(
		"AnimatedSprite2D"
	)

	if sprite != null:

		var animacion = create_tween()

		for i in range(5):

			animacion.tween_property(
				sprite,
				"modulate:a",
				0.25,
				0.15
			)

			animacion.tween_property(
				sprite,
				"modulate:a",
				1.0,
				0.15
			)

	await get_tree().create_timer(
		tiempo_invulnerabilidad
	).timeout

	invulnerable = false


# DERROTAR ENEMIGOS

func _al_derrotar_enemigo() -> void:

	if not combate_activo:
		return

	enemigos_restantes = maxi(
		enemigos_restantes - 1,
		0
	)

	actualizar_interfaz()

	if enemigos_restantes == 0:

		victoria()


# VICTORIA

func victoria() -> void:

	if not combate_activo:
		return

	combate_activo = false

	puede_disparar = false

	limpiar_proyectiles()

	if is_instance_valid(contador_enemigos):

		contador_enemigos.text = "¡VICTORIA!"

		contador_enemigos.add_theme_color_override(
			"font_color",
			Color("#79D69B")
		)

	if is_instance_valid(instrucciones):

		instrucciones.text = "Recupera el último fragmento."

	if is_instance_valid(anomalia):

		anomalia.resolver_anomalia()

	combate_completado.emit()

	await get_tree().create_timer(3.0).timeout

	if is_instance_valid(interfaz):

		interfaz.hide()


# DERROTA

func derrota() -> void:

	if not combate_activo:
		return

	combate_activo = false

	puede_disparar = false

	limpiar_proyectiles()

	if is_instance_valid(jugador):

		jugador.bloquear_movimiento()

	if is_instance_valid(contador_enemigos):

		contador_enemigos.text = "¡DERROTA!"

		contador_enemigos.add_theme_color_override(
			"font_color",
			ROJO
		)

	if is_instance_valid(instrucciones):

		instrucciones.text = "Te has quedado sin energía."

	# MOSTRAR GAME OVER

	if is_instance_valid(game_over):

		if game_over.has_method("mostrar_derrota"):

			game_over.call_deferred("mostrar_derrota")

			return

	# RESPALDO SI NO EXISTE GAME OVER

	GestorEscenas.call_deferred("reintentar_callejon")


# CREAR INTERFAZ DE COMBATE

func crear_interfaz() -> void:

	interfaz = CanvasLayer.new()

	interfaz.layer = 6

	add_child(interfaz)

	var panel = PanelContainer.new()

	panel.position = Vector2(25, 25)

	panel.custom_minimum_size = Vector2(
		310, 130
	)

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var estilo = StyleBoxFlat.new()

	estilo.bg_color = Color("#141C2B")

	estilo.border_color = DORADO

	estilo.set_border_width_all(2)

	estilo.set_corner_radius_all(8)

	estilo.content_margin_left = 15
	estilo.content_margin_right = 15
	estilo.content_margin_top = 10
	estilo.content_margin_bottom = 10

	panel.add_theme_stylebox_override(
		"panel",
		estilo
	)

	interfaz.add_child(panel)

	var contenido = VBoxContainer.new()

	contenido.mouse_filter = Control.MOUSE_FILTER_IGNORE

	contenido.add_theme_constant_override(
		"separation",
		5
	)

	panel.add_child(contenido)

	var titulo = Label.new()

	titulo.text = "MODO COMBATE"

	titulo.add_theme_font_size_override(
		"font_size",
		20
	)

	titulo.add_theme_color_override(
		"font_color",
		DORADO
	)

	contenido.add_child(titulo)

	corazones = Label.new()

	corazones.add_theme_font_size_override(
		"font_size",
		32
	)

	corazones.add_theme_color_override(
		"font_color",
		ROJO
	)

	contenido.add_child(corazones)

	contador_enemigos = Label.new()

	contador_enemigos.add_theme_font_size_override(
		"font_size",
		18
	)

	contenido.add_child(contador_enemigos)

	instrucciones = Label.new()

	instrucciones.text = "[Clic izquierdo] Disparar"

	instrucciones.add_theme_font_size_override(
		"font_size",
		16
	)

	instrucciones.add_theme_color_override(
		"font_color",
		ENERGIA
	)

	contenido.add_child(instrucciones)


# ACTUALIZAR INTERFAZ

func actualizar_interfaz() -> void:

	if not is_instance_valid(corazones):
		return

	var texto: String = ""

	for i in range(vida_maxima):

		if i < vida:

			texto += "♥ "

		else:

			texto += "♡ "

	corazones.text = texto

	if is_instance_valid(contador_enemigos):

		contador_enemigos.text = "Enemigos restantes: %d" % (
			enemigos_restantes
		)
