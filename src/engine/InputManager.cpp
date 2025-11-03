#include "InputManager.h"
#include <cstring>

namespace engine {

InputManager::InputManager() 
    : currentMouseState_(0)
    , previousMouseState_(0)
    , mouseX_(0)
    , mouseY_(0)
    , previousMouseX_(0)
    , previousMouseY_(0) {
    
    // Initialize keyboard state arrays
    currentKeyState_.fill(false);
    previousKeyState_.fill(false);
}

InputManager::~InputManager() {
}

void InputManager::HandleEvent(const SDL_Event& event) {
    // Handle specific events if needed
    // Most input is handled in Update() using SDL_GetKeyboardState
}

void InputManager::Update() {
    // Update previous state
    previousKeyState_ = currentKeyState_;
    previousMouseState_ = currentMouseState_;
    previousMouseX_ = mouseX_;
    previousMouseY_ = mouseY_;

    // Get current keyboard state
    const Uint8* keyState = SDL_GetKeyboardState(nullptr);
    for (int i = 0; i < SDL_NUM_SCANCODES; ++i) {
        currentKeyState_[i] = keyState[i] != 0;
    }

    // Get current mouse state
    currentMouseState_ = SDL_GetMouseState(&mouseX_, &mouseY_);
}

bool InputManager::IsKeyPressed(SDL_Scancode key) const {
    return currentKeyState_[key];
}

bool InputManager::IsKeyJustPressed(SDL_Scancode key) const {
    return currentKeyState_[key] && !previousKeyState_[key];
}

bool InputManager::IsKeyJustReleased(SDL_Scancode key) const {
    return !currentKeyState_[key] && previousKeyState_[key];
}

bool InputManager::IsMouseButtonPressed(Uint8 button) const {
    return (currentMouseState_ & SDL_BUTTON(button)) != 0;
}

bool InputManager::IsMouseButtonJustPressed(Uint8 button) const {
    return (currentMouseState_ & SDL_BUTTON(button)) != 0 && 
           (previousMouseState_ & SDL_BUTTON(button)) == 0;
}

bool InputManager::IsMouseButtonJustReleased(Uint8 button) const {
    return (currentMouseState_ & SDL_BUTTON(button)) == 0 && 
           (previousMouseState_ & SDL_BUTTON(button)) != 0;
}

void InputManager::GetMousePosition(int& x, int& y) const {
    x = mouseX_;
    y = mouseY_;
}

void InputManager::GetMouseDelta(int& deltaX, int& deltaY) const {
    deltaX = mouseX_ - previousMouseX_;
    deltaY = mouseY_ - previousMouseY_;
}

} // namespace engine