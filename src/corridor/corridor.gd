extends Node2D

signal scored
signal end_of_corridor

var player: CharacterBody2D

@onready var borders := %Borders

@export var icicles_scene: PackedScene
@export var end_trigger_scene: PackedScene
@export var min_length: float = 1000
@export var max_length: float = 1000

const SPACING = 450.0
#how far apart each pair of icicles is

const SPAWN_AHEAD = 1500.0
#how far in front of santa we create icicles

const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0
#the lowest and highest the centre of the gap can be.
#(the playable area is from y=64 to y=576, our gap is 220 tall,
#and i left a 30px margin so the gap never touches the floor or ceiling)

var next_icicle_x = 900.0
#where the very first pair goes

var icicle_list = []
#all the icicles that currently exist, oldest first

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("post_ready")


func post_ready() -> void:
	player = get_node("/root/Main").player
	var et: Area2D = end_trigger_scene.instantiate()
	add_child(et)
	et.position.x = randf_range(min_length, max_length)
	et.position.y = 320
	et.body_entered.connect(_on_end_trigger_body_entered)
	#%Parallax2D.position = Vector2.ZERO
	#%Parallax2D.screen_offset = global_position
	# %Parallax2D.scroll_offset = Vector2.ZERO


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if !player: return
	var lpp := to_local(player.global_position)
	borders.position.x = lpp.x

	while next_icicle_x < lpp.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < lpp.x - 1000.0:
		icicle_list.pop_front().queue_free()


func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(scored.emit)
	add_child(icicles)
	icicle_list.append(icicles)


func _on_end_trigger_body_entered(body: Node2D):
	if body is CharacterBody2D:
		end_of_corridor.emit()
		get_parent().queue_free()
