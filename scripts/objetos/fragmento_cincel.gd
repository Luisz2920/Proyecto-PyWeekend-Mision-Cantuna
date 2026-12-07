extends Area2D

@export_range(1, 4) var numero_fragmento: int = 1
@export var textura_fragmento: Texture2D

# Estado del fragmento
@export var disponible: bool = false

# Animacion
@export var amplitud_flotacion: float = 5.0
@export var velocidad_flotacion: float = 2.5
@export var velocidad_pulso: float = 3.0
@export var inclinacion_maxima: float = 5.0

@onready var sprite: Sprite2D = $Fragmento1
@onready var luz: PointLight2D = $PointLight2D
@onready var colision: CollisionShape2D = $CollisionShape2D

var tiempo: float = 0.0
var posicion_sprite: Vector2
var posicion_luz: Vector2
var recogido: bool = false


func _ready() -> void:

	posicion_sprite = sprite.position
	posicion_luz = luz.position

	if textura_fragmento != null:
		sprite.texture = textura_fragmento

	body_entered.connect(_al_entrar)

	var id: String = "fragmento_%d" % numero_fragmento

	# Evitar que aparezca nuevamente
	if GestorEscenas.callejon_completado(numero_fragmento):
		queue_free()
		return

	if Inventario.tiene_objeto(id):
		queue_free()
		return

	# Estado inicial
	if disponible:
		liberar_fragmento()
	else:
		ocultar_fragmento()


func _process(delta: float) -> void:

	if not disponible or recogido:
		return

	tiempo += delta

	# Flotacion
	var flotacion: float = sin(
		tiempo * velocidad_flotacion
	) * amplitud_flotacion

	sprite.position.y = posicion_sprite.y + flotacion
	luz.position.y = posicion_luz.y + flotacion

	# Inclinacion
	sprite.rotation_degrees = sin(
		tiempo * 1.5
	) * inclinacion_maxima

	# Iluminacion pulsante
	luz.energy = 0.8 + sin(
		tiempo * velocidad_pulso
	) * 0.3


func ocultar_fragmento() -> void:

	disponible = false

	sprite.hide()
	luz.enabled = false

	colision.set_deferred("disabled", true)


func liberar_fragmento() -> void:

	if recogido:
		return

	disponible = true

	sprite.show()
	luz.enabled = true

	colision.set_deferred("disabled", false)


func _al_entrar(body: Node2D) -> void:

	if not disponible or recogido:
		return

	if not body.is_in_group("jugador"):
		return

	if not GestorEscenas.mision_iniciada:
		return

	if GestorEscenas.mision_terminada:
		return

	if GestorEscenas.callejon_actual != numero_fragmento:
		return

	if GestorEscenas.callejon_completado(numero_fragmento):
		return

	var id: String = "fragmento_%d" % numero_fragmento

	if Inventario.tiene_objeto(id):
		return

	recogido = true

	# Agregar al inventario
	Inventario.agregar_objeto(
		id,
		"Fragmento %d" % numero_fragmento,
		Inventario.Categoria.MISION,
		1,
		"Una de las cuatro piezas del cincel de Cantuña."
	)

	# Actualizar la mision principal
	GestorEscenas.recoger_fragmento()

	print("Fragmento recuperado: ", numero_fragmento)

	queue_free()
