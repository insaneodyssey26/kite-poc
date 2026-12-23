import 'package:flutter/material.dart';

import '../models/market_models.dart';

/// Overflow-safe top bar: uses Expanded + FittedBox so wide values like
/// "62,374.95 -364.05 (-0.58%)" never clip behind the profile avatar.
class TopIndexBar extends StatelessWidget {
  const TopIndexBar({
    super.key,
    required this.indices,
  });

  final List<IndexQuote> indices;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(
        color: Palette.background,
        border: Border(
          bottom: BorderSide(color: Palette.surfaceBorder, width: 0.6),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < indices.length; i++) ...[
            Expanded(child: _IndexCell(quote: indices[i])),
            if (i < indices.length - 1) const SizedBox(width: 12),
          ],
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 17,
            backgroundColor: Palette.surface,
            child: const Text(
              'M',
              style: TextStyle(
                color: Palette.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndexCell extends StatelessWidget {
  const _IndexCell({required this.quote});

  final IndexQuote quote;

  @override
  Widget build(BuildContext context) {
    final color = quote.change >= 0 ? Palette.gain : Palette.loss;
    final sign = quote.change > 0 ? '+' : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          quote.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Palette.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '${Formatters.number(quote.price)}  '
            '$sign${Formatters.number(quote.change)} '
            '(${Formatters.signedPercent(quote.changePercent)})',
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
