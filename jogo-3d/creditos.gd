extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.y-=delta*10
	if Input.is_action_just_pressed("clique"):
		get_tree().change_scene_to_file("menu")
