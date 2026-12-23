extends Node

@export var corridor_scene: PackedScene

var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW

@onready var player = $Player
@onready var score_label = $UI/ScoreLabel #NEW
@onready var message_label = $UI/MessageLabel #NEW

func _ready() -> void: #NEW
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script
	new_corridor(0)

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
	message_label.text = "oh no, the reindeer are not impressed :(\npress space or click to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true


func _on_corridor_finished():
	print("finished corridor, callee side")
	new_corridor.bind(randi_range(0,3) * 90).call_deferred()

func new_corridor(rot: float):
	print("new corridor: ", rot)
	var c: Node2D = corridor_scene.instantiate()
	add_child(c)
	c.position = Vector2(player.position.x, 320)
	c.rotation_degrees = rot
	c.get_child(0).scored.connect(_on_scored)
	c.get_child(0).end_of_corridor.connect(_on_corridor_finished)
	print(c.get_child(0))
