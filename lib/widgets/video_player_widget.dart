import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// 视频播放器组件
class VideoPlayerWidget extends StatefulWidget {
  final String? videoPath;
  final int currentTime;
  final bool isPlaying;
  final Function(int duration)? onDurationChanged;
  final Function(int position)? onPositionChanged;

  const VideoPlayerWidget({
    super.key,
    this.videoPath,
    required this.currentTime,
    required this.isPlaying,
    this.onDurationChanged,
    this.onPositionChanged,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late final Player _player;
  late final VideoController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _controller = VideoController(_player);

    // 监听播放位置
    _player.stream.position.listen((position) {
      if (mounted) {
        widget.onPositionChanged?.call(position.inMilliseconds);
      }
    });

    // 监听时长
    _player.stream.duration.listen((duration) {
      if (mounted && duration != Duration.zero) {
        widget.onDurationChanged?.call(duration.inMilliseconds);
      }
    });

    if (widget.videoPath != null) {
      _loadVideo(widget.videoPath!);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 视频路径变化，重新加载
    if (widget.videoPath != oldWidget.videoPath) {
      if (widget.videoPath != null) {
        _loadVideo(widget.videoPath!);
      } else {
        _player.stop();
        setState(() => _isInitialized = false);
      }
    }

    // 播放状态变化
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _player.play();
      } else {
        _player.pause();
      }
    }

    // 时间位置变化（外部拖拽时间轴）
    if ((widget.currentTime - _player.state.position.inMilliseconds).abs() > 100) {
      _player.seek(Duration(milliseconds: widget.currentTime));
    }
  }

  Future<void> _loadVideo(String path) async {
    try {
      await _player.open(Media(path));
      setState(() => _isInitialized = true);

      // 自动跳转到当前时间
      if (widget.currentTime > 0) {
        await _player.seek(Duration(milliseconds: widget.currentTime));
      }

      // 根据播放状态决定是否播放
      if (widget.isPlaying) {
        await _player.play();
      } else {
        await _player.pause();
      }
    } catch (e) {
      debugPrint('视频加载失败: $e');
      setState(() => _isInitialized = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videoPath == null) {
      return Container(
        color: const Color(0xFF1A1A1F),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_library_outlined,
                size: 64,
                color: Colors.white.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                '点击加载参考视频',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        color: const Color(0xFF1A1A1F),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Video(
      controller: _controller,
      controls: NoVideoControls,
    );
  }
}
