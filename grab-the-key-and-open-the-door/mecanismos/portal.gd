@tool
class_name Portal
extends Area2D
## Portal: lleva al jugador o a un bloque a su portal de destino, a la misma altura sobre la base y
## con la misma velocidad y dirección. Quien llega no regresa hasta que sale del portal.
##
## El origen de la escena está en la base, para colocarlo sobre el suelo.

## Ancho del portal, en píxeles.
const ANCHO := 12.0

## Portal al que lleva. Para que sea de ida y vuelta, el otro tiene que apuntar a este. Vacío, es
## solo de salida y se dibuja hueco.
@export var destino: Portal
## Alto del portal, en píxeles. Conviene que sea igual al de su destino.
@export var alto: float = 32.0:
	set(valor):
		alto = valor
		queue_redraw()
## Color del portal; es el que indica cuál es su pareja.
@export var color := Color(0.4, 0.8, 1.0):
	set(valor):
		color = valor
		queue_redraw()

## Cuerpos que están dentro y todavía se pueden llevar.
var _dentro: Array[Node2D] = []
## Cuerpos que llegaron por este portal y aún no salen de él.
var _recien_llegados: Array[Node2D] = []

@onready var _colision: CollisionShape2D = $Colision


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	# La forma se crea aquí con el alto de este portal: la del .tscn la comparten todos.
	var forma := RectangleShape2D.new()
	forma.size = Vector2(ANCHO, alto)
	_colision.shape = forma
	_colision.position = Vector2(0.0, -alto / 2.0)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or destino == null:
		return

	for cuerpo in _dentro.duplicate():
		var jugador := cuerpo as Jugador
		# Colgado de una liana no viaja: se lo lleva en cuanto se suelta, si sigue dentro.
		if jugador != null and jugador.esta_colgado():
			continue
		_dentro.erase(cuerpo)
		destino.recibir(cuerpo, cuerpo.global_position.y - global_position.y)


func _draw() -> void:
	var zona := Rect2(-ANCHO / 2.0, -alto, ANCHO, alto)
	if destino != null:
		draw_rect(zona, Color(color, 0.35))
	draw_rect(zona.grow(-0.5), color, false, 1.0)


## La llama el portal de origen. altura es la posición del cuerpo respecto a la base, en píxeles.
func recibir(cuerpo: Node2D, altura: float) -> void:
	_recien_llegados.append(cuerpo)
	cuerpo.global_position = global_position + Vector2(0.0, altura)


func _on_body_entered(cuerpo: Node2D) -> void:
	if cuerpo.is_in_group(CapaAlterna.GRUPO_OCUPANTES) and cuerpo not in _recien_llegados:
		_dentro.append(cuerpo)


func _on_body_exited(cuerpo: Node2D) -> void:
	_dentro.erase(cuerpo)
	_recien_llegados.erase(cuerpo)
