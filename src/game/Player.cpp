#include "Player.h"
#include <algorithm>

namespace game {

Player::Player(const std::string& name, int playerId) 
    : name_(name)
    , playerId_(playerId)
    , food_(100)
    , wood_(100)
    , stone_(50)
    , metal_(0)
    , knowledge_(0)
    , population_(5)
    , foodRate_(1.0f)
    , woodRate_(0.8f)
    , stoneRate_(0.5f)
    , metalRate_(0.2f)
    , knowledgeRate_(0.1f) {
}

Player::~Player() {
}

void Player::Update(float deltaTime) {
    // Generate resources over time
    food_ += static_cast<int>(foodRate_ * deltaTime);
    wood_ += static_cast<int>(woodRate_ * deltaTime);
    stone_ += static_cast<int>(stoneRate_ * deltaTime);
    metal_ += static_cast<int>(metalRate_ * deltaTime);
    knowledge_ += static_cast<int>(knowledgeRate_ * deltaTime);
    
    // Cap resources at reasonable values
    food_ = std::min(food_, 10000);
    wood_ = std::min(wood_, 10000);
    stone_ = std::min(stone_, 10000);
    metal_ = std::min(metal_, 10000);
    knowledge_ = std::min(knowledge_, 10000);
}

void Player::Reset() {
    food_ = 100;
    wood_ = 100;
    stone_ = 50;
    metal_ = 0;
    knowledge_ = 0;
    population_ = 5;
}

void Player::AddResource(int food, int wood, int stone, int metal, int knowledge) {
    food_ += food;
    wood_ += wood;
    stone_ += stone;
    metal_ += metal;
    knowledge_ += knowledge;
}

bool Player::SpendResources(int food, int wood, int stone, int metal, int knowledge) {
    // Check if we have enough resources
    if (food_ >= food && wood_ >= wood && stone_ >= stone && 
        metal_ >= metal && knowledge_ >= knowledge) {
        
        food_ -= food;
        wood_ -= wood;
        stone_ -= stone;
        metal_ -= metal;
        knowledge_ -= knowledge;
        return true;
    }
    return false;
}

} // namespace game