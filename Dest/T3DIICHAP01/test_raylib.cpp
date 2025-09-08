// Test program to verify build system and raylib integration
// This is a minimal test before we start the actual T3D port

#include "raylib.h"
#include <stdio.h>

int main() {
    // Initialize raylib
    const int screenWidth = 640;
    const int screenHeight = 480;
    
    InitWindow(screenWidth, screenHeight, "T3D Raylib Port - Build System Test");
    SetTargetFPS(60);
    
    printf("T3D Raylib Port - Build System Test\n");
    printf("raylib version: %s\n", RAYLIB_VERSION);
    printf("MSVC Build: %s\n", 
    #ifdef _DEBUG
        "Debug"
    #else  
        "Release"
    #endif
    );
    
    // Main game loop
    while (!WindowShouldClose()) {
        BeginDrawing();
            ClearBackground(DARKBLUE);
            
            // Draw test content
            DrawText("T3D Raylib Port", 190, 200, 20, LIGHTGRAY);
            DrawText("Build System Test", 200, 220, 20, YELLOW);
            DrawText("Press ESC to exit", 210, 260, 16, WHITE);
            
            // Draw a simple animation
            static float rotation = 0.0f;
            rotation += 1.0f;
            
            Rectangle rect = {(float)screenWidth/2.0f, (float)screenHeight/2.0f + 60, 50, 50};
            Vector2 origin = {25, 25};
            DrawRectanglePro(rect, origin, rotation, RED);
            
        EndDrawing();
    }
    
    CloseWindow();
    
    printf("Test completed successfully!\n");
    return 0;
}