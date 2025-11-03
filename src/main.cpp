#include "engine/Engine.h"
#include <iostream>

int main(int argc, char* argv[]) {
    (void)argc; // Suppress unused parameter warning
    (void)argv;
    
    engine::Engine engine;
    
    if (!engine.Initialize(1024, 768, "Historical Empire RTS")) {
        std::cerr << "Failed to initialize engine!" << std::endl;
        return -1;
    }
    
    std::cout << "Starting Historical Empire RTS..." << std::endl;
    std::cout << "Controls:" << std::endl;
    std::cout << "  ESC - Exit game" << std::endl;
    std::cout << "  Mouse - Navigate" << std::endl;
    
    engine.Run();
    
    return 0;
}