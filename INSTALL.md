# 安装和运行指南

## 📋 系统要求

- **操作系统**: Windows 10/11, macOS 10.14+, Linux
- **Flutter SDK**: 3.0 或更高版本
- **磁盘空间**: 至少 2GB 可用空间
- **内存**: 建议 4GB 或以上

---

## 🚀 快速开始

### 1. 安装 Flutter SDK

如果尚未安装 Flutter，请访问官方网站下载：
https://flutter.dev/docs/get-started/install

#### Windows 安装
```bash
# 下载 Flutter SDK
# 解压到目录（如 C:\flutter）
# 添加 flutter\bin 到系统 PATH

# 验证安装
flutter doctor
```

#### macOS 安装
```bash
# 使用 Homebrew
brew install flutter

# 验证安装
flutter doctor
```

---

### 2. 启用桌面支持

```bash
# Windows
flutter config --enable-windows-desktop

# macOS
flutter config --enable-macos-desktop

# Linux
flutter config --enable-linux-desktop
```

---

### 3. 克隆/下载项目

```bash
# 如果使用 Git
git clone <repository-url>
cd dance_factory_flutter

# 或直接下载并解压项目文件
```

---

### 4. 安装依赖

```bash
cd dance_factory_flutter
flutter pub get
```

**注意**: 首次运行 `flutter pub get` 会下载所有依赖包，包括：
- flutter_riverpod（状态管理）
- media_kit（视频播放）
- ffmpeg_kit_flutter（音频波形和视频导出）
- 其他依赖...

这可能需要几分钟时间，取决于网络速度。

---

### 5. 运行应用

```bash
# Windows
flutter run -d windows

# macOS
flutter run -d macos

# Linux
flutter run -d linux

# 或使用 IDE（推荐）
# 在 VS Code 或 Android Studio 中打开项目
# 选择桌面设备，点击运行按钮
```

---

## 🔧 故障排除

### 问题1: flutter 命令不存在
```bash
# 确保 Flutter SDK 的 bin 目录已添加到 PATH
# Windows: 编辑系统环境变量
# macOS/Linux: 编辑 ~/.bashrc 或 ~/.zshrc

export PATH="$PATH:/path/to/flutter/bin"
source ~/.bashrc  # 或 ~/.zshrc
```

### 问题2: flutter pub get 失败
```bash
# 清理缓存后重试
flutter clean
flutter pub get

# 或使用镜像（中国用户）
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
flutter pub get
```

### 问题3: Windows 平台编译失败
```bash
# 确保安装了 Visual Studio 2022 或更高版本
# 需要"使用C++的桌面开发"工作负载

# 验证 Visual Studio 配置
flutter doctor -v
```

### 问题4: macOS 平台编译失败
```bash
# 确保安装了 Xcode 和命令行工具
xcode-select --install

# 验证 Xcode 配置
flutter doctor -v
```

### 问题5: FFmpeg 相关错误
```bash
# ffmpeg_kit_flutter 会自动下载平台特定的二进制文件
# 如果下载失败，手动清理后重试：

flutter clean
flutter pub get
```

---

## 📚 使用指南

### 首次启动
1. 启动应用后，点击"新建项目"
2. 输入项目名称（如"我的舞蹈编排"）
3. 设置舞台尺寸（默认 10m × 10m）
4. 点击"创建"

### 添加舞者
- **方式1**: 点击"添加舞者"按钮，单个添加
- **方式2**: 点击"群组+"按钮，使用队伍预设批量导入

### 编辑队形
1. 在舞台画布上拖拽舞者调整位置
2. 位置自动吸附到 0.5m 网格
3. 使用 `Ctrl+点击` 多选舞者进行批量操作

### 创建关键帧
1. 拖动时间轴到目标时间点
2. 按 `F` 键或点击"添加关键帧"按钮
3. 调整舞者位置形成新队形

### 加载音乐/视频
1. 菜单 → 加载视频
2. 选择视频或音频文件
3. 时长自动同步到时间轴

### 导出视频
1. 点击工具栏"导出视频"按钮
2. 配置参数：
   - 分辨率：4K、1080p、720p、480p
   - 帧率：24-60 FPS
   - 插值动画：开启/关闭
3. 点击"开始导出"，选择保存路径
4. 等待导出完成（显示实时进度）

---

## ⌨️ 常用快捷键

| 快捷键 | 功能 |
|--------|------|
| `Ctrl+N` | 新建项目 |
| `Ctrl+O` | 打开项目 |
| `Ctrl+S` | 保存项目 |
| `Ctrl+Z` | 撤销 |
| `Ctrl+Y` | 重做 |
| `Ctrl+A` | 全选舞者 |
| `Ctrl+D` | 复制选中舞者 |
| `Delete` / `Backspace` | 删除选中舞者 |
| `Space` | 播放/暂停 |
| `F` | 创建关键帧 |
| `←` / `→` | 快退/快进 1秒 |
| `Shift+←` / `Shift+→` | 快退/快进 5秒 |

---

## 📖 详细文档

- [FEATURE_GUIDE.md](./FEATURE_GUIDE.md) - 完整功能使用指南
- [QUICKSTART.md](./QUICKSTART.md) - 快速上手教程
- [PROGRESS.md](./PROGRESS.md) - 技术实现细节
- [CHANGELOG.md](./CHANGELOG.md) - 版本历史

---

## 🐛 常见问题

### Q: 导出视频需要多长时间？
A: 取决于分辨率和帧率：
- 1080p 30FPS: 约 2-3倍实时（3分钟音乐需5-10分钟）
- 4K 60FPS: 约 5-8倍实时（3分钟音乐需15-25分钟）

### Q: 可以导出纯视频（无音频）吗？
A: 可以，如果未加载音频/视频文件，导出的将是纯视频。

### Q: 支持哪些视频格式？
A: 输入支持 MP4、AVI、MOV、MKV等常见格式；输出为 MP4 (H.264)。

### Q: 音频波形在哪里显示？
A: 波形提取功能已实现，但UI集成尚未完成。可通过代码调用 `WaveformAnalyzer.extractWaveform()`。

---

## 💬 反馈与支持

如有问题或建议，请提交 Issue 到项目仓库。

**祝您使用愉快！ 🎉**
