#pragma once

#include <string>

namespace engine {
class Renderer;
}

namespace game {

/**
 * Represents a historical era in the game
 */
class Era {
public:
    Era(const std::string& name, int eraIndex);
    ~Era();

    void Update(float deltaTime);
    
    // Getters
    const std::string& GetName() const { return name_; }
    int GetEraIndex() const { return eraIndex_; }
    
    // Era progression
    bool CanAdvanceToNextEra() const;
    void AdvanceToNextEra();

private:
    std::string name_;
    int eraIndex_;
    float timeInEra_;
    
    // Requirements for advancement
    bool hasRequiredTechnology_;
    bool hasRequiredResources_;
    bool hasRequiredPopulation_;
};

} // namespace game