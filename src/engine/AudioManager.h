#pragma once

#include <SDL2/SDL_mixer.h>
#include <string>
#include <unordered_map>

namespace engine {

/**
 * Handles audio playback
 */
class AudioManager {
public:
    AudioManager();
    ~AudioManager();

    // Load and play sounds
    bool LoadSound(const std::string& name, const std::string& filename);
    void PlaySound(const std::string& name, int loops = 0);
    void StopSound(const std::string& name);

    // Load and play music
    bool LoadMusic(const std::string& filename);
    void PlayMusic(int loops = -1);
    void StopMusic();
    void PauseMusic();
    void ResumeMusic();

    // Volume control
    void SetSoundVolume(float volume); // 0.0f to 1.0f
    void SetMusicVolume(float volume); // 0.0f to 1.0f

private:
    std::unordered_map<std::string, Mix_Chunk*> sounds_;
    Mix_Music* currentMusic_;
};

} // namespace engine