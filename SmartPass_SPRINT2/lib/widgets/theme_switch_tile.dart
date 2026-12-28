import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../viewmodels/theme_viewmodel.dart';

class ThemeSwitchTile extends StatelessWidget {
  const ThemeSwitchTile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeViewModel>();

    Widget option(IconData icon, bool dark) {
      final selected = theme.isDark == dark;
      return GestureDetector(
        onTap: () => theme.setDark(dark),
        child: CircleAvatar(
          radius: 16,
          backgroundColor: selected ? Colors.white : Colors.transparent,
          child: Icon(
            icon,
            size: 18,
            color: selected ? const Color(0xFF960000) : Colors.white70,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(Icons.light_mode, false),
          option(Icons.dark_mode, true),
        ],
      ),
    );
  }
}