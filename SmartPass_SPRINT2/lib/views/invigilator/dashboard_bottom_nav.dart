import 'package:material_ui/material_ui.dart';
import 'dashboard_colors.dart';

class DashboardBottomNav extends StatelessWidget {
  final VoidCallback onBook;
  final VoidCallback onHome;
  final VoidCallback onProfile;
  const DashboardBottomNav({
    super.key,
    required this.onBook,
    required this.onHome,
    required this.onProfile,
  });

  Widget _item(IconData icon, VoidCallback onTap, {bool selected = false}) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 20,
        backgroundColor: kMaroon,
        child: Icon(icon, color: selected ? Colors.white : Colors.white70),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _item(Icons.menu_book, onBook),
            _item(Icons.home, onHome, selected: true),
            _item(Icons.person, onProfile),
          ],
        ),
      ),
    );
  }
}
