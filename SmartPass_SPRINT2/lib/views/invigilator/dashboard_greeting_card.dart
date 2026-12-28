import 'package:material_ui/material_ui.dart';
import '../../viewmodels/invigilator_dashboard_viewmodel.dart';
import 'dashboard_colors.dart';

class DashboardGreetingCard extends StatelessWidget {
  final InvigilatorDashboardViewModel vm;
  final VoidCallback onTap;
  const DashboardGreetingCard({super.key, required this.vm, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kMaroon,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: kMaroon, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good Morning, ${vm.userName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vm.examInfo,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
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
