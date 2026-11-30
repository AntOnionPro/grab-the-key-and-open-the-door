class_name CapaAlterna
extends TileMapLayer
## Tiles que cambian entre sólidos y fantasma cuando se activa alguna de sus fuentes. Sirve para
## bloques que aparecen o desaparecen y para rejas.
##
## Se pinta en el editor como cualquier capa de tiles. Nunca se vuelve sólida con el jugador
## adentro: espera a que los tiles queden libres.

## Grupo de los cuerpos que no deben quedar atrapados. Cada uno tiene un hijo Colision rectangular.
const GRUPO_OCUPANTES := &"ocupantes"
## Opacidad de los tiles mientras son fantasma.
const OPACIDAD_FANTASMA := 0.5
## Píxeles que se recortan por lado al revisar si hay alguien adentro, para que no cuente quien
## solo está parado encima o pegado a un lado.
const MARGEN := 0.5

## Nodos que la activan: cualquiera con la señal activacion_cambio (llave, liana...).
@export var activadores: Array[Node] = []
## true si es sólida mientras está apagada; al activarse cambia al otro estado.
@export var solida_al_inicio := true
## Segundos que tarda en volver a su estado inicial después de que se apaga la última fuente.
@export var retardo_apagado: float = 0.0

## Segundos que faltan para volver al estado inicial.
var _espera := 0.0
var _receptor := Receptor.new()


func _ready() -> void:
	_receptor.cambio.connect(_on_receptor_cambio)
	_receptor.conectar(activadores)
	_aplicar(solida_al_inicio)


func _physics_process(delta: float) -> void:
	if not _receptor.activo:
		_espera = maxf(_espera - delta, 0.0)

	var activada := _receptor.activo or _espera > 0.0
	var solida := solida_al_inicio != activada
	if solida == collision_enabled:
		return
	if solida and _hay_alguien_adentro():
		return
	_aplicar(solida)


func _aplicar(solida: bool) -> void:
	collision_enabled = solida
	self_modulate.a = 1.0 if solida else OPACIDAD_FANTASMA


func _hay_alguien_adentro() -> bool:
	for nodo in get_tree().get_nodes_in_group(GRUPO_OCUPANTES):
		var colision := nodo.get_node("Colision") as CollisionShape2D
		var tamano := (colision.shape as RectangleShape2D).size
		var zona := Rect2(colision.global_position - tamano / 2.0, tamano).grow(-MARGEN)
		var desde := local_to_map(to_local(zona.position))
		var hasta := local_to_map(to_local(zona.end))
		for x in range(desde.x, hasta.x + 1):
			for y in range(desde.y, hasta.y + 1):
				if get_cell_source_id(Vector2i(x, y)) != -1:
					return true
	return false


func _on_receptor_cambio(activo: bool) -> void:
	if not activo:
		_espera = retardo_apagado
