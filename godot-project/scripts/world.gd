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
	
	# Create heightmap mesh with MUCH higher subdivisions for smooth terrain
	var plane = PlaneMesh.new()
	plane.size = Vector2(world_width * tile_size, world_height * tile_size)
	# Ultra-high subdivisions for smooth, natural terrain (8x detail)
	plane.subdivide_width = (world_width * 4) - 1
	plane.subdivide_depth = (world_height * 4) - 1
	
	print("Plane mesh size: ", plane.size, ", subdivisions: ", plane.subdivide_width, "x", plane.subdivide_depth)
	
	if terrain_mesh:
		terrain_mesh.mesh = plane
		
		# Apply height to mesh vertices with smooth interpolation
		var surface_array = plane.get_mesh_arrays()
		if surface_array.size() > 0:
			var vertices = surface_array[Mesh.ARRAY_VERTEX] as PackedVector3Array
			
			# Smooth height application with bilinear interpolation
			for i in range(vertices.size()):
				var vertex = vertices[i]
				# Map vertex position to tile coordinates (float for interpolation)
				var tile_x = (vertex.x / tile_size) + world_width / 2.0
				var tile_z = (vertex.z / tile_size) + world_height / 2.0
				
				# Bilinear interpolation for ultra-smooth terrain
				tile_x = clamp(tile_x, 0, world_width - 1)
				tile_z = clamp(tile_z, 0, world_height - 1)
				
				var x0 = int(floor(tile_x))
				var x1 = min(x0 + 1, world_width - 1)
				var z0 = int(floor(tile_z))
				var z1 = min(z0 + 1, world_height - 1)
				
				var fx = tile_x - x0
				var fz = tile_z - z0
				
				# Get heights at four corners
				var h00 = height_map[z0][x0]
				var h10 = height_map[z0][x1]
				var h01 = height_map[z1][x0]
				var h11 = height_map[z1][x1]
				
				# Bilinear interpolation
				var h0 = lerp(h00, h10, fx)
				var h1 = lerp(h01, h11, fx)
				var height = lerp(h0, h1, fz)
				
				vertex.y = (height - sea_level) * height_scale
				vertices[i] = vertex
			
			# Update mesh with new heights
			surface_array[Mesh.ARRAY_VERTEX] = vertices
			var array_mesh = ArrayMesh.new()
			array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
			terrain_mesh.mesh = array_mesh
		
		# Create photorealistic PBR material with normal mapping
		var material = StandardMaterial3D.new()
		material.albedo_texture = terrain_texture
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
		# Generate normal map from height data for realistic lighting
		var normal_texture = create_normal_map()
		material.normal_enabled = true
		material.normal_texture = normal_texture
		material.normal_scale = 1.5  # Subtle surface detail
		
		# CRITICAL: Realistic PBR settings
		material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		material.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY  # Photorealistic diffuse
		material.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		
		# Natural earth material properties
		material.metallic = 0.0
		material.roughness = 0.95  # Earth is very rough (matte)
		
		# Enable depth features
		material.ao_enabled = true
		material.ao_light_affect = 1.2  # Strong ambient occlusion
		
		# Detail texture for close-up realism
		material.detail_enabled = true
		material.detail_mask = create_detail_mask()
		material.detail_albedo = create_detail_texture()
		material.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MIX
		material.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1
		
		# Disable cartoon effects
		material.emission_enabled = false
		material.rim_enabled = false
		material.clearcoat_enabled = false
		material.anisotropy_enabled = false
		material.heightmap_enabled = false
		material.subsurf_scatter_enabled = false
		material.backlight_enabled = false
		material.refraction_enabled = false
		material.proximity_fade_enabled = false
		material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_DISABLED
		
		# Depth and detail
		material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
		material.cull_mode = BaseMaterial3D.CULL_BACK
		material.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
		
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
	"""Create texture with smooth color transitions based on height"""
	var tex_width = world_width * 4
	var tex_height = world_height * 4
	var image = Image.create(tex_width, tex_height, false, Image.FORMAT_RGB8)
	
	# Very subtle natural variation
	var noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.6
	noise.fractal_octaves = 2
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	
	for y in range(tex_height):
		for x in range(tex_width):
			var tile_x_float = float(x) / 4.0
			var tile_y_float = float(y) / 4.0
			
			# Bilinear sampling for smooth color transitions
			var x0 = int(floor(tile_x_float))
			var x1 = min(x0 + 1, world_width - 1)
			var y0 = int(floor(tile_y_float))
			var y1 = min(y0 + 1, world_height - 1)
			
			var fx = tile_x_float - x0
			var fy = tile_y_float - y0
			
			# Sample heights at four corners for smooth gradient
			var h00 = height_map[y0][x0]
			var h10 = height_map[y0][x1]
			var h01 = height_map[y1][x0]
			var h11 = height_map[y1][x1]
			
			# Interpolated height
			var h0 = lerp(h00, h10, fx)
			var h1 = lerp(h01, h11, fx)
			var height = lerp(h0, h1, fy)
			
			# Sample moisture for blending
			var m00 = moisture_map[y0][x0]
			var m10 = moisture_map[y0][x1]
			var m01 = moisture_map[y1][x0]
			var m11 = moisture_map[y1][x1]
			
			var m0 = lerp(m00, m10, fx)
			var m1 = lerp(m01, m11, fx)
			var moisture = lerp(m0, m1, fy)
			
			# Get base color from HEIGHT-BASED gradient (smooth transitions)
			var base_color = get_color_from_height(height, moisture)
			
			# Very subtle texture variation
			var n = noise.get_noise_2d(float(x), float(y))
			n = (n + 1.0) / 2.0
			var variation = 0.92 + n * 0.16
			var final_color = base_color * variation
			
			# Wet soil is darker
			if moisture > 0.65:
				var wetness = (moisture - 0.65) * 0.6
				final_color = final_color * (1.0 - wetness)
			
			# Altitude atmospheric fade
			if height > 0.75:
				var fade = (height - 0.75) * 1.2
				final_color = final_color.lerp(Color(0.68, 0.72, 0.78), fade)
			
			# Natural desaturation
			var grey = (final_color.r + final_color.g + final_color.b) / 3.0
			final_color = final_color.lerp(Color(grey, grey, grey), 0.08)
			
			# Clamp
			final_color.r = clamp(final_color.r, 0.0, 1.0)
			final_color.g = clamp(final_color.g, 0.0, 1.0)
			final_color.b = clamp(final_color.b, 0.0, 1.0)
			
			image.set_pixel(x, y, final_color)
	
	return ImageTexture.create_from_image(image)

func get_color_from_height(height: float, moisture: float) -> Color:
	"""Real earth color gradient based on elevation - photorealistic tones"""
	
	# Photorealistic earth colors (like actual satellite imagery)
	var low_color = Color(0.35, 0.40, 0.28)      # Dark green-brown - valleys
	var mid_low_color = Color(0.45, 0.48, 0.35)  # Olive - plains
	var mid_color = Color(0.52, 0.50, 0.40)      # Tan-olive - foothills
	var mid_high_color = Color(0.58, 0.54, 0.46) # Warm grey-brown - mountains
	var high_color = Color(0.62, 0.60, 0.54)     # Light grey-brown - high peaks
	var peak_color = Color(0.68, 0.66, 0.62)     # Stone grey - highest peaks
	
	# Add more green to wet areas (vegetation)
	if moisture > 0.5:
		var green_boost = (moisture - 0.5) * 0.6
		low_color = low_color.lerp(Color(0.30, 0.42, 0.28), green_boost)
		mid_low_color = mid_low_color.lerp(Color(0.38, 0.50, 0.32), green_boost)
		mid_color = mid_color.lerp(Color(0.44, 0.52, 0.36), green_boost)
	
	# Dry areas are more brown/tan
	if moisture < 0.4:
		var dry_factor = (0.4 - moisture) * 0.5
		low_color = low_color.lerp(Color(0.48, 0.42, 0.32), dry_factor)
		mid_low_color = mid_low_color.lerp(Color(0.56, 0.48, 0.36), dry_factor)
		mid_color = mid_color.lerp(Color(0.60, 0.52, 0.40), dry_factor)
	
	# Smooth gradient interpolation
	var color: Color
	
	if height < 0.2:
		# Lowlands (0.0 - 0.2)
		var t = height / 0.2
		color = low_color.lerp(mid_low_color, t)
	elif height < 0.4:
		# Plains (0.2 - 0.4)
		var t = (height - 0.2) / 0.2
		color = mid_low_color.lerp(mid_color, t)
	elif height < 0.6:
		# Foothills (0.4 - 0.6)
		var t = (height - 0.4) / 0.2
		color = mid_color.lerp(mid_high_color, t)
	elif height < 0.8:
		# Mountains (0.6 - 0.8)
		var t = (height - 0.6) / 0.2
		color = mid_high_color.lerp(high_color, t)
	else:
		# High peaks (0.8 - 1.0)
		var t = (height - 0.8) / 0.2
		color = high_color.lerp(peak_color, t)
	
	return color

func create_normal_map() -> ImageTexture:
	"""Generate normal map from height data for realistic surface lighting"""
	var tex_width = world_width * 4
	var tex_height = world_height * 4
	var image = Image.create(tex_width, tex_height, false, Image.FORMAT_RGB8)
	
	for y in range(tex_height):
		for x in range(tex_width):
			var tile_x = float(x) / 4.0
			var tile_y = float(y) / 4.0
			
			# Sample neighboring heights for normal calculation
			var h_center = sample_height_smooth(tile_x, tile_y)
			var h_left = sample_height_smooth(tile_x - 0.5, tile_y)
			var h_right = sample_height_smooth(tile_x + 0.5, tile_y)
			var h_up = sample_height_smooth(tile_x, tile_y - 0.5)
			var h_down = sample_height_smooth(tile_x, tile_y + 0.5)
			
			# Calculate normal from height differences
			var dx = (h_right - h_left) * 2.0
			var dy = (h_down - h_up) * 2.0
			
			var normal = Vector3(-dx, 2.0, -dy).normalized()
			
			# Convert to RGB (0-1 range to 0-255)
			var color = Color(
				normal.x * 0.5 + 0.5,
				normal.y * 0.5 + 0.5,
				normal.z * 0.5 + 0.5
			)
			
			image.set_pixel(x, y, color)
	
	return ImageTexture.create_from_image(image)

func create_detail_texture() -> ImageTexture:
	"""Create high-frequency detail texture for close-up realism"""
	var size = 512
	var image = Image.create(size, size, false, Image.FORMAT_RGB8)
	
	var noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.8
	noise.fractal_octaves = 4
	
	for y in range(size):
		for x in range(size):
			var n = noise.get_noise_2d(float(x), float(y))
			n = (n + 1.0) / 2.0
			
			# Subtle brown/tan detail
			var detail_color = Color(0.5, 0.48, 0.42) * (0.9 + n * 0.2)
			image.set_pixel(x, y, detail_color)
	
	return ImageTexture.create_from_image(image)

func create_detail_mask() -> ImageTexture:
	"""Create mask for detail texture application"""
	var size = 512
	var image = Image.create(size, size, false, Image.FORMAT_L8)
	
	for y in range(size):
		for x in range(size):
			# Uniform detail application
			image.set_pixel(x, y, Color(0.5, 0.5, 0.5))
	
	return ImageTexture.create_from_image(image)

func sample_height_smooth(x: float, y: float) -> float:
	"""Sample height with bilinear interpolation"""
	x = clamp(x, 0, world_width - 1)
	y = clamp(y, 0, world_height - 1)
	
	var x0 = int(floor(x))
	var x1 = min(x0 + 1, world_width - 1)
	var y0 = int(floor(y))
	var y1 = min(y0 + 1, world_height - 1)
	
	var fx = x - x0
	var fy = y - y0
	
	var h00 = height_map[y0][x0]
	var h10 = height_map[y0][x1]
	var h01 = height_map[y1][x0]
	var h11 = height_map[y1][x1]
	
	var h0 = lerp(h00, h10, fx)
	var h1 = lerp(h01, h11, fx)
	
	return lerp(h0, h1, fy)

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
