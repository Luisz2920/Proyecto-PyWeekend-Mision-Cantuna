
extends Node2D

@export_range(1, 4) var numero_callejon: int = 1

@export_group("Animación")
@export var amplitud_flotacion: float = 4.0
@export var velocidad_flotacion: float = 3.0

@onready var panel: Panel = $PanelIndicador
@onready var nombre: Label = $PanelIndicador/NombreCallejon
@onready var estado: Label = $PanelIndicador/EstadoCallejon
@onready var flecha: Label = $Flecha

const COLOR_OBJETIVO = Color("#E5C37B")
const COLOR_COMPLETADO = Color("#79D69B")
const COLOR_PENDIENTE = Color("#A3A5AE")

const NUMEROS_ROMANOS = ["I", "II", "III", "IV"]

var estilo_panel: StyleBoxFlat
var posicion_flecha: Vector2
var tiempo: float = 0.0
var es_objetivo: bool = false


func _ready() -> void:

	posicion_flecha = flecha.position

	# Crear un estilo independiente para cada indicador

	estilo_panel = panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat

	panel.add_theme_stylebox_override(
		"panel", estilo_panel
	)

	# Evitar que el indicador capture el ratón

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flecha.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Actualizar cuando cambie la misión

	GestorEscenas.progreso_actualizado.connect(
		actualizar_indicador
	)

	actualizar_indicador()


func _process(delta: float) -> void:

	if not es_objetivo:
		return

	tiempo += delta

	flecha.position.y = posicion_flecha.y + sin(
		tiempo * velocidad_flotacion
	) * amplitud_flotacion


func actualizar_indicador() -> void:

	nombre.text = "CALLEJÓN " + NUMEROS_ROMANOS[
		numero_callejon - 1
	]

	es_objetivo = false

	flecha.position = posicion_flecha

	# Ocultar antes de iniciar la misión

	visible = GestorEscenas.mision_iniciada

	if not visible:
		return

	# CALLEJÓN COMPLETADO

	if GestorEscenas.callejon_completado(numero_callejon):

		estado.text = "COMPLETADO"

		flecha.text = "✓"

		aplicar_color(COLOR_COMPLETADO)

		return

	# SIGUIENTE OBJETIVO

	if numero_callejon == obtener_siguiente_callejon():

		estado.text = "OBJETIVO"

		flecha.text = "▼"

		es_objetivo = true

		aplicar_color(COLOR_OBJETIVO)

		return

	# CALLEJÓN PENDIENTE

	estado.text = "PENDIENTE"

	flecha.text = "▼"

	aplicar_color(COLOR_PENDIENTE)


func obtener_siguiente_callejon() -> int:

	for numero in range(1, 5):

		if not GestorEscenas.callejon_completado(numero):

			return numero

	return 0


func aplicar_color(color: Color) -> void:

	nombre.add_theme_color_override(
		"font_color", color
	)

	estado.add_theme_color_override(
		"font_color", color
	)

	flecha.add_theme_color_override(
		"font_color", color
	)

	estilo_panel.border_color = color
