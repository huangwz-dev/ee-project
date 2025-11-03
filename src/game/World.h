#pragma once

#include <vector>
#include <memory>

namespace engine {
class Renderer;
}

namespace game {

class Tile;

/**
 * Represents the game world/map
 */
class World {
public:
    World();
    ~World();

    bool Initialize();
    void Update(float deltaTime);
    void Render(engine::Renderer* renderer);
    void Reset();
    
    // World dimensions
    int GetWidth() const { return width_; }
    int GetHeight() const { return height_; }
    
    // Tile access
    Tile* GetTile(int x, int y);
    const Tile* GetTile(int x, int y) const;

private:
    void GenerateMap();
    
    int width_;
    int height_;
    std::vector<std::vector<std::unique_ptr<Tile>>> tiles_;
};

} // namespace game