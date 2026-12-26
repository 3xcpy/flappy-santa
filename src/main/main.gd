extends Node

@export var corridor_scene: PackedScene
@export var speed: float = 150

var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW
var dir: Vector2
var push_forward: float
var slow: bool = false

@onready var player = $Player
@onready var score_label = $UI/ScoreLabel #NEW
@onready var message_label = $UI/MessageLabel #NEW
@onready var screen = %Screen
@onready var push_forward_area = %PushForward

func _ready() -> void: #NEW
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script
	new_corridor(0)

func _physics_process(delta: float) -> void:
	if player.started and not game_over:
		screen.position += dir * (speed if !slow else (speed * 0.5)) * push_forward  * delta

func _process(_delta: float) -> void:
	if player.started and not game_over:
		message_label.hide()

	#press space to try again once we've crashed (NEW)
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()


func _on_scored() -> void: #NEW
	score += 1
	score_label.text = str(score)

func _on_player_died() -> void: #NEW
	game_over = true
	message_label.text = "The grinch got you. Will you let that slide?\nJump to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true


func _on_corridor_finished():
	new_corridor.bind(randi_range(0,3) * 90).call_deferred()
	player.speed *= 1.1
	speed = player.speed * 0.9

func new_corridor(rot: float):
	push_forward_area.rotation_degrees = rot
	print(rot)
	if rot == -90 or rot == 270:
		slow = true
	else:
		slow = false
	if rot == 180 or rot == -180:
		player.get_node("Sprite2D").flip_h = true
	else:
		player.get_node("Sprite2D").flip_h = false
	dir = Vector2.from_angle(deg_to_rad(rot))
	var c: Node2D = corridor_scene.instantiate()
	c.position = player.position
	c.rotation_degrees = rot
	add_child(c)
	c.get_child(0).scored.connect(_on_scored)
	c.get_child(0).end_of_corridor.connect(_on_corridor_finished)
	var tween = get_tree().create_tween()
	tween.tween_property(screen, "position", player.position, 0.5)
	$Screen/Parallax2D.position = player.position


func _on_push_forward_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		var t := get_tree().create_tween()
		t.tween_property(self, "push_forward", 1.0, 2.0).set_ease(Tween.EASE_IN_OUT)


func _on_push_forward_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		var t := get_tree().create_tween()
		t.tween_property(self, "push_forward", 3.0, 2.0).set_ease(Tween.EASE_IN_OUT)
