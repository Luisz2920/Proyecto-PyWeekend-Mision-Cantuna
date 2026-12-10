extends CanvasLayer

signal objeto_usado(id: String)
signal objetos_combinados(id_1: String, id_2: String)

@onready var fondo: ColorRect = $FondoOscuro
@onready var panel: Panel = $PanelInventario

@onready var titulo_mision: Label = $PanelInventario/TituloMision

@onready var objetos_mision: GridContainer = $PanelInventario/ObjetosMision
@onready var objetos_acertijos: GridContainer = $PanelInventario/ObjetosAcertijos
@onready var objetos_inventos: GridContainer = $PanelInventario/ObjetosInventos

@onready var descripcion: RichTextLabel = $PanelInventario/DescripcionObjeto

@onready var boton_cerrar: Button = $PanelInventario/BotonCerrar
@onready var boton_usar: Button = $PanelInventario/BotonUsar
@onready var boton_combinar: Button = $PanelInventario/BotonCombinar

var abierto: bool = false
var objeto_seleccionado: String = ""
var primer_objeto: String = ""
var combinando: bool = false

var jugador: Node = null
var proceso_jugador: bool = true

const COLOR_DORADO = Color("#E5C37B")
const COLOR_BORDE = Color("#786440")
const COLOR_CASILLA = Color("#202838")
const COLOR_SELECCION = Color("#51442E")

const TEXTURA_CAMPANA_CUERDA = preload(
	"res://assets/acertijos/callejon_02/campana_con_cuerda.png"
)

const INVENTOS = [
	["farol", "Farol"],
	["escaner", "Escáner"],
	["magnetico", "Magnético"],
	["gravedad", "Gravedad"],
	["temporal", "Temporal"]
]


func _ready() -> void:

	layer = 10

	boton_cerrar.pressed.connect(cerrar_inventario)
	boton_usar.pressed.connect(usar_objeto)
	boton_combinar.pressed.connect(iniciar_combinacion)

	Inventario.inventario_actualizado.connect(actualizar_inventario)

	fondo.hide()
	panel.hide()

	boton_usar.disabled = true
	boton_combinar.disabled = true

	# El farol está disponible desde el principio

	if not Inventario.tiene_objeto("farol"):

		Inventario.agregar_objeto(
			"farol",
			"Farol",
			Inventario.Categoria.TECNOLOGIA,
			1,
			"Permite iluminar lugares oscuros. Presiona F para aumentar su iluminación."
		)

	actualizar_inventario()


# ABRIR Y CERRAR CON LA TECLA I

func _input(event: InputEvent) -> void:

	if event is InputEventKey:

		if event.pressed and not event.echo:

			if event.physical_keycode == KEY_I:

				if abierto:
					cerrar_inventario()
				else:
					abrir_inventario()

				get_viewport().set_input_as_handled()


func abrir_inventario() -> void:

	var dialogo = get_parent().get_node_or_null("SistemaDialogo")

	if dialogo != null:

		if dialogo.dialogo_activo:
			return

	abierto = true

	fondo.show()
	panel.show()

	jugador = get_tree().get_first_node_in_group("jugador")

	if is_instance_valid(jugador):

		proceso_jugador = jugador.is_physics_processing()

		jugador.set_physics_process(false)

		if jugador is CharacterBody2D:
			jugador.velocity = Vector2.ZERO

		var sprite = jugador.get_node_or_null("AnimatedSprite2D")

		if sprite != null:
			sprite.play("idle")

	actualizar_inventario()


func cerrar_inventario() -> void:

	if not abierto:
		return

	abierto = false

	fondo.hide()
	panel.hide()

	objeto_seleccionado = ""
	primer_objeto = ""
	combinando = false

	if is_instance_valid(jugador):
		jugador.set_physics_process(proceso_jugador)


# ACTUALIZAR TODAS LAS CASILLAS

func actualizar_inventario() -> void:

	limpiar_cuadricula(objetos_mision)
	limpiar_cuadricula(objetos_acertijos)
	limpiar_cuadricula(objetos_inventos)

	var misiones: Dictionary = Inventario.obtener_por_categoria(
		Inventario.Categoria.MISION
	)

	var acertijos: Dictionary = Inventario.obtener_por_categoria(
		Inventario.Categoria.ACERTIJO
	)

	var tecnologias: Dictionary = Inventario.obtener_por_categoria(
		Inventario.Categoria.TECNOLOGIA
	)

	# Fragmentos del cincel

	var total_fragmentos: int = 0

	for id in misiones:
		total_fragmentos += int(misiones[id]["cantidad"])

	titulo_mision.text = "FRAGMENTOS DEL CINCEL · %d/4" % total_fragmentos

	# Crear cuatro casillas de misión

	for i in range(4):

		var id: String = "fragmento_%d" % (i + 1)

		if misiones.has(id):

			crear_casilla(
				objetos_mision,
				id,
				misiones[id]["nombre"],
				misiones[id]["cantidad"],
				true
			)

		else:

			crear_casilla(
				objetos_mision,
				"",
				"Fragmento " + str(i + 1) + "\nBloqueado",
				0,
				false
			)

	# Crear seis casillas de acertijos

	var ids_acertijos: Array = acertijos.keys()

	for i in range(6):

		if i < ids_acertijos.size():

			var id: String = str(ids_acertijos[i])

			crear_casilla(
				objetos_acertijos,
				id,
				acertijos[id]["nombre"],
				acertijos[id]["cantidad"],
				true
			)

		else:

			crear_casilla(
				objetos_acertijos,
				"",
				"Vacío",
				0,
				false
			)

	# Crear cinco casillas de inventos

	for invento in INVENTOS:

		var id: String = invento[0]
		var nombre: String = invento[1]

		if tecnologias.has(id):

			crear_casilla(
				objetos_inventos,
				id,
				nombre,
				1,
				true
			)

		else:

			crear_casilla(
				objetos_inventos,
				"",
				nombre + "\nBloqueado",
				0,
				false
			)

	actualizar_descripcion()


# ELIMINAR CASILLAS ANTERIORES

func limpiar_cuadricula(contenedor: GridContainer) -> void:

	for hijo in contenedor.get_children():

		contenedor.remove_child(hijo)
		hijo.queue_free()


# CREAR UNA CASILLA AUTOMÁTICAMENTE

func crear_casilla(
	contenedor: GridContainer,
	id: String,
	nombre: String,
	cantidad: int,
	disponible: bool
) -> void:

	var casilla = Button.new()

	casilla.custom_minimum_size = Vector2(0, 70)

	casilla.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	casilla.focus_mode = Control.FOCUS_NONE

	casilla.add_theme_font_size_override("font_size", 16)

	casilla.text = nombre

	if cantidad > 1:
		casilla.text += "\nx" + str(cantidad)

	casilla.disabled = not disponible

	# Estilo normal

	var normal = crear_estilo(
		COLOR_CASILLA,
		COLOR_BORDE
	)

	# Estilo al pasar el ratón

	var hover = crear_estilo(
		COLOR_SELECCION,
		COLOR_DORADO
	)

	# Estilo al presionar

	var pressed = crear_estilo(
		Color("#786440"),
		COLOR_DORADO
	)

	# Estilo bloqueado

	var disabled = crear_estilo(
		Color("#19202D"),
		Color("#414957")
	)

	if id != "" and (
		id == objeto_seleccionado or id == primer_objeto
	):
		normal = hover

	casilla.add_theme_stylebox_override("normal", normal)
	casilla.add_theme_stylebox_override("hover", hover)
	casilla.add_theme_stylebox_override("pressed", pressed)
	casilla.add_theme_stylebox_override("disabled", disabled)

	casilla.add_theme_color_override(
		"font_color",
		COLOR_DORADO
	)

	casilla.add_theme_color_override(
		"font_hover_color",
		COLOR_DORADO
	)

	casilla.add_theme_color_override(
		"font_pressed_color",
		COLOR_DORADO
	)

	casilla.add_theme_color_override(
		"font_disabled_color",
		Color("#78808F")
	)

	contenedor.add_child(casilla)

	if disponible:

		casilla.pressed.connect(
			seleccionar_objeto.bind(id)
		)


# CREAR ESTILO DE LAS CASILLAS

func crear_estilo(
	fondo_color: Color,
	borde_color: Color
) -> StyleBoxFlat:

	var estilo = StyleBoxFlat.new()

	estilo.bg_color = fondo_color
	estilo.border_color = borde_color

	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(5)

	return estilo


# SELECCIONAR UN OBJETO

func seleccionar_objeto(id: String) -> void:

	if not Inventario.tiene_objeto(id):
		return

	if combinando:

		if id == primer_objeto:

			descripcion.text = "Selecciona un objeto diferente."

			return

		var id_anterior: String = primer_objeto

		combinando = false
		primer_objeto = ""
		objeto_seleccionado = ""

		if combinar_objetos(id_anterior, id):

			objeto_seleccionado = "campana_con_cuerda"

			actualizar_inventario()

			objetos_combinados.emit(id_anterior, id)

			descripcion.text = (
				"[color=#E5C37B][b]"
				+ "¡Combinación exitosa!"
				+ "[/b][/color]\n"
				+ "Has creado una campana con cuerda."
			)

		else:

			actualizar_inventario()

			descripcion.text = "Estos objetos no se pueden combinar."

		return

	objeto_seleccionado = id

	actualizar_inventario()


# MOSTRAR INFORMACIÓN DEL OBJETO

func actualizar_descripcion() -> void:

	var objetos: Dictionary = Inventario.obtener_objetos()

	if combinando:

		descripcion.text = "Selecciona el segundo objeto que deseas combinar."

		boton_usar.disabled = true
		boton_combinar.disabled = false
		boton_combinar.text = "CANCELAR"

		return

	boton_combinar.text = "COMBINAR"

	if not objetos.has(objeto_seleccionado):

		objeto_seleccionado = ""

		descripcion.text = "Selecciona un objeto del inventario."

		boton_usar.disabled = true
		boton_combinar.disabled = true

		return

	var objeto: Dictionary = objetos[objeto_seleccionado]

	descripcion.text = (
		"[color=#E5C37B][b]"
		+ str(objeto["nombre"])
		+ "[/b][/color]\n"
		+ str(objeto["descripcion"])
	)

	var categoria: int = objeto["categoria"]

	boton_usar.disabled = (
		categoria == Inventario.Categoria.MISION
	)

	boton_combinar.disabled = (
		categoria != Inventario.Categoria.ACERTIJO
	)


# USAR OBJETO

func usar_objeto() -> void:

	if not Inventario.tiene_objeto(objeto_seleccionado):
		return

	if objeto_seleccionado == "farol":

		var robot = get_parent().get_node_or_null("RobotFarol")

		if robot != null:

			robot.iluminando = not robot.iluminando

			cerrar_inventario()

			return

	objeto_usado.emit(objeto_seleccionado)

	descripcion.text = "Este objeto debe utilizarse en el lugar adecuado."


# INICIAR COMBINACIÓN DE OBJETOS

func iniciar_combinacion() -> void:

	if combinando:

		combinando = false
		primer_objeto = ""

		actualizar_inventario()

		return

	if not Inventario.tiene_objeto(objeto_seleccionado):
		return

	primer_objeto = objeto_seleccionado
	combinando = true

	actualizar_inventario()


# RECETAS DE COMBINACIÓN

func combinar_objetos(id_1: String, id_2: String) -> bool:

	# RECETA 1: CAMPANA + CUERDA

	var receta_correcta: bool = (
		(id_1 == "campana" and id_2 == "cuerda")
		or
		(id_1 == "cuerda" and id_2 == "campana")
	)

	if not receta_correcta:
		return false

	if not Inventario.tiene_objeto("campana"):
		return false

	if not Inventario.tiene_objeto("cuerda"):
		return false

	# Eliminar los objetos originales

	Inventario.quitar_objeto("campana")
	Inventario.quitar_objeto("cuerda")

	# Agregar el nuevo objeto

	Inventario.agregar_objeto(
		"campana_con_cuerda",
		"Campana con cuerda",
		Inventario.Categoria.ACERTIJO,
		1,
		"Una campana antigua atada a una cuerda resistente. Podría colgarse de algún gancho."
	)

	print("Combinación exitosa: Campana con cuerda")

	return true
