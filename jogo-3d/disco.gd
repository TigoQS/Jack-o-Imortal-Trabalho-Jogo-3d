extends Area3D

var x: float = 3
var z: float = 3

func _ready() -> void:
	scale = Vector3(3, 3, 3)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	x += 35 * delta
	z += 35 * delta

	scale = Vector3(x, 3, z)

	if x >= 50:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.vida -= 1
