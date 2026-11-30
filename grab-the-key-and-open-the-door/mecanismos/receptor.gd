class_name Receptor
extends RefCounted
## Junta varias fuentes (llave, liana...) en un solo encendido o apagado: está activo mientras lo
## esté al menos una.
##
## Una fuente es cualquier nodo con la señal activacion_cambio(activo: bool).

## Se emite solo cuando el conjunto pasa de apagado a encendido o al revés.
signal cambio(activo: bool)

## true mientras al menos una fuente está activa.
var activo := false

## Fuentes activas en este momento.
var _activas: Array[Node] = []


func conectar(fuentes: Array[Node]) -> void:
	for fuente in fuentes:
		fuente.connect(&"activacion_cambio", _on_activacion_cambio.bind(fuente))


func _on_activacion_cambio(fuente_activa: bool, fuente: Node) -> void:
	_activas.erase(fuente)
	if fuente_activa:
		_activas.append(fuente)

	var ahora := not _activas.is_empty()
	if ahora != activo:
		activo = ahora
		cambio.emit(activo)
