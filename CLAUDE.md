# T3D 保真重写到 raylib — 概览与执行指引

> 目标：保留书中软件渲染与数据结构（理解原理），仅用 raylib 做窗口/输入/音频/纹理上传。

## 1) Source 概况
- 结构：`Source/T3DIICHAP01` … `T3DIICHAP16`，每章独立示例，含 `.cpp/.h`、`.exe`、素材。
- 技术：C/C++（Win32，DirectDraw/DirectSound 风格，DX7 时代），以软件光栅化为主。
- 公共库：逐章演进的 `t3dlib1..t3dlib13`（数学/相机/对象/渲染列表/软渲染/2D BOB等）。
- 资产：`.bmp/.wav/.mid/.pal`，中后期含 `.plg/.cob/.pcx/.md2`。

## 2) 重写路线（已确认：保真）
- 渲染管线：自研软渲染（像素/线/三角形、背面消隐、裁剪、投影、屏幕映射）
- 平台封装：raylib 负责 Window/Input/Audio/Texture 更新，不直接用其 3D 绘制。
- 数据结构：对齐原书（如 `OBJECT4DV1/CAM4DV1/RENDERLIST4DV1`），便于对照理解。
- 资产优先级：先 `.bmp/.pal/.wav/.plg`；`.cob/.pcx/.md2` 分阶段补（先离线转换，后最小 Loader）。

## 3) 技术决策（已确认）
- **色深**：统一使用 32 位 RGBA 格式，不保留原始的 8/16/32 位切换能力
- **显示模式**：仅支持窗口模式（640x480 或可配置），不需要全屏支持
- **调色板**：8 位索引色直接转换为 RGB Color 数组
- **数学运算**：使用浮点数，不保留定点数学运算
- **音频**：WAV 文件使用 raylib，MIDI 文件仅添加注释说明原功能

## 4) 目录结构设计
```
Dest/
├── T3DIICHAP01/         # 章节独立，便于对照学习
│   ├── raiders3d.cpp    # 主程序（移植版）
│   ├── t3dlib1.h/cpp    # 保留原结构，内部调用 raylib
│   ├── t3dlib2.h/cpp    
│   ├── t3dlib3.h/cpp
│   └── assets/          # 资源文件
├── T3DIICHAP02/
│   └── demo*.cpp        # 基础示例，基本不需改动
├── T3DIICHAP03/
│   ├── t3dlib1.h/cpp    # 第3章版本（可能有新增）
│   └── ...
└── ...（严格按章节逐步添加功能）
```

## 5) 核心平台抽象层

### T3DPlatform 类设计（最小化，逐章扩展）
```cpp
// t3d_platform.h - raylib 平台封装
class T3DPlatform {
private:
    Image framebuffer;      // 软渲染缓冲区 (RGBA32)
    Texture2D display_tex;  // 显示纹理
    Color* pixel_buffer;    // 直接像素访问
    int width, height;
    
public:
    // 初始化（替代 DDraw_Init）
    int Init(int w, int h, const char* title);
    
    // 帧缓冲操作
    void* LockBuffer();     // 返回 pixel_buffer
    void UnlockBuffer();    // 更新 texture
    void Flip();           // 显示到屏幕
};
```

## 6) API 映射策略

### DirectDraw → raylib
- `DDraw_Init()` → `T3DPlatform::Init()` + `InitWindow()`
- `Lock()/Unlock()` → `LockBuffer()/UnlockBuffer()`
- `primary_buffer/back_buffer` → `framebuffer` (Image)
- `Flip()` → `UpdateTexture()` + `DrawTexture()` + `EndDrawing()`

### DirectInput → raylib
- `DInput_Read_Keyboard()` → `IsKeyDown()/IsKeyPressed()`
- `DInput_Read_Mouse()` → `GetMousePosition()/GetMouseDelta()`
- `DInput_Read_Joystick()` → `GetGamepadAxisMovement()`

### DirectSound → raylib
- `DSound_Load_WAV()` → `LoadSound()`
- `DSound_Play()` → `PlaySound()`
- MIDI 播放 → 注释说明原功能，不实现

## 7) 章节功能累积表

| 章节 | 新增库 | 学习重点 | 核心新增功能 |
|------|--------|----------|-------------|
| Ch01 | t3dlib1-3 | 软件3D入门 | DDraw封装、2D绘制、BOB精灵、基础音频 |
| Ch02 | - | C++基础 | 控制台程序（无图形） |
| Ch03 | t3dlib1-3 | Win编程 | 窗口创建、消息循环、基础绘图 |
| Ch04 | - | - | 章节为空（书中设计预留） |
| Ch05 | +t3dlib4 | 3D数学基础 | 2D/3D向量、矩阵、参数化线段相交 |
| Ch06 | +t3dlib5 | 3D变换 | 3D变换矩阵、投影（透视/正交） |
| Ch07 | +t3dlib6 | 渲染管线 | OBJECT4DV1、CAM4DV1、RENDERLIST4DV1 |
| Ch08 | +t3dlib7 | 光栅化 | 三角形填充、深度缓冲、视锥裁剪 |
| Ch09 | t3dlib7 | 光照基础 | 平面/Gouraud着色、光源类型 |
| Ch10 | +t3dlib8 | 纹理映射 | 线性/透视纹理映射 |
| Ch11 | +t3dlib9 | 高级光照 | 高级着色、雾效 |
| Ch12 | +t3dlib10 | 高级纹理 | 多重纹理、环境映射 |
| Ch13 | +t3dlib11 | 空间划分 | BSP树、PVS、入口系统 |
| Ch14 | +t3dlib12 | 阴影 | 阴影体、模板缓冲 |
| Ch15 | +t3dlib13 | 动画系统 | MD2加载、骨骼动画 |
| Ch16 | t3dlib1-13 | 优化技术 | SIMD、多线程、最终整合 |

## 8) 实施步骤

### 第一阶段：架构验证（Chapter 1）
1. 创建最小 T3DPlatform 类
2. 移植 raiders3d.cpp 作为验证
3. 确保软渲染管线正常工作
4. 建立 DirectX → raylib 的基础映射

### 第二阶段：逐章学习（Chapter 2-16）
- **原则**：严格按章节顺序，不提前实现后续功能
- **方法**：每章保持独立，包含该章版本的所有 t3dlib
- **重点**：理解每个算法原理，详细注释

### 实现示例（保持原始接口）
```cpp
// t3dlib1.cpp - Chapter X 版本
int DDraw_Init(int width, int height, int bpp, int windowed) {
    // 原: DirectDraw 初始化
    // 新: 调用 T3DPlatform
    return T3DPlatform::Init(width, height, "T3D Graphics");
}

// 软渲染函数保持不变（理解原理）
void Draw_Line(int x0, int y0, int x1, int y1, Color c, Color* buffer) {
    // Bresenham 算法实现保持不变
}
```

## 9) 资源处理细节

### 像素格式转换
```cpp
// 8位索引色 → 32位 RGBA
Color pixel = palette[index_color];

// 16位 RGB565 → 32位 RGBA  
Color pixel = {
    (color >> 11) << 3,        // R
    ((color >> 5) & 0x3F) << 2, // G  
    (color & 0x1F) << 3,        // B
    255                         // A
};
```

### 资源加载优先级
1. `.bmp`：使用 raylib 或保留原始加载器
2. `.pal`：简单文本解析，转换为 Color[256]
3. `.wav`：直接使用 raylib LoadSound()
4. `.plg`：保留原始加载器（3D模型格式）
5. `.cob/.pcx/.md2`：后期考虑

## 10) 学习路线建议

### 阶段1：基础理解（Ch1-3）
- 软件渲染基本原理
- 像素/线段/三角形绘制
- 2D图形和精灵系统

### 阶段2：3D数学（Ch5-6）  
- 向量和矩阵运算
- 3D空间变换
- 投影理论

### 阶段3：3D管线（Ch7-9）
- 3D对象表示和管理
- 相机系统
- 渲染管线各阶段
- 基础光照模型

### 阶段4：高级技术（Ch10-16）
- 纹理映射
- 高级光照和阴影
- 空间优化
- 动画系统

## 11) 注意事项
- 每个算法实现后添加详细注释解释原理
- 保留原始代码作为注释对比
- 不使用 raylib 的 3D 功能，仅用作显示层
- 重点在理解，而非性能优化