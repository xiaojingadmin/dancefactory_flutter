# DanceFactory Flutter / 舞形工坊

DanceFactory Flutter（舞形工坊）是一款使用 Flutter 实现的开源 Windows 舞台队形编排工具，项目基于原版 [DanceFactory](https://github.com/SnowfallC/dancefactory) 的编排思路重新实现。

它主要面向需要把站位、换位节奏和参考媒体放在同一个工程中管理的用户：

- LoveLive! 等偶像企划的翻跳团、舞见团体和 Coser 团体；
- 舞团、校园舞社和唱跳组合；
- 负责走位设计、排练统筹与演出沟通的编舞、队长和舞台负责人。

编辑器可以导入带声音的参考视频，在舞台网格上安排成员位置，通过普通关键帧或 F 键拍打快速记录队形的保持和变化时间，并预览相邻队形之间的移动。

## 核心能力

- 图形化舞台：在 2D 网格上添加、选择和拖动舞者，支持 0.5 米网格吸附。
- 时间轴编排：创建、删除和切换关键帧，拖动播放头定位到毫秒。
- F 键拍打：播放时按下和松开 F，实时记录绿色保持段与红色变化段。
- 媒体对照：导入参考视频，播放位置与时间轴双向同步。
- 队形预览：使用线性和缓动插值显示相邻关键帧之间的移动。
- 舞者管理：设置姓名和代表色，支持多选、复制、批量移动与删除。
- 项目管理：新建、打开和保存 `.ftproj` / JSON 工程。
- 视频导出：配置分辨率、帧率和插值后导出队形演示视频。
- 编辑历史：提供 50 步撤销/重做记录。

## 内置预设

应用团队预设会把整组成员加入当前项目，并保留每位成员的代表色。

| 团队预设 | 人数 | 内容 |
| --- | ---: | --- |
| μ's | 9 人 | 内置成员姓名与代表色 |
| Aqours | 9 人 | 内置成员姓名与代表色 |
| 虹咲学园偶像同好会 | 12 人 | 内置成员姓名与代表色 |
| Liella! | 11 人 | 内置成员姓名与代表色 |
| 5 人组 | 5 人 | 通用编号成员 |
| 7 人组 | 7 人 | 通用编号成员 |

预设成员仍可继续调整站位；单个舞者也可以通过右侧舞者面板手动添加。

## Windows 编辑器

主界面由参考视频、中央舞台、舞者与关键帧列表以及底部时间轴组成。

### 创建与管理舞者

1. 新建或打开一个项目。
2. 点击舞者面板的 `+`，填写姓名并选择颜色；也可以直接应用队伍预设。
3. 在舞台上点击舞者进行选择，拖动调整站位。
4. 使用 `Ctrl + 点击` 多选，或用 `Ctrl+A` 全选后批量移动、复制和删除。

舞者的站位修改记录在当前关键帧中。新增舞者会同步到现有关键帧，删除舞者也会从所有关键帧中移除。

### 普通关键帧

在时间轴上定位后，点击关键帧面板的 `+`，输入名称即可复制当前队形并创建关键帧。普通关键帧适合精确编辑和事后微调。

### F 键拍打

F 拍打适合在媒体播放过程中跟随音乐节拍快速建立关键帧：

1. 按空格或播放按钮开始播放。
2. 按下 `F`：在当前播放位置建立关键帧，开始绿色“保持队形”区间。
3. 松开 `F`：结束绿色保持区，开始红色“队形变化”区间；此时不创建关键帧。
4. 再次按下 `F`：结束变化区间，建立下一关键帧并开始新的保持区间。
5. 按空格暂停：保存当前区间，并在播放头位置自动补充结束帧。

时间轴会直接显示拍打生成的红绿区间。键盘长按产生的系统重复事件会被忽略，因此一次按住只会建立一个关键帧。播放暂停时按 F 不会创建关键帧。

### 快速操作

快速操作集中在编辑器右下角，包括：

- 对齐网格：整理当前关键帧中略有偏差的站位。
- 快速编队：根据舞者人数生成一字、V 字、弧形或圆形队形。
- 清除选择：取消当前舞者选择，不删除数据。
- 显示名字：显示或隐藏舞台上的舞者姓名。
- 复制前帧：把上一关键帧站位复制到当前时间。
- 复制/粘贴关键帧：在不同时间点复用完整队形，保留目标帧的名称和时间。
- 显示 C 位线：检查中心位和左右对称。
- 翻转方向：切换观众视角与舞者视角。
- 自动吸附：控制拖动时是否吸附到 0.5 米舞台网格。

## 快捷键

| 快捷键 | 功能 |
| --- | --- |
| `Space` | 播放 / 暂停；暂停时结束当前 F 拍打 |
| `F` 按下 / 松开 | 开始保持 / 开始变化 |
| `←` / `→` | 后退 / 前进 1 秒 |
| `Shift+←` / `Shift+→` | 后退 / 前进 5 秒 |
| `Ctrl+Z` | 撤销 |
| `Ctrl+Y` 或 `Ctrl+Shift+Z` | 重做 |
| `Ctrl+A` | 全选舞者 |
| `Ctrl+D` | 复制选中舞者 |
| `Delete` / `Backspace` | 删除选中舞者 |
| `Ctrl+N` | 新建项目 |
| `Ctrl+O` | 打开项目 |
| `Ctrl+S` | 保存项目 |

## 工程文件

项目保存为 `.ftproj`，内容使用 JSON 序列化，主要包含：

- 项目名称、舞台宽度和深度；
- 舞者数量与各关键帧站位；
- 关键帧时间戳、保持时长和变化时长；
- 参考媒体路径及项目元数据。

工程格式沿用原版的核心数据结构，但跨版本交换前仍建议保留备份。

## 构建环境

- Windows 10/11 x64
- Flutter 3.x（Dart 3.x）
- Visual Studio 2022，安装“使用 C++ 的桌面开发”工作负载
- Windows 10/11 SDK

检查本机环境：

```powershell
flutter doctor
```

## 获取源码与运行

```powershell
git clone <本仓库地址>
cd dance_factory_flutter
flutter pub get
flutter run -d windows
```

## 测试与构建

```powershell
# 检查应用源码
flutter analyze lib

# 构建 Windows Release
flutter build windows --release
```

Release 产物位于 `build/windows/x64/runner/Release/`。

## 原生 iOS 版本

原生 SwiftUI 实现在 `ios-native/`，与 Flutter Windows 版本相互独立。它包含舞者编排、拖动定位、关键帧时间轴、快捷队形，以及 JSON 工程导入导出。

GitHub Actions 工作流 `.github/workflows/ios-native-ipa.yml` 会在 macOS runner 上生成 Xcode 工程、安装签名材料并导出 IPA。首次使用前，在仓库 Secrets 中配置 `IOS_TEAM_ID`、`IOS_CERTIFICATE_BASE64`、`IOS_CERTIFICATE_PASSWORD`、`IOS_KEYCHAIN_PASSWORD`、`IOS_PROVISIONING_PROFILE_NAME`、`APPSTORE_ISSUER_ID`、`APPSTORE_KEY_ID` 和 `APPSTORE_API_PRIVATE_KEY`，Bundle ID 为 `com.dancefactory.ios`。当前公开 Xcode 工具链尚不支持 Swift 7 language mode，因此工程使用可实际构建的 Swift 6 mode，并在每次 CI 构建中输出实际编译器版本。

## 技术栈

- Flutter / Dart：桌面界面和业务逻辑
- Riverpod：应用状态管理
- CustomPainter：舞台、时间轴和关键帧区间绘制
- media_kit：参考视频播放与时间同步
- file_picker：工程和媒体文件选择
- json_serializable：工程数据序列化
- FFmpeg Kit：波形分析与视频导出

## 代码结构

```text
lib/
├── main.dart                         # 应用入口与主窗口
├── models/                           # 舞者、关键帧和项目模型
├── providers/
│   └── formation_provider.dart       # 编辑状态、F 拍打、撤销与重做
├── services/                         # 文件、快捷键、插值和波形服务
└── widgets/                          # 舞台、时间轴、播放器和对话框
```

## 原项目与许可证

本项目基于原版 [SnowfallC/dancefactory](https://github.com/SnowfallC/dancefactory) 重新实现，遵循原项目的 GPL-3.0-or-later 许可证。分发或修改前请同时核对原项目的最新许可证文本和第三方依赖条款。
