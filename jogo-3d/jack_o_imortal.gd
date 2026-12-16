
extends CharacterBody3D

var SPEED: float = 0.7
var vida := 10
var andar := 0
var frente_ou_tras := 0
var atacando := false
var sreserva: float

@export var detection_range: float = 30.0
@export var disco: PackedScene

@onready var anim_player: AnimationPlayer = find_child("AnimationPlayer", true, false)

const ANIMATIONS = [
	"skarner_andando.glb",
	"skarner_pedra.glb",
	"skarner_jogapedra.glb",
	"skarner_w.glb",
	"skarner_scream.glb",
	"skarner_death.glb"
]

func _ready():
	importar_animacoes()
	anim_player.play("IdleBase")
	$CollisionShape3D.disabled = false
	sreserva = SPEED
	$Area3D/colisaoataque.disabled = true

func _process(delta: float) -> void:
	if vida == 0:
		velocity.y = 0
		vida=-1
		$CollisionShape3D.disabled = true
		anim_player.play("Death")
		await anim_player.animation_finished
		vida = -2
	if vida>=0:
		if get_real_velocity() == Vector3.ZERO and not atacando:
			if anim_player.current_animation != "IdleBase":
				anim_player.play("IdleBase")
	if vida == -2:
		position.y-=0.03*delta*60
		if position.y <=-20:
			vida=-3

func _physics_process(delta: float) -> void:
	if vida>=0:
		if not is_on_floor():
			velocity += get_gravity() * delta
		elif velocity.y < 0:
			velocity.y = 0

		move_and_slide()

func importar_animacoes():
	var library = anim_player.get_animation_library("")

	for file in ANIMATIONS:
		var scene = load("res://skarner/" + file)
		var instance = scene.instantiate()

		var source_player: AnimationPlayer = instance.find_child("AnimationPlayer", true, false)
		for animation_name in source_player.get_animation_list():
			if animation_name == "RESET":
				continue

			var animation = source_player.get_animation(animation_name)

			if not library.has_animation(animation_name):
				library.add_animation(animation_name, animation.duplicate(true))

		instance.free()

func anda(pos: float) -> void:
	if vida>=0:
	
		if atacando:
			return

		var direcao = transform.basis.z
	
		if anim_player.current_animation != "RunBase":
			anim_player.play("RunBase")

		velocity.x = SPEED * direcao.x * pos * 60
		velocity.z = SPEED * direcao.z * pos * 60

func ataque(x: int) -> void:
	if vida>=0:
		if atacando:
			return

		atacando = true
		SPEED = 0
		velocity.x = 0
		velocity.z = 0

		if x == 1:
			$Area3D/colisaoataque.set_deferred("disabled", false)
			velocity.y = 0
			anim_player.play("spell1_toss_to_idle")
			$golpe.play()

		elif x == 2:
			anim_player.play("Spell2_BASE")
			$pulo.play

		await anim_player.animation_finished

		$Area3D/colisaoataque.set_deferred("disabled", true)

		if x == 2:
			var instancia_disco = disco.instantiate()
			get_parent().add_child(instancia_disco)
			instancia_disco.global_position = global_position

		velocity.x = 0
		velocity.z = 0
		SPEED = sreserva
		atacando = false
		



func _on_area_3d_body_entered(body: Node3D) -> void:

	if body == get_parent().get_node("CharacterBody3D"):
		body.vida -= 1
		body.set_deferred("collision_layer", 0)
		await get_tree().create_timer(1.0).timeout
		body.collision_layer = 1
