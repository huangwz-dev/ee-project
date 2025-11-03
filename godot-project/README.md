# Historical Empire RTS - Godot 4 Edition

A real-time strategy game spanning 12 historical eras from prehistoric times to the information age, built with **Godot 4**.

## 🎮 Features

### Built-in 3D Engine
- ✅ **3D Graphics** with modern rendering
- ✅ **Physics & Collision** - Units navigate intelligently
- ✅ **Pathfinding** - NavigationAgent3D for smart movement
- ✅ **Camera Controls** - Rotate, zoom, edge scrolling
- ✅ **Selection System** - Click or box-select units

### Historical RTS Gameplay
- 🏛️ **12 Historical Eras** - Prehistoric to Information Age
- 🌍 **World Map System** - Large procedurally generated terrain
- 📊 **Resource Management** - Food, Wood, Stone, Metal, Knowledge
- 👥 **Multiple Civilizations** - Unique bonuses per culture
- 🏗️ **Era Progression** - Advance through technology and time

## 📋 Requirements

### Install Godot 4
1. Download **Godot 4.3** (or later) from https://godotengine.org/download
2. Choose **Godot Engine - .NET version** if you want C# support
3. Or choose **Standard version** for GDScript only (recommended for beginners)

### System Requirements
- **OS**: Windows 10+, Linux, or macOS
- **GPU**: Any GPU with OpenGL 3.3+ or Vulkan support
- **RAM**: 4GB minimum, 8GB recommended
- **Storage**: 500MB for engine + project

## 🚀 Getting Started

### 1. Open the Project
```bash
# Navigate to the godot project directory
cd /home/huangwz/cpp/ee-project/godot-project

# Open Godot 4
# In Godot: Click "Import" and select this folder
# Or double-click project.godot file
```

### 2. Project Structure
```
godot-project/
├── project.godot          # Main project configuration
├── scenes/                # Game scenes
│   ├── main.tscn         # Main game scene
│   ├── unit.tscn         # Unit prefab
│   └── building.tscn     # Building prefab
├── scripts/               # GDScript code
│   ├── game_manager.gd   # Core game logic
│   ├── era_manager.gd    # Historical era system
│   ├── resource_manager.gd # Resource handling
│   ├── rts_camera.gd     # Camera controls
│   ├── unit.gd           # Unit behavior
│   ├── selection_manager.gd # Unit selection
│   ├── world.gd          # Terrain generation
│   └── game_ui.gd        # User interface
├── assets/                # Graphics, sounds, models
└── data/                  # Game data (JSON configs)
```

### 3. Create the Main Scene

In Godot Editor:

1. **Create Main Scene** (scenes/main.tscn):
   - Root: Node3D (name it "Main")
   - Add child: Node (name it "Managers")
   - Under Managers, add Node with script `game_manager.gd`
   - Under GameManager, add Node with script `era_manager.gd`
   - Under GameManager, add Node with script `resource_manager.gd`
   - Add child to Main: Node with script `selection_manager.gd`

2. **Add World**:
   - Add Node3D to Main (name it "World")
   - Attach script `world.gd`
   - Add MeshInstance3D child (name it "TerrainMesh")

3. **Add Camera**:
   - Add Node3D to Main (name it "RTSCamera")
   - Add Camera3D as child
   - Attach script `rts_camera.gd` to RTSCamera

4. **Add Lighting**:
   - Add DirectionalLight3D to Main
   - Rotate it to shine down (-45° on X axis)

5. **Add UI**:
   - Add CanvasLayer to Main (name it "UI")
   - Add Control child with script `game_ui.gd`
   - Add UI elements (labels, panels) for resources and era display

6. **Save** the scene as `scenes/main.tscn`

### 4. Create Unit Scene

1. **Create Unit Scene** (scenes/unit.tscn):
   - Root: CharacterBody3D (name it "Unit")
   - Attach script `unit.gd`
   - Add MeshInstance3D child
     - Add BoxMesh or CapsuleMesh
   - Add CollisionShape3D child
     - Match the mesh shape
   - Add NavigationAgent3D child
   - Add Node3D child (name it "SelectionIndicator")
     - Add MeshInstance3D with torus or ring mesh
     - Set different color/material

2. **Add to "units" group**:
   - Select Unit root node
   - Go to Node tab → Groups
   - Add group "units"

3. **Save** as `scenes/unit.tscn`

## 🎮 Controls

| Action | Key/Mouse |
|--------|-----------|
| Move Camera | W/A/S/D or Edge Scrolling |
| Rotate Camera | Q/E |
| Zoom | Mouse Wheel or Page Up/Down |
| Select Unit | Left Click |
| Box Select | Click + Drag |
| Command Unit | Right Click |
| Pause | Escape |

## 🏗️ Building the Game

### Quick Test
1. Press **F5** in Godot to run the game
2. Or click the Play button (▶️) in top-right

### Current Features (Implemented)
- ✅ 3D terrain generation
- ✅ RTS camera controls
- ✅ Unit movement with pathfinding
- ✅ Unit selection (click and box select)
- ✅ Resource management system
- ✅ Era progression framework
- ✅ Game UI with resource display

### Coming Soon
- 🚧 Building construction
- 🚧 Unit production
- 🚧 Combat system
- 🚧 Technology research
- 🚧 AI opponents
- 🚧 Multiplayer

## 📚 Learning Resources

### Godot Tutorials
- Official Docs: https://docs.godotengine.org/en/stable/
- 3D Tutorial: https://docs.godotengine.org/en/stable/tutorials/3d/
- Navigation: https://docs.godotengine.org/en/stable/tutorials/navigation/

### RTS-Specific
- Pathfinding: Use NavigationAgent3D (already included!)
- Selection: Use Raycasting (implemented in selection_manager.gd)
- Camera: Study rts_camera.gd for Empire Earth-style controls

## 🔧 Customization

### Add New Eras
Edit `scripts/era_manager.gd` → ERAS array

### Modify Resources
Edit `scripts/resource_manager.gd` → Resource types

### Change Camera Speed
Select RTSCamera in scene → Inspector → Adjust exported variables

### Add Civilizations
Create new script or JSON file in `data/` folder

## 🐛 Troubleshooting

### "Cannot find NavigationAgent3D"
- Make sure you're using Godot 4.x (not 3.x)
- NavigationAgent3D is built into Godot 4

### Units not moving
- Check that World has navigation region
- Ensure unit has NavigationAgent3D child
- Verify collision layers are correct

### Camera not responding
- Check Input Map in Project Settings
- Verify camera script is attached to node

## 🤝 Contributing

This is a learning project! Feel free to:
- Add new features
- Improve graphics
- Create historical scenarios
- Build civilizations
- Design units and buildings

## 📖 Next Steps

1. **Add more units**: Duplicate unit.tscn and modify
2. **Create buildings**: Make building.tscn similar to unit
3. **Add models**: Import 3D models from Blender or asset stores
4. **Implement combat**: Add health, damage, and attack logic
5. **Build technology tree**: Create research system
6. **Design scenarios**: Historical battles and campaigns

## 💡 Tips

- Use **Groups** to organize units by type
- **Signals** make communication between nodes easy
- **@export** variables appear in Inspector for easy tweaking
- **NavigationServer3D** handles pathfinding automatically
- Study built-in demos in Godot for examples

## 🎯 Philosophy

**Godot 4 gives you:**
- 3D graphics without coding OpenGL
- Physics without coding collision
- Pathfinding without coding A*
- Professional tools for free

**You focus on:**
- Game design
- Historical accuracy
- Fun gameplay
- Strategy depth

That's the power of a modern game engine! 🚀

---

**Have fun building your historical empire!** 🏛️👑