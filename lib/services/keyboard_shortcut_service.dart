import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 键盘快捷键服务
class KeyboardShortcutService {
  /// 检查是否按下Ctrl键（Windows/Linux）或Cmd键（macOS）
  static bool isModifierPressed(RawKeyEvent event) {
    return event.isControlPressed || event.isMetaPressed;
  }

  /// 检查是否按下Shift键
  static bool isShiftPressed(RawKeyEvent event) {
    return event.isShiftPressed;
  }

  /// 处理键盘事件
  static KeyEventResult handleKeyEvent(
    RawKeyEvent event,
    KeyboardShortcutCallbacks callbacks,
  ) {
    if (event is! RawKeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final isCtrl = isModifierPressed(event);
    final isShift = isShiftPressed(event);
    final key = event.logicalKey;

    // Ctrl+Z - 撤销
    if (isCtrl && !isShift && key == LogicalKeyboardKey.keyZ) {
      callbacks.onUndo?.call();
      return KeyEventResult.handled;
    }

    // Ctrl+Y 或 Ctrl+Shift+Z - 重做
    if ((isCtrl && key == LogicalKeyboardKey.keyY) ||
        (isCtrl && isShift && key == LogicalKeyboardKey.keyZ)) {
      callbacks.onRedo?.call();
      return KeyEventResult.handled;
    }

    // Ctrl+S - 保存
    if (isCtrl && key == LogicalKeyboardKey.keyS) {
      callbacks.onSave?.call();
      return KeyEventResult.handled;
    }

    // Ctrl+O - 打开
    if (isCtrl && key == LogicalKeyboardKey.keyO) {
      callbacks.onOpen?.call();
      return KeyEventResult.handled;
    }

    // Ctrl+N - 新建
    if (isCtrl && key == LogicalKeyboardKey.keyN) {
      callbacks.onNew?.call();
      return KeyEventResult.handled;
    }

    // Space - 播放/暂停
    if (!isCtrl && key == LogicalKeyboardKey.space) {
      callbacks.onPlayPause?.call();
      return KeyEventResult.handled;
    }

    // F - 在当前时间创建关键帧
    if (!isCtrl && key == LogicalKeyboardKey.keyF) {
      callbacks.onCreateKeyframe?.call();
      return KeyEventResult.handled;
    }

    // Delete/Backspace - 删除选中项
    if (key == LogicalKeyboardKey.delete || key == LogicalKeyboardKey.backspace) {
      callbacks.onDelete?.call();
      return KeyEventResult.handled;
    }

    // 左箭头 - 快退
    if (key == LogicalKeyboardKey.arrowLeft) {
      final amount = isShift ? 5000 : 1000; // Shift: 5秒, 普通: 1秒
      callbacks.onSeekBackward?.call(amount);
      return KeyEventResult.handled;
    }

    // 右箭头 - 快进
    if (key == LogicalKeyboardKey.arrowRight) {
      final amount = isShift ? 5000 : 1000;
      callbacks.onSeekForward?.call(amount);
      return KeyEventResult.handled;
    }

    // Ctrl+A - 全选（预留）
    if (isCtrl && key == LogicalKeyboardKey.keyA) {
      callbacks.onSelectAll?.call();
      return KeyEventResult.handled;
    }

    // Ctrl+D - 复制选中项（预留）
    if (isCtrl && key == LogicalKeyboardKey.keyD) {
      callbacks.onDuplicate?.call();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }
}

/// 快捷键回调集合
class KeyboardShortcutCallbacks {
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final VoidCallback? onSave;
  final VoidCallback? onOpen;
  final VoidCallback? onNew;
  final VoidCallback? onPlayPause;
  final VoidCallback? onCreateKeyframe;
  final VoidCallback? onDelete;
  final Function(int milliseconds)? onSeekBackward;
  final Function(int milliseconds)? onSeekForward;
  final VoidCallback? onSelectAll;
  final VoidCallback? onDuplicate;

  const KeyboardShortcutCallbacks({
    this.onUndo,
    this.onRedo,
    this.onSave,
    this.onOpen,
    this.onNew,
    this.onPlayPause,
    this.onCreateKeyframe,
    this.onDelete,
    this.onSeekBackward,
    this.onSeekForward,
    this.onSelectAll,
    this.onDuplicate,
  });
}

/// 快捷键监听Widget
class KeyboardShortcutListener extends StatelessWidget {
  final Widget child;
  final KeyboardShortcutCallbacks callbacks;

  const KeyboardShortcutListener({
    super.key,
    required this.child,
    required this.callbacks,
  });

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKey: (event) {
        KeyboardShortcutService.handleKeyEvent(event, callbacks);
      },
      child: child,
    );
  }
}
