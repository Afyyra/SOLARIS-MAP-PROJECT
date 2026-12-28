import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../theme/app_palette.dart';
import '../../viewmodels/break_monitoring_viewmodel.dart';
import '../../viewmodels/exam_chat_viewmodel.dart';
import '../break_detail_view.dart';
import 'exam_chat_app_bar.dart';
import 'exam_chat_pane.dart';

/// Master (chat) | details (overtime student).
class ExamChatLandscape extends StatelessWidget {
  const ExamChatLandscape({
    super.key,
    required this.courseCode,
    required this.courseName,
  });
  final String courseCode;
  final String courseName;

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ExamChatViewModel>();
    final breaks = context.watch<BreakMonitoringViewModel>();
    final overtime = [
      ...breaks.activeFemale,
      ...breaks.activeMale,
    ].where(breaks.isOvertime).toList();
    final selected = overtime.any((b) => b.id == chat.selectedBreakId)
        ? chat.selectedBreakId
        : (overtime.isEmpty ? null : overtime.first.id);

    return Scaffold(
      backgroundColor: AppPalette.surface,
      appBar: examChatAppBar(courseCode, courseName),
      body: SafeArea(
        child: Row(
          children: [
            const Expanded(child: ExamChatPane()),
            VerticalDivider(width: 1, color: AppPalette.divider),
            Expanded(
              child: selected == null
                  ? const Center(child: Text('No student is overtime.'))
                  : Column(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              for (final b in overtime)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(b.studentName),
                                    selected: b.id == selected,
                                    onSelected: (_) => chat.selectBreak(b.id),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: BreakDetailView(
                            key: ValueKey(selected),
                            breakId: selected,
                            overtimeLimit: breaks.overtimeLimit,
                            embedded: true,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
