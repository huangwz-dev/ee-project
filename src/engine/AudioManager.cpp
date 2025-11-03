#include "AudioManager.h"
#include <iostream>

namespace engine {

AudioManager::AudioManager() 
    : currentMusic_(nullptr) {
}

AudioManager::~AudioManager() {
    // Clean up sounds
    for (auto& [name, chunk] : sounds_) {
        Mix_FreeChunk(chunk);
    }
    sounds_.clear();

    // Clean up music
    if (currentMusic_) {
        Mix_FreeMusic(currentMusic_);
        currentMusic_ = nullptr;
    }
}

bool AudioManager::LoadSound(const std::string& name, const std::string& filename) {
    Mix_Chunk* chunk = Mix_LoadWAV(filename.c_str());
    if (!chunk) {
        std::cerr << "Failed to load sound " << filename << ": " << Mix_GetError() << std::endl;
        return false;
    }

    // Free existing sound if it exists
    auto it = sounds_.find(name);
    if (it != sounds_.end()) {
        Mix_FreeChunk(it->second);
    }

    sounds_[name] = chunk;
    return true;
}

void AudioManager::PlaySound(const std::string& name, int loops) {
    auto it = sounds_.find(name);
    if (it != sounds_.end()) {
        Mix_PlayChannel(-1, it->second, loops);
    }
}

void AudioManager::StopSound(const std::string& name) {
    // Note: SDL_mixer doesn't have a direct way to stop a specific sound
    // This would require tracking which channel each sound is playing on
    // For now, we'll halt all channels
    Mix_HaltChannel(-1);
}

bool AudioManager::LoadMusic(const std::string& filename) {
    if (currentMusic_) {
        Mix_FreeMusic(currentMusic_);
    }

    currentMusic_ = Mix_LoadMUS(filename.c_str());
    if (!currentMusic_) {
        std::cerr << "Failed to load music " << filename << ": " << Mix_GetError() << std::endl;
        return false;
    }

    return true;
}

void AudioManager::PlayMusic(int loops) {
    if (currentMusic_) {
        Mix_PlayMusic(currentMusic_, loops);
    }
}

void AudioManager::StopMusic() {
    Mix_HaltMusic();
}

void AudioManager::PauseMusic() {
    Mix_PauseMusic();
}

void AudioManager::ResumeMusic() {
    Mix_ResumeMusic();
}

void AudioManager::SetSoundVolume(float volume) {
    int sdlVolume = static_cast<int>(volume * MIX_MAX_VOLUME);
    Mix_Volume(-1, sdlVolume);
}

void AudioManager::SetMusicVolume(float volume) {
    int sdlVolume = static_cast<int>(volume * MIX_MAX_VOLUME);
    Mix_VolumeMusic(sdlVolume);
}

} // namespace engine