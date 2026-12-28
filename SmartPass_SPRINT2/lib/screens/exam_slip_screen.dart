import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/exam.dart';
import '../models/user_profile.dart';
import '../viewmodels/exam_slip_viewmodel.dart';
import 'exam_slip/exam_slip_landscape.dart';
import 'exam_slip/exam_slip_portrait.dart';

/// Step 1 of the slip flow: choose a session. Tapping one opens the slip
/// for that session (subjects + QR). [exam] / [loading] are kept so the
/// shell does not need to change.
class ExamSlipScreen extends StatelessWidget {
  const ExamSlipScreen({
    super.key,
    required this.profile,
    required this.exam,
    required this.loading,
  });

  final UserProfile profile;
  final Exam? exam;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExamSlipViewModel(),
      child: MediaQuery.orientationOf(context) == Orientation.landscape
          ? ExamSlipLandscape(profile: profile)
          : ExamSlipPortrait(profile: profile),
    );
  }
}
