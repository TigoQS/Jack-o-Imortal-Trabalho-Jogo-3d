extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 6

var desativado:= 0
var atravessa:=0
var x_inicio:=-1000.0
var ataque:= 0
var vida:int = 3
var morreu:= 0
var vidabase:int = 3
var podeatirar:=1

@export var mouse_sensitivity: float = 0.003
@onready var modelo:= $MeshInstance3D
@onready var espada = $Area3D
@export var tiro: PackedScene

var camera_rotation_x: float = 0.0

func _ready():
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	espada.visible = false
	espada.set_deferred("disable", true)
	$Area3D/CollisionShape3D2.disabled = false
	global_position.x = 130
	

func _physics_process(delta: float) -> void:
	print(vida)
	espada.rotation.y+=0.1*delta*60
	if desativado == 0:
		get_node("CollisionShape3D").disabled = false
		if not is_on_floor():
			velocity += get_gravity() * delta

	
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			$pulo.play()
			velocity.y = JUMP_VELOCITY
			

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
		var input_dir := Input.get_vector("esquerda", "direita", "frente", "tras")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
		
		if Input.is_action_just_pressed("clique") and ataque == 0:
			ataque = 1
			espada.rotation.y =0
			espada.visible = true
			$Area3D/CollisionShape3D2.disabled = false
			espada.set_deferred("disable", false)
			
			
		move_and_slide()
	else:
		get_node("CollisionShape3D").disabled = true
		velocity += get_gravity() * 0
	if ataque == 1 and espada.rotation.y >= 3:
		ataque = 0
		espada.visible = false
		espada.set_deferred("disable", true)
		$Area3D/CollisionShape3D2.disabled = true
	if atravessa == 1:
		if x_inicio==-1000.0:
			x_inicio = position.x
		if position.x-x_inicio<2.5:
			position.x+=0.02
		else:
			atravessa = 0
			desativado = 0
			x_inicio = -1000.0
	if vida <= 0:
		$morte.play()
		desativado = 1
		morreu = 1
		vida = vidabase
	if Input.is_action_just_pressed("tiro"):
		disparar()
	
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)

		camera_rotation_x -= event.relative.y * mouse_sensitivity
		camera_rotation_x = clamp(camera_rotation_x, deg_to_rad(-60), deg_to_rad(60))

		$CameraPivo.rotation.x = camera_rotation_x
		
	
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == get_parent().get_node("jack o imortal"):
		body.vida -= 1
		$Area3D/CollisionShape3D2.disabled = false
		$"golpe certo".play()
	
	
func disparar() -> void:
	if podeatirar == 0:
		return
	podeatirar = 0
	var instancia = tiro.instantiate()
	get_tree().current_scene.add_child(instancia)

	instancia.global_position = global_position + Vector3.UP * 1.5

	var direcao = -global_transform.basis.z
	instancia.disparar(direcao, self)
	await get_tree().create_timer(3).timeout
	podeatirar = 1
