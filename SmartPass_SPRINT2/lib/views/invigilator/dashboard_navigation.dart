import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/break_monitoring_viewmodel.dart';
import '../../viewmodels/invigilator_dashboard_viewmodel.dart';
import '../../viewmodels/manual_check_in_viewmodel.dart';
import '../../viewmodels/qr_scan_viewmodel.dart';
import '../../viewmodels/waiting_list_viewmodel.dart';
import '../active_out_view.dart';
import '../manual_check_in_view.dart';
import '../qr_scan_view.dart';
import '../total_breaks_view.dart';
import '../waiting_list_view.dart';
import 'placeholder_page.dart';
import 'profile_page.dart';

void openPlaceholder(BuildContext context, String title) {
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => PlaceholderPage(title: title)));
}

void openBreakMonitoring(BuildContext context, String title) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => BreakMonitoringViewModel(examId: kBreakExamId),
        child: title == 'Total Breaks'
            ? const TotalBreaksView()
            : const ActiveOutView(),
      ),
    ),
  );
}

void openWaitingList(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => WaitingListViewModel(examId: kBreakExamId),
        child: const WaitingListView(),
      ),
    ),
  );
}

void openManualCheckIn(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => ManualCheckInViewModel(),
        child: const ManualCheckInView(examId: kBreakExamId, maxQuota: 2),
      ),
    ),
  );
}

void openQrScan(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => QrScanViewModel(),
        child: const QrScanView(),
      ),
    ),
  );
}

void openProfile(BuildContext context, String roleLabel) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => ProfilePage(roleLabel: roleLabel)));
}
