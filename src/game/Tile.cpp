#include "Tile.h"
#include "../engine/Renderer.h"
#include <algorithm>
#include <random>

namespace game {

Tile::Tile(int x, int y, TerrainType terrain) 
    : x_(x)
    , y_(y)
    , terrain_(terrain)
    , resourceAmount_(0)
    , animationTime_(0.0f) {
    
    // Set resource amounts based on terrain type
    std::random_device rd;
    std::mt19937 gen(rd());
    
    switch (terrain_) {
        case TerrainType::GRASS:
            resourceAmount_ = std::uniform_int_distribution<>(0, 10)(gen);
            break;
        case TerrainType::FOREST:
            resourceAmount_ = std::uniform_int_distribution<>(20, 50)(gen);
            break;
        case TerrainType::WATER:
            resourceAmount_ = std::uniform_int_distribution<>(5, 15)(gen);
            break;
        case TerrainType::MOUNTAIN:
            resourceAmount_ = std::uniform_int_distribution<>(30, 80)(gen);
            break;
    }
}

Tile::~Tile() {
}

void Tile::Update(float deltaTime) {
    animationTime_ += deltaTime;
}

void Tile::Render(engine::Renderer* renderer, int screenX, int screenY, int tileSize) {
    // Choose color based on terrain type
    Uint8 r, g, b;
    
    switch (terrain_) {
        case TerrainType::GRASS:
            r = 50; g = 150; b = 50;
            break;
        case TerrainType::FOREST:
            r = 20; g = 80; b = 20;
            break;
        case TerrainType::WATER:
            r = 50; g = 50; b = 200;
            break;
        case TerrainType::MOUNTAIN:
            r = 120; g = 120; b = 120;
            break;
        default:
            r = 100; g = 100; b = 100;
            break;
    }
    
    // Add slight variation for animation
    int variation = static_cast<int>(sin(animationTime_ + x_ + y_) * 10);
    r = std::max(0, std::min(255, static_cast<int>(r) + variation));
    g = std::max(0, std::min(255, static_cast<int>(g) + variation));
    b = std::max(0, std::min(255, static_cast<int>(b) + variation));
    
    renderer->DrawFilledRectangle(screenX, screenY, tileSize, tileSize, r, g, b);
    
    // Draw border
    renderer->DrawRectangle(screenX, screenY, tileSize, tileSize, 0, 0, 0, 100);
    
    // Draw resource indicator if tile has resources
    if (HasResources()) {
        int resourceSize = std::min(tileSize / 4, resourceAmount_ / 10 + 2);
        renderer->DrawFilledRectangle(
            screenX + tileSize - resourceSize - 1, 
            screenY + 1, 
            resourceSize, 
            resourceSize, 
            255, 255, 0
        );
    }
}

int Tile::HarvestResource(int amount) {
    int harvested = std::min(amount, resourceAmount_);
    resourceAmount_ -= harvested;
    return harvested;
}

} // namespace game