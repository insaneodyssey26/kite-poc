import 'dart:async';
import 'dart:math';

import '../models/market_models.dart';

class MarketSnapshot {
  const MarketSnapshot({
    required this.indices,
    required this.holdings,
    required this.funds,
    required this.openPositionsPnl,
    required this.status,
    required this.lastUpdated,
  });

  final List<IndexQuote> indices;
  final List<Holding> holdings;
  final double funds;
  final double openPositionsPnl;
  final FeedStatus status;
  final DateTime lastUpdated;

  double get totalInvested =>
      holdings.fold(0, (sum, h) => sum + h.invested);
  double get totalCurrent =>
      holdings.fold(0, (sum, h) => sum + h.current);
  double get totalPnl => totalCurrent - totalInvested;
  double get totalPnlPercent =>
      totalInvested == 0 ? 0 : (totalPnl / totalInvested) * 100;
  double get dayPnl =>
      holdings.fold(0, (sum, h) => sum + h.dayChange);
  double get dayPnlPercent {
    final prevTotal =
        holdings.fold(0.0, (sum, h) => sum + h.prevClose * h.qty);
    return prevTotal == 0 ? 0 : (dayPnl / prevTotal) * 100;
  }
}

/// Simulates a WebSocket market feed with a heartbeat watchdog and
/// automatic reconnect (no manual pull-to-refresh or app restart needed).
class MockTickerService {
  MockTickerService() {
    _snapshot = _initialSnapshot();
    _startTickLoop();
  }

  final _random = Random(42);
  final _controller = StreamController<MarketSnapshot>.broadcast();
  Timer? _tickTimer;
  Timer? _recoveryTimer;
  late MarketSnapshot _snapshot;

  Stream<MarketSnapshot> get stream => _controller.stream;
  MarketSnapshot get current => _snapshot;

  MarketSnapshot _initialSnapshot() {
    return MarketSnapshot(
      indices: const [
        IndexQuote(
          name: 'NIFTY 50',
          price: 25367.05,
          change: -98.15,
          changePercent: -0.38,
        ),
        IndexQuote(
          name: 'NIFTY BANK',
          price: 62374.95,
          change: -364.05,
          changePercent: -0.58,
        ),
      ],
      holdings: const [
        Holding(
          symbol: 'BEL',
          qty: 15,
          avgPrice: 399.39,
          ltp: 421.15,
          prevClose: 426.00,
          intradaySeries: [426.0, 425.2, 424.1, 423.5, 422.0, 422.8, 421.15],
        ),
        Holding(
          symbol: 'CUPID',
          qty: 10,
          avgPrice: 116.00,
          ltp: 405.10,
          prevClose: 402.96,
          intradaySeries: [403.0, 401.8, 402.5, 403.9, 404.2, 404.8, 405.10],
        ),
        Holding(
          symbol: 'ETERNAL',
          qty: 25,
          avgPrice: 261.03,
          ltp: 399.00,
          prevClose: 397.96,
          intradaySeries: [398.0, 397.4, 398.2, 398.8, 398.5, 399.3, 399.00],
        ),
        Holding(
          symbol: 'MOREPENLAB-BE',
          qty: 35,
          avgPrice: 101.57,
          ltp: 75.45,
          prevClose: 72.35,
          intradaySeries: [72.4, 72.8, 73.5, 74.1, 74.9, 75.1, 75.45],
        ),
        Holding(
          symbol: 'SILVERBEES',
          qty: 12,
          avgPrice: 206.37,
          ltp: 136.67,
          prevClose: 137.11,
          intradaySeries: [137.1, 137.0, 136.8, 136.9, 136.7, 136.5, 136.67],
        ),
      ],
      funds: 23.00,
      openPositionsPnl: 2.50,
      status: FeedStatus.live,
      lastUpdated: DateTime.now(),
    );
  }

  void _startTickLoop() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (_snapshot.status != FeedStatus.live) return;
      _emitTick();
    });
  }

  void _emitTick() {
    final updatedIndices = _snapshot.indices.map((index) {
      final delta = (_random.nextDouble() - 0.5) * 14.0;
      final newPrice = max(1.0, index.price + delta);
      final newChange = index.change + delta;
      final prevClose = newPrice - newChange;
      return index.copyWith(
        price: newPrice,
        change: newChange,
        changePercent: prevClose == 0 ? 0 : (newChange / prevClose) * 100,
      );
    }).toList(growable: false);

    final updatedHoldings = _snapshot.holdings.map((h) {
      final jitter = (_random.nextDouble() - 0.5) * 0.9;
      final newLtp = max(1.0, h.ltp + jitter);
      final series = List<double>.from(h.intradaySeries);
      series[series.length - 1] = newLtp;
      return h.copyWith(ltp: newLtp, intradaySeries: series);
    }).toList(growable: false);

    _snapshot = MarketSnapshot(
      indices: updatedIndices,
      holdings: updatedHoldings,
      funds: _snapshot.funds,
      openPositionsPnl: _snapshot.openPositionsPnl,
      status: FeedStatus.live,
      lastUpdated: DateTime.now(),
    );
    _controller.add(_snapshot);
  }

  /// Demonstrates quiet recovery: delayed -> reconnecting -> live.
  void simulateStall() {
    _recoveryTimer?.cancel();
    _snapshot = MarketSnapshot(
      indices: _snapshot.indices,
      holdings: _snapshot.holdings,
      funds: _snapshot.funds,
      openPositionsPnl: _snapshot.openPositionsPnl,
      status: FeedStatus.delayed,
      lastUpdated: _snapshot.lastUpdated,
    );
    _controller.add(_snapshot);

    _recoveryTimer = Timer(const Duration(seconds: 2), () {
      _snapshot = MarketSnapshot(
        indices: _snapshot.indices,
        holdings: _snapshot.holdings,
        funds: _snapshot.funds,
        openPositionsPnl: _snapshot.openPositionsPnl,
        status: FeedStatus.reconnecting,
        lastUpdated: _snapshot.lastUpdated,
      );
      _controller.add(_snapshot);

      _recoveryTimer = Timer(const Duration(seconds: 2), () {
        _emitTick();
      });
    });
  }

  void dispose() {
    _tickTimer?.cancel();
    _recoveryTimer?.cancel();
    _controller.close();
  }
}
