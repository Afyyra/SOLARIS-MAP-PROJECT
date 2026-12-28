import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/exam_slip_data.dart';
import '../../models/user_profile.dart';
import '../../theme/app_palette.dart';
import '../../viewmodels/exam_slip_viewmodel.dart';
import '../exam_slip_detail_screen.dart';
import 'exam_slip_list.dart';

/// Master (sessions) | details (slip).
class ExamSlipLandscape extends StatelessWidget {
  const ExamSlipLandscape({super.key, required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExamSlipViewModel>();
    final selected = vm.selected ?? sampleSlipSessions.first;

    return Row(
      children: [
        Expanded(
          child: ExamSlipList(selected: selected, onSelect: vm.select),
        ),
        VerticalDivider(width: 1, color: AppPalette.divider),
        Expanded(
          child: ExamSlipDetailScreen(
            key: ValueKey(selected.label),
            profile: profile,
            session: selected,
            embedded: true,
          ),
        ),
      ],
    );
  }
}
