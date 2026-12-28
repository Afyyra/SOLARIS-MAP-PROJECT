import 'package:material_ui/material_ui.dart';
import '../../models/invigilator_model.dart';
import 'dashboard_colors.dart';

class ActionGrid extends StatelessWidget {
  final List<DashboardAction> actions;
  final void Function(DashboardAction) onTap;
  const ActionGrid({super.key, required this.actions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.15,
      children: actions
          .map((a) => _ActionTile(action: a, onTap: () => onTap(a)))
          .toList(),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final DashboardAction action;
  final VoidCallback onTap;
  const _ActionTile({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Material(
            color: kMaroon,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(action.icon, color: Colors.white, size: 56),
                  const SizedBox(height: 6),
                  Text(
                    action.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (action.badge > 0)
          Positioned(
            right: -4,
            top: -6,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: kDarkGrey,
              child: Text(
                '${action.badge}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}
