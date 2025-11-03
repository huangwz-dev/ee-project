#pragma once

#include <SDL2/SDL.h>
#include <memory>
#include <vector>

namespace engine {

class Renderer;
class InputManager;
class AudioManager;
class GameState;

/**
 * Main engine class that manages the game loop and core systems
 */
class Engine {
public:
    Engine();
    ~Engine();

    // Initialize the engine
    bool Initialize(int screenWidth, int screenHeight, const char* title);
    
    // Run the main game loop
    void Run();
    
    // Shutdown the engine
    void Shutdown();

    // Getters for engine subsystems
    Renderer* GetRenderer() const { return renderer_.get(); }
    InputManager* GetInputManager() const { return inputManager_.get(); }
    AudioManager* GetAudioManager() const { return audioManager_.get(); }

private:
    // Core game loop functions
    void Update(float deltaTime);
    void Render();
    void HandleEvents();

    // Engine subsystems
    std::unique_ptr<Renderer> renderer_;
    std::unique_ptr<InputManager> inputManager_;
    std::unique_ptr<AudioManager> audioManager_;
    std::unique_ptr<GameState> gameState_;

    // SDL window and context
    SDL_Window* window_;
    SDL_Renderer* sdlRenderer_;

    // Game loop control
    bool isRunning_;
    Uint32 lastFrameTime_;
    
    // Screen dimensions
    int screenWidth_;
    int screenHeight_;
};

} // namespace engine