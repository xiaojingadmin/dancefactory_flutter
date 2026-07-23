import 'package:dance_factory_flutter/models/formation.dart';
import 'package:dance_factory_flutter/models/dancer.dart';
import 'package:dance_factory_flutter/providers/formation_provider.dart';
import 'package:dance_factory_flutter/services/interpolation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('F beat tap timeline', () {
    late FormationProvider provider;

    setUp(() {
      provider = FormationProvider();
      provider.createNewProject('Test');
      provider.setDuration(10000);
      provider.setPlaying(true);
    });

    test('key down creates a frame with an empty hold region', () {
      provider.setCurrentTime(1000);

      expect(provider.beatTapDown(), isTrue);

      final frames = provider.currentGroup!.formations;
      expect(frames.where((frame) => frame.timestamp == 1000), hasLength(1));
      final firstTapFrame =
          frames.singleWhere((frame) => frame.timestamp == 1000);
      expect(firstTapFrame.holdDuration, 0);
      expect(firstTapFrame.duration, 999);
      expect(
          frames.singleWhere((frame) => frame.timestamp == 0).holdDuration, 1);
      expect(provider.beatTapPhase, BeatTapPhase.holding);
    });

    test('key up stores hold duration without creating a frame', () {
      provider.setCurrentTime(1000);
      provider.beatTapDown();
      provider.setCurrentTime(2500);

      expect(provider.beatTapUp(), isTrue);

      final frames = provider.currentGroup!.formations;
      expect(frames.where((frame) => frame.timestamp == 2500), isEmpty);
      expect(
          frames.singleWhere((frame) => frame.timestamp == 1000).holdDuration,
          1500);
      expect(provider.beatTapPhase, BeatTapPhase.transition);
      expect(provider.beatTapReleaseTime, 2500);
    });

    test('next key down creates the target frame and red duration', () {
      provider.setCurrentTime(1000);
      provider.beatTapDown();
      provider.setCurrentTime(2500);
      provider.beatTapUp();
      provider.setCurrentTime(4000);

      expect(provider.beatTapDown(), isTrue);

      final frame = provider.currentGroup!.formations
          .singleWhere((formation) => formation.timestamp == 4000);
      expect(frame.duration, 1500);
      expect(frame.holdDuration, 0);
      expect(
          provider.currentGroup!.formations
              .where((formation) => formation.timestamp == 2500),
          isEmpty);
    });
  });

  group('Original red and green interpolation', () {
    test('only interpolates inside the target frame red region', () {
      final first = Formation(
        id: 'first',
        name: 'First',
        timestamp: 0,
        holdDuration: 1000,
        dancers: [
          Dancer(id: 'dancer', name: 'Dancer', x: 0, y: 0, color: 0),
        ],
      );
      final target = Formation(
        id: 'target',
        name: 'Target',
        timestamp: 3000,
        duration: 1000,
        holdDuration: 1000,
        dancers: [
          Dancer(id: 'dancer', name: 'Dancer', x: 10, y: 0, color: 0),
        ],
      );

      expect(
        InterpolationService.getDancersAtTime([first, target], 500).first.x,
        0,
      );
      expect(
        InterpolationService.getDancersAtTime([first, target], 2500).first.x,
        5,
      );
      expect(
        InterpolationService.getDancersAtTime([first, target], 3500).first.x,
        10,
      );
    });
  });

  group('Formation serialization', () {
    test('keeps old formation fields compatible', () {
      final frame = Formation.fromJson({
        'id': 'old',
        'name': 'Old frame',
        'timestamp': 0,
      });

      expect(frame.holdDuration, 4000);
      expect(frame.duration, 0);
      expect(Formation.fromJson(frame.toJson()).timestamp, 0);
    });
  });
}
