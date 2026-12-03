@tool
class_name PlataformaUnica
extends StaticBody2D
## Plataforma de un solo uso: se rompe cuando el jugador la deja, no mientras está parado en ella,
## así que puede detenerse a pensar. No vuelve a aparecer hasta que se recarga el nivel.
##
## El origen de la escena es la esquina superior izquierda, para alinearla con los tiles.

## Ancho de un tramo, en píxeles (un tile).
const ANCHO_TRAMO := 16.0
## Grosor de la plataforma, en píxeles; es el mismo que el de las plataformas del nivel.
const GROSOR := 6.0
## Alto de la zona, encima de la superficie, donde se detecta al jugador, en píxeles.
const ALTO_ZONA := 4.0
## Píxeles que cae al romperse.
const CAIDA := 24.0
## Segundos que tarda en caer y desvanecerse.
const TIEMPO_CAIDA := 0.35
## Color con el que se distingue de una plataforma normal (provisional).
const COLOR_ENTERA := Color(1.0, 0.78, 0.45)
## Color mientras está pisada: avisa que se va a romper.
const COLOR_PISADA := Color(1.0, 0.45, 0.35)

const TEXTURA := preload("res://niveles/tiles.png")
## Dónde están en la textura el extremo izquierdo, el centro y el extremo derecho, en píxeles.
const X_IZQUIERDA := 32.0
const X_CENTRO := 48.0
const X_DERECHA := 64.0

## Ancho de la plataforma, en tramos de 16 px.
@export_range(2, 6) var tramos := 2:
	set(valor):
		tramos = valor
		queue_redraw()

var _pisada := false

@onready var _colision: CollisionShape2D = $Colision
@onready var _zona: Area2D = $Zona
@onready var _colision_zona: CollisionShape2D = $Zona/Colision


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	modulate = COLOR_ENTERA
	# Las formas se crean aquí con el ancho de esta plataforma: las del .tscn las comparten todas
	# las instancias.
	var ancho := tramos * ANCHO_TRAMO
	_ajustar(_colision, Vector2(ancho, GROSOR), GROSOR / 2.0)
	_ajustar(_colision_zona, Vector2(ancho - 2.0, ALTO_ZONA), -ALTO_ZONA / 2.0)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	var pisada_ahora := _hay_alguien_parado()
	if _pisada and not pisada_ahora:
		_romper()
		return
	if pisada_ahora:
		modulate = COLOR_PISADA
	_pisada = pisada_ahora


func _draw() -> void:
	for i in tramos:
		var x_textura := X_CENTRO
		if i == 0:
			x_textura = X_IZQUIERDA
		elif i == tramos - 1:
			x_textura = X_DERECHA
		var destino := Rect2(i * ANCHO_TRAMO, 0.0, ANCHO_TRAMO, ANCHO_TRAMO)
		var origen := Rect2(x_textura, 0.0, ANCHO_TRAMO, ANCHO_TRAMO)
		draw_texture_rect_region(TEXTURA, destino, origen)


func _ajustar(colision: CollisionShape2D, tamano: Vector2, y: float) -> void:
	var forma := RectangleShape2D.new()
	forma.size = tamano
	colision.shape = forma
	colision.position = Vector2(tramos * ANCHO_TRAMO / 2.0, y)


## Solo cuenta si está apoyado: al subir de un salto la atraviesa sin pisarla.
func _hay_alguien_parado() -> bool:
	for cuerpo in _zona.get_overlapping_bodies():
		var jugador := cuerpo as Jugador
		if jugador != null and jugador.is_on_floor():
			return true
	return false


func _romper() -> void:
	set_physics_process(false)
	_colision.set_deferred("disabled", true)
	var caida := create_tween().set_parallel()
	caida.tween_property(self, "position:y", position.y + CAIDA, TIEMPO_CAIDA)
	caida.tween_property(self, "modulate:a", 0.0, TIEMPO_CAIDA)
	await caida.finished
	queue_free()
