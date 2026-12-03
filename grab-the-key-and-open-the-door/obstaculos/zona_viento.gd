@tool
class_name ZonaViento
extends Area2D
## Zona con viento constante hacia un lado. Solo empuja en el aire: al saltar, al volar después de
## soltarse de una liana y a las lianas. Parado o caminando no se nota, así se puede pensar sin que
## el viento tire al jugador.
##
## El origen de la escena es la esquina superior izquierda de la zona.

## Separación vertical entre las rayas del dibujo, en píxeles.
const SEPARACION := 14.0
## Largo de cada raya, en píxeles.
const LARGO_RAYA := 12.0
## Cuántas rayas hay por renglón.
const RAYAS := 3
## Qué tan rápido se mueven las rayas respecto al arrastre (provisional).
const RAPIDEZ_RAYAS := 2.0
const COLOR_RAYA := Color(0.85, 0.95, 1.0, 0.45)

## Tamaño de la zona, en píxeles.
@export var tamano := Vector2(64, 64):
	set(valor):
		tamano = valor
		queue_redraw()
## Velocidad que suma a un salto, en píxeles por segundo. Positivo empuja a la derecha.
@export var arrastre: float = 40.0
## Aceleración que le da a las lianas y al vuelo después de soltarse de una, en píxeles por
## segundo al cuadrado. Positivo empuja a la derecha.
@export var aceleracion: float = 240.0
## Nodos que la cambian: cualquiera con la señal activacion_cambio (llave, liana, placa...).
@export var activadores: Array[Node] = []
## true si sopla mientras está apagada; al activarse cambia al otro estado.
@export var sopla_al_inicio := true

var _tiempo := 0.0
var _receptor: Receptor

@onready var _colision: CollisionShape2D = $Colision


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	_receptor = Receptor.new()
	_receptor.conectar(activadores)
	# La forma se crea aquí con el tamaño de esta zona: la del .tscn la comparten todas.
	var forma := RectangleShape2D.new()
	forma.size = tamano
	_colision.shape = forma
	_colision.position = tamano / 2.0

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_tiempo += delta
	queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint() and not sopla():
		return

	var avance := _tiempo * arrastre * RAPIDEZ_RAYAS
	for renglon in int(tamano.y / SEPARACION):
		var y := (renglon + 0.5) * SEPARACION
		for i in RAYAS:
			var inicio := tamano.x * i / RAYAS + renglon * 37.0 + avance
			var x := fposmod(inicio, tamano.x - LARGO_RAYA)
			draw_line(Vector2(x, y), Vector2(x + LARGO_RAYA, y), COLOR_RAYA, 1.0)


func sopla() -> bool:
	return sopla_al_inicio != _receptor.activo


## Velocidad que suma a un salto en este momento, en píxeles por segundo.
func arrastre_actual() -> float:
	return arrastre if sopla() else 0.0


## Aceleración que da a lianas y vuelos en este momento, en píxeles por segundo al cuadrado.
func aceleracion_actual() -> float:
	return aceleracion if sopla() else 0.0


func _on_body_entered(cuerpo: Node2D) -> void:
	var jugador := cuerpo as Jugador
	if jugador != null:
		jugador.entrar_al_viento(self)


func _on_body_exited(cuerpo: Node2D) -> void:
	var jugador := cuerpo as Jugador
	if jugador != null:
		jugador.salir_del_viento(self)


func _on_area_entered(area: Area2D) -> void:
	var liana := area.get_parent() as Liana
	if liana != null:
		liana.entrar_al_viento(self)


func _on_area_exited(area: Area2D) -> void:
	var liana := area.get_parent() as Liana
	if liana != null:
		liana.salir_del_viento(self)
