import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/invigilator_model.dart';
import '../viewmodels/hall_movement_viewmodel.dart';
import '../viewmodels/invigilator_dashboard_viewmodel.dart';
import 'break_detail_view.dart';
import 'examination_details_view.dart';
import 'hall_movement_view.dart';
import 'in_app_chat_view.dart';
import 'invigilator/action_grid.dart';
import 'invigilator/active_students_card.dart';
import 'invigilator/dashboard_bottom_nav.dart';
import 'invigilator/dashboard_colors.dart';
import 'invigilator/dashboard_greeting_card.dart';
import 'invigilator/dashboard_navigation.dart';
import 'invigilator/invigilator_drawer.dart';
import 'invigilator/stats_row.dart';
import 'invigilator/waiting_card.dart';

// Other files import these from here.
export 'invigilator/dashboard_colors.dart';
export 'invigilator/placeholder_page.dart';
export 'invigilator/profile_page.dart';

class InvigilatorDashboardView extends StatefulWidget {
  final InvigilatorRole initialRole;

  const InvigilatorDashboardView({
    super.key,
    this.initialRole = InvigilatorRole.hallInvigilator,
  });

  @override
  State<InvigilatorDashboardView> createState() =>
      _InvigilatorDashboardPageState();
}

class _InvigilatorDashboardPageState extends State<InvigilatorDashboardView> {
  late final InvigilatorDashboardViewModel vm;

  @override
  void initState() {
    super.initState();
    vm = InvigilatorDashboardViewModel(widget.initialRole);
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: kMaroon,
            foregroundColor: Colors.white,
            actions: [
              // Switch role: ON = Hall Invigilator, OFF = Observer
              Text(vm.roleLabel, style: const TextStyle(fontSize: 12)),
              Switch(
                value: vm.isHall,
                onChanged: vm.setHall,
                thumbColor: const WidgetStatePropertyAll(Colors.white),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? Colors.black38
                      : Colors.white24,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => openPlaceholder(context, 'Settings'),
              ),
            ],
          ),

          drawer: InvigilatorDrawer(vm: vm),
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              DashboardGreetingCard(
                vm: vm,
                onTap: () => openProfile(context, vm.roleLabel),
              ),
              const SizedBox(height: 12),
              if (vm.isHall) ...[
                StatsRow(
                  vm: vm,
                  onTap: (title) => openBreakMonitoring(context, title),
                ),
                const SizedBox(height: 12),
              ],
              ActiveStudentsCard(
                students: vm.activeStudents,
                onSendAlert: vm.sendAlert,
                onTap: (s) => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BreakDetailView.forStudent(
                      examId: kBreakExamId,
                      matric: s.matric,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              WaitingCard(vm: vm, onTap: (_) => openWaitingList(context)),
              const SizedBox(height: 12),
              ActionGrid(
                actions: vm.actions,
                onTap: (a) {
                  if (a.label.contains('Manual')) {
                    openManualCheckIn(context);
                  } else if (a.label.contains('QR')) {
                    openQrScan(context);
                  } else if (a.label.contains('Examination')) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExaminationDetailsView(
                          examId: kBreakExamId,
                        ),
                      ),
                    );
                  } else if (
                      a.label.replaceAll('\n', ' ').contains('In-App Chat')
                    ) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InAppChatView(),
                      ),
                    );
                  }
                },
              ),
            ],
          ),

          bottomNavigationBar: DashboardBottomNav(
            onBook: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => HallMovementViewModel(),
                  child: const HallMovementView(),
                ),
              ),
            ),
            onHome: () {}, // dah kat home
            onProfile: () => openProfile(context, vm.roleLabel),
          ),
        );
      },
    );
  }
}
