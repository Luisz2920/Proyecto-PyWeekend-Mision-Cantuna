
extends Area2D

signal simbolo_activado(numero: int)

@export var numero_simbolo: int = 1
@export var textura_apagada: Texture2D
@export var textura_activada: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

var jugador_cerca: bool = false
var activado: bool = false


func _ready() -> void:
	if textura_apagada != null:
		sprite.texture = textura_apagada

	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)


func _al_entrar(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = true


func _al_salir(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false


func _unhandled_input(event: InputEvent) -> void:
	if jugador_cerca and not activado:
		if event.is_action_pressed("interactuar") and not event.is_echo():
			activar()
			get_viewport().set_input_as_handled()


func activar() -> void:
	activado = true
	sprite.texture = textura_activada
	simbolo_activado.emit(numero_simbolo)
	print("Símbolo activado: ", numero_simbolo)


func reiniciar() -> void:
	activado = false
	sprite.texture = textura_apagada
