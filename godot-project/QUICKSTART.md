# Quick Start Guide - Historical Empire RTS

## Step-by-Step Setup (5 Minutes)

### 1. Install Godot 4 (2 minutes)
```bash
# Ubuntu/Debian
wget https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip
unzip Godot_v4.3-stable_linux.x86_64.zip
chmod +x Godot_v4.3-stable_linux.x86_64
./Godot_v4.3-stable_linux.x86_64
```

Or download from: https://godotengine.org/download/linux/

### 2. Import Project (1 minute)
1. Launch Godot
2. Click "Import"
3. Navigate to `/home/huangwz/cpp/ee-project/godot-project`
4. Select `project.godot`
5. Click "Import & Edit"

### 3. Set Up Main Scene (2 minutes)

**Method A: Manual Setup** (Learn the engine)
Follow README.md "Create the Main Scene" section

**Method B: Quick Template** (Faster)
I'll create a basic scene template for you - coming next!

### 4. Test Run
Press **F5** or click Play button ▶️

## What You'll See

- 3D green terrain
- Camera controls (WASD to move)
- Mouse wheel to zoom
- Q/E to rotate camera

## Next Steps

1. **Add Units**:
   - Scene → New Scene → CharacterBody3D
   - Attach `unit.gd` script
   - Add mesh and collision

2. **Test Selection**:
   - Run game (F5)
   - Click on terrain (sets up navigation)
   - Right-click to command

3. **Customize**:
   - Adjust camera speed in Inspector
   - Modify eras in `era_manager.gd`
   - Change resources in `resource_manager.gd`

## Common First Steps

```gdscript
# Add this to any script to print debug info
func _ready():
    print("My script is running!")

# Test resource system
func test_resources():
    var rm = get_node("/root/Main/Managers/GameManager/ResourceManager")
    rm.add_resources(0, {"food": 100})
    print("Resources: ", rm.get_resources(0))
```

## Help!

- **"Navigation not working"**: Add NavigationRegion3D to World
- **"Camera too fast"**: Select RTSCamera → Inspector → Reduce move_speed
- **"Can't see units"**: Add DirectionalLight3D to scene

Happy coding! 🎮