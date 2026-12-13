extends Node3D

func _ready() -> void:
	add_child(_create_environment())
	add_child(_create_sun())
	var world := VoxelWorld.new()
	world.name = "World"
	add_child(world)
	var player := Player.new()
	player.name = "Player"
	player.position = Vector3(8, 60, 8)
	add_child(player)
	world.player = player

func _create_environment() -> WorldEnvironment:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.55, 0.85)
	sky_mat.sky_horizon_color = Color(0.70, 0.78, 0.88)
	sky_mat.ground_bottom_color = Color(0.25, 0.25, 0.25)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.70, 0.78, 0.88)
	environment.fog_density = 0.012
	env.environment = environment
	return env

func _create_sun() -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	return sun
