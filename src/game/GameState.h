#pragma once

#include <vector>
#include <memory>

namespace engine {
class Renderer;
}

namespace game {

class World;
class Player;
class Era;

/**
 * Main game state that manages the overall game
 */
class GameState {
public:
    GameState();
    ~GameState();

    bool Initialize();
    void Update(float deltaTime);
    void Render(engine::Renderer* renderer);

    // Game state management
    void StartNewGame();
    void LoadGame(const std::string& filename);
    void SaveGame(const std::string& filename);

private:
    std::unique_ptr<World> world_;
    std::vector<std::unique_ptr<Player>> players_;
    std::unique_ptr<Era> currentEra_;
    
    bool isInitialized_;
    float gameTime_;
};

} // namespace game