#pragma once

namespace engine {
class Renderer;
}

namespace game {

enum class TerrainType {
    GRASS,
    FOREST,
    WATER,
    MOUNTAIN
};

/**
 * Represents a single tile in the world
 */
class Tile {
public:
    Tile(int x, int y, TerrainType terrain);
    ~Tile();

    void Update(float deltaTime);
    void Render(engine::Renderer* renderer, int screenX, int screenY, int tileSize);
    
    // Getters
    int GetX() const { return x_; }
    int GetY() const { return y_; }
    TerrainType GetTerrain() const { return terrain_; }
    
    // Resources
    bool HasResources() const { return resourceAmount_ > 0; }
    int GetResourceAmount() const { return resourceAmount_; }
    int HarvestResource(int amount);

private:
    int x_, y_;
    TerrainType terrain_;
    int resourceAmount_;
    float animationTime_;
};

} // namespace game