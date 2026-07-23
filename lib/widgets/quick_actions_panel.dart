import 'package:flutter/material.dart';
import '../providers/formation_provider.dart';

/// 编辑器右下角的高频队形操作区。
class QuickActionsPanel extends StatelessWidget {
  final bool enabled;
  final bool hasDancers;
  final bool hasSelection;
  final bool canCopyPrevious;
  final bool canPaste;
  final bool showDancerNames;
  final bool showCenterLine;
  final bool isDirectionFlipped;
  final bool autoSnap;
  final VoidCallback? onAlignGrid;
  final ValueChanged<QuickFormationPattern>? onQuickFormation;
  final VoidCallback? onClearSelection;
  final VoidCallback? onToggleNames;
  final VoidCallback? onCopyPrevious;
  final VoidCallback? onCopyFormation;
  final VoidCallback? onPasteFormation;
  final VoidCallback? onToggleCenterLine;
  final VoidCallback? onToggleDirection;
  final VoidCallback? onToggleAutoSnap;

  const QuickActionsPanel({
    super.key,
    required this.enabled,
    required this.hasDancers,
    required this.hasSelection,
    required this.canCopyPrevious,
    required this.canPaste,
    required this.showDancerNames,
    required this.showCenterLine,
    required this.isDirectionFlipped,
    required this.autoSnap,
    this.onAlignGrid,
    this.onQuickFormation,
    this.onClearSelection,
    this.onToggleNames,
    this.onCopyPrevious,
    this.onCopyFormation,
    this.onPasteFormation,
    this.onToggleCenterLine,
    this.onToggleDirection,
    this.onToggleAutoSnap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFF2A2A3F)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 2, bottom: 6),
            child: Text(
              '快速操作',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              _action(
                icon: Icons.grid_on,
                tooltip: '对齐网格',
                onPressed: enabled && hasDancers ? onAlignGrid : null,
              ),
              PopupMenuButton<QuickFormationPattern>(
                enabled: enabled && hasDancers,
                tooltip: '快速编队',
                onSelected: onQuickFormation,
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: QuickFormationPattern.line,
                    child: Text('一字队形'),
                  ),
                  PopupMenuItem(
                    value: QuickFormationPattern.vShape,
                    child: Text('V 字队形'),
                  ),
                  PopupMenuItem(
                    value: QuickFormationPattern.arc,
                    child: Text('弧形队形'),
                  ),
                  PopupMenuItem(
                    value: QuickFormationPattern.circle,
                    child: Text('圆形队形'),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.groups,
                    size: 20,
                    color: enabled && hasDancers
                        ? null
                        : Theme.of(context).disabledColor,
                  ),
                ),
              ),
              _action(
                icon: Icons.clear_all,
                tooltip: '清除选择',
                onPressed: hasSelection ? onClearSelection : null,
              ),
              _action(
                icon: showDancerNames ? Icons.badge : Icons.badge_outlined,
                tooltip: showDancerNames ? '隐藏舞者姓名' : '显示舞者姓名',
                selected: showDancerNames,
                onPressed: enabled ? onToggleNames : null,
              ),
              _action(
                icon: Icons.skip_previous,
                tooltip: '复制前帧',
                onPressed:
                    canCopyPrevious && hasDancers ? onCopyPrevious : null,
              ),
              _action(
                icon: Icons.copy,
                tooltip: '复制关键帧',
                onPressed: enabled ? onCopyFormation : null,
              ),
              _action(
                icon: Icons.content_paste,
                tooltip: '粘贴关键帧',
                onPressed: canPaste ? onPasteFormation : null,
              ),
              _action(
                icon: Icons.vertical_align_center,
                tooltip: '显示 C 位线',
                selected: showCenterLine,
                onPressed: enabled ? onToggleCenterLine : null,
              ),
              _action(
                icon: Icons.flip,
                tooltip: isDirectionFlipped ? '切换观众视角' : '切换舞者视角',
                selected: isDirectionFlipped,
                onPressed: enabled ? onToggleDirection : null,
              ),
              _action(
                icon: Icons.grid_4x4,
                tooltip: autoSnap ? '关闭自动吸附' : '开启自动吸附',
                selected: autoSnap,
                onPressed: enabled ? onToggleAutoSnap : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    bool selected = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon, size: 20),
        color: selected ? Colors.cyanAccent : null,
        onPressed: onPressed,
        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
