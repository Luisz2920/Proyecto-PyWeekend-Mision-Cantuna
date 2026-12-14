extends Node2D

@export var vida_jugador: int = 100
@export var vida_diablo: int = 100
@export var dano_pilar: int = 20
@export var dano_cincel: int = 25
@export var modo_prueba: bool = true

@export var velocidad_cinematica: float = 150.0
@export var distancia_cantuna: float = 65.0

@export var escena_final: PackedScene
@export var escena_game_over: PackedScene

var batalla_activa: bool = false
var cincel_reconstruido: bool = false
var puede_recibir_dano: bool = true
var puede_atacar: bool = true

const FRAGMENTOS = [
	"fragmento_1",
	"fragmento_2",
	"fragmento_3",
	"fragmento_4"
]

@onready var jugador = $Jugador
@onready var diablo = $Diablo
@onready var cantuna = $Cantuna
@onready var robot = $RobotFarol
@onready var ambiente = $AmbienteNocturno
@onready var dialogo = $SistemaDialogo

@onready var sprite_jugador = $Jugador/AnimatedSprite2D
@onready var sprite_cantuna = $Cantuna/AnimatedSprite2D
@onready var sprite_diablo = $Diablo/AnimatedSprite2D

@onready var generador = $GeneradorAtaques

@onready var panel = $InterfazBatalla/PanelBatalla
@onready var barra_jugador = panel.get_node("VidaJugador")
@onready var barra_diablo = panel.get_node("VidaDiablo")
@onready var texto_jugador = panel.get_node("TextoJugador")
@onready var texto_diablo = panel.get_node("TextoDiablo")
@onready var boton_cincel = panel.get_node("BotonCincel")
@onready var boton_atacar = panel.get_node("BotonAtacar")


func _ready() -> void:

	# Cantuña solo participa en los diálogos de la cinemática.
	var area_dialogo = cantuna.get_node_or_null("AreaDialogo") as Area2D
	if area_dialogo != null:
		area_dialogo.monitoring = false
		area_dialogo.monitorable = false
		area_dialogo.collision_layer = 0
		area_dialogo.collision_mask = 0
		cantuna.set_process_input(false)
		cantuna.set_process_unhandled_input(false)

	panel.add_theme_stylebox_override(
		"panel",
		StyleBoxEmpty.new()
	)

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.hide()

	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO

	generador.detener_ataques()

	generador.jugador_golpeado.connect(_danar_jugador)

	boton_atacar.pressed.connect(atacar_diablo)

	dialogo.accion_narrativa.connect(_accion_narrativa)

	barra_jugador.max_value = vida_jugador
	barra_diablo.max_value = vida_diablo

	boton_atacar.text = "Descarga de energía"
	boton_cincel.hide()

	sprite_diablo.play("normal")
	diablo.hide()
	diablo.modulate.a = 0.0
	sprite_cantuna.play("idle")

	sprite_cantuna.sprite_frames = (
		sprite_cantuna.sprite_frames.duplicate()
	)

	sprite_cantuna.sprite_frames.set_animation_loop(
		"caida",
		false
	)

	if modo_prueba:

		for fragmento in FRAGMENTOS:

			if not Inventario.tiene_objeto(fragmento):

				Inventario.agregar_objeto(
					fragmento,
					fragmento,
					Inventario.Categoria.MISION
				)

	cincel_reconstruido = Inventario.tiene_objeto(
		"cincel_completo"
	)

	actualizar_interfaz()

	await get_tree().create_timer(1.0).timeout

	introduccion()


# ==========================================
# HISTORIA INICIAL
# ==========================================

func introduccion() -> void:

	await acercarse_cantuna()

	sprite_cantuna.flip_h = (
		jugador.global_position.x < cantuna.global_position.x
	)

	var conversacion: Array[Dictionary] = [

		{
			"personaje": "Cantuña",
			"texto": "¡Lo conseguimos! Está a punto de amanecer."
		},

		{
			"personaje": "Estudiante",
			"texto": "Recuperé los cuatro fragmentos del cincel."
		},

		{
			"accion": "reconstruir_cincel",
			"duracion": 2.0
		},

		{
			"personaje": "Cantuña",
			"texto": "Ahora podremos terminar con esta pesadilla."
		},

		{
			"accion": "amanecer",
			"duracion": 3.0
		},

		{
			"accion": "aparicion_diablo",
			"duracion": 2.0
		},

		{
			"personaje": "Diablo",
			"texto": "¡Cantuña! Ha llegado la hora de cumplir nuestro trato."
		},

		{
			"personaje": "Cantuña",
			"texto": "¡No! Todavía falta una piedra. No has cumplido tu parte."
		},

		{
			"personaje": "Diablo",
			"texto": "¡No permitiré que me engañes!"
		},

		{
			"personaje": "Estudiante",
			"texto": "¡Cantuña, cuidado!"
		},

		{
			"accion": "desmayo_cantuna",
			"duracion": 2.0
		},

		{
			"personaje": "Estudiante",
			"texto": "¡Cantuña! ¡Despierta!"
		},

		{
			"personaje": "Diablo",
			"texto": "Tú tampoco escaparás de aquí."
		},

		{
			"accion": "mirada_confundida",
			"duracion": 2.0
		},

		{
			"personaje": "Estudiante",
			"texto": "El cincel tiene una energía extraña. Quizás podamos utilizarla con el robot."
		},

		{
			"personaje": "Estudiante",
			"texto": "¡Vamos! Tenemos que detenerlo."
		}
	]

	dialogo.iniciar_conversacion(conversacion)

	await dialogo.dialogo_finalizado

	iniciar_batalla()


# ==========================================
# ACCIONES NARRATIVAS
# ==========================================

func _accion_narrativa(accion: String) -> void:

	match accion:

		"aparicion_diablo":

			diablo.show()
			var aparicion = create_tween()
			aparicion.tween_property(diablo, "modulate:a", 1.0, 1.5)

		"amanecer":

			var luz = create_tween()

			luz.tween_property(
				ambiente,
				"color",
				Color.WHITE,
				3.0
			)

		"reconstruir_cincel":

			reconstruir_cincel()

		"desmayo_cantuna":

			cantuna.velocity = Vector2.ZERO

			cantuna.set_physics_process(false)
			cantuna.set_process(false)

			sprite_cantuna.play("caida")
			sprite_cantuna.set_frame_and_progress(0, 0.0)

		"mirada_confundida":

			pass

		"desaparicion_diablo":

			await desaparecer_diablo()

		"despertar_cantuna":

			sprite_cantuna.play("idle")

			sprite_cantuna.flip_h = (
				jugador.global_position.x
				< cantuna.global_position.x
			)


# ==========================================
# RECONSTRUCCION DEL CINCEL
# ==========================================

func reconstruir_cincel() -> void:

	if cincel_reconstruido:
		return

	for fragmento in FRAGMENTOS:

		if not Inventario.tiene_objeto(fragmento):

			print("Faltan fragmentos del cincel")

			return

	for fragmento in FRAGMENTOS:

		Inventario.quitar_objeto(fragmento)

	Inventario.agregar_objeto(
		"cincel_completo",
		"Cincel de Cantuña",
		Inventario.Categoria.MISION,
		1,
		"Cincel reconstruido con los cuatro fragmentos."
	)

	cincel_reconstruido = true

	actualizar_interfaz()

	print("¡Cincel reconstruido!")


# ==========================================
# INICIAR BATALLA
# ==========================================

func iniciar_batalla() -> void:

	if not cincel_reconstruido:

		var aviso: Array[Dictionary] = [

			{
				"personaje": "Estudiante",
				"texto": "Me faltan fragmentos para reconstruir el cincel."
			}
		]

		dialogo.iniciar_conversacion(aviso)

		await dialogo.dialogo_finalizado

		jugador.set_physics_process(true)

		return

	batalla_activa = true

	jugador.set_physics_process(true)

	panel.show()

	generador.iniciar_ataques()

	actualizar_interfaz()


# ==========================================
# INTERFAZ
# ==========================================

func actualizar_interfaz() -> void:

	barra_jugador.value = vida_jugador
	barra_diablo.value = vida_diablo

	texto_jugador.text = "ESTUDIANTE: %d" % vida_jugador
	texto_diablo.text = "DIABLO: %d" % vida_diablo

	boton_atacar.disabled = (
		not cincel_reconstruido
		or not batalla_activa
		or not puede_atacar
	)

	if cincel_reconstruido:

		boton_cincel.text = "Cincel reconstruido"


# ==========================================
# DANO AL JUGADOR
# ==========================================

func _danar_jugador() -> void:

	if not batalla_activa:
		return

	if not puede_recibir_dano:
		return

	puede_recibir_dano = false

	vida_jugador = maxi(
		0,
		vida_jugador - dano_pilar
	)

	actualizar_interfaz()

	print("Vida jugador: ", vida_jugador)

	if vida_jugador <= 0:

		derrota()

		return

	jugador.modulate = Color(1, 0.3, 0.3)

	await get_tree().create_timer(0.5).timeout

	jugador.modulate = Color.WHITE

	puede_recibir_dano = true


# ==========================================
# ATAQUE DEL ROBOT
# ==========================================

func atacar_diablo() -> void:

	if not batalla_activa:
		return

	if not cincel_reconstruido:
		return

	if not puede_atacar:
		return

	puede_atacar = false

	actualizar_interfaz()

	var descarga = Line2D.new()

	descarga.width = 8.0
	descarga.default_color = Color("#65DDFF")
	descarga.z_index = 100

	add_child(descarga)

	var origen = to_local(robot.global_position)
	var destino = to_local(diablo.global_position)

	descarga.add_point(origen)

	for i in range(1, 8):

		var punto = origen.lerp(
			destino,
			float(i) / 8.0
		)

		punto += Vector2(
			randf_range(-15, 15),
			randf_range(-15, 15)
		)

		descarga.add_point(punto)

	descarga.add_point(destino)

	sprite_diablo.modulate = Color(2, 2, 2)

	await get_tree().create_timer(0.2).timeout

	descarga.queue_free()

	sprite_diablo.modulate = Color.WHITE

	if not batalla_activa:
		return

	vida_diablo = maxi(
		0,
		vida_diablo - dano_cincel
	)

	actualizar_interfaz()

	print("Vida Diablo: ", vida_diablo)

	if vida_diablo <= 0:

		victoria()

		return

	await get_tree().create_timer(1.8).timeout

	puede_atacar = true

	actualizar_interfaz()


# ==========================================
# DESAPARICION DEL DIABLO
# ==========================================

func desaparecer_diablo() -> void:

	sprite_diablo.play("muerte")

	var desaparecer = create_tween()

	desaparecer.tween_property(
		diablo,
		"modulate:a",
		0.0,
		2.5
	)

	await desaparecer.finished

	diablo.hide()


# ==========================================
# ANIMACIONES DEL ESTUDIANTE
# ==========================================

func animar_jugador(animacion: String) -> void:

	if sprite_jugador.sprite_frames.has_animation(
		animacion
	):

		sprite_jugador.play(animacion)

	elif animacion == "walk":

		if sprite_jugador.sprite_frames.has_animation(
			"caminar"
		):

			sprite_jugador.play("caminar")


# ==========================================
# ACERCARSE AUTOMATICAMENTE A CANTUNA
# ==========================================

func acercarse_cantuna() -> void:

	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO

	var posicion_inicial: Vector2 = jugador.global_position
	var posicion_cantuna: Vector2 = cantuna.global_position

	var distancia: float = posicion_inicial.distance_to(
		posicion_cantuna
	)

	if distancia <= distancia_cantuna:

		animar_jugador("idle")

		sprite_jugador.flip_h = (
			posicion_cantuna.x < posicion_inicial.x
		)

		return

	var direccion: Vector2 = (
		posicion_inicial - posicion_cantuna
	).normalized()

	var destino: Vector2 = (
		posicion_cantuna
		+ direccion * distancia_cantuna
	)

	sprite_jugador.flip_h = (
		destino.x < posicion_inicial.x
	)

	animar_jugador("walk")

	var duracion: float = (
		posicion_inicial.distance_to(destino)
		/ maxf(velocidad_cinematica, 1.0)
	)

	var movimiento = create_tween()

	movimiento.tween_property(
		jugador,
		"global_position",
		destino,
		duracion
	)

	await movimiento.finished

	jugador.velocity = Vector2.ZERO

	animar_jugador("idle")

	sprite_jugador.flip_h = (
		cantuna.global_position.x
		< jugador.global_position.x
	)

	await get_tree().create_timer(0.5).timeout


# ==========================================
# VICTORIA
# ==========================================

func victoria() -> void:

	batalla_activa = false

	generador.detener_ataques()

	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO

	jugador.modulate = Color.WHITE
	sprite_diablo.modulate = Color.WHITE

	animar_jugador("idle")

	actualizar_interfaz()

	panel.hide()

	sprite_diablo.play("muerte")

	await get_tree().create_timer(1.0).timeout

	# Ultimas palabras del Diablo

	var despedida_diablo: Array[Dictionary] = [

		{
			"personaje": "Diablo",
			"texto": "¡Imposible! ¡No puede terminar así!"
		},

		{
			"accion": "desaparicion_diablo",
			"duracion": 3.0
		}
	]

	dialogo.iniciar_conversacion(despedida_diablo)

	await dialogo.dialogo_finalizado

	# El estudiante camina hacia Cantuna

	await acercarse_cantuna()

	# Conversacion final

	var conversacion: Array[Dictionary] = [

		{
			"personaje": "Estudiante",
			"texto": "¡Cantuña! ¿Estás bien?"
		},

		{
			"accion": "despertar_cantuna",
			"duracion": 2.0
		},

		{
			"personaje": "Cantuña",
			"texto": "¿Qué ha sucedido? ¿Dónde está el Diablo?"
		},

		{
			"personaje": "Estudiante",
			"texto": "Se ha ido. Ya no tienes que preocuparte por él."
		},

		{
			"personaje": "Cantuña",
			"texto": "Me has salvado la vida. No sé cómo agradecerte."
		},

		{
			"personaje": "Estudiante",
			"texto": "No tienes que agradecerme. Lo importante es que estás bien."
		},

		{
			"personaje": "Cantuña",
			"texto": "Nunca olvidaré lo que hiciste por mí."
		},

		{
			"personaje": "Robot",
			"texto": "Simulación completada. La anomalía ha sido eliminada."
		},

		{
			"personaje": "Estudiante",
			"texto": "¿Eso significa que podemos regresar?"
		},

		{
			"personaje": "Robot",
			"texto": "Afirmativo. Preparando el regreso al presente."
		},

		{
			"personaje": "Estudiante",
			"texto": "Bueno, Cantuña. Es hora de despedirnos."
		},

		{
			"personaje": "Cantuña",
			"texto": "Buen viaje, amigo mío."
		},

		{
			"personaje": "Estudiante",
			"texto": "¡Y pensar que todo esto comenzó porque no hice el deber!"
		}
	]

	dialogo.iniciar_conversacion(conversacion)

	await dialogo.dialogo_finalizado

	await regresar_presente()


# ==========================================
# REGRESO AL PRESENTE
# ==========================================

func regresar_presente() -> void:

	var capa = CanvasLayer.new()

	capa.layer = 100

	add_child(capa)

	var destello = ColorRect.new()

	capa.add_child(destello)

	destello.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	destello.color = Color(1, 1, 1, 0)

	destello.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var portal = create_tween()

	portal.tween_property(
		destello,
		"color:a",
		1.0,
		1.5
	)

	await portal.finished

	await get_tree().create_timer(0.5).timeout

	print("¡Victoria! Simulación completada.")

	if escena_final != null:

		get_tree().change_scene_to_packed(
			escena_final
		)

	else:

		destello.color = Color.BLACK

		var mensaje = Label.new()

		capa.add_child(mensaje)

		mensaje.set_anchors_and_offsets_preset(
			Control.PRESET_FULL_RECT
		)

		mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mensaje.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

		mensaje.add_theme_font_size_override(
			"font_size",
			32
		)

		mensaje.text = "MISIÓN CUMPLIDA\n\n¡Fin de la simulación!"


# ==========================================
# DERROTA
# ==========================================

func derrota() -> void:

	batalla_activa = false

	generador.detener_ataques()

	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO

	jugador.modulate = Color.WHITE

	actualizar_interfaz()

	animar_jugador("idle")

	print("Game Over")

	await get_tree().create_timer(1.0).timeout

	if escena_game_over != null:

		get_tree().change_scene_to_packed(
			escena_game_over
		)
