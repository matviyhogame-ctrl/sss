extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const PORT := 24560
const MAX_PLAYERS := 12

var players_root: Node3D
var menu_layer: CanvasLayer
var status_label: Label
var address_input: LineEdit

func _ready() -> void:
	_build_world()
	_build_menu()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.55, 0.7)
	environment.ambient_light_energy = 0.7
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.2
	add_child(sun)

	players_root = Node3D.new()
	players_root.name = "Players"
	add_child(players_root)

	var floor := MeshInstance3D.new()
	floor.name = "ArenaFloor"
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(42, 1, 42)
	floor.mesh = floor_mesh
	floor.position.y = -0.5
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.075, 0.09, 0.13)
	floor_material.roughness = 0.82
	floor.material_override = floor_material
	add_child(floor)

	var floor_body := StaticBody3D.new()
	floor_body.position.y = -0.5
	var floor_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(42, 1, 42)
	floor_shape.shape = box_shape
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	for i in range(4):
		var block := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(3, 2.5, 3)
		block.mesh = mesh
		block.position = Vector3([-9, 9, -9, 9][i], 1.25, [ -7, -7, 7, 7 ][i])
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.12, 0.2, 0.29)
		mat.metallic = 0.25
		block.material_override = mat
		add_child(block)
		var body := StaticBody3D.new()
		body.position = block.position
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = mesh.size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)

func _build_menu() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-190, -210)
	panel.size = Vector2(380, 420)
	menu_layer.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "STRIKECORE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "ONLINE ARENA  •  BETA 0.2"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)

	address_input = LineEdit.new()
	address_input.placeholder_text = "Host IP (e.g. 192.168.1.10)"
	address_input.text = "127.0.0.1"
	layout.add_child(address_input)

	var host_button := Button.new()
	host_button.text = "CREATE ROOM"
	host_button.custom_minimum_size.y = 48
	host_button.pressed.connect(_host_game)
	layout.add_child(host_button)

	var join_button := Button.new()
	join_button.text = "JOIN ROOM"
	join_button.custom_minimum_size.y = 48
	join_button.pressed.connect(_join_game)
	layout.add_child(join_button)

	status_label = Label.new()
	status_label.text = "Choose Host or Join. LAN test build."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

func _host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT, MAX_PLAYERS)
	if error != OK:
		status_label.text = "Could not create room. Error: %s" % error
		return
	multiplayer.multiplayer_peer = peer
	menu_layer.hide()
	_spawn_player.rpc(multiplayer.get_unique_id())

func _join_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(address_input.text.strip_edges(), PORT)
	if error != OK:
		status_label.text = "Could not connect. Error: %s" % error
		return
	multiplayer.multiplayer_peer = peer
	status_label.text = "Connecting..."

func _on_connected() -> void:
	menu_layer.hide()
	_request_spawn.rpc_id(1, multiplayer.get_unique_id())

func _on_connection_failed() -> void:
	multiplayer.multiplayer_peer = null
	status_label.text = "Connection failed. Check the IP and firewall."

func _on_server_disconnected() -> void:
	get_tree().reload_current_scene()

func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		_spawn_player.rpc(id)

func _on_peer_disconnected(id: int) -> void:
	if players_root.has_node(str(id)):
		players_root.get_node(str(id)).queue_free()

@rpc("any_peer", "reliable")
func _request_spawn(id: int) -> void:
	if multiplayer.is_server():
		_spawn_player.rpc(id)

@rpc("authority", "call_local", "reliable")
func _spawn_player(id: int) -> void:
	if players_root.has_node(str(id)):
		return
	var player := PLAYER_SCENE.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	players_root.add_child(player)
	player.position = Vector3(randf_range(-5.0, 5.0), 1.0, randf_range(-5.0, 5.0))
	if id == multiplayer.get_unique_id():
		player.setup_local()
