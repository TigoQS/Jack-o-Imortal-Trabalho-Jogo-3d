
extends RigidBody3D

@export var velocidade: float = 30.0

var tempo: float = 0.0

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4

	var boss = get_tree().current_scene.get_node_or_null("jack o imortal")

	if boss != null:
		add_collision_exception_with(boss)

	$Area3D.body_entered.connect(_on_area_3d_body_entered)


func disparar(direcao: Vector3, dono: CharacterBody3D) -> void:
	linear_velocity = direcao.normalized() * velocidade


func _physics_process(delta: float) -> void:
	tempo += delta

	if tempo >= 3.0:
		queue_free()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.name == "jack o imortal":
		$"tiro certo".play()
		body.vida-=1
		
		queue_free()
