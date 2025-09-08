# T3D Raylib Port

A faithful port of **"Tricks of the 3D Game Programming Gurus"** by André LaMothe to **raylib**.

## 🎯 Project Goals

This project aims to preserve the educational value of the original book while modernizing the platform layer:

- **Preserve**: Original software rendering algorithms and data structures
- **Modernize**: Replace DirectX/Win32 with raylib for cross-platform compatibility  
- **Learn**: Chapter-by-chapter progression to understand 3D graphics fundamentals

## 📚 What's Inside

### Source Material
- **16 Chapters** of progressive 3D graphics programming
- **t3dlib1-13**: Evolving game engine libraries
- **Complete Examples**: From basic 2D to advanced 3D rendering
- **Original Assets**: Textures, models, and audio files

### Modern Implementation
- **C++ with raylib**: Cross-platform windowing and input
- **Software Rendering**: Faithful pixel-level algorithms
- **Learning Focus**: Detailed comments explaining every concept

## 🗂️ Project Structure

```
T3D_Raylib/
├── Source/           # Original T3D source code (16 chapters)
├── Dest/            # Modern raylib ports
├── CLAUDE.md        # Detailed porting strategy
├── Misc/Debug/      # RemedyBG debugger setup
└── .vscode/         # Development environment
```

## 🚀 Getting Started

### Prerequisites
- **Compiler**: MSVC 2019+ or GCC/Clang
- **raylib**: Will be cloned as submodule
- **Optional**: RemedyBG for debugging

### Quick Start
```bash
# Clone the repository
git clone https://github.com/[USERNAME]/T3D_Raylib.git
cd T3D_Raylib

# Clone raylib source
git clone https://github.com/raysan5/raylib.git Libs/raylib

# Build first chapter (Windows/MSVC)
build.bat Debug T3DIICHAP01

# Or use VSCode tasks (Ctrl+Shift+P -> Tasks: Run Task)
```

## 📖 Learning Path

### Phase 1: Foundations (Ch 1-3)
- Software rendering basics
- Pixel manipulation and 2D graphics
- Platform abstraction concepts

### Phase 2: 3D Mathematics (Ch 5-6)  
- Vector and matrix operations
- 3D transformations
- Projection theory

### Phase 3: 3D Pipeline (Ch 7-9)
- 3D object representation
- Camera systems and culling
- Lighting and shading

### Phase 4: Advanced Topics (Ch 10-16)
- Texture mapping and filtering  
- Advanced lighting models
- Optimization techniques

## 🔧 Technical Approach

### What We Keep
```cpp
// Original algorithms preserved
void Draw_Triangle_2D(int x1, int y1, int x2, int y2, int x3, int y3, 
                      USHORT color, UCHAR *vb_start, int lpitch);

// Software rasterization stays identical
void Rasterize_Triangle(...) {
    // Bresenham, scanline conversion, etc.
    // Educational value preserved
}
```

### What We Modernize  
```cpp
// Platform layer abstraction
class T3DPlatform {
    // DirectDraw -> raylib Image/Texture
    // DirectInput -> raylib input functions  
    // DirectSound -> raylib audio
};
```

## 🎓 Educational Value

This project demonstrates:
- **Software rendering** from first principles
- **3D graphics pipeline** step-by-step construction
- **Game engine architecture** evolution
- **Platform abstraction** techniques
- **Performance optimization** strategies

## 📄 Documentation

- **[CLAUDE.md](CLAUDE.md)**: Complete technical strategy
- **Chapter READMEs**: Each chapter's learning objectives
- **Code comments**: Algorithm explanations and insights

## 🤝 Contributing

This is primarily an educational project, but contributions welcome:
- **Bug fixes** in porting
- **Documentation** improvements  
- **Cross-platform** testing
- **Performance** comparisons

## 📜 License

This project respects the original book's educational purpose:
- **Source/**: Original code (see book's license terms)
- **Dest/**: Modern ports under MIT license
- **Documentation**: MIT license

## 🙏 Acknowledgments

- **André LaMothe** for the exceptional original book
- **raylib community** for the amazing graphics library
- **3D graphics pioneers** who built these foundations

---

*"The best way to understand 3D graphics is to implement it yourself"* - The motivation behind this port