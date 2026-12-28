import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/invigilator_dashboard_viewmodel.dart';
import '../../widgets/theme_switch_tile.dart';
import 'dashboard_colors.dart';
import 'dashboard_navigation.dart';

class InvigilatorDrawer extends StatelessWidget {
  final InvigilatorDashboardViewModel vm;
  const InvigilatorDrawer({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  width: double.infinity,
                  color: kMaroon,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    MediaQuery.of(context).padding.top + 24,
                    20,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person, color: kMaroon, size: 42),
                          ),
                          Spacer(),
                          ThemeSwitchTile(),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        vm.userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vm.roleLabel,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                _drawerItem(
                  Icons.home_rounded,
                  'Home',
                  () => Navigator.pop(context),
                ),

                if (vm.isHall) ...[
                  _drawerItem(
                    Icons.qr_code_scanner,
                    'QR Scan',
                    () {
                      Navigator.pop(context);
                      openQrScan(context);
                    },
                  ),
                  _drawerItem(
                    Icons.login,
                    'Manual Check-In',
                    () {
                      Navigator.pop(context);
                      openManualCheckIn(context);
                    },
                  ),
                ],

                _drawerItem(
                  Icons.people_outline,
                  'Active Students',
                  () {
                    Navigator.pop(context);
                    openPlaceholder(context, 'Active Students');
                  },
                ),

                _drawerItem(
                  Icons.hourglass_empty,
                  'Waiting List',
                  () {
                    Navigator.pop(context);
                    openWaitingList(context);
                  },
                ),

                _drawerItem(
                  Icons.description_outlined,
                  'Exam Records',
                  () {
                    Navigator.pop(context);
                    openPlaceholder(context, 'Exam Records');
                  },
                ),

                _drawerItem(
                  Icons.info_outline,
                  'Examination Details',
                  () {
                    Navigator.pop(context);
                    openPlaceholder(context, 'Examination Detail');
                  },
                ),

                _drawerItem(
                  Icons.chat_bubble_outline,
                  'In-App Chat',
                  () {
                    Navigator.pop(context);
                    openPlaceholder(context, 'In-App Chat');
                  },
                ),

                _drawerItem(
                  Icons.person_outline,
                  'Profile',
                  () {
                    Navigator.pop(context);
                    openProfile(context, vm.roleLabel);
                  },
                ),

                _drawerItem(
                  Icons.settings_outlined,
                  'Settings',
                  () {
                    Navigator.pop(context);
                    openPlaceholder(context, 'Settings');
                  },
                ),

                const Divider(height: 1),

                _drawerItem(
                  Icons.logout,
                  'Logout',
                  () {
                    Navigator.pop(context);
                    context.read<AuthViewModel>().logout();
                  },
                ),

                SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
              ],
            ),
          );
  }
}

Widget _drawerItem(
  IconData icon,
  String label,
  VoidCallback onTap,
) {
  return ListTile(
    leading: Icon(
      icon,
      color: kMaroon,
    ),
    title: Text(
      label,
      style: const TextStyle(
        fontSize: 15,
      ),
    ),
    onTap: onTap,
  );
}
