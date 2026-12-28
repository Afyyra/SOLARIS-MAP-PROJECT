import 'dart:math';

import 'package:material_ui/material_ui.dart';
import '../../viewmodels/invigilator_dashboard_viewmodel.dart';
import 'dashboard_colors.dart';

class StatsRow extends StatelessWidget {
  final InvigilatorDashboardViewModel vm;
  final void Function(String title) onTap;
  const StatsRow({super.key, required this.vm, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _DarkCard(
              title: 'Active Out',
              onTap: () => onTap('Active Out'),
              child: Column(
                children: [
                  _QuotaBar(
                    label: 'Female',
                    out: vm.femaleOut,
                    quota: vm.quota,
                    color: kFemale,
                  ),
                  const SizedBox(height: 8),
                  _QuotaBar(
                    label: 'Male',
                    out: vm.maleOut,
                    quota: vm.quota,
                    color: kMale,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _DarkCard(
              title: 'Total Breaks',
              onTap: () => onTap('Total Breaks'),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CustomPaint(
                      painter: _DonutPainter(
                        male: vm.totalMaleBreaks,
                        female: vm.totalFemaleBreaks,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Legend(color: kMale, text: 'Male'),
                        SizedBox(height: 4),
                        _Legend(color: kFemale, text: 'Female'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkCard extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback onTap;
  const _DarkCard({
    required this.title,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kDarkGrey,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _QuotaBar extends StatelessWidget {
  final String label;
  final int out;
  final int quota;
  final Color color;
  const _QuotaBar({
    required this.label,
    required this.out,
    required this.quota,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: out / quota,
              minHeight: 12,
              color: color,
              backgroundColor: Colors.white24,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$out/$quota',
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final int male;
  final int female;
  _DonutPainter({required this.male, required this.female});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.24;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final total = male + female;

    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = Colors.white24;

    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * pi, false, base);
      return;
    }

    final maleSweep = 2 * pi * male / total;
    final femaleSweep = 2 * pi * female / total;

    canvas.drawArc(rect, -pi / 2, maleSweep, false, base..color = kMale);
    canvas.drawArc(
      rect,
      -pi / 2 + maleSweep,
      femaleSweep,
      false,
      base..color = kFemale,
    );
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.male != male || old.female != female;
}
