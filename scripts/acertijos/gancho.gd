
extends Area2D

signal campana_sonada

@onready var campana_instalada: Sprite2D = $CampanaInstalada
@onready var colision_campana: CollisionShape2D = $ColisionCampana/CollisionShape2D
@onready var sonido_campana: AudioStreamPlayer2D = $SonidoCampana

@onready var guardian = get_node_or_null("../Guardian")

var jugador_cerca: bool = false
var instalada: bool = false
var sonando: bool = false
var sistema_inventario: Node = null


func _ready() -> void:

	campana_instalada.hide()
	colision_campana.set_deferred("disabled", true)

	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)

	call_deferred("_conectar_sistemas")


func _conectar_sistemas() -> void:

	var escena = get_tree().current_scene

	sistema_inventario = escena.get_node_or_null("SistemaInventario")

	if sistema_inventario != null:
		sistema_inventario.objeto_usado.connect(_al_usar_objeto)

	var anomalia = escena.get_node_or_null("AnomaliaTemporal")

	# Conectar la campana con el guardián
	if guardian != null:

		campana_sonada.connect(guardian.distraer)

		# Resolver la anomalía cuando llegue al destino
		if is_instance_valid(anomalia):
			guardian.distraccion_completada.connect(
				anomalia.resolver_anomalia
			)

	else:
		push_warning("No se encontró al Guardian")


# DETECTAR AL JUGADOR

func _al_entrar(body: Node2D) -> void:

	if body.is_in_group("jugador"):
		jugador_cerca = true
		print("Gancho dentro del alcance")


func _al_salir(body: Node2D) -> void:

	if body.is_in_group("jugador"):
		jugador_cerca = false


# UTILIZAR OBJETO DEL INVENTARIO

func _al_usar_objeto(id: String) -> void:

	if id != "campana_con_cuerda":
		return

	if instalar_campana():

		if sistema_inventario != null:
			sistema_inventario.cerrar_inventario()


# INSTALAR LA CAMPANA

func instalar_campana() -> bool:

	if not jugador_cerca or instalada:
		return false

	if not Inventario.tiene_objeto("campana_con_cuerda"):
		return false

	Inventario.quitar_objeto("campana_con_cuerda")

	instalada = true

	campana_instalada.show()
	colision_campana.set_deferred("disabled", false)

	print("Campana instalada correctamente")

	return true


# INTERACTUAR CON LA CAMPANA

func _unhandled_input(event: InputEvent) -> void:

	if not jugador_cerca or not instalada or sonando:
		return

	if sistema_inventario != null:
		if sistema_inventario.abierto:
			return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		get_viewport().set_input_as_handled()

		hacer_sonar_campana()


# SONIDO Y ANIMACIÓN DE LA CAMPANA

func hacer_sonar_campana() -> void:

	sonando = true

	sonido_campana.play()

	# Distraer al guardián al escuchar la campana
	campana_sonada.emit()

	var animacion = create_tween()

	animacion.tween_property(
		campana_instalada, "rotation_degrees", 12.0, 0.18
	)

	animacion.tween_property(
		campana_instalada, "rotation_degrees", -12.0, 0.35
	)

	animacion.tween_property(
		campana_instalada, "rotation_degrees", 8.0, 0.30
	)

	animacion.tween_property(
		campana_instalada, "rotation_degrees", -5.0, 0.25
	)

	animacion.tween_property(
		campana_instalada, "rotation_degrees", 2.0, 0.20
	)

	animacion.tween_property(
		campana_instalada, "rotation_degrees", 0.0, 0.20
	)

	await animacion.finished

	sonando = false

	print("La campana ha sonado")
