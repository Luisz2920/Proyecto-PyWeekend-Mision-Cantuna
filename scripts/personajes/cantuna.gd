
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sistema_dialogo = $"../SistemaDialogo"
@onready var sistema_misiones = $"../SistemaMisiones"
@onready var robot = $"../RobotFarol"

var conversando: bool = false
var jugador_actual: Node2D = null


# CONVERSACION INICIAL

var conversacion_inicial: Array[Dictionary] = [

	{
		"personaje": "Cantuña",
		"texto": "¡Oye, muchacho! ¿Qué haces aquí?"
	},

	{
		"personaje": "Cantuña",
		"texto": "Por favor, guarda silencio. Nadie debe enterarse de lo que has visto."
	},

	{
		"personaje": "Estudiante",
		"texto": "¿Qué está pasando aquí? ¿Qué son esas criaturas?"
	},

	{
		"personaje": "Cantuña",
		"texto": "Hice un pacto con el Diablo para terminar esta iglesia antes del amanecer."
	},

	{
		"personaje": "Cantuña",
		"texto": "Si fracaso, se llevará mi alma."
	},

	{
		"personaje": "Estudiante",
		"texto": "¿Y no existe alguna manera de romper ese pacto?"
	},

	{
		"personaje": "Cantuña",
		"texto": "Sí. Debo grabar una runa en la última piedra con mi cincel sagrado."
	},

	{
		"personaje": "Cantuña",
		"texto": "Pero una fuerza extraña apareció y dispersó mi cincel en cuatro fragmentos por los callejones."
	},

	{
		"accion": "mirada_confundida",
		"duracion": 2.5
	},

	{
		"personaje": "Estudiante",
		"texto": "¿Una fuerza extraña...? ¿Y sabes dónde están esos fragmentos?"
	},

	{
		"personaje": "Cantuña",
		"texto": "Se encuentran dispersos por los cuatro callejones cercanos a la plaza."
	},

	{
		"personaje": "Cantuña",
		"texto": "Desde entonces, cosas inexplicables ocurren allí."
	},

	{
		"personaje": "Cantuña",
		"texto": "Necesito tu ayuda, muchacho. Sin ese cincel no podré romper el pacto."
	},

	{
		"personaje": "Estudiante",
		"texto": "Está bien. Nosotros te ayudaremos a recuperarlo."
	},

	{
		"personaje": "Cantuña",
		"texto": "¡Muchas gracias! Pero date prisa, no queda mucho tiempo para el amanecer."
	},

	{
		"personaje": "Cantuña",
		"texto": "Y procura que el Diablo no lo descubra."
	}
]


# DIALOGOS DURANTE LA MISION

var dialogos_recordatorio: Array[String] = [

	"¡Date prisa! Debemos terminar antes del amanecer.",

	"Encuentra los fragmentos del cincel que todavía faltan."
]


# DIALOGOS AL COMPLETAR LA MISION

var dialogos_mision_completada: Array[String] = [

	"¡Lo conseguiste! Has recuperado los cuatro fragmentos del cincel.",

	"Ahora podré grabar la runa en la última piedra.",

	"¡Todavía estamos a tiempo de romper el pacto!"
]


# CONFIGURACION INICIAL

func _ready() -> void:

	sprite.play("idle")

	sistema_dialogo.dialogo_finalizado.connect(finalizar_dialogo)

	sistema_dialogo.frase_iniciada.connect(empezar_a_hablar)

	sistema_dialogo.frase_terminada.connect(dejar_de_hablar)

	sistema_dialogo.accion_narrativa.connect(ejecutar_accion)


# INTERACCION CON EL JUGADOR

func interactuar(jugador: Node2D) -> void:

	if conversando or sistema_dialogo.dialogo_activo:
		return

	conversando = true

	jugador_actual = jugador

	# Cantuña mira hacia el estudiante
	sprite.flip_h = jugador.global_position.x < global_position.x

	# Mision completada
	if GestorEscenas.mision_terminada:

		sistema_dialogo.iniciar_dialogo(
			"Cantuña",
			dialogos_mision_completada
		)

	# Primera conversacion
	elif not GestorEscenas.mision_iniciada:

		sistema_dialogo.iniciar_conversacion(
			conversacion_inicial
		)

	# Mision en progreso
	else:

		var dialogos_progreso: Array[String] = dialogos_recordatorio.duplicate()

		dialogos_progreso.append(
			"Has recuperado %d de los %d fragmentos." % [
				GestorEscenas.fragmentos_recogidos,
				GestorEscenas.fragmentos_necesarios
			]
		)

		sistema_dialogo.iniciar_dialogo(
			"Cantuña",
			dialogos_progreso
		)


# ANIMACION DURANTE EL DIALOGO

func empezar_a_hablar() -> void:

	if not conversando:
		return

	# Finalizar la pausa cinematica
	if is_instance_valid(robot):

		robot.desactivar_modo_cinematico()

	# El estudiante vuelve a mirar a Cantuña
	if is_instance_valid(jugador_actual):

		var sprite_jugador = jugador_actual.get_node("AnimatedSprite2D")

		sprite_jugador.flip_h = global_position.x < jugador_actual.global_position.x

	# Cantuña solo habla cuando le corresponde
	if sistema_dialogo.hablante_actual == "Cantuña":

		sprite.stop()
		sprite.play("hablar")

	else:

		sprite.play("idle")


# DETENER ANIMACION DE HABLA

func dejar_de_hablar() -> void:

	if conversando:

		sprite.play("idle")


# EJECUTAR ACCIONES NARRATIVAS

func ejecutar_accion(accion: String) -> void:

	if not conversando:
		return

	match accion:

		"mirada_confundida":

			mirada_confundida()


# MIRADA ENTRE EL ESTUDIANTE Y EL ROBOT

func mirada_confundida() -> void:

	if not is_instance_valid(jugador_actual):
		return

	if not is_instance_valid(robot):
		return

	# Cantuña permanece quieto
	sprite.play("idle")

	# El robot deja de seguir al estudiante
	robot.activar_modo_cinematico()

	var sprite_jugador = jugador_actual.get_node("AnimatedSprite2D")

	# El estudiante mira hacia el robot
	sprite_jugador.flip_h = robot.global_position.x < jugador_actual.global_position.x


# FINALIZAR LA CONVERSACION

func finalizar_dialogo() -> void:

	if not conversando:
		return

	conversando = false

	sprite.play("idle")

	# El robot recupera su comportamiento normal
	if is_instance_valid(robot):

		robot.desactivar_modo_cinematico()

	jugador_actual = null

	# Iniciar la mision una sola vez
	if not GestorEscenas.mision_iniciada:

		sistema_misiones.iniciar_mision()
