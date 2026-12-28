import 'package:material_ui/material_ui.dart';
import '../../models/invigilator_model.dart';
import '../../viewmodels/invigilator_dashboard_viewmodel.dart';
import 'dashboard_colors.dart';

class WaitingCard extends StatelessWidget {
  final InvigilatorDashboardViewModel vm;
  final void Function(WaitingStudent) onTap;
  const WaitingCard({super.key, required this.vm, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final list = vm.waitingStudents;
    // Maroon is hard to read on a dark background, so use pink there.
    final accent = Theme.of(context).brightness == Brightness.dark
        ? kFemale
        : kMaroon;
    var femaleCount = 0;
    var maleCount = 0;

    final rows = list.map((s) {
      final position = s.isFemale ? ++femaleCount : ++maleCount;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: _WaitingTile(
          student: s,
          position: position,
          onTap: () => onTap(s),
        ),
      );
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kMaroon, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
            child: Row(
              children: [
                Text(
                  'Waiting (${list.length})',
                  style: TextStyle(
                    color: accent,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (vm.quotaNote.isNotEmpty)
                  Text(
                    vm.quotaNote,
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: Text(
                'No one waiting',
                style: TextStyle(fontSize: 12),
              ),
            )
          else
            ...rows,
        ],
      ),
    );
  }
}

class _WaitingTile extends StatelessWidget {
  final WaitingStudent student;
  final int position;
  final VoidCallback onTap;
  const _WaitingTile({
    required this.student,
    required this.position,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gender = student.isFemale ? 'Female' : 'Male';
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: student.isFemale ? kFemale : kMale,
                child: Text(
                  '$position',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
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
                    Text(
                      '${student.matric} · $gender queue',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: kMaroon,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Seat',
                      style: TextStyle(color: Colors.white70, fontSize: 9),
                    ),
                    Text(
                      student.seat,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
