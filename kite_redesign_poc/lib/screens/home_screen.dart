import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/market_models.dart';
import '../services/mock_ticker_service.dart';
import '../widgets/sparkline.dart';
import 'screeners_screen.dart';

enum _MoverSort { movers, alpha, pnl }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.snapshot,
    required this.hideAmounts,
    required this.onTogglePrivacy,
    required this.onOpenPortfolio,
    required this.onOpenBids,
    required this.onSimulateStall,
  });

  final MarketSnapshot snapshot;
  final bool hideAmounts;
  final VoidCallback onTogglePrivacy;
  final VoidCallback onOpenPortfolio;
  final VoidCallback onOpenBids;
  final VoidCallback onSimulateStall;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _MoverSort _sort = _MoverSort.movers;
  late List<String> _frozenOrder;

  @override
  void initState() {
    super.initState();
    _frozenOrder = _computeOrder(widget.snapshot.holdings, _sort);
  }

  List<String> _computeOrder(List<Holding> holdings, _MoverSort sort) {
    final copy = [...holdings];
    switch (sort) {
      case _MoverSort.movers:
        copy.sort(
          (a, b) =>
              b.dayChangePercent.abs().compareTo(a.dayChangePercent.abs()),
        );
      case _MoverSort.alpha:
        copy.sort((a, b) => a.symbol.compareTo(b.symbol));
      case _MoverSort.pnl:
        copy.sort((a, b) => b.pnl.compareTo(a.pnl));
    }
    return copy.map((h) => h.symbol).toList(growable: false);
  }

  void _changeSort(_MoverSort next) {
    if (next == _sort) return;
    setState(() {
      _sort = next;
      _frozenOrder = _computeOrder(widget.snapshot.holdings, next);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bySymbol = {for (final h in widget.snapshot.holdings) h.symbol: h};
    final movers = _frozenOrder
        .map((sym) => bySymbol[sym])
        .whereType<Holding>()
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        _AccountSummaryCard(
          snapshot: widget.snapshot,
          hideAmounts: widget.hideAmounts,
          onTapHoldings: widget.onOpenPortfolio,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MiniStatCard(
                label: 'Funds',
                value: widget.hideAmounts
                    ? '••••'
                    : Formatters.inr(widget.snapshot.funds),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniStatCard(
                label: 'Positions (1)',
                value: widget.hideAmounts
                    ? '••••'
                    : Formatters.inr(
                        widget.snapshot.openPositionsPnl,
                        showSign: true,
                      ),
                valueColor: widget.hideAmounts
                    ? Palette.textPrimary
                    : (widget.snapshot.openPositionsPnl >= 0
                        ? Palette.gain
                        : Palette.loss),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your holdings (1D)',
              style: TextStyle(
                color: Palette.textPrimary,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: widget.onTogglePrivacy,
                  tooltip:
                      widget.hideAmounts ? 'Show amounts' : 'Hide amounts',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  icon: Icon(
                    widget.hideAmounts ? LucideIcons.eyeOff : LucideIcons.eye,
                    size: 16,
                    color: Palette.textMuted,
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: widget.onOpenPortfolio,
                  style: TextButton.styleFrom(
                    foregroundColor: Palette.kiteBlue,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'All holdings',
                    style:
                        TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _SortChip(
              label: 'Movers',
              selected: _sort == _MoverSort.movers,
              onTap: () => _changeSort(_MoverSort.movers),
            ),
            const SizedBox(width: 8),
            _SortChip(
              label: 'A–Z',
              selected: _sort == _MoverSort.alpha,
              onTap: () => _changeSort(_MoverSort.alpha),
            ),
            const SizedBox(width: 8),
            _SortChip(
              label: 'P&L',
              selected: _sort == _MoverSort.pnl,
              onTap: () => _changeSort(_MoverSort.pnl),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Palette.surfaceBorder),
          ),
          child: Column(
            children: [
              for (var i = 0; i < movers.length; i++) ...[
                _MoverRow(
                  holding: movers[i],
                  hideAmounts: widget.hideAmounts,
                ),
                if (i < movers.length - 1)
                  const Divider(
                    height: 1,
                    indent: 14,
                    endIndent: 14,
                    color: Palette.surfaceBorder,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        _CompactLinkRow(
          title: 'IPOs',
          subtitle: '6 ongoing · includes NEP',
          actionLabel: 'Open Bids',
          onTap: widget.onOpenBids,
        ),
        const SizedBox(height: 10),
        _CompactLinkRow(
          title: 'Screeners',
          subtitle: 'Top gainers, losers, volatility, 52W highs',
          actionLabel: 'Explore',
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder<void>(
                transitionDuration: const Duration(milliseconds: 140),
                reverseTransitionDuration: const Duration(milliseconds: 120),
                pageBuilder: (_, _, _) => const ScreenersScreen(),
                transitionsBuilder: (_, animation, _, child) =>
                    FadeTransition(opacity: animation, child: child),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => _showFixesSheet(context),
            style: TextButton.styleFrom(
              foregroundColor: Palette.textMuted,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            icon: const Icon(LucideIcons.info, size: 14),
            label: const Text('Demo notes · No live APIs'),
          ),
        ),
      ],
    );
  }

  void _showFixesSheet(BuildContext context) {
    const notes = [
      (
        'Header clipping',
        'On Watchlist, Orders, and IPO & Bids, NIFTY BANK gets clipped behind the avatar when the change is 3 digits. Used Expanded + FittedBox so it always fits.',
      ),
      (
        'Rounding & formatting',
        'Home rounds instead of truncating (19,708.45 → ₹19.71k), adds ₹ on Positions, keeps the + sign on day changes, and drops the stray space before %.',
      ),
      (
        'Stable list order',
        'Prices update in place instead of re-sorting rows under your thumb. Order only changes when you tap Movers, A–Z, or P&L.',
      ),
      (
        'Home & Screeners',
        'Moved screeners out of Home into their own screen with 1D sparklines matching 1D %. Replaced the duplicate IPO list on Home with a single link to Bids.',
      ),
      (
        'Missing NEP IPO',
        'IPO & Bids lists all 6 ongoing IPOs including NEP (Neptune Holidays), which was missing from Home → IPOs in v3.12.1.',
      ),
      (
        'Quiet delayed-price state',
        'Shows nothing when ticks are healthy. If the feed stalls, a muted line fades in and clears itself once ticks come back.',
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Palette.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'What I changed from v3.12.1',
                style: TextStyle(
                  color: Palette.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'All numbers here are fake demo data—no live APIs are hooked up. Sometimes on Kite, prices stop updating even when the market is open and there’s no warning. Tap below to pause ticks and see how a quiet delayed-price line could handle it.',
                style: TextStyle(
                  color: Palette.textMuted,
                  fontSize: 11.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onSimulateStall();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Palette.kiteBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  icon: const Icon(LucideIcons.wifiOff, size: 14),
                  label: const Text('Pause ticks for 4s (demo)'),
                ),
              ),
              const SizedBox(height: 14),
              for (final item in notes) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: const TextStyle(
                          color: Palette.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          color: Palette.textMuted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? Palette.kiteBlue.withValues(alpha: 0.14)
              : Palette.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selected
                ? Palette.kiteBlue.withValues(alpha: 0.7)
                : Palette.surfaceBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Palette.kiteBlue : Palette.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _AccountSummaryCard extends StatelessWidget {
  const _AccountSummaryCard({
    required this.snapshot,
    required this.hideAmounts,
    required this.onTapHoldings,
  });

  final MarketSnapshot snapshot;
  final bool hideAmounts;
  final VoidCallback onTapHoldings;

  @override
  Widget build(BuildContext context) {
    final pnlColor = snapshot.totalPnl >= 0 ? Palette.gain : Palette.loss;
    final dayColor = snapshot.dayPnl >= 0 ? Palette.gain : Palette.loss;

    return InkWell(
      onTap: onTapHoldings,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Palette.surfaceBorder),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MetricColumn(
                  label: 'Invested',
                  value: hideAmounts
                      ? '•••••'
                      : Formatters.compactInr(snapshot.totalInvested),
                ),
                _MetricColumn(
                  label: 'Current',
                  value: hideAmounts
                      ? '•••••'
                      : Formatters.compactInr(snapshot.totalCurrent),
                  alignEnd: true,
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: Palette.surfaceBorder),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'P&L',
                  style: TextStyle(color: Palette.textMuted, fontSize: 13),
                ),
                Text(
                  hideAmounts
                      ? '•••••'
                      : '${Formatters.compactInr(snapshot.totalPnl, showSign: true)} '
                          '(${Formatters.signedPercent(snapshot.totalPnlPercent)})',
                  style: TextStyle(
                    color: hideAmounts ? Palette.textMuted : pnlColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Day's P&L",
                  style: TextStyle(color: Palette.textMuted, fontSize: 12.5),
                ),
                Text(
                  hideAmounts
                      ? '••••'
                      : '${Formatters.inr(snapshot.dayPnl, showSign: true)} '
                          '(${Formatters.signedPercent(snapshot.dayPnlPercent)})',
                  style: TextStyle(
                    color: hideAmounts ? Palette.textMuted : dayColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Palette.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Palette.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Palette.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Palette.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoverRow extends StatelessWidget {
  const _MoverRow({
    required this.holding,
    required this.hideAmounts,
  });

  final Holding holding;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final color = holding.dayChangePercent >= 0 ? Palette.gain : Palette.loss;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hideAmounts ? '••••••' : holding.symbol,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hideAmounts ? '•• qty' : '${holding.qty} qty',
                  style: const TextStyle(
                    color: Palette.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Sparkline(
            values: holding.intradaySeries,
            color: color,
            baseline: holding.prevClose,
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  hideAmounts ? '•••••' : Formatters.number(holding.ltp),
                  style: const TextStyle(
                    color: Palette.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hideAmounts
                      ? '••••'
                      : Formatters.signedPercent(holding.dayChangePercent),
                  style: TextStyle(
                    color: hideAmounts ? Palette.textMuted : color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactLinkRow extends StatelessWidget {
  const _CompactLinkRow({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Palette.surfaceBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Palette.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Palette.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              actionLabel,
              style: const TextStyle(
                color: Palette.kiteBlue,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: Palette.kiteBlue,
            ),
          ],
        ),
      ),
    );
  }
}
