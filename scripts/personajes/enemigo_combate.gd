
extends CharacterBody2D

signal derrotado

@export var vida_maxima: int = 2
@export var velocidad: float = 85.0
@export var distancia_ataque: float = 35.0
@export var dano: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var vida: int
var jugador: Node2D
var muerto: bool = false
var recibiendo_dano: bool = false


func _ready() -> void:

	vida = vida_maxima

	add_to_group("enemigos_combate")

	sprite.play("idle")


func _physics_process(_delta: float) -> void:

	if muerto:
		return

	if not is_instance_valid(jugador):

		jugador = get_tree().get_first_node_in_group(
			"jugador"
		)

		return

	var combate = get_tree().get_first_node_in_group(
		"sistema_combate"
	)

	if not is_instance_valid(combate):
		return

	if not combate.combate_activo:

		velocity = Vector2.ZERO

		sprite.play("idle")

		return

	var distancia = global_position.distance_to(
		jugador.global_position
	)

	var direccion = global_position.direction_to(
		jugador.global_position
	)

	if distancia > distancia_ataque:

		velocity = direccion * velocidad

		sprite.play("walk")

		if abs(direccion.x) > 0.1:

			sprite.flip_h = direccion.x < 0

	else:

		velocity = Vector2.ZERO

		sprite.play("hammer")

		combate.recibir_dano(dano)

	move_and_slide()


# RECIBIR IMPACTOS

func recibir_dano(cantidad: int = 1) -> void:

	if muerto or recibiendo_dano:
		return

	vida -= cantidad

	if vida <= 0:

		morir()

		return

	recibiendo_dano = true

	sprite.modulate = Color("#FF5555")

	await get_tree().create_timer(0.15).timeout

	sprite.modulate = Color.WHITE

	recibiendo_dano = false


# DERROTAR ENEMIGO

func morir() -> void:

	if muerto:
		return

	muerto = true

	velocity = Vector2.ZERO

	set_physics_process(false)

	collision_layer = 0
	collision_mask = 0

	derrotado.emit()

	var animacion = create_tween()

	animacion.set_parallel(true)

	animacion.tween_property(
		sprite,
		"modulate:a",
		0.0,
		0.3
	)

	animacion.tween_property(
		sprite,
		"scale",
		sprite.scale * 0.5,
		0.3
	)

	await animacion.finished

	queue_free()
