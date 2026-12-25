import 'dart:math';

import '../../domain/tasks/content/memory_pair.dart';
import '../../domain/tasks/memory_board_source.dart';
import 'memory_board_picker.dart';

class WeightedMemoryBoardSource implements MemoryBoardSource {
  WeightedMemoryBoardSource({
    required List<MemoryPair> pool,
    required this.pairsPerBoard,
    this.failedPairWeight = 1,
    Random? random,
  }) : _pool = List.unmodifiable(pool),
       _random = random ?? Random() {
    assert(pool.every((pair) => pair.id != null));
    assert(pool.length >= pairsPerBoard);
  }

  @override
  final int pairsPerBoard;

  final double failedPairWeight;

  final List<MemoryPair> _pool;
  final Random _random;
  final Map<String, double> _weights = {};

  @override
  List<MemoryPair> nextBoard() => const MemoryBoardPicker().pick(
    pool: _pool,
    count: pairsPerBoard,
    random: _random,
    weightOf: (pair) => _weights[pair.id] ?? 1.0,
  );

  @override
  void reportPairResult(String pairId, {required bool failed}) {
    if (failed) {
      _weights[pairId] = failedPairWeight;
    } else {
      _weights.remove(pairId);
    }
  }
}
