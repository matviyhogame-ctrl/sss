extends CharacterBody3D

const SPEED := 7.0
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var local_player := false
var camera_pitch := 0.0
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	$CollisionShape3D.shape = capsule
	$CollisionShape3D.position.y = 0.85
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.38
	capsule_mesh.height = 1.7
	$BodyVisual.mesh = capsule_mesh
	$BodyVisual.position.y = 0.85
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.15, 0.68, 0.9) if int(name) % 2 == 0 else Color(0.95, 0.48, 0.2)
	$BodyVisual.material_override = material
	camera.current = false

func setup_local() -> void:
	local_player = true
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if not local_player:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * LOOK_SENSITIVITY)
		camera_pitch = clampf(camera_pitch - event.relative.y * LOOK_SENSITIVITY, -1.45, 1.45)
		head.rotation.x = camera_pitch
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not local_player:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0, SPEED * 7.0 * delta)
	move_and_slide()
