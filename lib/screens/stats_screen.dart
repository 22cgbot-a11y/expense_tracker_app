import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';

// ─── Improved Bar Chart Painter ────────────────────────────────────────────
class _BarChartPainter extends CustomPainter {
  final List<MapEntry<String, double>> data;
  final double maxValue;
  final Map<String, Color> colors;
  final double animValue;

  _BarChartPainter({
    required this.data,
    required this.maxValue,
    required this.colors,
    required this.animValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || maxValue == 0) return;

    final barCount = data.length;
    final labelH = 36.0;   // bottom label area
    final topPad = 30.0;   // top padding for value labels
    final chartH = size.height - labelH - topPad;
    final slotW = size.width / barCount;
    final barW = slotW * 0.55; // 55% of slot → wide but with clear gaps

    // ── Horizontal grid lines ──────────────────────────────────────
    final gridPaint = Paint()
      ..color = Colors.white.withAlpha(16)
      ..strokeWidth = 1;
    final gridLabelStyle = TextStyle(
      color: Colors.white.withAlpha(80),
      fontSize: 9,
    );
    for (int g = 1; g <= 4; g++) {
      final y = topPad + chartH * (1 - g / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);

      // Grid value label on left
      final gridVal = (maxValue * g / 4);
      final gridLabel = gridVal >= 1000
          ? '${(gridVal / 1000).toStringAsFixed(1)}k'
          : gridVal.toStringAsFixed(0);
      final gtp = TextPainter(
        text: TextSpan(text: gridLabel, style: gridLabelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      gtp.paint(canvas, Offset(0, y - 10));
    }

    // Baseline
    final basePaint = Paint()
      ..color = Colors.white.withAlpha(30)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, topPad + chartH),
      Offset(size.width, topPad + chartH),
      basePaint,
    );

    // ── Bars ───────────────────────────────────────────────────────
    for (int i = 0; i < barCount; i++) {
      final entry = data[i];
      final color = colors[entry.key] ?? const Color(0xFF6C63FF);
      final barH = (entry.value / maxValue) * chartH * animValue;
      final slotCenter = slotW * i + slotW / 2;
      final left = slotCenter - barW / 2;
      final top = topPad + chartH - barH;

      if (barH < 1) continue; // skip zero-height bars

      // Glow / shadow
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left - 2, top + 4, barW + 4, barH),
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
        ),
        Paint()
          ..color = color.withAlpha(60)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      // Gradient bar (rounded top only)
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, barW, barH),
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
        ),
        Paint()
          ..shader = LinearGradient(
            colors: [color, color.withAlpha(160)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTWH(left, top, barW, barH)),
      );

      // ── Amount pill above bar ──────────────────────────────────
      if (animValue > 0.6) {
        final amt = entry.value >= 1000
            ? '${(entry.value / 1000).toStringAsFixed(1)}k'
            : entry.value.toStringAsFixed(0);
        final amtTp = TextPainter(
          text: TextSpan(
            text: amt,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final pillPad = 5.0;
        final pillW = amtTp.width + pillPad * 2;
        final pillH = amtTp.height + pillPad;
        final pillLeft = slotCenter - pillW / 2;
        final pillTop = top - pillH - 4;

        // Pill background
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
            const Radius.circular(6),
          ),
          Paint()..color = color.withAlpha(35),
        );
        // Pill text
        amtTp.paint(
          canvas,
          Offset(pillLeft + pillPad, pillTop + pillPad / 2),
        );
      }

      // ── Category name below bar ────────────────────────────────
      final label = entry.key; // full name (Food, Travel, etc.)
      final labelTp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color, // match bar color for clarity
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slotW);
      labelTp.paint(
        canvas,
        Offset(slotCenter - labelTp.width / 2, topPad + chartH + 10),
      );
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.animValue != animValue || old.data != data;
}

// ─── Animated wrapper ──────────────────────────────────────────────────────
class _AnimatedBarChart extends StatefulWidget {
  final List<MapEntry<String, double>> data;
  final double maxValue;
  final Map<String, Color> colors;

  const _AnimatedBarChart({
    required this.data,
    required this.maxValue,
    required this.colors,
  });

  @override
  State<_AnimatedBarChart> createState() => _AnimatedBarChartState();
}

class _AnimatedBarChartState extends State<_AnimatedBarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => CustomPaint(
        painter: _BarChartPainter(
          data: widget.data,
          maxValue: widget.maxValue,
          colors: widget.colors,
          animValue: _anim.value,
        ),
        size: Size.infinite,
      ),
    );
  }
}

// ─── Stats Screen ──────────────────────────────────────────────────────────
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const _catColors = {
    'Food': Color(0xFFFF6B6B),
    'Travel': Color(0xFF4ECDC4),
    'Bills': Color(0xFF45B7D1),
    'Shopping': Color(0xFFFFBE0B),
    'Other': Color(0xFF6C63FF),
  };

  static const _catIcons = {
    'Food': Icons.restaurant_rounded,
    'Travel': Icons.directions_car_rounded,
    'Bills': Icons.receipt_long_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Other': Icons.category_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final expenses = Provider.of<ExpenseProvider>(context).expenses;
    final settings = Provider.of<SettingsProvider>(context);
    final total = expenses.fold(0.0, (s, e) => s + e.amount);
    final avg = expenses.isEmpty ? 0.0 : total / expenses.length;

    final Map<String, double> byCat = {};
    for (var e in expenses) {
      byCat[e.category] = (byCat[e.category] ?? 0) + e.amount;
    }

    final sortedEntries = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxCatValue =
        sortedEntries.isEmpty ? 1.0 : sortedEntries.first.value;
    final topCat = sortedEntries.isEmpty ? 'N/A' : sortedEntries.first.key;

    return Scaffold(
      backgroundColor: settings.darkMode
          ? const Color(0xFF1A1A2E)
          : const Color(0xFF4C48A5),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withAlpha(26)),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
        ),
        title: const Text(
          'Statistics',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: SettingsProvider.backgroundGradient(settings.darkMode),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: expenses.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bar_chart_rounded,
                          size: 72, color: Colors.white24),
                      SizedBox(height: 16),
                      Text('No data yet',
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Text('Add some expenses to see stats',
                          style: TextStyle(
                              color: Colors.white38, fontSize: 13)),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    // ── Summary cards 2×2 ──────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            'Total Spent',
                            settings.formatAmount(total),
                            const Color(0xFF6C63FF),
                            Icons.account_balance_wallet_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            'Transactions',
                            '${expenses.length}',
                            const Color(0xFF3ECFCF),
                            Icons.receipt_long_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            'Average',
                            settings.formatAmount(avg),
                            const Color(0xFFFFBE0B),
                            Icons.analytics_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            'Top Category',
                            topCat,
                            _catColors[topCat] ?? const Color(0xFF6C63FF),
                            _catIcons[topCat] ?? Icons.category_rounded,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    // ── Bar Chart ───────────────────────────────────────
                    const Text(
                      'Spending by Category',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withAlpha(26)),
                      ),
                      child: SizedBox(
                        height: 220,
                        child: _AnimatedBarChart(
                          data: sortedEntries,
                          maxValue: maxCatValue,
                          colors: _catColors,
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // ── Category breakdown list ─────────────────────────
                    const Text(
                      'Category Breakdown',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    for (final entry in sortedEntries)
                      _categoryBar(
                        entry.key,
                        entry.value,
                        total == 0 ? 0.0 : entry.value / total,
                        _catColors[entry.key] ?? const Color(0xFF6C63FF),
                        _catIcons[entry.key] ?? Icons.category_rounded,
                        settings,
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _statCard(
      String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(38),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(title,
              style:
                  const TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 17,
                  fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _categoryBar(String label, double amount, double pct, Color color,
      IconData icon, SettingsProvider settings) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(38),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ),
              Text(settings.formatAmount(amount),
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: Colors.white.withAlpha(20),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(pct * 100).toStringAsFixed(1)}%',
                style:
                    const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
