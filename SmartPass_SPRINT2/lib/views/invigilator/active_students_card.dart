import 'package:material_ui/material_ui.dart';
import '../../models/invigilator_model.dart';
import '../../widgets/gesture_wrappers.dart';
import 'dashboard_colors.dart';

class ActiveStudentsCard extends StatelessWidget {
  final List<ActiveStudent> students;
  final void Function(ActiveStudent) onTap;
  const ActiveStudentsCard({
    super.key,
    required this.students,
    required this.onTap,
    required this.onSendAlert,
  });
  final Future<void> Function(String message) onSendAlert;

  Widget _section(String title, List<ActiveStudent> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Text(
              'No one out',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          )
        else
          ...list.map(
            (s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _StudentTile(
                student: s,
                onTap: () => onTap(s),
                onSendAlert: onSendAlert,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final female = students.where((s) => s.isFemale).toList();
    final male = students.where((s) => !s.isFemale).toList();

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
          _section('Female', female),
          const SizedBox(height: 6),
          _section('Male', male),
        ],
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final ActiveStudent student;
  final VoidCallback onTap;
  final Future<void> Function(String message) onSendAlert;
  const _StudentTile({
    required this.student,
    required this.onTap,
    required this.onSendAlert,
  });

  @override
  Widget build(BuildContext context) {
    return LongPressAlert(
      title: student.name,
      onSendAlert: (msg) async {
        await onSendAlert(msg);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alert sent to chat.')),
        );
      },
      child: ExpandableStudentCard(
        header: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.account_circle_outlined, size: 34),
                      if (student.overTime)
                        Positioned(
                          left: -2,
                          top: -2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: kMaroon,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(student.matric, style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: kMaroon,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.white, size: 22),
                      const SizedBox(width: 6),
                      Text(
                        student.timer,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        details: [
          GestureDetailRow(icon: Icons.person, label: 'Name', value: student.name),
          GestureDetailRow(icon: Icons.badge, label: 'Matric', value: student.matric),
          GestureDetailRow(icon: Icons.timer, label: 'Elapsed', value: student.timer),
          GestureDetailRow(
            icon: Icons.warning_amber,
            label: 'Overtime',
            value: student.overTime ? 'Yes' : 'No',
          ),
          GestureDetailRow(
            icon: Icons.wc,
            label: 'Gender',
            value: student.isFemale ? 'Female' : 'Male',
          ),
        ],
      ),
    );
  }
}
