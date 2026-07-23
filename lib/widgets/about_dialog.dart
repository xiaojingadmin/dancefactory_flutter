import 'package:flutter/material.dart';

/// 关于对话框
class AboutDialog extends StatelessWidget {
  const AboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[400]),
          const SizedBox(width: 8),
          const Text('关于舞形工坊'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '舞形工坊 (Dance Factory)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '版本: 1.0.0-beta',
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 16),
            const Text(
              '一款专业的舞蹈队形编排工具，适用于舞蹈编导、舞台设计师和舞蹈爱好者。',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              '核心功能',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildFeature(Icons.grid_on, '2D舞台画布', '直观的网格系统，0.5米精度'),
            _buildFeature(Icons.timeline, '时间轴编辑', '关键帧动画，精确到毫秒'),
            _buildFeature(Icons.video_library, '视频参考', '同步播放参考视频'),
            _buildFeature(Icons.undo, '撤销/重做', '50步历史记录'),
            _buildFeature(Icons.group, '队伍预设', '快速导入LoveLive!等预设'),
            _buildFeature(Icons.save, '项目管理', '保存/加载.ftproj格式'),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              '技术栈',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Flutter 3.x - 跨平台UI框架\n'
              '• Riverpod - 状态管理\n'
              '• CustomPainter - 2D渲染\n'
              '• media_kit - 视频播放\n'
              '• file_picker - 文件对话框',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.code, size: 18, color: Colors.white70),
                const SizedBox(width: 8),
                const Text(
                  '基于开源项目 dancefactory (Android) 重新实现',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  Widget _buildFeature(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blue[300]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 快捷键帮助对话框
class KeyboardShortcutsDialog extends StatelessWidget {
  const KeyboardShortcutsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.keyboard, color: Colors.blue[400]),
          const SizedBox(width: 8),
          const Text('快捷键'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSection(
              '通用操作',
              [
                _Shortcut('Ctrl+Z', '撤销'),
                _Shortcut('Ctrl+Y / Ctrl+Shift+Z', '重做'),
                _Shortcut('Ctrl+S', '保存项目'),
                _Shortcut('Ctrl+O', '打开项目'),
                _Shortcut('Ctrl+N', '新建项目'),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              '编辑操作',
              [
                _Shortcut('鼠标点击', '选中舞者'),
                _Shortcut('Ctrl + 点击', '多选舞者'),
                _Shortcut('鼠标拖拽', '移动舞者位置'),
                _Shortcut('Delete / Backspace', '删除选中的舞者'),
                _Shortcut('Ctrl+A', '全选舞者'),
                _Shortcut('Ctrl+D', '复制选中舞者'),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              '播放控制',
              [
                _Shortcut('Space', '播放/暂停'),
                _Shortcut('← →', '快退/快进 (1秒)'),
                _Shortcut('Shift + ← →', '快退/快进 (5秒)'),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              '关键帧操作',
              [
                _Shortcut('按下 F', '创建关键帧并开始绿色保持区'),
                _Shortcut('松开 F', '结束保持并开始红色过渡区'),
                _Shortcut('暂停', '保存拍打区间并补充结束帧'),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<_Shortcut> shortcuts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...shortcuts.map((s) => _buildShortcutRow(s.key, s.description)),
      ],
    );
  }

  Widget _buildShortcutRow(String key, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A3F),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              key,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: Colors.white70,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcut {
  final String key;
  final String description;

  _Shortcut(this.key, this.description);
}
