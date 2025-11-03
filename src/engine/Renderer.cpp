#include "Renderer.h"

namespace engine {

Renderer::Renderer(SDL_Renderer* sdlRenderer) 
    : sdlRenderer_(sdlRenderer) {
}

Renderer::~Renderer() {
    // SDL_Renderer is owned by Engine, so we don't destroy it here
}

void Renderer::DrawRectangle(int x, int y, int width, int height, Uint8 r, Uint8 g, Uint8 b, Uint8 a) {
    SDL_SetRenderDrawColor(sdlRenderer_, r, g, b, a);
    SDL_Rect rect = {x, y, width, height};
    SDL_RenderDrawRect(sdlRenderer_, &rect);
}

void Renderer::DrawFilledRectangle(int x, int y, int width, int height, Uint8 r, Uint8 g, Uint8 b, Uint8 a) {
    SDL_SetRenderDrawColor(sdlRenderer_, r, g, b, a);
    SDL_Rect rect = {x, y, width, height};
    SDL_RenderFillRect(sdlRenderer_, &rect);
}

void Renderer::DrawLine(int x1, int y1, int x2, int y2, Uint8 r, Uint8 g, Uint8 b, Uint8 a) {
    SDL_SetRenderDrawColor(sdlRenderer_, r, g, b, a);
    SDL_RenderDrawLine(sdlRenderer_, x1, y1, x2, y2);
}

void Renderer::DrawPoint(int x, int y, Uint8 r, Uint8 g, Uint8 b, Uint8 a) {
    SDL_SetRenderDrawColor(sdlRenderer_, r, g, b, a);
    SDL_RenderDrawPoint(sdlRenderer_, x, y);
}

} // namespace engine