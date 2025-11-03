#include "GameState.h"
#include "World.h"
#include "Player.h"
#include "Era.h"
#include "../engine/Renderer.h"
#include <iostream>

namespace game {

GameState::GameState() 
    : isInitialized_(false)
    , gameTime_(0.0f) {
}

GameState::~GameState() {
}

bool GameState::Initialize() {
    // Create world
    world_ = std::make_unique<World>();
    if (!world_->Initialize()) {
        std::cerr << "Failed to initialize world!" << std::endl;
        return false;
    }

    // Create initial era (Prehistoric)
    currentEra_ = std::make_unique<Era>("Prehistoric Era", 0);

    // Create players
    auto player1 = std::make_unique<Player>("Player 1", 0);
    auto player2 = std::make_unique<Player>("AI Player", 1);
    
    players_.push_back(std::move(player1));
    players_.push_back(std::move(player2));

    isInitialized_ = true;
    std::cout << "Game state initialized successfully!" << std::endl;
    return true;
}

void GameState::Update(float deltaTime) {
    if (!isInitialized_) return;

    gameTime_ += deltaTime;

    // Update world
    world_->Update(deltaTime);

    // Update players
    for (auto& player : players_) {
        player->Update(deltaTime);
    }

    // Update current era
    currentEra_->Update(deltaTime);
}

void GameState::Render(engine::Renderer* renderer) {
    if (!isInitialized_) return;

    // Render world
    world_->Render(renderer);

    // Render UI elements
    // Draw era information
    renderer->DrawFilledRectangle(10, 10, 200, 30, 50, 50, 50, 180);
    
    // Draw player resources (placeholder)
    renderer->DrawFilledRectangle(10, 50, 300, 80, 30, 30, 30, 180);
    
    // Draw some debug info
    renderer->DrawRectangle(0, 0, 1024, 768, 255, 255, 255, 255);
}

void GameState::StartNewGame() {
    gameTime_ = 0.0f;
    
    // Reset world
    world_->Reset();
    
    // Reset players
    for (auto& player : players_) {
        player->Reset();
    }
    
    // Start in Prehistoric Era
    currentEra_ = std::make_unique<Era>("Prehistoric Era", 0);
    
    std::cout << "New game started!" << std::endl;
}

void GameState::LoadGame(const std::string& filename) {
    // TODO: Implement save/load system
    std::cout << "Loading game from: " << filename << std::endl;
}

void GameState::SaveGame(const std::string& filename) {
    // TODO: Implement save/load system
    std::cout << "Saving game to: " << filename << std::endl;
}

} // namespace game