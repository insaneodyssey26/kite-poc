import 'package:flutter/material.dart';

import '../models/market_models.dart';
import '../widgets/sparkline.dart';

class _ScreenerRow {
  const _ScreenerRow({
    required this.symbol,
    required this.exchange,
    required this.ltp,
    required this.changePercent,
    required this.series,
  });

  final String symbol;
  final String exchange;
  final double ltp;
  final double changePercent;
  final List<double> series;
}

/// Dedicated Screeners view moved out of Home so Home stays focused on the
/// user's own portfolio. Every sparkline uses the same 1D timeframe as the %.
class ScreenersScreen extends StatefulWidget {
  const ScreenersScreen({super.key});

  @override
  State<ScreenersScreen> createState() => _ScreenersScreenState();
}

class _ScreenersScreenState extends State<ScreenersScreen> {
  static const _tabs = [
    'Top gainers',
    'Top losers',
    'High volatility',
    '52W highs',
  ];

  static const Map<int, List<_ScreenerRow>> _data = {
    0: [
      _ScreenerRow(
        symbol: 'IREDA',
        exchange: 'NSE',
        ltp: 119.89,
        changePercent: 9.20,
        series: [109.8, 111.0, 112.4, 114.2, 116.8, 118.4, 119.89],
      ),
      _ScreenerRow(
        symbol: 'CGCL',
        exchange: 'NSE',
        ltp: 213.84,
        changePercent: 7.43,
        series: [199.0, 201.4, 203.1, 206.5, 208.9, 211.2, 213.84],
      ),
      _ScreenerRow(
        symbol: 'COHANCE',
        exchange: 'NSE',
        ltp: 607.80,
        changePercent: 5.62,
        series: [575.4, 579.2, 584.0, 591.5, 596.0, 602.1, 607.80],
      ),
      _ScreenerRow(
        symbol: 'ESCORTS',
        exchange: 'NSE',
        ltp: 2470.10,
        changePercent: 5.15,
        series: [2349.1, 2368.0, 2390.5, 2412.0, 2435.5, 2454.0, 2470.10],
      ),
      _ScreenerRow(
        symbol: 'SJVN',
        exchange: 'NSE',
        ltp: 66.95,
        changePercent: 4.90,
        series: [63.8, 64.1, 64.7, 65.3, 65.8, 66.4, 66.95],
      ),
    ],
    1: [
      _ScreenerRow(
        symbol: 'IDEA',
        exchange: 'NSE',
        ltp: 11.42,
        changePercent: -4.83,
        series: [12.0, 11.9, 11.82, 11.71, 11.6, 11.51, 11.42],
      ),
      _ScreenerRow(
        symbol: 'SUZLON',
        exchange: 'NSE',
        ltp: 58.15,
        changePercent: -3.21,
        series: [60.1, 59.8, 59.4, 59.0, 58.7, 58.4, 58.15],
      ),
      _ScreenerRow(
        symbol: 'PAYTM',
        exchange: 'NSE',
        ltp: 812.40,
        changePercent: -2.64,
        series: [834.4, 830.0, 826.5, 822.1, 818.0, 815.2, 812.40],
      ),
    ],
    2: [
      _ScreenerRow(
        symbol: 'MOREPENLAB-BE',
        exchange: 'NSE',
        ltp: 75.45,
        changePercent: 4.28,
        series: [72.4, 70.8, 74.2, 71.9, 75.0, 73.6, 75.45],
      ),
      _ScreenerRow(
        symbol: 'BSE',
        exchange: 'NSE',
        ltp: 2890.00,
        changePercent: -2.12,
        series: [2952.0, 2988.0, 2910.0, 2965.0, 2875.0, 2920.0, 2890.0],
      ),
    ],
    3: [
      _ScreenerRow(
        symbol: 'BEL',
        exchange: 'NSE',
        ltp: 421.15,
        changePercent: 1.84,
        series: [413.5, 415.0, 416.2, 418.4, 419.1, 420.5, 421.15],
      ),
      _ScreenerRow(
        symbol: 'CUPID',
        exchange: 'NSE',
        ltp: 405.10,
        changePercent: 0.53,
        series: [403.0, 402.1, 403.2, 404.0, 403.8, 404.6, 405.10],
      ),
    ],
  };

  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final rows = _data[_selectedTab] ?? const [];

    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        backgroundColor: Palette.background,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: const Text(
          'Screeners',
          style: TextStyle(
            color: Palette.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 18),
              itemBuilder: (context, index) {
                final active = index == _selectedTab;
                return InkWell(
                  onTap: () => setState(() => _selectedTab = index),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: active ? Palette.kiteBlue : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      _tabs[index],
                      style: TextStyle(
                        color: active ? Palette.kiteBlue : Palette.textMuted,
                        fontSize: 13.5,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const Divider(height: 1, color: Palette.surfaceBorder),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: rows.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: Palette.surfaceBorder),
                itemBuilder: (context, index) {
                  final row = rows[index];
                  final color =
                      row.changePercent >= 0 ? Palette.gain : Palette.loss;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.symbol,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Palette.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                row.exchange,
                                style: const TextStyle(
                                  color: Palette.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Sparkline(
                          values: row.series,
                          color: color,
                          width: 64,
                          height: 24,
                          baseline: row.series.first,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.number(row.ltp),
                                style: const TextStyle(
                                  color: Palette.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Formatters.signedPercent(row.changePercent),
                                style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
