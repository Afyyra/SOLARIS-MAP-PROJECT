import 'package:material_ui/material_ui.dart';
import '../../models/invigilator_model.dart';
import '../../viewmodels/invigilator_dashboard_viewmodel.dart';
import '../../widgets/gesture_student_card.dart';
import 'dashboard_colors.dart';

/// Dark card listing students who are out. Connects the gestures on each
/// [GestureStudentCard] to the ViewModel.
class ActiveStudentsCard extends StatelessWidget {
  final InvigilatorDashboardViewModel vm;
  final void Function(ActiveStudent) onTap;
  const ActiveStudentsCard({super.key, required this.vm, required this.onTap});

  /// Runs a gesture action and shows the result at the bottom of the screen.
  Future<void> _run(
    BuildContext context,
    Future<void> Function() action, [
    String? done,
  ]) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (done != null) {
        messenger.showSnackBar(SnackBar(content: Text(done)));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  /// "Female" / "Male" heading followed by that group's gesture cards.
  List<Widget> _section(BuildContext context, String title, bool female) {
    final students = vm.activeStudents.where((s) => s.isFemale == female);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      if (students.isEmpty)
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 6),
          child: Text(
            'No one out',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ),
      for (final s in students)
        Padding(
          key: ValueKey(s.breakId),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: GestureStudentCard(
            student: s,
            onOpen: () => onTap(s),
            // [GESTURE-1]
            onEndSession: () =>
                _run(context, () => vm.endStudentSession(s.breakId)),
            // [GESTURE-2]
            onAlert: () => _run(
              context,
              () => vm.sendStudentAlert(s),
              'Alert sent to chat.',
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kDarkGrey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._section(context, 'Female', true),
          ..._section(context, 'Male', false),
          // ===== [GESTURE-1] "SESSION ENDED" MESSAGE =====
          if (vm.canUndo)
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text(
                'Session ended',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              trailing: TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => _run(context, vm.undoEndSession),
                child: const Text('UNDO'),
              ),
            ),
        ],
      ),
    );
  }
}
