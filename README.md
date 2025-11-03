# Historical Empire RTS

A real-time strategy game inspired by Empire Earth, featuring progression through historical eras from prehistoric times to the modern age.

## Features

- **12 Historical Eras**: Progress from Prehistoric times to the Information Age
- **Multiple Civilizations**: Each with unique bonuses and units
- **World Map Campaigns**: Play on historically accurate world maps  
- **Era Progression**: Advance through technology, resources, and population
- **Resource Management**: Food, Wood, Stone, Metal, and Knowledge
- **Historical Accuracy**: Units and buildings based on real history

## Building the Game

### Prerequisites
- CMake 3.16 or higher
- C++17 compatible compiler
- SDL2 development libraries
- nlohmann/json library

### Ubuntu/Debian
```bash
sudo apt-get install cmake build-essential
sudo apt-get install libsdl2-dev libsdl2-image-dev libsdl2-ttf-dev libsdl2-mixer-dev
sudo apt-get install nlohmann-json3-dev
```

### Build Instructions
```bash
mkdir build
cd build
cmake ..
make -j4
./HistoricalEmpireRTS
```

## Game Controls

- **Mouse**: Navigate and interact
- **ESC**: Exit game
- **Left Click**: Select units/buildings
- **Right Click**: Move/attack

## Current Status

This is an early prototype with:
- ✅ Basic engine framework (SDL2-based)
- ✅ World generation and rendering
- ✅ Era system foundation
- ✅ Resource management
- ✅ Player system
- 🚧 Unit/building system (in progress)
- 🚧 AI system (planned)
- 🚧 Multiplayer (planned)

## Architecture

The game uses a modular C++ architecture:

- **Engine Layer**: Graphics, input, audio, main loop
- **Game Layer**: World, players, eras, units, buildings
- **Data Layer**: JSON-based configuration for easy modding

## Contributing

This is an open-source project. Contributions are welcome!

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Inspiration

This game is inspired by:
- Empire Earth (Sierra Entertainment)
- Age of Empires series (Microsoft)
- 0 A.D. (Wildfire Games)
- OpenAge (SFT Technologies)