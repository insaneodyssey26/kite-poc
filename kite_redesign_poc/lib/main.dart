import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'models/market_models.dart';
import 'screens/home_screen.dart';
import 'screens/portfolio_screen.dart';
import 'services/mock_ticker_service.dart';
import 'widgets/stale_feed_banner.dart';
import 'widgets/top_index_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Palette.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const KitePocApp());
}

class KitePocApp extends StatelessWidget {
  const KitePocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kite POC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        fontFamily: GoogleFonts.inter().fontFamily,
        scaffoldBackgroundColor: Palette.background,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.white.withValues(alpha: 0.04),
        colorScheme: const ColorScheme.dark(
          primary: Palette.kiteBlue,
          surface: Palette.surface,
        ),
        dividerColor: Palette.surfaceBorder,
      ),
      home: const _RootShell(),
    );
  }
}

class _RootShell extends StatefulWidget {
  const _RootShell();

  @override
  State<_RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<_RootShell> {
  final _ticker = MockTickerService();

  /// Maintains a real tab back stack so pressing Back from IPO & Bids or
  /// Portfolio returns to the previous tab instead of closing the app.
  final List<int> _tabHistory = [0];
  bool _hideAmounts = false;

  int get _tabIndex => _tabHistory.last;

  void _togglePrivacy() => setState(() => _hideAmounts = !_hideAmounts);

  void _selectTab(int index) {
    if (index == _tabIndex) return;
    setState(() {
      _tabHistory.remove(index);
      _tabHistory.add(index);
    });
  }

  void _handlePop() {
    if (_tabHistory.length > 1) {
      setState(() => _tabHistory.removeLast());
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: _tabHistory.length <= 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handlePop();
      },
      child: StreamBuilder<MarketSnapshot>(
        stream: _ticker.stream,
        initialData: _ticker.current,
        builder: (context, asyncSnapshot) {
          final snapshot = asyncSnapshot.data ?? _ticker.current;

          final pages = [
            HomeScreen(
              snapshot: snapshot,
              hideAmounts: _hideAmounts,
              onTogglePrivacy: _togglePrivacy,
              onOpenPortfolio: () => _selectTab(1),
              onOpenBids: () => _selectTab(2),
              onSimulateStall: _ticker.simulateStall,
            ),
            PortfolioScreen(
              snapshot: snapshot,
              hideAmounts: _hideAmounts,
              onTogglePrivacy: _togglePrivacy,
            ),
            const _BidsStubScreen(),
          ];

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  TopIndexBar(indices: snapshot.indices),
                  StaleFeedBanner(status: snapshot.status),
                  Expanded(
                    child: IndexedStack(
                      index: _tabIndex,
                      children: pages,
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: _KiteBottomBar(
              currentIndex: _tabIndex,
              onTap: _selectTab,
            ),
          );
        },
      ),
    );
  }
}

class _KiteBottomBar extends StatelessWidget {
  const _KiteBottomBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (LucideIcons.home, 'Home'),
      (LucideIcons.briefcase, 'Portfolio'),
      (LucideIcons.gavel, 'IPO & Bids'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Palette.background,
        border: Border(
          top: BorderSide(color: Palette.surfaceBorder, width: 0.7),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].$1,
                          size: 20,
                          color: currentIndex == i
                              ? Palette.kiteBlue
                              : Palette.textPrimary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: currentIndex == i
                                ? FontWeight.w500
                                : FontWeight.w400,
                            color: currentIndex == i
                                ? Palette.kiteBlue
                                : Palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BidsStubScreen extends StatelessWidget {
  const _BidsStubScreen();

  @override
  Widget build(BuildContext context) {
    const ipos = [
      ('Eco Fuel Systems (India)', 'ECOFUEL', '₹102 – ₹108', '21st – 23rd Dec', true),
      ('Neptune Holidays', 'NEP', '₹68 – ₹72', '21st – 23rd Dec', true),
      ('Krishna Buildspace', 'KBUILD', '₹129 – ₹136', '22nd – 24th Dec', false),
      ('Maharaja Polyfab', 'MAHARAJA', '₹84', '22nd – 24th Dec', true),
      ('Sagar Defence Engineering', 'SDE', '₹93 – ₹98', '22nd – 24th Dec', false),
      ('Supreet Chemicals', 'SUPREET', '₹134 – ₹142', '22nd – 24th Dec', false),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Text(
            'Ongoing IPOs (6)',
            style: TextStyle(
              color: Palette.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Divider(height: 1, color: Palette.surfaceBorder),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: ipos.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: Palette.surfaceBorder),
            itemBuilder: (context, index) {
              final item = ipos[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Palette.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text(
                                item.$2,
                                style: const TextStyle(
                                  color: Palette.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (item.$5) ...[
                                const SizedBox(width: 6),
                                const Text(
                                  'SME',
                                  style: TextStyle(
                                    color: Palette.kiteBlue,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.$3}  ·  ${item.$4}',
                            style: const TextStyle(
                              color: Palette.textMuted,
                              fontSize: 12,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 32,
                      child: FilledButton(
                        onPressed: () {},
                        style: FilledButton.styleFrom(
                          backgroundColor: Palette.kiteBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text(
                          'Apply',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
