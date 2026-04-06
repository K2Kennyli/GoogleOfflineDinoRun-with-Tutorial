extends Node

var stump_scene = preload("res://scenes/stump.tscn")
var rock_scene = preload("res://scenes/rock.tscn")
var barrel_scene = preload("res://scenes/barrel.tscn")
var bird_scene = preload("res://scenes/bird.tscn")
var obstacle_types := [stump_scene, rock_scene, barrel_scene] #tracks all the different types of obstacles in a predefined array
var obstacles : Array #instantiates an array for obstacles created in game
var bird_heights := [200,390]

#game variables
var difficulty
const MAX_DIFFICULTY : int = 2
const DINO_START_POS := Vector2i(150,485)
const CAM_START_POS := Vector2i(576,324)
var score : int
var high_score : int
var speed : float
const SCORE_MODIFIER : int = 10
const START_SPEED : float = 5
const SPEED_MODIFIER : int = 5000
const MAX_SPEED : int = 10
var screen_size : Vector2i
var ground_height : int
var game_running : bool
var last_obstacle #tracks the last obstacle generated

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$"Restart Screen".get_node("Button").pressed.connect(new_game)
	new_game()

func new_game():
	#reset variables
	$CanvasLayer.get_node("Instruction Label").show()
	$"Restart Screen".hide()
	difficulty = 0
	score = 0
	show_score()
	game_running = false
	get_tree().paused = false
	
	#delete all old obstacles
	for obs in obstacles:
		obs.queue_free()
		obstacles.clear()
	
	#reset nodes
	$Dino.position = DINO_START_POS
	$Dino.velocity = Vector2i(0,0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0,0)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_running:
		
		#speed up and adjust difficulty
		speed = START_SPEED + score / SPEED_MODIFIER
		if speed > MAX_SPEED:
			speed = MAX_SPEED
		adjust_difficulty()
		
		#generate obstacles
		generate_obstacles()
		
		#move Dino and Camera
		$Dino.position.x += speed
		$Camera2D.position.x += speed
		score += speed
		show_score()
		
		#update Ground position
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
			$Ground.position.x += screen_size.x
			
		#remove obstacles off the screen
		for obs in obstacles:
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obstacles(obs)
				
	else:
		if Input.is_action_pressed("ui_accept"):
			$CanvasLayer.get_node("Instruction Label").hide()
			game_running = true

func generate_obstacles():
	#generate ground obstacles
	if obstacles.is_empty() or last_obstacle.position.x < score + randi_range(500,800): #if the player has caught up with where the last obstacle initially spawned in, plus some extra
		var type = obstacle_types[randi() % obstacle_types.size()]
		var obs
		var max_obs : int = difficulty + 1
		for i in range(randi() % max_obs + 1):
			obs = type.instantiate()
			var obs_height = obs.get_node("Sprite2D").texture.get_height()
			var obs_scale = obs.get_node("Sprite2D").scale
			var obs_x : int = screen_size.x + score + 800 + (i * 100)
			var obs_y : int = screen_size.y - ground_height - (obs_height * obs_scale.y / 2)
			last_obstacle = obs
			add_obstacle(obs, obs_x, obs_y)
			
			if difficulty == MAX_DIFFICULTY:
				if (randi() % 4) == 1:
					obs = bird_scene.instantiate()
					var bird_x : int = screen_size.x + score + 100
					var bird_y : int = bird_heights[randi() % bird_heights.size()]
					add_obstacle(obs, bird_x, bird_y)
		
		
func add_obstacle(obs, x, y):
	obs.position = Vector2i(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)
	
func remove_obstacles(obs):
	obs.queue_free()
	obstacles.erase(obs)

func show_score():
	$CanvasLayer.get_node("Score Label").text = "SCORE: " + str(score / SCORE_MODIFIER)
	
func check_high_score():
	if score > high_score:
		high_score = score
		$CanvasLayer.get_node("High Score Label").text = "HIGH SCORE: " + str(high_score / SCORE_MODIFIER)
		
func hit_obs(body):
	if body.name == "Dino":
		game_over()
	
func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY
	
func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	$"Restart Screen".show()
