import 'package:flutter/material.dart';

class IndexQuote {
  const IndexQuote({
    required this.name,
    required this.price,
    required this.change,
    required this.changePercent,
  });

  final String name;
  final double price;
  final double change;
  final double changePercent;

  IndexQuote copyWith({double? price, double? change, double? changePercent}) {
    return IndexQuote(
      name: name,
      price: price ?? this.price,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
    );
  }
}

class Holding {
  const Holding({
    required this.symbol,
    required this.qty,
    required this.avgPrice,
    required this.ltp,
    required this.prevClose,
    required this.intradaySeries,
  });

  final String symbol;
  final int qty;
  final double avgPrice;
  final double ltp;
  final double prevClose;
  final List<double> intradaySeries;

  double get invested => qty * avgPrice;
  double get current => qty * ltp;
  double get pnl => current - invested;
  double get pnlPercent => invested == 0 ? 0 : (pnl / invested) * 100;
  double get dayChange => (ltp - prevClose) * qty;
  double get dayChangePercent =>
      prevClose == 0 ? 0 : ((ltp - prevClose) / prevClose) * 100;

  Holding copyWith({double? ltp, List<double>? intradaySeries}) {
    return Holding(
      symbol: symbol,
      qty: qty,
      avgPrice: avgPrice,
      ltp: ltp ?? this.ltp,
      prevClose: prevClose,
      intradaySeries: intradaySeries ?? this.intradaySeries,
    );
  }
}

enum FeedStatus { live, delayed, reconnecting }

class Formatters {
  const Formatters._();

  /// Proper rounding to 2 decimals with thousands separators (e.g. 19,708.45).
  static String number(double value, {int decimals = 2}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buf.write(intPart[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(',');
      }
    }
    if (parts.length > 1) {
      buf.write('.');
      buf.write(parts[1]);
    }
    return value < 0 ? '-$buf' : buf.toString();
  }

  /// Rounds properly instead of truncating: 19,708.45 -> ₹19.71k.
  static String compactInr(double value, {bool showSign = false}) {
    final abs = value.abs();
    final sign = value < 0
        ? '-'
        : (showSign && value > 0 ? '+' : '');
    if (abs >= 100000) {
      return '$sign₹${(abs / 100000).toStringAsFixed(2)}L';
    }
    if (abs >= 1000) {
      return '$sign₹${(abs / 1000).toStringAsFixed(2)}k';
    }
    return '$sign₹${abs.toStringAsFixed(2)}';
  }

  static String inr(double value, {bool showSign = false}) {
    final sign = value < 0
        ? '-'
        : (showSign && value > 0 ? '+' : '');
    return '$sign₹${number(value.abs())}';
  }

  /// Always keeps consistent sign & no stray space before '%'.
  static String signedPercent(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }
}

class Palette {
  const Palette._();

  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF101214);
  static const Color surfaceBorder = Color(0xFF1E2125);
  static const Color textPrimary = Color(0xFFE8EAED);
  static const Color textMuted = Color(0xFF8A9099);
  static const Color kiteBlue = Color(0xFF4184F3);
  static const Color gain = Color(0xFF4CAF50);
  static const Color loss = Color(0xFFDF514C);
  static const Color warningMuted = Color(0xFFB5A47A);
}
