#pragma once

#include <SDL2/SDL.h>
#include <array>

namespace engine {

/**
 * Handles input from keyboard and mouse
 */
class InputManager {
public:
    InputManager();
    ~InputManager();

    void HandleEvent(const SDL_Event& event);
    void Update();

    // Keyboard input
    bool IsKeyPressed(SDL_Scancode key) const;
    bool IsKeyJustPressed(SDL_Scancode key) const;
    bool IsKeyJustReleased(SDL_Scancode key) const;

    // Mouse input
    bool IsMouseButtonPressed(Uint8 button) const;
    bool IsMouseButtonJustPressed(Uint8 button) const;
    bool IsMouseButtonJustReleased(Uint8 button) const;
    void GetMousePosition(int& x, int& y) const;
    void GetMouseDelta(int& deltaX, int& deltaY) const;

private:
    // Keyboard state
    std::array<bool, SDL_NUM_SCANCODES> currentKeyState_;
    std::array<bool, SDL_NUM_SCANCODES> previousKeyState_;

    // Mouse state
    Uint32 currentMouseState_;
    Uint32 previousMouseState_;
    int mouseX_, mouseY_;
    int previousMouseX_, previousMouseY_;
};

} // namespace engine