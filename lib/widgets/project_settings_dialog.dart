import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 项目设置对话框
class ProjectSettingsDialog extends StatefulWidget {
  final String projectName;
  final double stageWidth;
  final double stageDepth;
  final Function(String name, double width, double depth)? onSave;

  const ProjectSettingsDialog({
    super.key,
    required this.projectName,
    required this.stageWidth,
    required this.stageDepth,
    this.onSave,
  });

  @override
  State<ProjectSettingsDialog> createState() => _ProjectSettingsDialogState();
}

class _ProjectSettingsDialogState extends State<ProjectSettingsDialog> {
  late TextEditingController _nameController;
  late TextEditingController _widthController;
  late TextEditingController _depthController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.projectName);
    _widthController = TextEditingController(text: widget.stageWidth.toString());
    _depthController = TextEditingController(text: widget.stageDepth.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _widthController.dispose();
    _depthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('项目设置'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '项目名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '舞台尺寸 (米)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _widthController,
                    decoration: const InputDecoration(
                      labelText: '宽度',
                      border: OutlineInputBorder(),
                      suffixText: 'm',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text('×'),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _depthController,
                    decoration: const InputDecoration(
                      labelText: '深度',
                      border: OutlineInputBorder(),
                      suffixText: 'm',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              '常用尺寸：',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _PresetButton(
                  label: '10×10',
                  onPressed: () {
                    _widthController.text = '10.0';
                    _depthController.text = '10.0';
                  },
                ),
                _PresetButton(
                  label: '12×8',
                  onPressed: () {
                    _widthController.text = '12.0';
                    _depthController.text = '8.0';
                  },
                ),
                _PresetButton(
                  label: '15×10',
                  onPressed: () {
                    _widthController.text = '15.0';
                    _depthController.text = '10.0';
                  },
                ),
                _PresetButton(
                  label: '20×15',
                  onPressed: () {
                    _widthController.text = '20.0';
                    _depthController.text = '15.0';
                  },
                ),
              ],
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
            final name = _nameController.text;
            final width = double.tryParse(_widthController.text) ?? widget.stageWidth;
            final depth = double.tryParse(_depthController.text) ?? widget.stageDepth;

            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入项目名称')),
              );
              return;
            }

            if (width <= 0 || depth <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('舞台尺寸必须大于0')),
              );
              return;
            }

            widget.onSave?.call(name, width, depth);
            Navigator.pop(context);
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _PresetButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PresetButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(60, 32),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
