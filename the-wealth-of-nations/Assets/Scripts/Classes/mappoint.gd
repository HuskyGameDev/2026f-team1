class_name MapPoint
extends Resource


@export var point: Vector2
@export var weight: int

func _init(x: int, y: int, w: int):
	point = Vector2(x, y)
	weight = w

func getWeightFactor(from: Vector2) -> float:
	return weight / max(pow(point.distance_to(from) / 10, 3), 1)
