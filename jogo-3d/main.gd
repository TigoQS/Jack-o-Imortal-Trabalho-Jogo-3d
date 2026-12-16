
extends Node3D

var porta := 0
var matou:=0
var checkpoint := 0
var conta:int= 0
@onready var player := $CharacterBody3D
@onready var enemy := $"jack o imortal"
@onready var respawn := $respawn


var boss_scene = preload("res://jack_o_imortal.tscn")

var tempo := 0.0
var tempo_ataque := 0.0
var frente_ou_tras := 0
var boss_ativo := 0
var xboss: float
var zboss: float
var yrotboss: float
var porta_ybase:float


func _ready() -> void:
	xboss = enemy.position.x
	zboss = enemy.position.z
	yrotboss = enemy.rotation.y
	respawn.x_check = player.position.x
	respawn.z_check = player.position.z
	respawn.y_rotcheck = player.rotation.y

func _process(delta: float) -> void:
	if porta == 1 and player.is_on_floor() and matou == 0:
		if Input.is_action_just_pressed("interagir"):
			player.desativado = 1
			player.atravessa = 1
	if checkpoint == 1 and player.is_on_floor():
		if Input.is_action_just_pressed("interagir"):
			$checkpointaudio.play()
			player.vida = player.vidabase
			respawn.x_check = player.position.x
			respawn.z_check = player.position.z
			respawn.y_rotcheck = player.rotation.y
	if player.morreu == 1:
		player.modelo.rotation.x = deg_to_rad(90)
		player.morreu = 2
		recomeca_boss(player)
		respawnar()

func _physics_process(delta: float) -> void:
	
	if enemy.vida>0:
	
		var direction = player.global_position - enemy.global_position
		direction.y = 0
		var distance = direction.length()

		if abs(distance) <= enemy.detection_range:

			var alvo_horizontal = player.global_position
			alvo_horizontal.y = enemy.global_position.y

			if direction.length_squared() > 0.001:
				enemy.look_at(alvo_horizontal, Vector3.UP, true)

			if enemy.atacando:
				return

			tempo += delta

			if tempo >= 2.0:
				tempo = 0.0
				frente_ou_tras = randi_range(0, 3)

			if distance <= 8:
				tempo_ataque += delta

				if tempo_ataque >= 6.0:
					tempo_ataque = 0.0
					enemy.ataque(1)
					return

			if frente_ou_tras == 1 and distance <= 15:
				frente_ou_tras = 0
				enemy.ataque(2)
				return

			if distance > 7:
				enemy.anda(delta)
			elif distance > 5:
				enemy.velocity.x = 0
				enemy.velocity.z = 0
			else:
				enemy.anda(-delta)
	
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		porta =1

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == player:
		porta =0

func _on_area_3d_2_body_entered(body: Node3D) -> void:
	if conta< 3:
		player.position.x-=100
		recomeca_boss(body)
		conta +=1
	else:
		get_tree().change_scene_to_file("res://creditos.tscn")
			
		
func recomeca_boss(body:Node3D)-> void:
	if body == player and boss_ativo == 0:
		boss_ativo = 1
		enemy.name = "antes"
		enemy.queue_free()
		enemy = boss_scene.instantiate()	
		enemy.name = "jack o imortal"
		add_child(enemy)
		enemy.scale = Vector3(5, 5, 5)
		enemy.position.x = xboss
		enemy.position.z = zboss
		enemy.rotation.y = yrotboss
		
		var direction = player.global_position - enemy.global_position
		direction.y = 0
		var distance = direction.length()
		
func respawnar() -> void:
	await get_tree().create_timer(2).timeout
	player.position.x = respawn.x_check
	player.position.z = respawn.z_check
	player.rotation.y = respawn.y_rotcheck
	player.modelo.rotation.x = 0
	player.desativado = 0
	player.atravessa = 0
	matou = 0
	


func _on_respawn_body_entered(body: Node3D) -> void:
	if body == player:
		checkpoint = 1


func _on_respawn_body_exited(body: Node3D) -> void:
	if body == player:
		checkpoint = 0
