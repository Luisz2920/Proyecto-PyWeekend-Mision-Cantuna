
extends CanvasLayer

signal mision_iniciada
signal mision_completada

@onready var panel: Panel = $PanelMision
@onready var titulo: Label = $PanelMision/TituloMision
@onready var nombre: Label = $PanelMision/NombreMision
@onready var objetivo: Label = $PanelMision/ObjetivoMision

var mision_activa: bool = false
var mision_terminada: bool = false

var fragmentos_recogidos: int = 0
var fragmentos_necesarios: int = 4


func _ready() -> void:

	panel.hide()

	GestorEscenas.progreso_actualizado.connect(sincronizar_mision)

	sincronizar_mision()


func iniciar_mision() -> void:

	if GestorEscenas.mision_iniciada:
		return

	GestorEscenas.iniciar_mision()

	mision_iniciada.emit()


func recoger_fragmento() -> void:

	GestorEscenas.recoger_fragmento()


func sincronizar_mision() -> void:

	var estaba_terminada = mision_terminada

	mision_activa = (
		GestorEscenas.mision_iniciada
		and not GestorEscenas.mision_terminada
	)

	mision_terminada = GestorEscenas.mision_terminada

	fragmentos_recogidos = GestorEscenas.fragmentos_recogidos
	fragmentos_necesarios = GestorEscenas.fragmentos_necesarios

	if not GestorEscenas.mision_iniciada:
		panel.hide()
		return

	nombre.text = "El pacto de Cantuña"

	panel.show()

	if mision_terminada:

		completar_mision()

		if not estaba_terminada:
			mision_completada.emit()

	else:

		titulo.text = "MISIÓN PRINCIPAL"
		objetivo.modulate = Color.WHITE

		actualizar_objetivo()


func actualizar_objetivo() -> void:

	objetivo.text = "Fragmentos del cincel: %d/%d" % [
		fragmentos_recogidos,
		fragmentos_necesarios
	]


func completar_mision() -> void:

	mision_activa = false
	mision_terminada = true

	titulo.text = "MISIÓN COMPLETADA"
	objetivo.text = "Regresa con Cantuña"

	objetivo.modulate = Color("#8FE09A")


func ocultar_mision() -> void:

	panel.hide()
