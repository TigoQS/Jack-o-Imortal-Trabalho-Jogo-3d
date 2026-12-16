extends Area3D

var checkpointed:=0
var x_check:float
var z_check:float
var y_rotcheck:float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation.y+=0.01*delta*60
