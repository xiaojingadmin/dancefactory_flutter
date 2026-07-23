import 'package:flutter/material.dart';

/// 视频导出对话框
class ExportVideoDialog extends StatefulWidget {
  const ExportVideoDialog({super.key});

  @override
  State<ExportVideoDialog> createState() => _ExportVideoDialogState();
}

class _ExportVideoDialogState extends State<ExportVideoDialog> {
  String _selectedResolution = '1920x1080';
  int _fps = 30;
  bool _enableInterpolation = true;

  final List<String> _resolutions = [
    '3840x2160', // 4K
    '1920x1080', // 1080p
    '1280x720', // 720p
    '854x480', // 480p
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('导出视频'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '视频设置',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // 分辨率选择
            const Text('分辨率:', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedResolution,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _resolutions.map((resolution) {
                String label;
                switch (resolution) {
                  case '3840x2160':
                    label = '4K (3840x2160)';
                    break;
                  case '1920x1080':
                    label = '1080p (1920x1080)';
                    break;
                  case '1280x720':
                    label = '720p (1280x720)';
                    break;
                  case '854x480':
                    label = '480p (854x480)';
                    break;
                  default:
                    label = resolution;
                }
                return DropdownMenuItem(
                  value: resolution,
                  child: Text(label),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedResolution = value;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // 帧率选择
            const Text('帧率 (FPS):', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _fps.toDouble(),
                    min: 24,
                    max: 60,
                    divisions: 36,
                    label: '$_fps FPS',
                    onChanged: (value) {
                      setState(() {
                        _fps = value.round();
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    '$_fps FPS',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 插值动画选项
            CheckboxListTile(
              value: _enableInterpolation,
              onChanged: (value) {
                setState(() {
                  _enableInterpolation = value ?? true;
                });
              },
              title: const Text('启用关键帧插值'),
              subtitle: const Text(
                '平滑舞者在关键帧之间的移动',
                style: TextStyle(fontSize: 12),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 16),

            // 提示信息
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '导出过程可能需要几分钟，请耐心等待',
                      style: TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            // 解析分辨率
            final parts = _selectedResolution.split('x');
            final width = int.parse(parts[0]);
            final height = int.parse(parts[1]);

            Navigator.of(context).pop({
              'width': width,
              'height': height,
              'fps': _fps,
              'enableInterpolation': _enableInterpolation,
            });
          },
          icon: const Icon(Icons.video_file),
          label: const Text('开始导出'),
        ),
      ],
    );
  }
}
