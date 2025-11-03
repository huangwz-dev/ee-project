#include "World.h"
#include "Tile.h"
#include "../engine/Renderer.h"
#include <random>

namespace game {

World::World() 
    : width_(64)
    , height_(48) {
}

World::~World() {
}

bool World::Initialize() {
    GenerateMap();
    return true;
}

void World::Update(float deltaTime) {
    // Update world logic
    for (int y = 0; y < height_; ++y) {
        for (int x = 0; x < width_; ++x) {
            if (tiles_[y][x]) {
                tiles_[y][x]->Update(deltaTime);
            }
        }
    }
}

void World::Render(engine::Renderer* renderer) {
    const int tileSize = 16; // Size of each tile in pixels
    
    for (int y = 0; y < height_; ++y) {
        for (int x = 0; x < width_; ++x) {
            if (tiles_[y][x]) {
                tiles_[y][x]->Render(renderer, x * tileSize, y * tileSize, tileSize);
            }
        }
    }
}

void World::Reset() {
    GenerateMap();
}

Tile* World::GetTile(int x, int y) {
    if (x >= 0 && x < width_ && y >= 0 && y < height_) {
        return tiles_[y][x].get();
    }
    return nullptr;
}

const Tile* World::GetTile(int x, int y) const {
    if (x >= 0 && x < width_ && y >= 0 && y < height_) {
        return tiles_[y][x].get();
    }
    return nullptr;
}

void World::GenerateMap() {
    // Initialize the tile grid
    tiles_.clear();
    tiles_.resize(height_);
    
    std::random_device rd;
    std::mt19937 gen(rd());
    std::uniform_int_distribution<> terrainDist(0, 3);
    
    for (int y = 0; y < height_; ++y) {
        tiles_[y].resize(width_);
        for (int x = 0; x < width_; ++x) {
            // Generate random terrain
            TerrainType terrain = static_cast<TerrainType>(terrainDist(gen));
            tiles_[y][x] = std::make_unique<Tile>(x, y, terrain);
        }
    }
}

} // namespace game