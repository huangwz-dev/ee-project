#include "Engine.h"
#include "Renderer.h"
#include "InputManager.h"
#include "AudioManager.h"
#include "../game/GameState.h"

#include <SDL2/SDL_image.h>
#include <SDL2/SDL_ttf.h>
#include <SDL2/SDL_mixer.h>
#include <iostream>

namespace engine {

Engine::Engine() 
    : window_(nullptr)
    , sdlRenderer_(nullptr)
    , isRunning_(false)
    , lastFrameTime_(0)
    , screenWidth_(1024)
    , screenHeight_(768)
{
}

Engine::~Engine() {
    Shutdown();
}

bool Engine::Initialize(int screenWidth, int screenHeight, const char* title) {
    screenWidth_ = screenWidth;
    screenHeight_ = screenHeight;

    // Initialize SDL
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_AUDIO | SDL_INIT_TIMER) < 0) {
        std::cerr << "SDL could not initialize! SDL_Error: " << SDL_GetError() << std::endl;
        return false;
    }

    // Initialize SDL_image
    int imgFlags = IMG_INIT_PNG | IMG_INIT_JPG;
    if (!(IMG_Init(imgFlags) & imgFlags)) {
        std::cerr << "SDL_image could not initialize! SDL_image Error: " << IMG_GetError() << std::endl;
        return false;
    }

    // Initialize SDL_ttf
    if (TTF_Init() == -1) {
        std::cerr << "SDL_ttf could not initialize! SDL_ttf Error: " << TTF_GetError() << std::endl;
        return false;
    }

    // Initialize SDL_mixer
    if (Mix_OpenAudio(44100, MIX_DEFAULT_FORMAT, 2, 2048) < 0) {
        std::cerr << "SDL_mixer could not initialize! SDL_mixer Error: " << Mix_GetError() << std::endl;
        return false;
    }

    // Create window
    window_ = SDL_CreateWindow(title, 
                              SDL_WINDOWPOS_UNDEFINED, 
                              SDL_WINDOWPOS_UNDEFINED, 
                              screenWidth_, 
                              screenHeight_, 
                              SDL_WINDOW_SHOWN);
    if (!window_) {
        std::cerr << "Window could not be created! SDL_Error: " << SDL_GetError() << std::endl;
        return false;
    }

    // Create renderer
    sdlRenderer_ = SDL_CreateRenderer(window_, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!sdlRenderer_) {
        std::cerr << "Renderer could not be created! SDL_Error: " << SDL_GetError() << std::endl;
        return false;
    }

    // Set renderer color
    SDL_SetRenderDrawColor(sdlRenderer_, 0x00, 0x00, 0x00, 0xFF);

    // Initialize subsystems
    renderer_ = std::make_unique<Renderer>(sdlRenderer_);
    inputManager_ = std::make_unique<InputManager>();
    audioManager_ = std::make_unique<AudioManager>();
    gameState_ = std::make_unique<game::GameState>();

    // Initialize game state
    if (!gameState_->Initialize()) {
        std::cerr << "Failed to initialize game state!" << std::endl;
        return false;
    }

    isRunning_ = true;
    lastFrameTime_ = SDL_GetTicks();

    std::cout << "Engine initialized successfully!" << std::endl;
    return true;
}

void Engine::Run() {
    while (isRunning_) {
        Uint32 currentTime = SDL_GetTicks();
        float deltaTime = (currentTime - lastFrameTime_) / 1000.0f;
        lastFrameTime_ = currentTime;

        HandleEvents();
        Update(deltaTime);
        Render();
    }
}

void Engine::HandleEvents() {
    SDL_Event e;
    while (SDL_PollEvent(&e)) {
        if (e.type == SDL_QUIT) {
            isRunning_ = false;
        }
        
        // Pass events to input manager
        inputManager_->HandleEvent(e);
    }
}

void Engine::Update(float deltaTime) {
    // Update input manager
    inputManager_->Update();
    
    // Update game state
    gameState_->Update(deltaTime);
}

void Engine::Render() {
    // Clear screen
    SDL_SetRenderDrawColor(sdlRenderer_, 0x00, 0x00, 0x00, 0xFF);
    SDL_RenderClear(sdlRenderer_);

    // Render game state
    gameState_->Render(renderer_.get());

    // Present the back buffer
    SDL_RenderPresent(sdlRenderer_);
}

void Engine::Shutdown() {
    // Clean up subsystems
    gameState_.reset();
    audioManager_.reset();
    inputManager_.reset();
    renderer_.reset();

    // Destroy SDL objects
    if (sdlRenderer_) {
        SDL_DestroyRenderer(sdlRenderer_);
        sdlRenderer_ = nullptr;
    }

    if (window_) {
        SDL_DestroyWindow(window_);
        window_ = nullptr;
    }

    // Quit SDL subsystems
    Mix_Quit();
    TTF_Quit();
    IMG_Quit();
    SDL_Quit();

    std::cout << "Engine shutdown complete." << std::endl;
}

} // namespace engine