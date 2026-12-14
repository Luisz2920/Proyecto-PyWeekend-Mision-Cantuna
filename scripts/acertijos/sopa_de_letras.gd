
extends CanvasLayer

signal acertijo_resuelto

@export var anomalia: Node2D


# CONFIGURACIÓN DEL ACERTIJO

const TAMANO: int = 8

const PALABRAS = [
	"CANTUÑA",
	"DIABLO",
	"PIEDRA",
	"QUITO",
	"CINCEL"
]

const PISTAS = [
	"Constructor de la leyenda.",
	"Enemigo de Cantuña.",
	"Material de construcción.",
	"Ciudad de la leyenda.",
	"Herramienta que buscamos."
]

const LETRAS = "ABCDEFGHIJKLMNÑOPQRSTUVWXYZ"

const DIRECCIONES = [
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(1, 1),
	Vector2i(-1, 1)
]


# COLORES

const DORADO = Color("#E5C37B")
const VERDE = Color("#79D69B")
const AZUL = Color("#141C2B")


# VARIABLES

var tablero: Array = []

var botones: Dictionary = {}
var etiquetas: Dictionary = {}

var encontradas: Array[String] = []
var celdas_resueltas: Array[Vector2i] = []

var seleccionando: bool = false

var inicio: Vector2i
var final: Vector2i

var abierto: bool = false
var resuelto: bool = false

var interfaz: Control
var contador: Label
var jugador: Node


func _ready() -> void:

	layer = 15

	generar_tablero()

	crear_interfaz()

	interfaz.hide()

	if GestorEscenas.callejon_completado(3):

		resuelto = true


# GENERAR SOPA DE LETRAS

func generar_tablero() -> void:

	while true:

		tablero.clear()

		for y in range(TAMANO):

			var fila: Array = []

			for x in range(TAMANO):

				fila.append("")

			tablero.append(fila)

		var correcto: bool = true

		for palabra in PALABRAS:

			if not colocar_palabra(palabra):

				correcto = false

				break

		if correcto:

			break

	# RELLENAR CASILLAS VACÍAS

	for y in range(TAMANO):

		for x in range(TAMANO):

			if tablero[y][x] == "":

				tablero[y][x] = LETRAS[
					randi_range(0, LETRAS.length() - 1)
				]


# COLOCAR PALABRAS

func colocar_palabra(palabra: String) -> bool:

	for intento in range(200):

		var posicion = Vector2i(
			randi_range(0, TAMANO - 1),
			randi_range(0, TAMANO - 1)
		)

		var direccion: Vector2i = DIRECCIONES.pick_random()

		var valida: bool = true

		for i in range(palabra.length()):

			var celda = posicion + direccion * i

			if not dentro_tablero(celda):

				valida = false

				break

			var letra = tablero[celda.y][celda.x]

			if letra != "" and letra != palabra[i]:

				valida = false

				break

		if not valida:

			continue

		for i in range(palabra.length()):

			var celda = posicion + direccion * i

			tablero[celda.y][celda.x] = palabra[i]

		return true

	return false


func dentro_tablero(celda: Vector2i) -> bool:

	return (
		celda.x >= 0
		and celda.x < TAMANO
		and celda.y >= 0
		and celda.y < TAMANO
	)


# CREAR INTERFAZ

func crear_interfaz() -> void:

	interfaz = Control.new()

	add_child(interfaz)

	interfaz.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# FONDO OSCURO

	var fondo = ColorRect.new()

	fondo.color = Color("#080A12E8")

	interfaz.add_child(fondo)

	fondo.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# CENTRAR INTERFAZ

	var centro = CenterContainer.new()

	interfaz.add_child(centro)

	centro.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# PANEL PRINCIPAL

	var panel = PanelContainer.new()

	panel.custom_minimum_size = Vector2(900, 590)

	panel.add_theme_stylebox_override(
		"panel",
		crear_estilo(AZUL, DORADO)
	)

	centro.add_child(panel)

	var contenido = VBoxContainer.new()

	contenido.add_theme_constant_override(
		"separation", 10
	)

	panel.add_child(contenido)

	# TÍTULO

	var titulo = Label.new()

	titulo.text = "LAS PALABRAS PERDIDAS"

	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	titulo.add_theme_font_size_override(
		"font_size", 28
	)

	titulo.add_theme_color_override(
		"font_color", DORADO
	)

	contenido.add_child(titulo)

	# INSTRUCCIONES

	var instrucciones = Label.new()

	instrucciones.text = "Arrastra el ratón sobre las letras para resolver las pistas."

	instrucciones.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	contenido.add_child(instrucciones)

	# CONTENEDOR PRINCIPAL

	var cuerpo = HBoxContainer.new()

	cuerpo.alignment = BoxContainer.ALIGNMENT_CENTER

	cuerpo.add_theme_constant_override(
		"separation", 30
	)

	contenido.add_child(cuerpo)

	# CUADRÍCULA

	var cuadricula = GridContainer.new()

	cuadricula.columns = TAMANO

	cuadricula.add_theme_constant_override(
		"h_separation", 3
	)

	cuadricula.add_theme_constant_override(
		"v_separation", 3
	)

	cuerpo.add_child(cuadricula)

	# GENERAR LOS 64 BOTONES

	for y in range(TAMANO):

		for x in range(TAMANO):

			var boton = Button.new()

			boton.text = tablero[y][x]

			boton.custom_minimum_size = Vector2(46, 46)

			boton.focus_mode = Control.FOCUS_NONE

			boton.add_theme_font_size_override(
				"font_size", 24
			)

			cuadricula.add_child(boton)

			var celda = Vector2i(x, y)

			botones[celda] = boton

			boton.button_down.connect(
				_iniciar_seleccion.bind(celda)
			)

	# PANEL DE PISTAS

	var pistas = VBoxContainer.new()

	pistas.custom_minimum_size.x = 330

	pistas.add_theme_constant_override(
		"separation", 18
	)

	cuerpo.add_child(pistas)

	var titulo_pistas = Label.new()

	titulo_pistas.text = "PISTAS DEL ROBOT"

	titulo_pistas.add_theme_font_size_override(
		"font_size", 22
	)

	titulo_pistas.add_theme_color_override(
		"font_color", DORADO
	)

	pistas.add_child(titulo_pistas)

	# GENERAR PISTAS

	for i in range(PALABRAS.size()):

		var etiqueta = Label.new()

		etiqueta.text = "%d. %s" % [
			i + 1, PISTAS[i]
		]

		etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		etiqueta.add_theme_font_size_override(
			"font_size", 17
		)

		pistas.add_child(etiqueta)

		etiquetas[PALABRAS[i]] = etiqueta

	# CONTADOR

	contador = Label.new()

	contador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	contador.add_theme_color_override(
		"font_color", DORADO
	)

	contador.add_theme_font_size_override(
		"font_size", 20
	)

	contenido.add_child(contador)

	# BOTÓN CERRAR

	var cerrar = Button.new()

	cerrar.text = "Cerrar [ESC]"

	cerrar.custom_minimum_size.y = 38

	contenido.add_child(cerrar)

	cerrar.pressed.connect(cerrar_acertijo)

	actualizar_colores()

	actualizar_contador()


# CREAR ESTILOS

func crear_estilo(
	fondo: Color,
	borde: Color
) -> StyleBoxFlat:

	var estilo = StyleBoxFlat.new()

	estilo.bg_color = fondo

	estilo.set_border_width_all(2)

	estilo.border_color = borde

	estilo.set_corner_radius_all(5)

	estilo.content_margin_left = 8
	estilo.content_margin_right = 8
	estilo.content_margin_top = 5
	estilo.content_margin_bottom = 5

	return estilo


# INICIAR SELECCIÓN

func _iniciar_seleccion(celda: Vector2i) -> void:

	if not abierto or resuelto:

		return

	seleccionando = true

	inicio = celda

	final = celda

	actualizar_colores()


# DETECTAR MOVIMIENTO DEL RATÓN

func _process(_delta: float) -> void:

	if not abierto or not seleccionando:

		return

	var raton = interfaz.get_global_mouse_position()

	for celda in botones:

		var boton: Button = botones[celda]

		if boton.get_global_rect().has_point(raton):

			if final != celda:

				final = celda

				actualizar_colores()

			break

	if not Input.is_mouse_button_pressed(
		MOUSE_BUTTON_LEFT
	):

		finalizar_seleccion()


# OBTENER LÍNEA SELECCIONADA

func obtener_linea() -> Array[Vector2i]:

	var linea: Array[Vector2i] = []

	var diferencia = final - inicio

	if (
		diferencia.x != 0
		and diferencia.y != 0
		and abs(diferencia.x) != abs(diferencia.y)
	):

		return linea

	var direccion = Vector2i(
		signi(diferencia.x),
		signi(diferencia.y)
	)

	var longitud = maxi(
		abs(diferencia.x),
		abs(diferencia.y)
	)

	for i in range(longitud + 1):

		linea.append(inicio + direccion * i)

	return linea


# VALIDAR PALABRA

func finalizar_seleccion() -> void:

	var linea = obtener_linea()

	seleccionando = false

	var palabra: String = ""

	for celda in linea:

		palabra += tablero[celda.y][celda.x]

	# PERMITIR SELECCIONAR DESDE AMBOS EXTREMOS

	if palabra not in PALABRAS:

		palabra = palabra.reverse()

	if palabra in PALABRAS:

		if palabra not in encontradas:

			encontradas.append(palabra)

			for celda in linea:

				if celda not in celdas_resueltas:

					celdas_resueltas.append(celda)

			var etiqueta: Label = etiquetas[palabra]

			etiqueta.text = "✓ " + palabra

			etiqueta.add_theme_color_override(
				"font_color", VERDE
			)

	actualizar_colores()

	actualizar_contador()

	if encontradas.size() == PALABRAS.size():

		completar_acertijo()


# ACTUALIZAR COLORES

func actualizar_colores() -> void:

	var linea: Array[Vector2i] = []

	if seleccionando:

		linea = obtener_linea()

	for celda in botones:

		var boton: Button = botones[celda]

		var fondo = Color("#252E3D")

		var borde = Color("#485060")

		var letra = DORADO

		# PALABRA ENCONTRADA

		if celda in celdas_resueltas:

			fondo = Color("#315747")

			borde = VERDE

			letra = VERDE

		# SELECCIÓN ACTUAL

		elif celda in linea:

			fondo = Color("#68552F")

			borde = DORADO

			letra = Color.WHITE

		var estilo = crear_estilo(fondo, borde)

		for estado in [
			"normal",
			"hover",
			"pressed"
		]:

			boton.add_theme_stylebox_override(
				estado, estilo
			)

		for estado in [
			"font_color",
			"font_hover_color",
			"font_pressed_color"
		]:

			boton.add_theme_color_override(
				estado, letra
			)


# ACTUALIZAR CONTADOR

func actualizar_contador() -> void:

	contador.text = "Palabras encontradas: %d/%d" % [
		encontradas.size(),
		PALABRAS.size()
	]


# ABRIR ACERTIJO

func abrir_acertijo() -> void:

	if abierto or resuelto:

		return

	if not GestorEscenas.mision_iniciada:

		return

	jugador = get_tree().get_first_node_in_group(
		"jugador"
	)

	if is_instance_valid(jugador):

		jugador.bloquear_movimiento()

	abierto = true

	interfaz.show()


# CERRAR ACERTIJO

func cerrar_acertijo() -> void:

	abierto = false

	seleccionando = false

	interfaz.hide()

	actualizar_colores()

	if is_instance_valid(jugador):

		jugador.desbloquear_movimiento()


# DETECTAR TECLA ESC

func _input(event: InputEvent) -> void:

	if not abierto:

		return

	if event is InputEventKey:

		if event.pressed and not event.echo:

			if event.keycode == KEY_ESCAPE:

				cerrar_acertijo()

			get_viewport().set_input_as_handled()


# COMPLETAR ACERTIJO

func completar_acertijo() -> void:

	if resuelto:

		return

	resuelto = true

	seleccionando = false

	contador.text = "¡SELLO TEMPORAL DESACTIVADO!"

	contador.add_theme_color_override(
		"font_color", VERDE
	)

	await get_tree().create_timer(1.5).timeout

	cerrar_acertijo()

	if is_instance_valid(anomalia):

		anomalia.resolver_anomalia()

	acertijo_resuelto.emit()
