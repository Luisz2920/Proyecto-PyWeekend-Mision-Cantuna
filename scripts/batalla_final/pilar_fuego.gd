extends Area2D

signal jugador_golpeado

@export var tiempo_aviso: float = 0.8
@export var duracion: float = 2.0

var activo: bool = false

@onready var sprite = $AnimatedSprite2D
@onready var temporizador = $Timer


func _ready() -> void:
	body_entered.connect(_al_tocar)
	temporizador.timeout.connect(queue_free)

	sprite.play("fuego")

	# Advertencia antes del ataque
	sprite.modulate.a = 0.25

	await get_tree().create_timer(tiempo_aviso).timeout

	# Activar el fuego
	sprite.modulate.a = 1.0
	activo = true

	for cuerpo in get_overlapping_bodies():
		_al_tocar(cuerpo)

	temporizador.start(duracion)


func _al_tocar(body: Node2D) -> void:
	if not activo:
		return

	if body.is_in_group("jugador"):
		jugador_golpeado.emit()
