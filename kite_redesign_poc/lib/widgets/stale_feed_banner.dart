import 'package:flutter/material.dart';

import '../models/market_models.dart';

/// Silence when healthy: renders nothing when ticks are live.
/// Only surfaces a quiet single-line caption when delayed or reconnecting.
class StaleFeedBanner extends StatelessWidget {
  const StaleFeedBanner({super.key, required this.status});

  final FeedStatus status;

  @override
  Widget build(BuildContext context) {
    final isHealthy = status == FeedStatus.live;
    final label = status == FeedStatus.reconnecting
        ? 'Prices delayed · Reconnecting…'
        : 'Prices delayed · Retrying';

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: isHealthy
          ? const SizedBox.shrink()
          : Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: const Color(0xFF1A1813),
              child: Text(
                label,
                style: const TextStyle(
                  color: Palette.warningMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
    );
  }
}
