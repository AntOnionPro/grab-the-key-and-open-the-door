extends Node2D
## Nivel 4, el acertijo: cuántas lianas hay de cada color son los números de la ecuación
## A · X + B = C. Al tomar la llave las lianas pierden su color y abajo aparece la ecuación, con
## los colores en lugar de los números. De los tres pozos, solo el que lleva el valor de X manda a
## la puerta; los otros dos tiran al pozo de piedras.
##
## Cada vez que se carga el nivel (también al reaparecer) se sortean otros números, otro color
## para cada número, otras lianas pintadas y otro orden de los pozos.
##
## Las lianas que se pintan son las hijas de Lianas y los pozos los hijos de Pozos (cada uno con
## una etiqueta Valor). En el editor se pueden mover, agregar o quitar: con más lianas el sorteo
## puede dar números más grandes.

## Tinte de las lianas para cada color (modulate). Pasa de 1 para que el verde de la textura
## se vuelva de ese color.
const TINTES: Array[Color] = [
	Color(2.6, 0.45, 0.4),  # rojo
	Color(0.55, 0.85, 2.8),  # azul
	Color(2.4, 1.6, 0.3),  # amarillo
]
## Cómo se ve en pantalla cada tinte sobre la liana: es el color de su cuadro en la ecuación.
const MUESTRAS: Array[Color] = [
	Color(1.0, 0.33, 0.08),
	Color(0.3, 0.65, 0.95),
	Color(1.0, 0.95, 0.1),
]
## Rangos del sorteo. Solo salen las combinaciones cuyas lianas (A + B + C) caben en el nivel.
const A_MINIMO := 2
const A_MAXIMO := 4
const X_MAXIMO := 4
const B_MAXIMO := 4
## Segundos que tardan las lianas en perder su color al tomar la llave.
const DURACION_BORRADO := 0.6

## Lianas pintadas en este intento, para quitarles el color al tomar la llave.
var _pintadas: Array[Node2D] = []

@onready var _lianas: Array[Node] = $Lianas.get_children()
@onready var _pozos: Array[Node] = $Pozos.get_children()
@onready var _ecuacion: Control = $Textos/Ecuacion
@onready var _cuadros: Array[ColorRect] = [
	$Textos/Ecuacion/CuadroA, $Textos/Ecuacion/CuadroB, $Textos/Ecuacion/CuadroC
]
@onready var _llave: Llave = $Llave
@onready var _portal_puerta: Portal = $PortalPuerta
@onready var _portal_caida: Portal = $PortalCaida


func _ready() -> void:
	var sorteo := _sortear()
	var a := sorteo.x
	var x := sorteo.y
	var b := sorteo.z
	_pintar_lianas([a, b, a * x + b])
	_repartir_pozos(a, x, b)

	# Lo de abajo no se ve hasta tomar la llave: la ecuación se asoma bajo el último tramo, y el
	# portal de la caída se ve desde el inicio del nivel.
	_ecuacion.hide()
	_portal_caida.hide()
	for pozo in _pozos:
		pozo.get_node("Valor").hide()
	_llave.activacion_cambio.connect(_on_llave_activacion_cambio)


## Elige (A, X, B) en un Vector3i. Primero se elige X y luego A y B, para que todos los valores de
## X salgan igual de seguido: X = 1 tiene muchas más combinaciones que quepan que X = 4.
func _sortear() -> Vector3i:
	var combinaciones := _combinaciones()
	var valores_x: Array[int] = []
	for combinacion in combinaciones:
		if combinacion.y not in valores_x:
			valores_x.append(combinacion.y)
	var x: int = valores_x.pick_random()
	return combinaciones.filter(func(c: Vector3i) -> bool: return c.y == x).pick_random()


## Combinaciones (A, X, B) del sorteo, en un Vector3i cada una.
func _combinaciones() -> Array[Vector3i]:
	var lista: Array[Vector3i] = []
	for a in range(A_MINIMO, A_MAXIMO + 1):
		for x in range(1, X_MAXIMO + 1):
			for b in range(1, B_MAXIMO + 1):
				if a + b + (a * x + b) <= _lianas.size():
					lista.append(Vector3i(a, x, b))
	return lista


## Pinta tantas lianas como dice cada número, revueltas, y los cuadros de la ecuación con el
## mismo color. Cada número se queda con uno de los tres colores al azar; las que sobran se
## quedan verdes.
func _pintar_lianas(numeros: Array[int]) -> void:
	var colores := [0, 1, 2]
	colores.shuffle()
	var lianas := _lianas.duplicate()
	lianas.shuffle()
	for i in numeros.size():
		_cuadros[i].color = MUESTRAS[colores[i]]
		for _n in numeros[i]:
			var liana: Node2D = lianas.pop_back()
			liana.modulate = TINTES[colores[i]]
			_pintadas.append(liana)


## Le pone a cada pozo un número y su destino: el que lleva X va a la puerta y los demás a la caída.
func _repartir_pozos(a: int, x: int, b: int) -> void:
	var valores: Array[int] = [x]
	var falsos := _respuestas_falsas(a, x, b)
	valores.append_array(falsos.slice(0, _pozos.size() - 1))
	valores.shuffle()
	for i in _pozos.size():
		var pozo: Portal = _pozos[i]
		pozo.destino = _portal_puerta if valores[i] == x else _portal_caida
		(pozo.get_node("Valor") as Label).text = str(valores[i])


## Resultados de los errores más comunes al despejar X, revueltos y sin repetir: olvidar dividir
## entre A, sumar B en vez de restarlo, olvidar B, o quedarse a uno o dos de distancia.
func _respuestas_falsas(a: int, x: int, b: int) -> Array[int]:
	var c := a * x + b
	var candidatos: Array[int] = [c - b, x + 1, x + 2, x - 1]
	for valor in range(1, c + b + 1):
		if valor * a == c + b or valor * a == c:
			candidatos.append(valor)
	var falsos: Array[int] = []
	for valor in candidatos:
		if valor >= 1 and valor != x and valor not in falsos:
			falsos.append(valor)
	falsos.shuffle()
	return falsos


func _on_llave_activacion_cambio(_activo: bool) -> void:
	var animacion := create_tween().set_parallel()
	for liana in _pintadas:
		animacion.tween_property(liana, "modulate", Color.WHITE, DURACION_BORRADO)
	_ecuacion.show()
	_portal_caida.show()
	for pozo in _pozos:
		pozo.get_node("Valor").show()
