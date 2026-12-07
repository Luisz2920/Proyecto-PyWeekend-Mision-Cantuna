extends PointLight2D

@export var energia_base: float = 1.5
@export var amplitud: float = 0.4
@export var velocidad_pulso: float = 3.0

var tiempo: float = 0.0


func _process(delta: float) -> void:
	tiempo += delta

	energy = energia_base + sin(
		tiempo * velocidad_pulso
	) * amplitud
