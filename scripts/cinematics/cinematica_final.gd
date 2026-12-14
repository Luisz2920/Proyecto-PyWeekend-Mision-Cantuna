extends Control

@export var imagen_portal: Texture2D
@export var imagen_habitacion: Texture2D
@export var imagen_computadora: Texture2D
@export var imagen_reloj: Texture2D
@export var imagen_sorpresa: Texture2D

@export var escena_menu: PackedScene

@onready var fondo = $Fondo
@onready var imagen = $ImagenVineta
@onready var nombre = $NombrePersonaje
@onready var dialogo = $TextoDialogo
@onready var aviso = $AvisoContinuar
@onready var destello = $DestelloPortal

var vinetas: Array = []
var indice: int = 0
var cambiando: bool = false
var terminado: bool = false
var creditos_activos: bool = false

var panel_dialogo: ColorRect
var contenedor_creditos: VBoxContainer
var tween_creditos: Tween


func _ready() -> void:

	configurar_interfaz()

	vinetas = [
		{
			"imagen": imagen_portal,
			"personaje": "Robot",
			"texto": "Simulación completada. Regresando al presente."
		},
		{
			"imagen": imagen_habitacion,
			"personaje": "Estudiante",
			"texto": "¡Por fin estamos en casa!"
		},
		{
			"imagen": imagen_computadora,
			"personaje": "Estudiante",
			"texto": "Ahora sí, tengo todo lo necesario para hacer el deber."
		},
		{
			"imagen": imagen_reloj,
			"personaje": "Robot",
			"texto": "Advertencia: son las 7:45 de la mañana. Tus clases están a punto de comenzar."
		},
		{
			"imagen": imagen_sorpresa,
			"personaje": "Estudiante",
			"texto": "¡NOOO! ¡NO HICE EL DEBER!"
		}
	]

	mostrar_vineta()


func configurar_interfaz() -> void:

	set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	fondo.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	fondo.color = Color.BLACK

	imagen.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Panel del diálogo

	panel_dialogo = ColorRect.new()

	add_child(panel_dialogo)

	move_child(
		panel_dialogo,
		nombre.get_index()
	)

	panel_dialogo.color = Color(
		0.02, 0.02, 0.04, 0.92
	)

	posicionar_control(
		panel_dialogo,
		0.0, 0.72, 1.0, 1.0
	)

	panel_dialogo.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Nombre del personaje

	posicionar_control(
		nombre,
		0.04, 0.75, 0.96, 0.81
	)

	nombre.add_theme_font_size_override(
		"font_size", 28
	)

	nombre.add_theme_color_override(
		"font_color",
		Color("#E5C37B")
	)

	# Texto del diálogo

	posicionar_control(
		dialogo,
		0.04, 0.82, 0.96, 0.93
	)

	dialogo.fit_content = false
	dialogo.scroll_active = false

	dialogo.add_theme_font_size_override(
		"normal_font_size", 24
	)

	dialogo.add_theme_color_override(
		"default_color",
		Color.WHITE
	)

	# Aviso para continuar

	posicionar_control(
		aviso,
		0.04, 0.94, 0.96, 0.99
	)

	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	aviso.add_theme_font_size_override(
		"font_size", 18
	)

	aviso.add_theme_color_override(
		"font_color",
		Color("#BFBFBF")
	)

	aviso.text = "Presiona E para continuar"

	# Destello del portal

	destello.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	destello.color = Color.WHITE
	destello.modulate.a = 0.0
	destello.mouse_filter = Control.MOUSE_FILTER_IGNORE

	destello.hide()


func posicionar_control(
	nodo: Control,
	izquierda: float,
	arriba: float,
	derecha: float,
	abajo: float
) -> void:

	nodo.anchor_left = izquierda
	nodo.anchor_top = arriba
	nodo.anchor_right = derecha
	nodo.anchor_bottom = abajo

	nodo.offset_left = 0
	nodo.offset_top = 0
	nodo.offset_right = 0
	nodo.offset_bottom = 0


func mostrar_vineta() -> void:

	if indice >= vinetas.size():
		mostrar_creditos()
		return

	cambiando = true

	var vineta = vinetas[indice]

	imagen.texture = vineta["imagen"]
	nombre.text = vineta["personaje"]
	dialogo.text = vineta["texto"]

	dialogo.visible_ratio = 0.0

	var tween = create_tween()

	tween.tween_property(
		dialogo,
		"visible_ratio",
		1.0,
		0.8
	)

	await tween.finished

	cambiando = false


func _input(event: InputEvent) -> void:

	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if event.keycode != KEY_E:
		return

	get_viewport().set_input_as_handled()

	if terminado:

		regresar_menu()
		return

	if creditos_activos:

		if tween_creditos != null:
			tween_creditos.kill()

		mostrar_pantalla_final()
		return

	if cambiando:
		return

	indice += 1

	mostrar_vineta()


func mostrar_creditos() -> void:

	cambiando = true

	destello.show()
	destello.color = Color.BLACK
	destello.modulate.a = 0.0

	var transicion = create_tween()

	transicion.tween_property(
		destello,
		"modulate:a",
		1.0,
		1.5
	)

	await transicion.finished

	imagen.hide()
	nombre.hide()
	dialogo.hide()
	aviso.hide()
	panel_dialogo.hide()
	destello.hide()

	fondo.color = Color.BLACK

	creditos_activos = true
	cambiando = false

	# Contenedor de créditos

	contenedor_creditos = VBoxContainer.new()

	add_child(contenedor_creditos)

	contenedor_creditos.add_theme_constant_override(
		"separation", 20
	)

	contenedor_creditos.size.x = size.x

	contenedor_creditos.position = Vector2(
		0, size.y
	)

	# Título del videojuego

	agregar_credito(
		"MISIÓN CANTUÑA",
		48,
		Color("#E5C37B")
	)

	agregar_credito(
		"¡NO HICE EL DEBER!",
		34,
		Color("#E5C37B")
	)

	agregar_espacio(50)

	agregar_credito(
		"Desarrollado para PY Weekend",
		26,
		Color.WHITE
	)

	agregar_espacio(60)

	# Equipo

	agregar_credito(
		"EQUIPO DE DESARROLLO",
		32,
		Color("#E5C37B")
	)

	agregar_espacio(20)

	agregar_credito(
		"Luis Gerardo Zambrano Simbaña",
		28,
		Color.WHITE
	)

	agregar_espacio(18)

	agregar_credito(
		"Juan Carlos Alava Vasquez",
		28,
		Color.WHITE
	)

	agregar_credito(
		"Miguel David Ávila Arteaga",
		28,
		Color.WHITE
	)

	agregar_credito(
		"John Luis Macias Garcia",
		28,
		Color.WHITE
	)

	agregar_espacio(70)

	# Profesor

	agregar_credito(
		"AGRADECIMIENTO ESPECIAL",
		32,
		Color("#E5C37B")
	)

	agregar_credito(
		"MSc. Víctor Hugo Cruz Ruiz",
		28,
		Color.WHITE
	)

	agregar_credito(
		"Profesor",
		22,
		Color("#BFBFBF")
	)

	agregar_espacio(70)

	# Universidad

	agregar_credito(
		"ESCUELA SUPERIOR POLITÉCNICA DEL LITORAL",
		26,
		Color("#E5C37B")
	)

	agregar_credito(
		"ESPOL",
		32,
		Color.WHITE
	)

	agregar_espacio(70)

	# Herramientas

	agregar_credito(
		"MOTOR DE DESARROLLO",
		30,
		Color("#E5C37B")
	)

	agregar_credito(
		"Godot Engine",
		28,
		Color.WHITE
	)

	agregar_espacio(40)

	agregar_credito(
		"RECURSOS Y ASISTENCIA CREATIVA",
		30,
		Color("#E5C37B")
	)

	agregar_credito(
		"ChatGPT - OpenAI",
		26,
		Color.WHITE
	)

	agregar_espacio(70)

	# Inspiración

	agregar_credito(
		"INSPIRADO EN",
		30,
		Color("#E5C37B")
	)

	agregar_credito(
		"La leyenda de Cantuña",
		30,
		Color.WHITE
	)

	agregar_credito(
		"Quito, Ecuador",
		24,
		Color("#BFBFBF")
	)

	agregar_espacio(90)

	agregar_credito(
		"¡GRACIAS POR JUGAR!",
		42,
		Color("#E5C37B")
	)

	agregar_espacio(60)

	await get_tree().process_frame

	if not creditos_activos:
		return

	var altura_creditos = contenedor_creditos.size.y

	var distancia = size.y + altura_creditos

	var duracion = distancia / 75.0

	tween_creditos = create_tween()

	tween_creditos.tween_property(
		contenedor_creditos,
		"position:y",
		-altura_creditos,
		duracion
	)

	tween_creditos.finished.connect(
		mostrar_pantalla_final
	)


func agregar_credito(
	texto: String,
	tamano: int,
	color: Color
) -> void:

	var etiqueta = Label.new()

	etiqueta.text = texto

	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	etiqueta.add_theme_font_size_override(
		"font_size",
		tamano
	)

	etiqueta.add_theme_color_override(
		"font_color",
		color
	)

	contenedor_creditos.add_child(etiqueta)


func agregar_espacio(altura: float) -> void:

	var espacio = Control.new()

	espacio.custom_minimum_size.y = altura

	contenedor_creditos.add_child(espacio)


func mostrar_pantalla_final() -> void:

	if terminado:
		return

	creditos_activos = false
	cambiando = false
	terminado = true

	if is_instance_valid(contenedor_creditos):
		contenedor_creditos.queue_free()

	var titulo = Label.new()

	add_child(titulo)

	posicionar_control(
		titulo,
		0.0, 0.25, 1.0, 0.70
	)

	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	titulo.add_theme_font_size_override(
		"font_size", 42
	)

	titulo.add_theme_color_override(
		"font_color",
		Color("#E5C37B")
	)

	titulo.text = "MISIÓN CANTUÑA\n¡NO HICE EL DEBER!\n\nFIN"

	var mensaje = Label.new()

	add_child(mensaje)

	posicionar_control(
		mensaje,
		0.0, 0.85, 1.0, 0.95
	)

	mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	mensaje.add_theme_font_size_override(
		"font_size", 22
	)

	if escena_menu != null:

		mensaje.text = "Presiona E para regresar al menú principal"

	else:

		mensaje.text = "¡Gracias por jugar!"

	titulo.modulate.a = 0.0
	mensaje.modulate.a = 0.0

	var aparicion = create_tween()

	aparicion.set_parallel(true)

	aparicion.tween_property(
		titulo,
		"modulate:a",
		1.0,
		1.5
	)

	aparicion.tween_property(
		mensaje,
		"modulate:a",
		1.0,
		1.5
	)


func regresar_menu() -> void:

	if escena_menu == null:
		return

	get_tree().change_scene_to_packed(
		escena_menu
	)
