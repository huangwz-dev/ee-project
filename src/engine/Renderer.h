#pragma once

#include <SDL2/SDL.h>
#include <memory>

namespace engine {

/**
 * Handles rendering operations
 */
class Renderer {
public:
    explicit Renderer(SDL_Renderer* sdlRenderer);
    ~Renderer();

    // Drawing functions
    void DrawRectangle(int x, int y, int width, int height, Uint8 r, Uint8 g, Uint8 b, Uint8 a = 255);
    void DrawFilledRectangle(int x, int y, int width, int height, Uint8 r, Uint8 g, Uint8 b, Uint8 a = 255);
    void DrawLine(int x1, int y1, int x2, int y2, Uint8 r, Uint8 g, Uint8 b, Uint8 a = 255);
    void DrawPoint(int x, int y, Uint8 r, Uint8 g, Uint8 b, Uint8 a = 255);

    // Get SDL renderer for direct access if needed
    SDL_Renderer* GetSDLRenderer() const { return sdlRenderer_; }

private:
    SDL_Renderer* sdlRenderer_;
};

} // namespace engine