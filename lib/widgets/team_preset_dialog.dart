import 'package:flutter/material.dart';

/// 队伍预设数据
class TeamPreset {
  final String name;
  final String description;
  final List<PresetMember> members;

  const TeamPreset({
    required this.name,
    required this.description,
    required this.members,
  });
}

/// 预设成员
class PresetMember {
  final String name;
  final int color;

  const PresetMember({
    required this.name,
    required this.color,
  });
}

/// 队伍预设对话框
class TeamPresetDialog extends StatefulWidget {
  final Function(TeamPreset)? onSelected;

  const TeamPresetDialog({
    super.key,
    this.onSelected,
  });

  @override
  State<TeamPresetDialog> createState() => _TeamPresetDialogState();
}

class _TeamPresetDialogState extends State<TeamPresetDialog> {
  static final List<TeamPreset> _presets = [
    TeamPreset(
      name: 'μ\'s',
      description: 'LoveLive! 9人组合',
      members: const [
        PresetMember(name: '高坂穗乃果', color: 0xFFFF7F00),
        PresetMember(name: '绚濑绘里', color: 0xFF00BFFF),
        PresetMember(name: '南小鸟', color: 0xFFBBBBBB),
        PresetMember(name: '园田海未', color: 0xFF0000CD),
        PresetMember(name: '星空凛', color: 0xFFFFFF00),
        PresetMember(name: '西木野真姬', color: 0xFFFF0000),
        PresetMember(name: '东条希', color: 0xFF9966CC),
        PresetMember(name: '小泉花阳', color: 0xFF32CD32),
        PresetMember(name: '矢泽妮可', color: 0xFFFF69B4),
      ],
    ),
    TeamPreset(
      name: 'Aqours',
      description: 'LoveLive! Sunshine!! 9人组合',
      members: const [
        PresetMember(name: '高海千歌', color: 0xFFFF8C00),
        PresetMember(name: '樱内梨子', color: 0xFFFF69B4),
        PresetMember(name: '松浦果南', color: 0xFF00CED1),
        PresetMember(name: '黑泽黛雅', color: 0xFFFF0000),
        PresetMember(name: '渡边曜', color: 0xFF87CEEB),
        PresetMember(name: '津岛善子', color: 0xFF808080),
        PresetMember(name: '国木田花丸', color: 0xFFFFA500),
        PresetMember(name: '小原鞠莉', color: 0xFFAA00FF),
        PresetMember(name: '黑泽露比', color: 0xFFFF1493),
      ],
    ),
    TeamPreset(
      name: '虹咲学园偶像同好会',
      description: 'LoveLive! 虹咲 12人组合',
      members: const [
        PresetMember(name: '上原步梦', color: 0xFFFF69B4),
        PresetMember(name: '中须霞', color: 0xFFFFD700),
        PresetMember(name: '樱坂雫', color: 0xFF87CEEB),
        PresetMember(name: '朝香果林', color: 0xFFDC143C),
        PresetMember(name: '宫下爱', color: 0xFFFF4500),
        PresetMember(name: '近江彼方', color: 0xFFB19CD9),
        PresetMember(name: '优木雪菜', color: 0xFF98FB98),
        PresetMember(name: '艾玛·薇达', color: 0xFF90EE90),
        PresetMember(name: '天王寺璃奈', color: 0xFFBBBBBB),
        PresetMember(name: '三船栞子', color: 0xFF4169E1),
        PresetMember(name: '钟岚珠', color: 0xFFFF1493),
        PresetMember(name: '米娅·泰勒', color: 0xFF00CED1),
      ],
    ),
    TeamPreset(
      name: 'Liella!',
      description: 'LoveLive! Superstar!! 11人组合',
      members: const [
        PresetMember(name: '涩谷香音', color: 0xFFFFA500),
        PresetMember(name: '岚千砂都', color: 0xFF87CEEB),
        PresetMember(name: '平安名堇', color: 0xFFB19CD9),
        PresetMember(name: '唐可可', color: 0xFFFF69B4),
        PresetMember(name: '叶月恋', color: 0xFF00BFFF),
        PresetMember(name: '樱小路绮罗罗', color: 0xFFFFFFFF),
        PresetMember(name: '若菜四季', color: 0xFF98FB98),
        PresetMember(name: '日野下花帆', color: 0xFFFF1493),
        PresetMember(name: '鬼冢夏美', color: 0xFFFFD700),
        PresetMember(name: '米女梅', color: 0xFF9966CC),
        PresetMember(name: '若菜诗织', color: 0xFF4169E1),
      ],
    ),
    const TeamPreset(
      name: '5人组',
      description: '标准5人队形',
      members: [
        PresetMember(name: '成员1', color: 0xFFFF0000),
        PresetMember(name: '成员2', color: 0xFF00FF00),
        PresetMember(name: '成员3', color: 0xFF0000FF),
        PresetMember(name: '成员4', color: 0xFFFFFF00),
        PresetMember(name: '成员5', color: 0xFFFF00FF),
      ],
    ),
    const TeamPreset(
      name: '7人组',
      description: '标准7人队形',
      members: [
        PresetMember(name: '成员1', color: 0xFFFF0000),
        PresetMember(name: '成员2', color: 0xFF00FF00),
        PresetMember(name: '成员3', color: 0xFF0000FF),
        PresetMember(name: '成员4', color: 0xFFFFFF00),
        PresetMember(name: '成员5', color: 0xFFFF00FF),
        PresetMember(name: '成员6', color: 0xFF00FFFF),
        PresetMember(name: '成员7', color: 0xFFFFFFFF),
      ],
    ),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final selectedPreset = _presets[_selectedIndex];

    return AlertDialog(
      title: const Text('选择队伍预设'),
      content: SizedBox(
        width: 600,
        height: 500,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 左侧预设列表
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _presets.length,
                  itemBuilder: (context, index) {
                    final preset = _presets[index];
                    return ListTile(
                      selected: index == _selectedIndex,
                      selectedTileColor: Colors.blue.withOpacity(0.2),
                      title: Text(preset.name),
                      subtitle: Text(
                        preset.description,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        '${preset.members.length}人',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      onTap: () {
                        setState(() => _selectedIndex = index);
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            // 右侧成员预览
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedPreset.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      selectedPreset.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '成员列表：',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: selectedPreset.members.length,
                        itemBuilder: (context, index) {
                          final member = selectedPreset.members[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Color(member.color),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white70,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  member.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSelected?.call(selectedPreset);
            Navigator.pop(context);
          },
          child: const Text('使用此预设'),
        ),
      ],
    );
  }
}

