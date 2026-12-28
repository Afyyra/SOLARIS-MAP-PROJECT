import 'package:material_ui/material_ui.dart';

import '../../models/exam_slip_data.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';

/// The session list, used by portrait and landscape.
class ExamSlipList extends StatelessWidget {
  const ExamSlipList({super.key, required this.onSelect, this.selected});

  final void Function(SlipSession) onSelect;
  final SlipSession? selected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      children: [
        Text(
          'Session',
          style: AppFonts.serif(size: 18, color: AppColors.charcoal),
        ),
        const SizedBox(height: 6),
        Divider(color: AppPalette.divider, height: 1),
        const SizedBox(height: 16),
        for (final s in sampleSlipSessions)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: s == selected
                  ? AppColors.charcoal
                  : AppColors.maroon,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onSelect(s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.label,
                          style: AppFonts.serif(
                            size: 20,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
