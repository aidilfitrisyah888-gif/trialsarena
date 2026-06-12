extends CharacterBody2D

@export var speed: float = 50.0 # Ini nilai dasar (default) untuk semua slime
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D 

func _ready():
	add_to_group("slime") # Baris ini otomatis memasukkan setiap slime ke group
	
func _physics_process(delta: float) -> void:
	# 1. Gravitasi
	if not is_on_floor():
		velocity += get_gravity() * delta 
	
	# 2. Logika Berbalik (Pindahkan ke fungsi yang lebih kuat)
	handle_flip_logic()
	
	# 3. Tentukan Kecepatan
	if animated_sprite_2d.flip_h == false:
		velocity.x = speed
	else:
		velocity.x = -speed
	
	# 4. Gerakkan
	move_and_slide()

func handle_flip_logic() -> void:
	# Cek apakah nabrak tembok atau sensor tidak menyentuh lantai
	if is_on_wall() or (is_on_floor() and not ray_cast_2d.is_colliding()):
		# Balik arah visual
		animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
		
		# Pindahkan posisi RayCast secara absolut
		if animated_sprite_2d.flip_h == false:
			ray_cast_2d.position.x = abs(ray_cast_2d.position.x)
		else:
			ray_cast_2d.position.x = -abs(ray_cast_2d.position.x)
		
		# PAKSA UPDATE: Agar frame ini juga dia tahu posisi barunya aman
		ray_cast_2d.force_raycast_update()
		
		# ANTI-DIEM: Beri sedikit dorongan posisi agar RayCast benar-benar 
		# meninggalkan area kosong tersebut (misal geser 2 pixel)
		position.x += 2.0 if animated_sprite_2d.flip_h == false else -2.0

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if body.has_method("death_effect"):
			body.death_effect()
