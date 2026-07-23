import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dance_group.dart';
import '../models/formation.dart';
import '../models/dancer.dart';
import '../services/interpolation_service.dart';

/// 全局 Provider
final formationProvider = ChangeNotifierProvider<FormationProvider>((ref) {
  return FormationProvider();
});

/// F 键拍打所处的时间轴阶段。
enum BeatTapPhase { idle, holding, transition }

/// 快速编队预设。
enum QuickFormationPattern { line, vShape, arc, circle }

/// 队形编排核心ViewModel
class FormationProvider extends ChangeNotifier {
  DanceGroup? _currentGroup;
  int _currentFormationIndex = 0;
  int _currentTime = 0;
  int _duration = 180000; // 默认3分钟
  bool _isPlaying = false;
  bool _isDirty = false;
  String? _videoPath;
  String? _audioPath;
  bool _enableInterpolation = true; // 是否启用插值
  final Set<String> _selectedDancerIds = {}; // 多选支持
  BeatTapPhase _beatTapPhase = BeatTapPhase.idle;
  String? _beatTapFormationId;
  int? _beatTapReleaseTime;
  int _beatTapCount = 0;
  bool _showDancerNames = true;
  bool _showCenterLine = false;
  bool _isDirectionFlipped = false;
  bool _autoSnap = true;
  Formation? _copiedFormation;

  // Undo/Redo栈
  final List<DanceGroup> _undoStack = [];
  final List<DanceGroup> _redoStack = [];
  static const int _maxUndoStackSize = 50;

  DanceGroup? get currentGroup => _currentGroup;
  int get currentFormationIndex => _currentFormationIndex;
  int get currentTime => _currentTime;
  int get duration => _duration;
  bool get isPlaying => _isPlaying;
  bool get isDirty => _isDirty;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;
  String? get videoPath => _videoPath;
  String? get audioPath => _audioPath;
  bool get enableInterpolation => _enableInterpolation;
  BeatTapPhase get beatTapPhase => _beatTapPhase;
  bool get isBeatTapping => _beatTapPhase != BeatTapPhase.idle;
  bool get showDancerNames => _showDancerNames;
  bool get showCenterLine => _showCenterLine;
  bool get isDirectionFlipped => _isDirectionFlipped;
  bool get autoSnap => _autoSnap;
  bool get canCopyPreviousFormation =>
      _currentGroup != null && _currentFormationIndex > 0;
  bool get canPasteFormation =>
      _currentGroup != null && _copiedFormation != null;
  Set<String> get selectedDancerIds => _selectedDancerIds;
  bool get hasSelection => _selectedDancerIds.isNotEmpty;

  Formation? get currentFormation {
    if (_currentGroup == null || _currentGroup!.formations.isEmpty) return null;
    if (_currentFormationIndex < 0 ||
        _currentFormationIndex >= _currentGroup!.formations.length) {
      return null;
    }
    return _currentGroup!.formations[_currentFormationIndex];
  }

  /// 获取当前时间点的舞者位置（带插值）
  List<Dancer> get interpolatedDancers {
    if (_currentGroup == null || _currentGroup!.formations.isEmpty) return [];

    if (!_enableInterpolation) {
      return currentFormation?.dancers ?? [];
    }

    return InterpolationService.getDancersAtTime(
      _currentGroup!.formations,
      _currentTime,
      easing: 'easeInOut',
    );
  }

  void setEnableInterpolation(bool enable) {
    _enableInterpolation = enable;
    notifyListeners();
  }

  void setCurrentGroup(DanceGroup? group) {
    _resetBeatTap(resetCount: true);
    _copiedFormation = null;
    _selectedDancerIds.clear();
    _currentGroup = group;
    _currentFormationIndex = 0;
    _currentTime = 0;
    _isDirty = false;
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }

  DanceGroup createNewProject(String name) {
    final initialFormation = Formation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: '起始位置',
      timestamp: 0,
    );

    final newGroup = DanceGroup(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      stageWidth: 10.0,
      stageDepth: 10.0,
      dancerCount: 0,
      formations: [initialFormation],
    );

    setCurrentGroup(newGroup);
    return newGroup;
  }

  void setCurrentFormationIndex(int index) {
    if (_currentGroup == null) return;
    if (index >= 0 && index < _currentGroup!.formations.length) {
      _currentFormationIndex = index;
      notifyListeners();
    }
  }

  void updateProjectSettings(String name, double width, double depth) {
    if (_currentGroup == null) return;

    _saveStateForUndo();

    _currentGroup!.name = name;
    _currentGroup!.stageWidth = width;
    _currentGroup!.stageDepth = depth;

    _markDirty();
    notifyListeners();
  }

  void setCurrentTime(int time) {
    _currentTime = time.clamp(0, _duration);
    final active = _findFormationById(_beatTapFormationId);
    if (active != null && _currentTime < active.timestamp) {
      _resetBeatTap();
    }
    _updateCurrentFormationByTime();
    notifyListeners();
  }

  void setPlaying(bool playing) {
    if (_isPlaying && !playing) {
      finishBeatTap();
    }
    _isPlaying = playing;
    notifyListeners();
  }

  void setDuration(int duration) {
    _duration = duration;
    notifyListeners();
  }

  void setVideoPath(String? path) {
    _videoPath = path;
    notifyListeners();
  }

  void setAudioPath(String? path) {
    _audioPath = path;
    notifyListeners();
  }

  void _updateCurrentFormationByTime() {
    if (_currentGroup == null || _currentGroup!.formations.isEmpty) return;

    for (int i = _currentGroup!.formations.length - 1; i >= 0; i--) {
      if (_currentTime >= _currentGroup!.formations[i].timestamp) {
        _currentFormationIndex = i;
        return;
      }
    }
    _currentFormationIndex = 0;
  }

  void addDancer(String name, double x, double y, int color) {
    if (_currentGroup == null || currentFormation == null) return;

    _saveStateForUndo();

    final dancer = Dancer(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      x: x,
      y: y,
      color: color,
    );

    // 添加到所有关键帧
    for (var formation in _currentGroup!.formations) {
      formation.dancers.add(dancer.copy());
    }

    _currentGroup!.dancerCount = currentFormation!.dancers.length;
    _markDirty();
    notifyListeners();
  }

  void addDancersFromPreset(List<Map<String, dynamic>> members) {
    if (_currentGroup == null || currentFormation == null) return;

    _saveStateForUndo();

    // 自动排列成一行，居中对齐
    final spacing = 1.0;
    final totalWidth = (members.length - 1) * spacing;
    final startX = -totalWidth / 2;

    for (int i = 0; i < members.length; i++) {
      final member = members[i];
      final x = startX + i * spacing;
      final y = 0.0;

      final dancer = Dancer(
        id: DateTime.now().millisecondsSinceEpoch.toString() + '_$i',
        name: member['name'] as String,
        x: x,
        y: y,
        color: member['color'] as int,
      );

      // 添加到所有关键帧
      for (var formation in _currentGroup!.formations) {
        formation.dancers.add(dancer.copy());
      }
    }

    _currentGroup!.dancerCount = currentFormation!.dancers.length;
    _markDirty();
    notifyListeners();
  }

  void deleteDancer(String dancerId) {
    if (_currentGroup == null) return;

    _saveStateForUndo();

    for (var formation in _currentGroup!.formations) {
      formation.dancers.removeWhere((d) => d.id == dancerId);
    }

    if (_currentGroup!.formations.isNotEmpty) {
      _currentGroup!.dancerCount = _currentGroup!.formations[0].dancers.length;
    }

    _markDirty();
    notifyListeners();
  }

  void updateDancerPosition(String dancerId, double x, double y) {
    if (currentFormation == null) return;

    final dancer =
        currentFormation!.dancers.firstWhere((d) => d.id == dancerId);
    dancer.x = x;
    dancer.y = y;

    _markDirty();
    notifyListeners();
  }

  void addFormation(String name, int timestamp) {
    if (_currentGroup == null) return;

    _saveStateForUndo();

    final formation = Formation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      timestamp: timestamp,
    );

    // 复制当前关键帧的舞者位置
    if (currentFormation != null) {
      formation.dancers =
          currentFormation!.dancers.map((d) => d.copy()).toList();
    }

    _currentGroup!.formations.add(formation);
    _currentGroup!.formations
        .sort((a, b) => a.timestamp.compareTo(b.timestamp));

    _markDirty();
    notifyListeners();
  }

  /// 按下 F：结束红色变化段，在当前播放位置创建关键帧并开始绿色保持段。
  bool beatTapDown() {
    if (_currentGroup == null ||
        !_isPlaying ||
        _beatTapPhase == BeatTapPhase.holding) {
      return false;
    }

    final timestamp = _currentTime.clamp(0, _duration);
    if (_beatTapPhase == BeatTapPhase.transition &&
        _beatTapReleaseTime != null &&
        timestamp <= _beatTapReleaseTime!) {
      return false;
    }

    _saveStateForUndo();
    final sourceDancers =
        currentFormation?.dancers.map((d) => d.copy()).toList() ?? <Dancer>[];
    Formation? formation;
    for (final item in _currentGroup!.formations) {
      if (item.timestamp == timestamp) {
        formation = item;
        break;
      }
    }

    final transitionDuration = _beatTapPhase == BeatTapPhase.transition
        ? timestamp - (_beatTapReleaseTime ?? timestamp)
        : 0;

    if (formation == null) {
      _beatTapCount++;
      formation = Formation(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: '节拍 $_beatTapCount',
        timestamp: timestamp,
        holdDuration: 0,
        duration: transitionDuration,
        dancers: sourceDancers,
      );
      _currentGroup!.formations.add(formation);
      _currentGroup!.formations
          .sort((a, b) => a.timestamp.compareTo(b.timestamp));
    } else {
      formation.duration = transitionDuration;
      formation.holdDuration = 0;
    }

    _currentFormationIndex =
        _currentGroup!.formations.indexWhere((f) => f.id == formation!.id);
    _beatTapFormationId = formation.id;
    _beatTapReleaseTime = null;
    _beatTapPhase = BeatTapPhase.holding;
    _markDirty();
    notifyListeners();
    return true;
  }

  /// 松开 F：结束绿色保持段并进入红色变化段。
  bool beatTapUp() {
    if (_beatTapPhase != BeatTapPhase.holding) return false;

    final formation = _findFormationById(_beatTapFormationId);
    if (formation == null) {
      _resetBeatTap();
      return false;
    }

    final releaseTime = _currentTime.clamp(formation.timestamp, _duration);
    formation.holdDuration = releaseTime - formation.timestamp;
    _beatTapReleaseTime = releaseTime;
    _beatTapPhase = BeatTapPhase.transition;
    _markDirty();
    notifyListeners();
    return true;
  }

  /// 暂停时保存当前区间，并在播放头处补充一个结束帧。
  bool finishBeatTap() {
    if (_currentGroup == null || _beatTapPhase == BeatTapPhase.idle) {
      return false;
    }

    final active = _findFormationById(_beatTapFormationId);
    if (active == null) {
      _resetBeatTap();
      return false;
    }

    final endTime = _currentTime.clamp(active.timestamp, _duration);
    if (_beatTapPhase == BeatTapPhase.holding) {
      active.holdDuration = endTime - active.timestamp;
      _beatTapReleaseTime = endTime;
    }

    if (endTime > active.timestamp &&
        !_currentGroup!.formations.any((f) => f.timestamp == endTime)) {
      _beatTapCount++;
      final endFormation = Formation(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: '节拍结束 $_beatTapCount',
        timestamp: endTime,
        holdDuration: 0,
        duration: _beatTapPhase == BeatTapPhase.transition
            ? endTime - (_beatTapReleaseTime ?? endTime)
            : 0,
        dancers: active.dancers.map((d) => d.copy()).toList(),
      );
      _currentGroup!.formations.add(endFormation);
      _currentGroup!.formations
          .sort((a, b) => a.timestamp.compareTo(b.timestamp));
      _currentFormationIndex =
          _currentGroup!.formations.indexWhere((f) => f.id == endFormation.id);
    }

    _resetBeatTap();
    _markDirty();
    notifyListeners();
    return true;
  }

  Formation? _findFormationById(String? id) {
    if (_currentGroup == null || id == null) return null;
    for (final formation in _currentGroup!.formations) {
      if (formation.id == id) return formation;
    }
    return null;
  }

  void _resetBeatTap({bool resetCount = false}) {
    _beatTapPhase = BeatTapPhase.idle;
    _beatTapFormationId = null;
    _beatTapReleaseTime = null;
    if (resetCount) {
      _beatTapCount = 0;
    }
  }

  void deleteFormation(int index) {
    if (_currentGroup == null || _currentGroup!.formations.length <= 1) return;

    _saveStateForUndo();

    _currentGroup!.formations.removeAt(index);
    if (_currentFormationIndex >= _currentGroup!.formations.length) {
      _currentFormationIndex = _currentGroup!.formations.length - 1;
    }

    _markDirty();
    notifyListeners();
  }

  void _saveStateForUndo() {
    if (_currentGroup == null) return;

    // 深拷贝当前状态
    final stateCopy = DanceGroup(
      id: _currentGroup!.id,
      name: _currentGroup!.name,
      stageWidth: _currentGroup!.stageWidth,
      stageDepth: _currentGroup!.stageDepth,
      dancerCount: _currentGroup!.dancerCount,
      formations: _currentGroup!.formations.map((f) => f.copy()).toList(),
    );

    _undoStack.add(stateCopy);
    if (_undoStack.length > _maxUndoStackSize) {
      _undoStack.removeAt(0);
    }

    _redoStack.clear();
  }

  bool undo() {
    if (!canUndo) return false;

    _resetBeatTap();

    // 保存当前状态到redo栈
    final currentState = DanceGroup(
      id: _currentGroup!.id,
      name: _currentGroup!.name,
      stageWidth: _currentGroup!.stageWidth,
      stageDepth: _currentGroup!.stageDepth,
      dancerCount: _currentGroup!.dancerCount,
      formations: _currentGroup!.formations.map((f) => f.copy()).toList(),
    );
    _redoStack.add(currentState);

    // 恢复上一个状态
    _currentGroup = _undoStack.removeLast();
    notifyListeners();
    return true;
  }

  bool redo() {
    if (!canRedo) return false;

    _resetBeatTap();

    // 保存当前状态到undo栈
    _saveStateForUndo();

    // 恢复redo状态
    _currentGroup = _redoStack.removeLast();
    notifyListeners();
    return true;
  }

  void _markDirty() {
    _isDirty = true;
  }

  void clearDirty() {
    _isDirty = false;
  }

  // ========== 多选功能 ==========

  /// 切换舞者选中状态
  void toggleDancerSelection(String dancerId, {bool isMultiSelect = false}) {
    if (isMultiSelect) {
      if (_selectedDancerIds.contains(dancerId)) {
        _selectedDancerIds.remove(dancerId);
      } else {
        _selectedDancerIds.add(dancerId);
      }
    } else {
      // 单选模式：清空其他选中，只保留当前
      _selectedDancerIds.clear();
      _selectedDancerIds.add(dancerId);
    }
    notifyListeners();
  }

  /// 设置单个舞者为选中
  void selectDancer(String dancerId) {
    _selectedDancerIds.clear();
    _selectedDancerIds.add(dancerId);
    notifyListeners();
  }

  /// 全选舞者
  void selectAllDancers() {
    if (currentFormation == null) return;
    _selectedDancerIds.clear();
    _selectedDancerIds.addAll(currentFormation!.dancers.map((d) => d.id));
    notifyListeners();
  }

  /// 取消所有选中
  void clearSelection() {
    _selectedDancerIds.clear();
    notifyListeners();
  }

  void toggleDancerNames() {
    _showDancerNames = !_showDancerNames;
    notifyListeners();
  }

  void toggleCenterLine() {
    _showCenterLine = !_showCenterLine;
    notifyListeners();
  }

  void toggleDirection() {
    _isDirectionFlipped = !_isDirectionFlipped;
    notifyListeners();
  }

  void toggleAutoSnap() {
    _autoSnap = !_autoSnap;
    notifyListeners();
  }

  /// 将当前关键帧的舞者整理到 0.5 米网格。
  bool alignCurrentFormationToGrid() {
    final formation = currentFormation;
    if (formation == null || formation.dancers.isEmpty) return false;

    _saveStateForUndo();
    for (final dancer in formation.dancers) {
      dancer.x = (dancer.x * 2).round() / 2.0;
      dancer.y = (dancer.y * 2).round() / 2.0;
    }
    _markDirty();
    notifyListeners();
    return true;
  }

  /// 按当前舞者人数生成一组居中的常用队形。
  bool applyQuickFormation(QuickFormationPattern pattern) {
    final formation = currentFormation;
    final group = _currentGroup;
    if (formation == null || group == null || formation.dancers.isEmpty) {
      return false;
    }

    _saveStateForUndo();
    final count = formation.dancers.length;
    final maxX = math.max(0.0, group.stageWidth / 2 - 0.5);
    final maxY = math.max(0.0, group.stageDepth / 2 - 0.5);
    final spacing = math.min(1.2, count > 1 ? (maxX * 2) / (count - 1) : 1.0);

    for (var i = 0; i < count; i++) {
      double x;
      double y;
      final centeredIndex = i - (count - 1) / 2;

      switch (pattern) {
        case QuickFormationPattern.line:
          x = centeredIndex * spacing;
          y = 0;
        case QuickFormationPattern.vShape:
          x = centeredIndex * spacing;
          y = centeredIndex.abs() * 0.65 - math.min(maxY, 1.5);
        case QuickFormationPattern.arc:
          final progress = count == 1 ? 0.5 : i / (count - 1);
          final angle = math.pi * (0.15 + progress * 0.7);
          final radius = math.min(maxX, maxY) * 0.85;
          x = -math.cos(angle) * radius;
          y = math.sin(angle) * radius - radius * 0.65;
        case QuickFormationPattern.circle:
          if (count == 1) {
            x = 0;
            y = 0;
          } else {
            final angle = -math.pi / 2 + math.pi * 2 * i / count;
            final radius = math.min(maxX, maxY) * 0.75;
            x = math.cos(angle) * radius;
            y = math.sin(angle) * radius;
          }
      }

      formation.dancers[i]
        ..x = _snapAndClamp(x, maxX)
        ..y = _snapAndClamp(y, maxY);
    }

    _markDirty();
    notifyListeners();
    return true;
  }

  /// 把上一关键帧中同一舞者的站位复制到当前关键帧。
  bool copyPreviousFormationPositions() {
    if (!canCopyPreviousFormation || currentFormation == null) return false;

    _saveStateForUndo();
    final previous = _currentGroup!.formations[_currentFormationIndex - 1];
    final previousById = {
      for (final dancer in previous.dancers) dancer.id: dancer
    };
    for (final dancer in currentFormation!.dancers) {
      final source = previousById[dancer.id];
      if (source == null) continue;
      dancer
        ..x = source.x
        ..y = source.y
        ..z = source.z
        ..rotation = source.rotation
        ..scale = source.scale;
    }

    _markDirty();
    notifyListeners();
    return true;
  }

  bool copyCurrentFormation() {
    if (currentFormation == null) return false;
    _copiedFormation = currentFormation!.copy();
    notifyListeners();
    return true;
  }

  /// 粘贴完整舞者队形，保留目标关键帧的名称、时间和红绿区间。
  bool pasteFormation() {
    if (currentFormation == null || _copiedFormation == null) return false;

    _saveStateForUndo();
    currentFormation!
      ..dancers = _copiedFormation!.dancers.map((d) => d.copy()).toList()
      ..notes = _copiedFormation!.notes;
    _selectedDancerIds.removeWhere(
      (id) => !currentFormation!.dancers.any((dancer) => dancer.id == id),
    );
    _currentGroup!.dancerCount = currentFormation!.dancers.length;
    _markDirty();
    notifyListeners();
    return true;
  }

  double _snapAndClamp(double value, double limit) {
    return ((value * 2).round() / 2.0).clamp(-limit, limit);
  }

  /// 删除所有选中的舞者
  void deleteSelectedDancers() {
    if (_currentGroup == null || _selectedDancerIds.isEmpty) return;

    _saveStateForUndo();

    for (var formation in _currentGroup!.formations) {
      formation.dancers.removeWhere((d) => _selectedDancerIds.contains(d.id));
    }

    if (_currentGroup!.formations.isNotEmpty) {
      _currentGroup!.dancerCount = _currentGroup!.formations[0].dancers.length;
    }

    _selectedDancerIds.clear();
    _markDirty();
    notifyListeners();
  }

  /// 复制选中的舞者
  void duplicateSelectedDancers() {
    if (currentFormation == null || _selectedDancerIds.isEmpty) return;

    _saveStateForUndo();

    final newDancerIds = <String>[];
    final offset = 0.5; // 复制偏移量（米）

    for (var formation in _currentGroup!.formations) {
      final dancersToDuplicate = formation.dancers
          .where((d) => _selectedDancerIds.contains(d.id))
          .toList();

      for (var dancer in dancersToDuplicate) {
        final newDancer = Dancer(
          id: DateTime.now().millisecondsSinceEpoch.toString() +
              '_${newDancerIds.length}',
          name: '${dancer.name} (副本)',
          x: dancer.x + offset,
          y: dancer.y + offset,
          color: dancer.color,
        );
        formation.dancers.add(newDancer);
        newDancerIds.add(newDancer.id);
      }
    }

    _currentGroup!.dancerCount = currentFormation!.dancers.length;

    // 选中新复制的舞者
    _selectedDancerIds.clear();
    _selectedDancerIds.addAll(newDancerIds);

    _markDirty();
    notifyListeners();
  }

  /// 批量移动选中的舞者
  void moveSelectedDancers(double deltaX, double deltaY) {
    if (currentFormation == null || _selectedDancerIds.isEmpty) return;

    for (var dancer in currentFormation!.dancers) {
      if (_selectedDancerIds.contains(dancer.id)) {
        dancer.x += deltaX;
        dancer.y += deltaY;
      }
    }

    _markDirty();
    notifyListeners();
  }
}
