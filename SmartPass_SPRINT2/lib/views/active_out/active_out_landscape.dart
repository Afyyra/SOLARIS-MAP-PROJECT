import '../../theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/break_monitoring_viewmodel.dart';
import '../../widgets/break_widgets.dart';
import '../break_detail_view.dart';
import 'active_out_list.dart';

/// Landscape: master (list) | details (selected student).
class ActiveOutLandscape extends StatelessWidget {
  const ActiveOutLandscape({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BreakMonitoringViewModel>();
    final active = [...vm.activeFemale, ...vm.activeMale];
    // Keep the chosen student; if they returned, show the first one.
    final selected = active.any((b) => b.id == vm.selectedBreakId)
        ? vm.selectedBreakId
        : (active.isEmpty ? null : active.first.id);

    return Scaffold(
      backgroundColor: AppPalette.surface,
      appBar: breakAppBar(context, 'Active Out'),
      body: SafeArea(
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: ActiveOutList(
                selectedId: selected,
                onSelect: (b) => vm.selectBreak(b.id),
              ),
            ),
            VerticalDivider(width: 1, color: AppPalette.divider),
            Expanded(
              flex: 1,
              child: selected == null
                  ? const Center(child: Text('No student is out.'))
                  : BreakDetailView(
                      key: ValueKey(selected),
                      breakId: selected,
                      overtimeLimit: vm.overtimeLimit,
                      embedded: true,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
