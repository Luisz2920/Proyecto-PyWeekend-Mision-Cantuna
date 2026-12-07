extends Control

@export_file("*.tscn") var escena_siguiente: String = "res://scenes/levels/plaza_san_francisco.tscn"

@onready var imagen_vineta: TextureRect = $ImagenVineta
@onready var etiqueta_personaje: Label = $PanelDialogo/MarginContainer/VBoxContainer/EtiquetaPersonaje
@onready var texto_dialogo: RichTextLabel = $PanelDialogo/MarginContainer/VBoxContainer/TextoDialogo
@onready var etiqueta_aviso: Label = $EtiquetaAviso
@onready var destello_portal: ColorRect = $DestelloPortal

var vinetas: Array[Dictionary] = [
	{
		"personaje": "NOCHE DE ENTREGA",
		"texto": "Es la noche antes de la entrega del proyecto universitario y sigues atascado buscando información sobre las leyendas del Ecuador.",
		"destello": false
	},
	{
		"personaje": "ESTUDIANTE",
		"texto": "A ver, prototipo... muéstrame una simulación realista de la leyenda de Cantuña.",
		"destello": false
	},
	{
		"personaje": "PROTOTIPO",
		"texto": "[color=cyan]Inmersión ejecutada: Quito, año 1535.[/color] [color=orange]Salto sin calibrar: 4 anomalías temporales detectadas.[/color]",
		"destello": true
	},
	{
		"personaje": "CAMUFLAJE COLONIAL",
		"texto": "Activando protocolo de camuflaje: vestimenta colonial para el joven y chasis de farol para el robot para no levantar sospechas.",
		"destello": false
	},
	{
		"personaje": "CANTUÑA",
		"texto": "¡Chsh! ¡No le cuenten a nadie lo que acaban de ver en los andamios...! ¡Ayúdenme a recuperar las 4 piezas de mi cincel!",
		"destello": false
	}
]

var indice_actual: int = 0
var escribiendo: bool = false
var cambiando_escena: bool = false
var tween_texto: Tween


func _ready() -> void:
	print("Cinemática iniciada correctamente")

	set_process_input(true)

	destello_portal.modulate.a = 0.0
	destello_portal.mouse_filter = Control.MOUSE_FILTER_IGNORE

	texto_dialogo.bbcode_enabled = true

	cargar_vineta(0)


func _input(event: InputEvent) -> void:

	if cambiando_escena:
		return

	var clic_izquierdo: bool = (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
	)

	var tecla_avanzar: bool = (
		event.is_action_pressed("ui_accept")
	)

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			tecla_avanzar = true

	if not tecla_avanzar and not clic_izquierdo:
		return

	print("Entrada detectada. Viñeta actual: ", indice_actual + 1)

	get_viewport().set_input_as_handled()

	if escribiendo:

		if tween_texto and tween_texto.is_valid():
			tween_texto.kill()

		texto_dialogo.visible_ratio = 1.0
		escribiendo = false
		etiqueta_aviso.visible = true

		print("Texto completado")

	else:

		indice_actual += 1

		if indice_actual < vinetas.size():
			cargar_vineta(indice_actual)
		else:
			ir_a_siguiente_escena()


func cargar_vineta(indice: int) -> void:

	print("Cargando viñeta: ", indice + 1)

	var datos: Dictionary = vinetas[indice]

	etiqueta_personaje.text = datos["personaje"]

	texto_dialogo.text = datos["texto"]
	texto_dialogo.visible_ratio = 0.0

	escribiendo = true
	etiqueta_aviso.visible = false

	var ruta_img: String = "res://assets/comic/vineta_%d.jpeg" % (indice + 1)

	if ResourceLoader.exists(ruta_img):
		imagen_vineta.texture = load(ruta_img)
	else:
		push_error("No se encontró la imagen: " + ruta_img)

	if datos.get("destello", false):
		activar_destello()

	if tween_texto and tween_texto.is_valid():
		tween_texto.kill()

	var duracion: float = maxf(
		0.7,
		float(datos["texto"].length()) * 0.025
	)

	tween_texto = create_tween()

	tween_texto.tween_property(
		texto_dialogo,
		"visible_ratio",
		1.0,
		duracion
	)

	tween_texto.finished.connect(func() -> void:
		escribiendo = false
		etiqueta_aviso.visible = true
		print("Viñeta lista para avanzar")
	)


func activar_destello() -> void:

	var tween_flash: Tween = create_tween()

	tween_flash.tween_property(
		destello_portal,
		"modulate:a",
		0.9,
		0.15
	)

	tween_flash.tween_property(
		destello_portal,
		"modulate:a",
		0.0,
		0.45
	)


func ir_a_siguiente_escena() -> void:

	if cambiando_escena:
		return

	cambiando_escena = true

	print("Cinemática finalizada")
	print("Cargando escena: ", escena_siguiente)

	var tween_salida: Tween = create_tween()

	tween_salida.tween_property(
		destello_portal,
		"modulate:a",
		1.0,
		0.4
	)

	await tween_salida.finished

	if ResourceLoader.exists(escena_siguiente):

		var resultado = get_tree().change_scene_to_file(escena_siguiente)

		if resultado != OK:
			push_error("No se pudo cargar la plaza. Error: " + str(resultado))
			cambiando_escena = false
			destello_portal.modulate.a = 0.0
			indice_actual = vinetas.size() - 1

	else:

		push_error("No existe la escena: " + escena_siguiente)
		cambiando_escena = false
		destello_portal.modulate.a = 0.0
		indice_actual = vinetas.size() - 1
