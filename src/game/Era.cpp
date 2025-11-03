#include "Era.h"
#include <iostream>

namespace game {

// Define the historical eras
static const std::vector<std::string> ERA_NAMES = {
    "Prehistoric Era",
    "Stone Age", 
    "Copper Age",
    "Bronze Age",
    "Iron Age",
    "Dark Ages",
    "Middle Ages",
    "Renaissance",
    "Imperial Age",
    "Industrial Age",
    "Modern Age",
    "Information Age"
};

Era::Era(const std::string& name, int eraIndex) 
    : name_(name)
    , eraIndex_(eraIndex)
    , timeInEra_(0.0f)
    , hasRequiredTechnology_(false)
    , hasRequiredResources_(false)
    , hasRequiredPopulation_(false) {
}

Era::~Era() {
}

void Era::Update(float deltaTime) {
    timeInEra_ += deltaTime;
    
    // Check advancement conditions periodically
    // TODO: Implement proper technology/resource/population checks
    if (timeInEra_ > 60.0f) { // 60 seconds in era for testing
        hasRequiredTechnology_ = true;
        hasRequiredResources_ = true;
        hasRequiredPopulation_ = true;
    }
}

bool Era::CanAdvanceToNextEra() const {
    return hasRequiredTechnology_ && 
           hasRequiredResources_ && 
           hasRequiredPopulation_ &&
           eraIndex_ < static_cast<int>(ERA_NAMES.size()) - 1;
}

void Era::AdvanceToNextEra() {
    if (CanAdvanceToNextEra()) {
        eraIndex_++;
        name_ = ERA_NAMES[eraIndex_];
        timeInEra_ = 0.0f;
        hasRequiredTechnology_ = false;
        hasRequiredResources_ = false;
        hasRequiredPopulation_ = false;
        
        std::cout << "Advanced to " << name_ << "!" << std::endl;
    }
}

} // namespace game