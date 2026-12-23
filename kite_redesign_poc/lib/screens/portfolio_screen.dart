import 'package:flutter/material.dart';

import '../models/market_models.dart';
import '../services/mock_ticker_service.dart';
import '../widgets/sparkline.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key, required this.snapshot});

  final MarketSnapshot snapshot;

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _showSparklines = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.snapshot;
    final pnlColor = s.totalPnl >= 0 ? Palette.gain : Palette.loss;
    final dayColor = s.dayPnl >= 0 ? Palette.gain : Palette.loss;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Palette.surfaceBorder),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ValuePair(
                    label: 'Invested',
                    value: Formatters.number(s.totalInvested),
                  ),
                  _ValuePair(
                    label: 'Current',
                    value: Formatters.number(s.totalCurrent),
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
                    'Total P&L',
                    style: TextStyle(color: Palette.textMuted, fontSize: 13),
                  ),
                  Text(
                    '${Formatters.number(s.totalPnl)} '
                    '(${Formatters.signedPercent(s.totalPnlPercent)})',
                    style: TextStyle(
                      color: pnlColor,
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
                    '${Formatters.inr(s.dayPnl, showSign: true)} '
                    '(${Formatters.signedPercent(s.dayPnlPercent)})',
                    style: TextStyle(
                      color: dayColor,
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
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Holdings (${s.holdings.length})',
              style: const TextStyle(
                color: Palette.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            FilterChip(
              label: const Text('1D sparklines'),
              selected: _showSparklines,
              onSelected: (value) => setState(() => _showSparklines = value),
              labelStyle: TextStyle(
                color: _showSparklines ? Palette.kiteBlue : Palette.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
              backgroundColor: Palette.surface,
              selectedColor: Palette.kiteBlue.withValues(alpha: 0.14),
              side: BorderSide(
                color: _showSparklines
                    ? Palette.kiteBlue.withValues(alpha: 0.6)
                    : Palette.surfaceBorder,
              ),
              checkmarkColor: Palette.kiteBlue,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Palette.surfaceBorder),
          ),
          child: Column(
            children: [
              for (var i = 0; i < s.holdings.length; i++) ...[
                _HoldingRow(
                  holding: s.holdings[i],
                  showSparkline: _showSparklines,
                ),
                if (i < s.holdings.length - 1)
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
      ],
    );
  }
}

class _ValuePair extends StatelessWidget {
  const _ValuePair({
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
            fontSize: 17,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({
    required this.holding,
    required this.showSparkline,
  });

  final Holding holding;
  final bool showSparkline;

  @override
  Widget build(BuildContext context) {
    final pnlColor = holding.pnl >= 0 ? Palette.gain : Palette.loss;
    final dayColor = holding.dayChangePercent >= 0 ? Palette.gain : Palette.loss;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Qty. ${holding.qty}  ·  Avg. ${Formatters.number(holding.avgPrice)}',
                  style: const TextStyle(
                    color: Palette.textMuted,
                    fontSize: 11,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  holding.symbol,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Invested ${Formatters.number(holding.invested)}',
                  style: const TextStyle(
                    color: Palette.textMuted,
                    fontSize: 11.5,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (showSparkline) ...[
            Sparkline(
              values: holding.intradaySeries,
              color: dayColor,
              width: 52,
              height: 22,
              baseline: holding.prevClose,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.signedPercent(holding.pnlPercent),
                  style: TextStyle(
                    color: pnlColor,
                    fontSize: 11.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  Formatters.number(holding.pnl),
                  style: TextStyle(
                    color: pnlColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'LTP ${Formatters.number(holding.ltp)} '
                  '(${Formatters.signedPercent(holding.dayChangePercent)})',
                  style: TextStyle(
                    color: dayColor,
                    fontSize: 11,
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
