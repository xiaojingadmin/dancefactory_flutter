import 'package:flutter/material.dart';

/// 导出进度对话框
class ExportProgressDialog extends StatelessWidget {
  final double progress;
  final String status;

  const ExportProgressDialog({
    super.key,
    required this.progress,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 阻止用户关闭对话框
      child: AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.video_file, color: Colors.blue),
            SizedBox(width: 8),
            Text('正在导出视频'),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 进度条
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.withOpacity(0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              ),

              const SizedBox(height: 16),

              // 进度百分比
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),

              const SizedBox(height: 8),

              // 状态文本
              Text(
                status,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
              ),

              const SizedBox(height: 24),

              // 提示信息
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.hourglass_empty, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '请勿关闭窗口，导出过程可能需要几分钟',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 显示导出进度对话框
  static void show(
    BuildContext context,
    double progress,
    String status,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ExportProgressDialog(
        progress: progress,
        status: status,
      ),
    );
  }

  /// 更新进度
  static void update(
    BuildContext context,
    double progress,
    String status,
  ) {
    Navigator.of(context).pop();
    show(context, progress, status);
  }

  /// 关闭对话框
  static void close(BuildContext context) {
    Navigator.of(context).pop();
  }
}
