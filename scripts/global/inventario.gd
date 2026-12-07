
extends Node

signal inventario_actualizado

enum Categoria {
	MISION,
	ACERTIJO,
	TECNOLOGIA
}

var objetos: Dictionary = {}


# Agregar un objeto
func agregar_objeto(
	id: String,
	nombre: String,
	categoria: Categoria,
	cantidad: int = 1,
	descripcion: String = ""
) -> void:

	if cantidad <= 0:
		return

	if objetos.has(id):

		objetos[id]["cantidad"] += cantidad

	else:

		objetos[id] = {
			"nombre": nombre,
			"categoria": categoria,
			"cantidad": cantidad,
			"descripcion": descripcion
		}

	inventario_actualizado.emit()

	print("Objeto obtenido: ", nombre)


# Comprobar si tenemos un objeto
func tiene_objeto(
	id: String,
	cantidad: int = 1
) -> bool:

	if not objetos.has(id):
		return false

	return objetos[id]["cantidad"] >= cantidad


# Eliminar o consumir un objeto
func quitar_objeto(
	id: String,
	cantidad: int = 1
) -> bool:

	if cantidad <= 0:
		return false

	if not tiene_objeto(id, cantidad):
		return false

	objetos[id]["cantidad"] -= cantidad

	if objetos[id]["cantidad"] <= 0:
		objetos.erase(id)

	inventario_actualizado.emit()

	return true


# Consultar cantidad de un objeto
func obtener_cantidad(id: String) -> int:

	if objetos.has(id):
		return objetos[id]["cantidad"]

	return 0


# Obtener todos los objetos
func obtener_objetos() -> Dictionary:

	return objetos.duplicate(true)


# Obtener objetos por categoria
func obtener_por_categoria(
	categoria: Categoria
) -> Dictionary:

	var resultado: Dictionary = {}

	for id in objetos:

		if objetos[id]["categoria"] == categoria:
			resultado[id] = objetos[id].duplicate(true)

	return resultado


# Reiniciar inventario
func reiniciar() -> void:

	objetos.clear()

	inventario_actualizado.emit()
