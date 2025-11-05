extends Node3D
## World - Generates world map with continents, oceans, mountains like EU4

@export var world_width: int = 200  # Map width
@export var world_height: int = 200  # Map height (changed to 200 for square map)
@export var tile_size: float = 2.0
@export var height_scale: float = 20.0  # How tall mountains are
@export var sea_level: float = -1.0  # All-land mode (no sea)

@onready var terrain_mesh: MeshInstance3D = $TerrainMesh

# Terrain types (topography/elevation)
enum TerrainType {
	OCEAN,
	PLAINS,
	HILLS,
	MOUNTAINS,
	PEAKS
}

# Soil types (composition/fertility)
enum SoilType {
	# Coarse-grained soils
	SANDY_SOIL,      # Desert/coastal sandy soil
	DESERT_SOIL,     # Dry, nutrient-poor
	# Fine-grained soils
	CLAY_SOIL,       # Heavy, water-retaining
	SILT_SOIL,       # Smooth, retains water
	LOAMY_SOIL,      # Ideal balanced soil
	# Organic soils
	FOREST_SOIL,     # Dark, humus-rich
	PRAIRIE_SOIL,    # Dark, fertile grassland (chernozem)
	PEATY_SOIL,      # Moisture-rich, organic
	# Geologically important
	RED_SOIL,        # Iron-rich tropical/subtropical
	LATERITE_SOIL,   # Reddish, tropical
	VOLCANIC_SOIL,   # Highly fertile ash-based
	# Mountain soils
	MOUNTAIN_SOIL,   # Shallow, rocky
	ALPINE_SOIL,     # Thin, high-altitude
	# Special
	SNOW_ICE         # Permanent snow/ice
}

var height_map: Array = []  # Stores height value for each tile
var terrain_map: Array = []  # Stores terrain type (topography) for each tile
var soil_map: Array = []  # Stores soil type for each tile
var moisture_map: Array = []  # Stores moisture/climate data

func _ready():
	print("World._ready() called")
	if not terrain_mesh:
		push_error("TerrainMesh node not found!")
		return
	print("TerrainMesh found: ", terrain_mesh)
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
	
	# Moisture/climate noise for soil variation
	var moisture_noise = FastNoiseLite.new()
	moisture_noise.seed = randi() + 1000
	moisture_noise.frequency = 0.03
	moisture_noise.fractal_octaves = 3
	
	height_map.clear()
	terrain_map.clear()
	soil_map.clear()
	moisture_map.clear()
	
	# Count types for debugging
	var terrain_counts = {}
	var soil_counts = {}
	
	# For seamless wraparound, we use trigonometric mapping for x-axis
	# This makes left edge connect smoothly to right edge
	var wrap_radius = world_width / (2.0 * PI)
	
	for y in range(world_height):
		var row_height = []
		var row_terrain = []
		var row_soil = []
		var row_moisture = []
		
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
			
			# Get moisture/climate value
			var moisture = moisture_noise.get_noise_3d(nx, ny, nz)
			moisture = (moisture + 1.0) / 2.0  # Convert to 0-1
			
			# Determine terrain type (topography) from height
			var terrain_type = get_terrain_type_from_height(height)
			
			# Determine soil type from height, moisture, and latitude
			var soil_type = get_soil_type_from_conditions(height, moisture, y, terrain_type)
			
			# Count them
			if not terrain_counts.has(terrain_type):
				terrain_counts[terrain_type] = 0
			terrain_counts[terrain_type] += 1
			
			if not soil_counts.has(soil_type):
				soil_counts[soil_type] = 0
			soil_counts[soil_type] += 1
			
			row_height.append(height)
			row_terrain.append(terrain_type)
			row_soil.append(soil_type)
			row_moisture.append(moisture)
		
		height_map.append(row_height)
		terrain_map.append(row_terrain)
		soil_map.append(row_soil)
		moisture_map.append(row_moisture)
	
	# Print distributions
	print("Terrain (topography) distribution:")
	for terrain_type in terrain_counts.keys():
		var percent = (terrain_counts[terrain_type] * 100.0) / (world_width * world_height)
		print("  ", TerrainType.keys()[terrain_type], ": ", "%.1f" % percent, "%")
	
	print("Soil type distribution:")
	for soil_type in soil_counts.keys():
		var percent = (soil_counts[soil_type] * 100.0) / (world_width * world_height)
		print("  ", SoilType.keys()[soil_type], ": ", "%.1f" % percent, "%")

func get_terrain_type_from_height(height: float) -> TerrainType:
	"""Determine terrain type (topography) based on elevation"""
	if height < 0.35:
		return TerrainType.PLAINS
	elif height < 0.60:
		return TerrainType.HILLS
	elif height < 0.85:
		return TerrainType.MOUNTAINS
	else:
		return TerrainType.PEAKS

func get_soil_type_from_conditions(height: float, moisture: float, latitude: int, terrain: TerrainType) -> SoilType:
	"""Determine soil type based on elevation, moisture, climate, and terrain"""
	# Calculate latitude factor (0 = equator/middle, 1 = poles)
	var lat_factor = abs(float(latitude - world_height / 2) / (world_height / 2.0))
	
	# Peaks always have snow/ice
	if terrain == TerrainType.PEAKS:
		return SoilType.SNOW_ICE
	
	# Mountains - rocky soils
	if terrain == TerrainType.MOUNTAINS:
		if lat_factor > 0.7:
			return SoilType.ALPINE_SOIL  # Near poles = alpine
		else:
			return SoilType.MOUNTAIN_SOIL  # Rocky mountain soil
	
	# Hills - varied based on moisture
	if terrain == TerrainType.HILLS:
		if moisture < 0.3:
			return SoilType.CLAY_SOIL  # Dry hills
		elif moisture < 0.65:
			return SoilType.PRAIRIE_SOIL  # Grassland hills
		else:
			return SoilType.FOREST_SOIL  # Forested hills
	
	# Plains - most variety based on moisture and climate
	if terrain == TerrainType.PLAINS:
		# Very dry = desert
		if moisture < 0.25:
			return SoilType.SANDY_SOIL if moisture < 0.15 else SoilType.DESERT_SOIL
		# Dry = various soils
		elif moisture < 0.45:
			if lat_factor < 0.4:
				return SoilType.RED_SOIL  # Tropical dry = red soil
			else:
				return SoilType.SILT_SOIL  # Temperate dry = silt
		# Medium moisture = best farmland
		elif moisture < 0.65:
			if lat_factor > 0.5:
				return SoilType.PRAIRIE_SOIL  # Temperate grasslands (chernozem!)
			else:
				return SoilType.LOAMY_SOIL  # Tropical/subtropical farmland
		# Wet = organic soils
		else:
			if moisture > 0.8:
				return SoilType.PEATY_SOIL  # Very wet = peat
			else:
				return SoilType.FOREST_SOIL  # Wet = forest
	
	# Default
	return SoilType.LOAMY_SOIL

func create_terrain_mesh():
	print("Creating terrain with height and texture-based colors...")
	
	# Create a texture from terrain data
	var terrain_texture = create_terrain_texture()
	
	# Create heightmap mesh with more subdivisions for smoother terrain
	var plane = PlaneMesh.new()
	plane.size = Vector2(world_width * tile_size, world_height * tile_size)
	# Higher subdivisions = smoother terrain (but heavier)
	plane.subdivide_width = world_width - 1
	plane.subdivide_depth = world_height - 1
	
	print("Plane mesh size: ", plane.size, ", subdivisions: ", plane.subdivide_width, "x", plane.subdivide_depth)
	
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
		
		# Realistic PBR material with advanced features
		var material = StandardMaterial3D.new()
		material.albedo_texture = terrain_texture
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
		# PBR settings for realistic terrain
		material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		material.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX  # Realistic specular
		
		# Natural terrain material properties
		material.metallic = 0.0  # Soil is not metallic
		material.roughness = 0.95  # Very rough surface (soil/earth)
		
		# Subsurface scattering for organic look (subtle)
		material.subsurf_scatter_enabled = true
		material.subsurf_scatter_strength = 0.05
		material.subsurf_scatter_skin_mode = false
		
		# Ambient occlusion for depth and realism
		material.ao_enabled = true
		material.ao_light_affect = 0.8
		material.ao_on_uv2 = false
		
		# Height-based displacement effect (makes terrain feel more 3D)
		material.heightmap_enabled = false  # We already have actual geometry height
		
		# Normal mapping would go here if we had a normal map texture
		# For now, rely on geometry and lighting
		
		# Anisotropy for directional highlights (subtle)
		material.anisotropy_enabled = false  # Soil is isotropic
		
		# Clearcoat disabled (not relevant for terrain)
		material.clearcoat_enabled = false
		
		terrain_mesh.set_surface_override_material(0, material)
		
		print("✓ Terrain mesh created successfully!")
		print("  - Mesh triangles: ", (world_width - 1) * (world_height - 1) * 2)
		print("  - Material texture size: ", terrain_texture.get_width(), "x", terrain_texture.get_height())
		print("  - Position: ", terrain_mesh.global_position)
		print("  - Visible: ", terrain_mesh.visible)
		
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
	"""Create a photorealistic texture with detailed soil patterns"""
	# Create ultra high-res texture for realism
	var tex_width = world_width * 8  # 8x resolution for ultra detail
	var tex_height = world_height * 8
	var image = Image.create(tex_width, tex_height, false, Image.FORMAT_RGB8)
	
	# Multi-layer detail noise for photorealistic terrain
	var detail_noise = FastNoiseLite.new()
	detail_noise.seed = randi()
	detail_noise.frequency = 1.2  # High frequency for fine grain
	detail_noise.fractal_octaves = 4
	detail_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	
	# Macro detail noise for larger patterns
	var macro_noise = FastNoiseLite.new()
	macro_noise.seed = randi() + 500
	macro_noise.frequency = 0.3
	macro_noise.fractal_octaves = 3
	
	# Micro detail for soil particles
	var micro_noise = FastNoiseLite.new()
	micro_noise.seed = randi() + 1000
	micro_noise.frequency = 3.0
	micro_noise.fractal_octaves = 2
	
	for y in range(tex_height):
		for x in range(tex_width):
			# Map texture coordinates back to terrain tiles
			var tile_x = float(x) / 8.0
			var tile_y = float(y) / 8.0
			
			var ix = int(tile_x)
			var iy = int(tile_y)
			
			# Clamp to valid range
			ix = clamp(ix, 0, world_width - 1)
			iy = clamp(iy, 0, world_height - 1)
			
			var soil_type = soil_map[iy][ix]
			var height = height_map[iy][ix]
			var base_color = get_soil_color(soil_type)
			
			# Multi-layer noise for photorealism
			var detail = detail_noise.get_noise_2d(float(x), float(y))
			detail = (detail + 1.0) / 2.0  # Convert to 0-1
			
			var macro = macro_noise.get_noise_2d(float(x) * 0.5, float(y) * 0.5)
			macro = (macro + 1.0) / 2.0
			
			var micro = micro_noise.get_noise_2d(float(x), float(y))
			micro = (micro + 1.0) / 2.0
			
			# Apply sophisticated multi-layer detail based on soil type
			var final_color = base_color
			
			if soil_type == SoilType.SANDY_SOIL or soil_type == SoilType.DESERT_SOIL:
				# Sandy: high contrast micro detail, subtle macro patterns
				var detail_factor = 0.7 + detail * 0.6
				var micro_factor = 0.85 + micro * 0.3
				var macro_factor = 0.9 + macro * 0.2
				final_color = base_color * detail_factor * micro_factor * macro_factor
				
			elif soil_type == SoilType.PRAIRIE_SOIL or soil_type == SoilType.FOREST_SOIL or soil_type == SoilType.LOAMY_SOIL:
				# Rich dark soil: organic texture with clumping
				var detail_factor = 0.75 + detail * 0.5
				var macro_factor = 0.85 + macro * 0.3
				var micro_factor = 0.9 + micro * 0.2
				final_color = base_color * detail_factor * macro_factor * micro_factor
				# Add slight hue variation for organic feel
				final_color = final_color.lerp(base_color * 1.1, micro * 0.15)
				
			elif soil_type == SoilType.MOUNTAIN_SOIL or soil_type == SoilType.ALPINE_SOIL:
				# Rocky: sharp detail, high variation
				var detail_factor = 0.6 + detail * 0.8
				var macro_factor = 0.7 + macro * 0.6
				var micro_factor = 0.8 + micro * 0.4
				final_color = base_color * detail_factor * macro_factor * micro_factor
				
			elif soil_type == SoilType.CLAY_SOIL or soil_type == SoilType.SILT_SOIL:
				# Clay/silt: smooth but with cracks
				var detail_factor = 0.85 + detail * 0.3
				var macro_factor = 0.8 + macro * 0.4  # Crack patterns
				var micro_factor = 0.95 + micro * 0.1
				final_color = base_color * detail_factor * macro_factor * micro_factor
				
			elif soil_type == SoilType.RED_SOIL or soil_type == SoilType.LATERITE_SOIL:
				# Laterite: earthy texture with mineral streaks
				var detail_factor = 0.75 + detail * 0.5
				var macro_factor = 0.8 + macro * 0.4
				var micro_factor = 0.88 + micro * 0.24
				final_color = base_color * detail_factor * macro_factor * micro_factor
				# Add reddish highlights
				final_color.r = min(final_color.r * (1.0 + macro * 0.15), 1.0)
				
			elif soil_type == SoilType.SNOW_ICE:
				# Snow: smooth with subtle detail
				var detail_factor = 0.9 + detail * 0.2
				var macro_factor = 0.92 + macro * 0.16
				final_color = base_color * detail_factor * macro_factor
				
			else:
				# Default: moderate detail
				var detail_factor = 0.8 + detail * 0.4
				var macro_factor = 0.85 + macro * 0.3
				final_color = base_color * detail_factor * macro_factor
			
			# Clamp to valid color range
			final_color.r = clamp(final_color.r, 0.0, 1.0)
			final_color.g = clamp(final_color.g, 0.0, 1.0)
			final_color.b = clamp(final_color.b, 0.0, 1.0)
			
			image.set_pixel(x, y, final_color)
	
	return ImageTexture.create_from_image(image)

func get_soil_color(soil_type: SoilType) -> Color:
	"""Get realistic color for each soil type"""
	match soil_type:
		SoilType.SANDY_SOIL:
			return Color(0.85, 0.78, 0.65)  # Light tan sand
		SoilType.DESERT_SOIL:
			return Color(0.78, 0.70, 0.58)  # Dusty beige
		SoilType.CLAY_SOIL:
			return Color(0.62, 0.52, 0.45)  # Reddish-grey
		SoilType.SILT_SOIL:
			return Color(0.68, 0.60, 0.50)  # Medium brown
		SoilType.LOAMY_SOIL:
			return Color(0.52, 0.42, 0.32)  # Rich dark brown
		SoilType.FOREST_SOIL:
			return Color(0.38, 0.30, 0.24)  # Very dark brown (humus)
		SoilType.PRAIRIE_SOIL:
			return Color(0.30, 0.26, 0.22)  # Black-brown (chernozem)
		SoilType.PEATY_SOIL:
			return Color(0.28, 0.24, 0.20)  # Dark peat
		SoilType.RED_SOIL:
			return Color(0.68, 0.42, 0.35)  # Reddish-brown (laterite)
		SoilType.LATERITE_SOIL:
			return Color(0.72, 0.38, 0.30)  # Bright red
		SoilType.VOLCANIC_SOIL:
			return Color(0.35, 0.30, 0.28)  # Dark volcanic ash
		SoilType.MOUNTAIN_SOIL:
			return Color(0.55, 0.50, 0.46)  # Grey-brown rocky
		SoilType.ALPINE_SOIL:
			return Color(0.70, 0.68, 0.65)  # Light grey
		SoilType.SNOW_ICE:
			return Color(0.96, 0.97, 0.98)  # Bright white
	return Color(0.6, 0.5, 0.4)  # Default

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

func get_soil_at_position(pos: Vector2) -> SoilType:
	var x = int((pos.x / tile_size) + world_width / 2.0)
	var y = int((pos.y / tile_size) + world_height / 2.0)
	
	# Wrap x coordinate (horizontal wraparound)
	x = x % world_width
	if x < 0:
		x += world_width
	
	# Clamp y coordinate (vertical bounded at poles)
	y = clamp(y, 0, world_height - 1)
	
	if x >= 0 and x < world_width and y >= 0 and y < world_height:
		return soil_map[y][x]
	return SoilType.SANDY_SOIL
