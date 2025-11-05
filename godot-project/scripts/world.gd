extends Node3D
## World - Generates world map with continents, oceans, mountains like EU4

@export var world_width: int = 200  # Map width
@export var world_height: int = 200  # Map height (changed to 200 for square map)
@export var tile_size: float = 2.0
@export var height_scale: float = 20.0  # How tall mountains are
@export var sea_level: float = -1.0  # All-land mode (no sea)

@onready var terrain_mesh: MeshInstance3D = $TerrainMesh

# Terrain types
enum TerrainType {
	DEEP_OCEAN,
	OCEAN,
	COAST,
	PLAINS,
	HILLS,
	MOUNTAINS,
	SNOW_PEAKS
}

var height_map: Array = []  # Stores height value for each tile
var terrain_map: Array = []  # Stores terrain type for each tile

func _ready():
	generate_world()

func generate_world():
	print("Generating world map...")
	print("World size: ", world_width, "x", world_height, " tiles = ", world_width * tile_size, "x", world_height * tile_size, " units")
	
	# Generate height map using noise (creates continents)
	generate_height_map()
	print("Height map generated: ", height_map.size(), " rows")
	
	# Create 3D mesh from height map
	create_terrain_mesh()
	
	print("World map generation complete!")

func generate_height_map():
	var noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.02  # Lower = bigger continents
	noise.fractal_octaves = 4  # More detail
	
	height_map.clear()
	terrain_map.clear()
	
	# Count terrain types for debugging
	var terrain_counts = {}
	
	# For seamless wraparound, we use trigonometric mapping for x-axis
	# This makes left edge connect smoothly to right edge
	var wrap_radius = world_width / (2.0 * PI)
	
	for y in range(world_height):
		var row_height = []
		var row_terrain = []
		
		for x in range(world_width):
			# Map x to a circle for seamless horizontal wraparound
			var angle = (float(x) / world_width) * 2.0 * PI
			var nx = cos(angle) * wrap_radius
			var nz = sin(angle) * wrap_radius
			
			# Y stays linear (poles don't wrap)
			var ny = float(y)
			
			# Get noise value using 3D coordinates for seamless wraparound
			var height = noise.get_noise_3d(nx, ny, nz)
			height = (height + 1.0) / 2.0  # Convert to 0-1
			
			# Determine terrain type based on height
			var terrain_type = get_terrain_type_from_height(height)
			
			# Count it
			if not terrain_counts.has(terrain_type):
				terrain_counts[terrain_type] = 0
			terrain_counts[terrain_type] += 1
			
			row_height.append(height)
			row_terrain.append(terrain_type)
		
		height_map.append(row_height)
		terrain_map.append(row_terrain)
	
	# Print terrain distribution
	print("Terrain distribution:")
	for terrain_type in terrain_counts.keys():
		var percent = (terrain_counts[terrain_type] * 100.0) / (world_width * world_height)
		print("  ", TerrainType.keys()[terrain_type], ": ", terrain_counts[terrain_type], " tiles (", "%.1f" % percent, "%)")

func get_terrain_type_from_height(height: float) -> TerrainType:
	# All-land mode: map height directly to land types
	# height is 0..1
	if height < 0.45:
		return TerrainType.PLAINS
	elif height < 0.65:
		return TerrainType.HILLS
	elif height < 0.85:
		return TerrainType.MOUNTAINS
	else:
		return TerrainType.SNOW_PEAKS

func create_terrain_mesh():
	print("Creating terrain with height and texture-based colors...")
	
	# Create a texture from terrain data
	var terrain_texture = create_terrain_texture()
	
	# Create heightmap mesh
	var plane = PlaneMesh.new()
	plane.size = Vector2(world_width * tile_size, world_height * tile_size)
	plane.subdivide_width = world_width - 1
	plane.subdivide_depth = world_height - 1
	
	if terrain_mesh:
		terrain_mesh.mesh = plane
		
		# Apply height to mesh vertices
		var surface_array = plane.get_mesh_arrays()
		if surface_array.size() > 0:
			var vertices = surface_array[Mesh.ARRAY_VERTEX] as PackedVector3Array
			
			# Modify heights based on height_map
			for i in range(vertices.size()):
				var vertex = vertices[i]
				# Map vertex position back to tile coordinates
				var tile_x = int((vertex.x / tile_size) + world_width / 2.0)
				var tile_z = int((vertex.z / tile_size) + world_height / 2.0)
				
				# Clamp to valid range
				tile_x = clamp(tile_x, 0, world_width - 1)
				tile_z = clamp(tile_z, 0, world_height - 1)
				
				# Get height from height_map and apply
				var height = height_map[tile_z][tile_x]
				vertex.y = (height - sea_level) * height_scale
				vertices[i] = vertex
			
			# Update mesh with new heights
			surface_array[Mesh.ARRAY_VERTEX] = vertices
			var array_mesh = ArrayMesh.new()
			array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
			terrain_mesh.mesh = array_mesh
		
		# Material with terrain texture
		var material = StandardMaterial3D.new()
		material.albedo_texture = terrain_texture
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST  # Pixelated look for clear colors
		terrain_mesh.set_surface_override_material(0, material)
		
		print("Terrain created with ", world_width, "x", world_height, " tiles, varied heights and colors")
		
		# Add collision (flat for simplicity)
		var static_body = StaticBody3D.new()
		var collision_shape = CollisionShape3D.new()
		var box_shape = BoxShape3D.new()
		box_shape.size = Vector3(world_width * tile_size, 1, world_height * tile_size)
		collision_shape.shape = box_shape
		collision_shape.position.y = -0.5
		static_body.add_child(collision_shape)
		static_body.collision_layer = 1
		terrain_mesh.add_child(static_body)

func create_terrain_texture() -> ImageTexture:
	"""Create a texture where each pixel represents a terrain tile's color"""
	var image = Image.create(world_width, world_height, false, Image.FORMAT_RGB8)
	
	for y in range(world_height):
		for x in range(world_width):
			var terrain_type = terrain_map[y][x]
			var height = height_map[y][x]
			var color = get_terrain_color(terrain_type, height)
			image.set_pixel(x, y, color)
	
	return ImageTexture.create_from_image(image)

func get_terrain_color(terrain_type: TerrainType, height: float) -> Color:
	# Realistic terrain colors with varied grass tones
	match terrain_type:
		TerrainType.DEEP_OCEAN:
			return Color(0.05, 0.15, 0.4)  # Dark blue (shouldn't appear in all-land mode)
		TerrainType.OCEAN:
			return Color(0.1, 0.3, 0.6)  # Blue (shouldn't appear in all-land mode)
		TerrainType.COAST:
			return Color(0.8, 0.75, 0.5)  # Sandy (shouldn't appear in all-land mode)
		TerrainType.PLAINS:
			# Rich grass greens - varied based on height
			var grass_variation = (height - 0.3) * 0.5  # Subtle variation
			return Color(0.25 + grass_variation * 0.1, 0.55 + grass_variation * 0.2, 0.15)
		TerrainType.HILLS:
			# Darker green for hills (more forested)
			return Color(0.2, 0.45, 0.15)
		TerrainType.MOUNTAINS:
			# Rocky brown/grey for mountains
			return Color(0.45, 0.4, 0.35)
		TerrainType.SNOW_PEAKS:
			# White/light grey snow on peaks
			return Color(0.9, 0.92, 0.95)
	return Color(0.3, 0.6, 0.2)  # Default grass green

func get_height_at_position(pos: Vector2) -> float:
	var x = int((pos.x / tile_size) + world_width / 2.0)
	var y = int((pos.y / tile_size) + world_height / 2.0)
	
	# Wrap x coordinate (horizontal wraparound)
	x = x % world_width
	if x < 0:
		x += world_width
	
	# Clamp y coordinate (vertical bounded at poles)
	y = clamp(y, 0, world_height - 1)
	
	if x >= 0 and x < world_width and y >= 0 and y < world_height:
		return (height_map[y][x] - sea_level) * height_scale
	return 0.0

func get_terrain_at_position(pos: Vector2) -> TerrainType:
	var x = int((pos.x / tile_size) + world_width / 2.0)
	var y = int((pos.y / tile_size) + world_height / 2.0)
	
	# Wrap x coordinate (horizontal wraparound)
	x = x % world_width
	if x < 0:
		x += world_width
	
	# Clamp y coordinate (vertical bounded at poles)
	y = clamp(y, 0, world_height - 1)
	
	if x >= 0 and x < world_width and y >= 0 and y < world_height:
		return terrain_map[y][x]
	return TerrainType.OCEAN
