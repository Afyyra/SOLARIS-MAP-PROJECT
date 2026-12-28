import '../../theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/break_monitoring_viewmodel.dart';
import '../../widgets/break_widgets.dart';
import '../break_detail_view.dart';
import 'active_out_list.dart';

/// Portrait: the list only. Tapping a student opens a new page.
class ActiveOutPortrait extends StatelessWidget {
  const ActiveOutPortrait({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<BreakMonitoringViewModel>();

    return Scaffold(
      backgroundColor: AppPalette.surface,
      appBar: breakAppBar(context, 'Active Out'),
      bottomNavigationBar: const BreakBottomNav(),
      body: ActiveOutList(
        onSelect: (b) {
          vm.selectBreak(b.id);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BreakDetailView(
                breakId: b.id,
                overtimeLimit: vm.overtimeLimit,
              ),
            ),
          );
        },
      ),
    );
  }
}
