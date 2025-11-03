#pragma once

#include <string>

namespace engine {
class Renderer;
}

namespace game {

/**
 * Represents a player in the game
 */
class Player {
public:
    Player(const std::string& name, int playerId);
    ~Player();

    void Update(float deltaTime);
    void Reset();
    
    // Getters
    const std::string& GetName() const { return name_; }
    int GetPlayerId() const { return playerId_; }
    
    // Resources
    int GetFood() const { return food_; }
    int GetWood() const { return wood_; }
    int GetStone() const { return stone_; }
    int GetMetal() const { return metal_; }
    int GetKnowledge() const { return knowledge_; }
    int GetPopulation() const { return population_; }
    
    void AddResource(int food, int wood, int stone, int metal, int knowledge);
    bool SpendResources(int food, int wood, int stone, int metal, int knowledge);

private:
    std::string name_;
    int playerId_;
    
    // Resources
    int food_;
    int wood_;
    int stone_;
    int metal_;
    int knowledge_;
    int population_;
    
    // Resource generation rates
    float foodRate_;
    float woodRate_;
    float stoneRate_;
    float metalRate_;
    float knowledgeRate_;
};

} // namespace game