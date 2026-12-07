
extends CharacterBody2D

enum Tipo {
	CONSTRUCTOR,
	TRANSPORTISTA,
	ESCULTOR,
	INQUIETO,
	ALBANIL
}

@export var tipo: Tipo = Tipo.CONSTRUCTOR
@export var velocidad: float = 45.0
@export var distancia_recorrido: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var posicion_inicial: Vector2
var direccion: float = 1.0
var tiempo: float = 0.0
var saltando: bool = false


func _ready() -> void:

	posicion_inicial = global_position
	tiempo = randf_range(1.0, 4.0)

	match tipo:

		Tipo.CONSTRUCTOR:
			sprite.play("hammer")

		Tipo.TRANSPORTISTA:
			sprite.play("carry")

		Tipo.ESCULTOR:
			sprite.play("chisel")

		Tipo.INQUIETO:
			sprite.play("walk")

		Tipo.ALBANIL:
			sprite.play("build")

	sprite.frame_progress = randf()


func _physics_process(delta: float) -> void:

	match tipo:

		Tipo.TRANSPORTISTA:
			mover_diablillo(delta)

		Tipo.INQUIETO:
			comportamiento_inquieto(delta)


func mover_diablillo(delta: float) -> void:

	if global_position.x >= posicion_inicial.x + distancia_recorrido:
		direccion = -1.0

	elif global_position.x <= posicion_inicial.x - distancia_recorrido:
		direccion = 1.0

	velocity = Vector2(direccion * velocidad, 0)

	sprite.flip_h = direccion < 0

	var colision = move_and_collide(velocity * delta)

	if colision:
		direccion *= -1.0


func comportamiento_inquieto(delta: float) -> void:

	tiempo -= delta

	if tiempo <= 0:

		saltando = not saltando

		if saltando:
			sprite.play("celebrate")
			tiempo = randf_range(1.0, 2.0)

		else:
			sprite.play("walk")
			tiempo = randf_range(2.0, 5.0)

	if saltando:
		velocity = Vector2.ZERO

	else:
		mover_diablillo(delta)
