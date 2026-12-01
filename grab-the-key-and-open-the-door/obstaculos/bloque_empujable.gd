class_name BloqueEmpujable
extends CharacterBody2D
## Bloque que el jugador empuja al caminar contra él. Solo se empuja, no se jala. Sirve de peso
## para las placas y de escalón.
##
## Choca con los obstáculos que hacen daño, así que no sirve para taparlos: además de la capa 1,
## su máscara incluye la capa física 2, donde cada obstáculo tiene un cuerpo sólido (Cuerpo). El
## jugador no choca con esa capa.
##
## Si cae al vacío reaparece en su lugar de inicio, así que nunca se pierde. Conviene que empiece
## sobre suelo fijo y no sobre algo que se apaga.
##
## El origen de la escena está en la base. La colisión mide 14 px de ancho y no 16: así cae solo en
## un hueco de un tile.

## Lado del dibujo, en píxeles.
const LADO := 16.0
const TEXTURA := preload("res://niveles/tiles.png")
## Dónde está el tile de tierra en la textura, en píxeles.
const REGION := Rect2(16.0, 0.0, LADO, LADO)
const COLOR_BORDE := Color(0.95, 0.85, 0.6)

## Velocidad al empujarlo, en píxeles por segundo.
@export var velocidad_empuje: float = 50.0
## Aceleración al caer, en píxeles por segundo al cuadrado.
@export var gravedad: float = 650.0
## Coordenada Y del nivel, en píxeles, a partir de la cual cuenta como caído al vacío y
## reaparece en su lugar de inicio.
@export var limite_caida: float = 212.0

## Hacia dónde lo empujan en este fotograma: -1, 0 o 1.
var _empuje := 0.0
## Lugar donde empieza, al que regresa si cae al vacío.
var _inicio := Vector2.ZERO


func _ready() -> void:
	add_to_group(CapaAlterna.GRUPO_OCUPANTES)
	_inicio = global_position


func _physics_process(delta: float) -> void:
	if global_position.y > limite_caida:
		_reaparecer()
		return

	if is_on_floor():
		velocity.x = _empuje * velocidad_empuje
	else:
		# En el aire no avanza: en cuanto se queda sin apoyo cae derecho.
		velocity.x = 0.0
		velocity.y += gravedad * delta
	_empuje = 0.0
	move_and_slide()


func _draw() -> void:
	var dibujo := Rect2(-LADO / 2.0, -LADO, LADO, LADO)
	draw_texture_rect_region(TEXTURA, dibujo, REGION)
	draw_rect(dibujo.grow(-0.5), COLOR_BORDE, false, 1.0)


## La llama el jugador en cada fotograma que camina contra el bloque. direccion es -1 o 1.
func empujar(direccion: float) -> void:
	_empuje = signf(direccion)


## Regresa a su lugar de inicio, quieto. Si algo lo ocupa, espera abajo hasta que quede libre.
func _reaparecer() -> void:
	velocity = Vector2.ZERO
	# Se revisa un píxel arriba para que no cuente el suelo donde se apoya.
	var lugar := Transform2D(0.0, _inicio + Vector2.UP)
	if test_move(lugar, Vector2.ZERO, null, safe_margin, true):
		return
	global_position = _inicio
