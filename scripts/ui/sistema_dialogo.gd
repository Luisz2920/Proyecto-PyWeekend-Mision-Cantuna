extends CanvasLayer

signal dialogo_iniciado
signal dialogo_finalizado
signal frase_iniciada
signal frase_terminada
signal accion_narrativa(accion: String)

@export var velocidad_texto: float = 35.0

@onready var panel: Panel = $PanelDialogo
@onready var nombre: Label = $PanelDialogo/NombrePersonaje
@onready var texto: RichTextLabel = $PanelDialogo/TextoDialogo
@onready var indicador: Label = $PanelDialogo/IndicadorContinuar

var frases: Array[Dictionary] = []
var indice: int = 0

var dialogo_activo: bool = false
var escribiendo: bool = false
var en_pausa: bool = false

var caracteres: float = 0.0
var hablante_actual: String = ""


func _ready() -> void:

	panel.hide()
	indicador.hide()


func iniciar_dialogo(
	nombre_personaje: String,
	nuevos_dialogos: Array[String]
) -> void:

	var conversacion: Array[Dictionary] = []

	for frase in nuevos_dialogos:

		conversacion.append({
			"personaje": nombre_personaje,
			"texto": frase
		})

	iniciar_conversacion(conversacion)


func iniciar_conversacion(
	conversacion: Array[Dictionary]
) -> void:

	if dialogo_activo or conversacion.is_empty():
		return

	frases = conversacion
	indice = 0

	dialogo_activo = true

	panel.show()

	dialogo_iniciado.emit()

	mostrar_frase()


func mostrar_frase() -> void:

	var frase: Dictionary = frases[indice]

	# Acciones y pausas narrativas
	if frase.has("accion"):

		en_pausa = true
		escribiendo = false
		hablante_actual = ""

		nombre.text = ""
		nombre.modulate = Color.WHITE

		panel.show()
		indicador.hide()

		texto.text = "..."
		texto.visible_characters = -1

		accion_narrativa.emit(
			str(frase["accion"])
		)

		await get_tree().create_timer(
			float(frase.get("duracion", 2.0))
		).timeout

		if not dialogo_activo:
			return

		en_pausa = false

		siguiente_frase()

		return

	# Identificar personaje
	hablante_actual = str(
		frase.get("personaje", "")
	)

	nombre.text = hablante_actual

	# Colores de personajes
	match hablante_actual:

		"Estudiante":
			nombre.modulate = Color("#8DC8FF")

		"Robot":
			nombre.modulate = Color("#71E5E8")

		"Cantuña":
			nombre.modulate = Color("#E5C37B")

		"Diablo":
			nombre.modulate = Color("#FF5555")

		_:
			nombre.modulate = Color.WHITE

	panel.show()

	texto.text = str(frase.get("texto", "..."))
	texto.visible_characters = 0

	caracteres = 0.0
	escribiendo = true

	indicador.hide()

	frase_iniciada.emit()


func _process(delta: float) -> void:

	if not dialogo_activo or en_pausa:
		return

	if escribiendo:

		caracteres += velocidad_texto * delta

		texto.visible_characters = int(caracteres)

		if texto.visible_characters >= texto.get_total_character_count():

			completar_texto()


func _input(event: InputEvent) -> void:

	if not dialogo_activo:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		get_viewport().set_input_as_handled()

		if en_pausa:
			return

		if escribiendo:

			completar_texto()

		else:

			siguiente_frase()


func completar_texto() -> void:

	texto.visible_characters = -1

	escribiendo = false

	indicador.show()

	frase_terminada.emit()


func siguiente_frase() -> void:

	indice += 1

	if indice < frases.size():

		mostrar_frase()

	else:

		finalizar_dialogo()


func finalizar_dialogo() -> void:

	panel.hide()
	indicador.hide()

	dialogo_activo = false
	escribiendo = false
	en_pausa = false

	hablante_actual = ""

	dialogo_finalizado.emit()
