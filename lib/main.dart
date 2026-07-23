import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'providers/formation_provider.dart';
import 'widgets/stage_canvas.dart';
import 'widgets/timeline_widget.dart';
import 'widgets/video_player_widget.dart';
import 'widgets/project_settings_dialog.dart';
import 'widgets/team_preset_dialog.dart';
import 'widgets/about_dialog.dart' as about;
import 'widgets/export_video_dialog.dart';
import 'widgets/export_progress_dialog.dart';
import 'widgets/quick_actions_panel.dart';
import 'services/keyboard_shortcut_service.dart';
import 'services/file_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  runApp(
    const ProviderScope(
      child: DanceFactoryApp(),
    ),
  );
}

class DanceFactoryApp extends StatelessWidget {
  const DanceFactoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '舞形工坊 - Flutter桌面版',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1A1A1F),
        colorScheme: ColorScheme.dark(
          primary: Colors.blue[400]!,
          secondary: Colors.cyan[400]!,
          surface: const Color(0xFF1E1E2E),
        ),
      ),
      home: const MainWindow(),
    );
  }
}

class MainWindow extends ConsumerWidget {
  const MainWindow({super.key});

  void _showTeamPresetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => TeamPresetDialog(
        onSelected: (preset) {
          final members = preset.members
              .map((m) => {'name': m.name, 'color': m.color})
              .toList();

          ref.read(formationProvider.notifier).addDancersFromPreset(members);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('已添加 ${preset.name} (${preset.members.length}人)'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _showKeyboardShortcutsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const about.KeyboardShortcutsDialog(),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const about.AboutDialog(),
    );
  }

  void _showAddDancerDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    Color selectedColor = Colors.red;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('添加舞者'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '舞者名称',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('选择颜色：'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Colors.red,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.purple,
                  Colors.orange,
                  Colors.pink,
                  Colors.cyan,
                ].map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedColor = color);
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selectedColor == color
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  ref.read(formationProvider.notifier).addDancer(
                        nameController.text,
                        0.0,
                        0.0,
                        selectedColor.value,
                      );
                  Navigator.pop(context);
                }
              },
              child: const Text('添加'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddFormationDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final formation = ref.read(formationProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加关键帧'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: '关键帧名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '将在当前时间 ${_formatTime(formation.currentTime)} 创建关键帧',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref.read(formationProvider.notifier).addFormation(
                      nameController.text,
                      formation.currentTime,
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _showProjectSettingsDialog(BuildContext context, WidgetRef ref) {
    final formation = ref.read(formationProvider);
    if (formation.currentGroup == null) return;

    showDialog(
      context: context,
      builder: (context) => ProjectSettingsDialog(
        projectName: formation.currentGroup!.name,
        stageWidth: formation.currentGroup!.stageWidth,
        stageDepth: formation.currentGroup!.stageDepth,
        onSave: (name, width, depth) {
          ref.read(formationProvider.notifier).updateProjectSettings(
                name,
                width,
                depth,
              );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('项目设置已更新'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _showNewProjectDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController(text: '新项目');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建项目'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: '项目名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '将创建一个空项目，包含一个初始关键帧',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              // 创建新项目
              ref.read(formationProvider.notifier).createNewProject(
                    nameController.text,
                  );
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('项目 "${nameController.text}" 已创建'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const ExportVideoDialog(),
    );

    if (result != null && context.mounted) {
      await _exportVideo(
        context,
        width: result['width'] as int,
        height: result['height'] as int,
        fps: result['fps'] as int,
        enableInterpolation: result['enableInterpolation'] as bool,
      );
    }
  }

  Future<void> _exportVideo(
    BuildContext context, {
    required int width,
    required int height,
    required int fps,
    required bool enableInterpolation,
  }) async {
    final ref = ProviderScope.containerOf(context);
    final formation = ref.read(formationProvider);

    if (formation.currentGroup == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先创建或打开项目')),
        );
      }
      return;
    }

    try {
      // 显示进度对话框
      if (context.mounted) {
        ExportProgressDialog.show(context, 0.0, '准备导出...');
      }

      final outputPath = await FileService.exportVideo(
        group: formation.currentGroup!,
        audioVideoPath: formation.videoPath ?? '',
        width: width,
        height: height,
        fps: fps,
        enableInterpolation: enableInterpolation,
        onProgress: (progress, status) {
          if (context.mounted) {
            ExportProgressDialog.update(context, progress, status);
          }
        },
      );

      if (context.mounted) {
        ExportProgressDialog.close(context);
      }

      if (outputPath != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('视频导出成功: $outputPath'),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: '打开',
              onPressed: () {
                // TODO: 打开文件所在目录
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ExportProgressDialog.close(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出失败: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _openProject(BuildContext context, WidgetRef ref) async {
    try {
      final group = await FileService.openProject();
      if (group != null) {
        ref.read(formationProvider.notifier).setCurrentGroup(group);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('已打开项目: ${group.name}'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('打开失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveProject(BuildContext context, WidgetRef ref) async {
    final group = ref.read(formationProvider).currentGroup;
    if (group == null) return;

    try {
      final path = await FileService.saveProject(group);
      if (path != null) {
        ref.read(formationProvider.notifier).clearDirty();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('已保存到: $path'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadVideo(BuildContext context, WidgetRef ref) async {
    try {
      final path = await FileService.pickVideoFile();
      if (path != null) {
        ref.read(formationProvider.notifier).setVideoPath(path);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('视频已加载'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载视频失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formationNotifier = ref.read(formationProvider.notifier);
    final formation = ref.watch(formationProvider);

    return KeyboardShortcutListener(
      callbacks: KeyboardShortcutCallbacks(
        onUndo: formation.canUndo ? () => formationNotifier.undo() : null,
        onRedo: formation.canRedo ? () => formationNotifier.redo() : null,
        onSave: formation.currentGroup != null
            ? () => _saveProject(context, ref)
            : null,
        onOpen: () => _openProject(context, ref),
        onNew: () => _showNewProjectDialog(context, ref),
        onPlayPause: () {
          formationNotifier.setPlaying(!formation.isPlaying);
        },
        onBeatTapDown: formation.currentGroup != null
            ? () {
                if (!formationNotifier.beatTapDown() && !formation.isPlaying) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('请先播放媒体，再使用 F 键拍打节拍'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              }
            : null,
        onBeatTapUp: formationNotifier.beatTapUp,
        onSeekBackward: (ms) {
          final newTime = (formation.currentTime - ms).clamp(0, formation.duration);
          formationNotifier.setCurrentTime(newTime);
        },
        onSeekForward: (ms) {
          final newTime = (formation.currentTime + ms).clamp(0, formation.duration);
          formationNotifier.setCurrentTime(newTime);
        },
        onSelectAll: formation.currentFormation != null && formation.currentFormation!.dancers.isNotEmpty
            ? () => formationNotifier.selectAllDancers()
            : null,
        onDuplicate: formation.hasSelection
            ? () => formationNotifier.duplicateSelectedDancers()
            : null,
        onDelete: formation.hasSelection
            ? () => formationNotifier.deleteSelectedDancers()
            : null,
      ),
      child: Scaffold(
        appBar: AppBar(
        title: const Text('舞形工坊 - Windows桌面版'),
        leading: formation.currentGroup != null
            ? PopupMenuButton<String>(
                icon: const Icon(Icons.menu),
                tooltip: '文件菜单',
                onSelected: (value) async {
                  switch (value) {
                    case 'open':
                      await _openProject(context, ref);
                      break;
                    case 'save':
                      await _saveProject(context, ref);
                      break;
                    case 'load_video':
                      await _loadVideo(context, ref);
                      break;
                    case 'export_video':
                      _showExportDialog(context);
                      break;
                    case 'new':
                      _showNewProjectDialog(context, ref);
                      break;
                    case 'settings':
                      _showProjectSettingsDialog(context, ref);
                      break;
                    case 'shortcuts':
                      _showKeyboardShortcutsDialog(context);
                      break;
                    case 'about':
                      _showAboutDialog(context);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'new',
                    child: Row(
                      children: [
                        Icon(Icons.add),
                        SizedBox(width: 8),
                        Text('新建项目'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'open',
                    child: Row(
                      children: [
                        Icon(Icons.folder_open),
                        SizedBox(width: 8),
                        Text('打开项目'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'save',
                    child: Row(
                      children: [
                        Icon(Icons.save),
                        SizedBox(width: 8),
                        Text('保存项目'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings),
                        SizedBox(width: 8),
                        Text('项目设置'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'load_video',
                    child: Row(
                      children: [
                        Icon(Icons.video_file),
                        SizedBox(width: 8),
                        Text('加载视频'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'export_video',
                    child: Row(
                      children: [
                        Icon(Icons.video_library),
                        SizedBox(width: 8),
                        Text('导出视频'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'shortcuts',
                    child: Row(
                      children: [
                        Icon(Icons.keyboard),
                        SizedBox(width: 8),
                        Text('快捷键'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'about',
                    child: Row(
                      children: [
                        Icon(Icons.info_outline),
                        SizedBox(width: 8),
                        Text('关于'),
                      ],
                    ),
                  ),
                ],
              )
            : null,
        actions: [
          // 新建项目按钮
          if (formation.currentGroup == null)
            TextButton.icon(
              onPressed: () => _showNewProjectDialog(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('新建项目'),
            ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: formation.canUndo
                ? () => formationNotifier.undo()
                : null,
            tooltip: '撤销',
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: formation.canRedo
                ? () => formationNotifier.redo()
                : null,
            tooltip: '重做',
          ),
          const SizedBox(width: 16),
          // 插值动画开关
          Tooltip(
            message: '启用/禁用关键帧插值动画',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.animation,
                  size: 20,
                  color: formation.enableInterpolation
                      ? Colors.blue[400]
                      : Colors.white54,
                ),
                const SizedBox(width: 4),
                Switch(
                  value: formation.enableInterpolation,
                  onChanged: (value) {
                    formationNotifier.setEnableInterpolation(value);
                  },
                  activeColor: Colors.blue[400],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => _showExportDialog(context),
            icon: const Icon(Icons.video_library),
            label: const Text('导出视频'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
            ),
          ),
          const SizedBox(width: 16),
          // 多选工具按钮
          if (formation.hasSelection) ...[
            ElevatedButton.icon(
              onPressed: () => formationNotifier.duplicateSelectedDancers(),
              icon: const Icon(Icons.content_copy, size: 18),
              label: Text('复制 (${formation.selectedDancerIds.length})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () => formationNotifier.deleteSelectedDancers(),
              icon: const Icon(Icons.delete, size: 18),
              label: const Text('删除'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => formationNotifier.clearSelection(),
              icon: const Icon(Icons.clear),
              tooltip: '取消选中',
            ),
            const SizedBox(width: 16),
          ],
        ],
      ),
      body: Row(
        children: [
          // 左侧：视频预览 + 舞台
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // 视频区域
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E2E),
                            border: Border.all(color: const Color(0xFF2A2A3F)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: GestureDetector(
                              onTap: formation.videoPath == null
                                  ? () => _loadVideo(context, ref)
                                  : null,
                              child: VideoPlayerWidget(
                                videoPath: formation.videoPath,
                                currentTime: formation.currentTime,
                                isPlaying: formation.isPlaying,
                                onDurationChanged: (duration) {
                                  formationNotifier.setDuration(duration);
                                },
                                onPositionChanged: (position) {
                                  // 视频播放时自动更新时间
                                  if (formation.isPlaying) {
                                    formationNotifier.setCurrentTime(position);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      // 舞台区域
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E2E),
                            border: Border.all(color: const Color(0xFF2A2A3F)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: formation.currentGroup != null
                                ? StageCanvas(
                                    formation: formation.currentFormation,
                                    interpolatedDancers: formation.isPlaying
                                        ? formation.interpolatedDancers
                                        : null,
                                    stageWidth: formation.currentGroup!.stageWidth,
                                    stageDepth: formation.currentGroup!.stageDepth,
                                    selectedDancerIds: formation.selectedDancerIds,
                                    showDancerNames: formation.showDancerNames,
                                    showCenterLine: formation.showCenterLine,
                                    isDirectionFlipped: formation.isDirectionFlipped,
                                    autoSnap: formation.autoSnap,
                                    onDancerMoved: (dancerId, x, y) {
                                      formationNotifier.updateDancerPosition(
                                        dancerId,
                                        x,
                                        y,
                                      );
                                    },
                                    onDancerSelected: (dancerId, isMultiSelect) {
                                      formationNotifier.toggleDancerSelection(
                                        dancerId,
                                        isMultiSelect: isMultiSelect,
                                      );
                                    },
                                  )
                                : const Center(
                                    child: Text(
                                      '请创建或加载项目',
                                      style: TextStyle(color: Colors.white54),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 时间轴区域
                formation.currentGroup != null
                    ? TimelineWidget(
                        currentTime: formation.currentTime,
                        duration: formation.duration,
                        formations: formation.currentGroup!.formations,
                        isPlaying: formation.isPlaying,
                        isBeatTapHolding:
                            formation.beatTapPhase == BeatTapPhase.holding,
                        isBeatTapTransition:
                            formation.beatTapPhase == BeatTapPhase.transition,
                        beatTapStartTime: formation.beatTapStartTime,
                        beatTapReleaseTime: formation.beatTapReleaseTime,
                        beatTapStatus: formation.beatTapPhase == BeatTapPhase.holding
                            ? 'F 拍打：保持'
                            : formation.beatTapPhase == BeatTapPhase.transition
                                ? 'F 拍打：变化'
                                : null,
                        onTimeChanged: (time) {
                          formationNotifier.setCurrentTime(time);
                        },
                        onPlayPause: () {
                          formationNotifier.setPlaying(!formation.isPlaying);
                        },
                      )
                    : Container(
                        height: 240,
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2E),
                          border: Border.all(color: const Color(0xFF2A2A3F)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            '时间轴',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),
              ],
            ),
          ),
          // 右侧：控制面板
          Container(
            width: 250,
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: Color(0xFF2A2A3F)),
              ),
            ),
            child: Material(
              color: const Color(0xFF1E1E2E),
              child: Column(
              children: [
                // 舞者列表
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '舞者列表',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.group_add),
                                  onPressed: formation.currentGroup != null
                                      ? () => _showTeamPresetDialog(context, ref)
                                      : null,
                                  tooltip: '使用队伍预设',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: formation.currentGroup != null
                                      ? () => _showAddDancerDialog(context, ref)
                                      : null,
                                  tooltip: '添加舞者',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: formation.currentFormation != null &&
                                formation.currentFormation!.dancers.isNotEmpty
                            ? ListView.builder(
                                itemCount: formation.currentFormation!.dancers.length,
                                itemBuilder: (context, index) {
                                  final dancer = formation.currentFormation!.dancers[index];
                                  final isSelected = formation.selectedDancerIds.contains(dancer.id);
                                  return ListTile(
                                    selected: isSelected,
                                    selectedTileColor: Colors.blue.withOpacity(0.2),
                                    title: Text(dancer.name),
                                    leading: CircleAvatar(
                                      backgroundColor: Color(dancer.color),
                                      radius: 12,
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, size: 18),
                                      onPressed: () {
                                        formationNotifier.deleteDancer(dancer.id);
                                      },
                                    ),
                                    onTap: () {
                                      formationNotifier.selectDancer(dancer.id);
                                    },
                                  );
                                },
                              )
                            : const Center(
                                child: Text(
                                  '暂无舞者',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                // 关键帧列表
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '关键帧',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: formation.currentGroup != null
                                  ? () => _showAddFormationDialog(context, ref)
                                  : null,
                              tooltip: '添加关键帧',
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: formation.currentGroup != null &&
                                formation.currentGroup!.formations.isNotEmpty
                            ? ListView.builder(
                                itemCount: formation.currentGroup!.formations.length,
                                itemBuilder: (context, index) {
                                  final f = formation.currentGroup!.formations[index];
                                  final isActive = index == formation.currentFormationIndex;
                                  return ListTile(
                                    title: Text(f.name),
                                    subtitle: Text(_formatTime(f.timestamp)),
                                    selected: isActive,
                                    leading: CircleAvatar(
                                      backgroundColor: isActive
                                          ? Colors.cyan
                                          : Colors.grey,
                                      radius: 12,
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, size: 18),
                                      onPressed: formation.currentGroup!.formations.length > 1
                                          ? () {
                                              formationNotifier.deleteFormation(index);
                                            }
                                          : null,
                                    ),
                                    onTap: () {
                                      formationNotifier.setCurrentFormationIndex(index);
                                    },
                                  );
                                },
                              )
                            : const Center(
                                child: Text(
                                  '暂无关键帧',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                QuickActionsPanel(
                  enabled: formation.currentFormation != null,
                  hasDancers: formation.currentFormation != null &&
                      formation.currentFormation!.dancers.isNotEmpty,
                  hasSelection: formation.hasSelection,
                  canCopyPrevious: formation.canCopyPreviousFormation,
                  canPaste: formation.canPasteFormation,
                  showDancerNames: formation.showDancerNames,
                  showCenterLine: formation.showCenterLine,
                  isDirectionFlipped: formation.isDirectionFlipped,
                  autoSnap: formation.autoSnap,
                  onAlignGrid: formationNotifier.alignCurrentFormationToGrid,
                  onQuickFormation: formationNotifier.applyQuickFormation,
                  onClearSelection: formationNotifier.clearSelection,
                  onToggleNames: formationNotifier.toggleDancerNames,
                  onCopyPrevious: formationNotifier.copyPreviousFormationPositions,
                  onCopyFormation: formationNotifier.copyCurrentFormation,
                  onPasteFormation: formationNotifier.pasteFormation,
                  onToggleCenterLine: formationNotifier.toggleCenterLine,
                  onToggleDirection: formationNotifier.toggleDirection,
                  onToggleAutoSnap: formationNotifier.toggleAutoSnap,
                ),
              ],
            ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
