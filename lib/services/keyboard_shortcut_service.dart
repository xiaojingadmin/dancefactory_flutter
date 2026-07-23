import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 键盘快捷键服务
class KeyboardShortcutService {
  /// 检查是否按下Ctrl键（Windows/Linux）或Cmd键（macOS）
  static bool isModifierPressed() {
    return HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
  }

  /// 检查是否按下Shift键
  static bool isShiftPressed() {
    return HardwareKeyboard.instance.isShiftPressed;
  }

  static bool _isTextInputFocused() {
    final context = FocusManager.instance.primaryFocus?.context;
    return context != null &&
        (context.widget is EditableText ||
            context.findAncestorWidgetOfExactType<EditableText>() != null);
  }

  /// 处理键盘事件
  static KeyEventResult handleKeyEvent(
    KeyEvent event,
    KeyboardShortcutCallbacks callbacks,
  ) {
    // F 是唯一需要同时处理按下和松开的快捷键。
    if (event is KeyUpEvent && event.logicalKey == LogicalKeyboardKey.keyF) {
      callbacks.onBeatTapUp?.call();
      return KeyEventResult.handled;
    }
    // KeyRepeatEvent 会落到这里，避免长按 F 或其他快捷键时重复触发。
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final isCtrl = isModifierPressed();
    final isShift = isShiftPressed();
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

    // F - 拍打音乐节拍。KeyRepeatEvent 已在上方过滤，避免长按重复建帧。
    if (!isCtrl && key == LogicalKeyboardKey.keyF) {
      if (_isTextInputFocused()) return KeyEventResult.ignored;
      (callbacks.onBeatTapDown ?? callbacks.onCreateKeyframe)?.call();
      return KeyEventResult.handled;
    }

    // Delete/Backspace - 删除选中项
    if (key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.backspace) {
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
  final VoidCallback? onBeatTapDown;
  final VoidCallback? onBeatTapUp;
  @Deprecated('Use onBeatTapDown/onBeatTapUp for F tap recording')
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
    this.onBeatTapDown,
    this.onBeatTapUp,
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
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) =>
          KeyboardShortcutService.handleKeyEvent(event, callbacks),
      child: child,
    );
  }
}
