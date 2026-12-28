import 'package:material_ui/material_ui.dart';

import '../../models/user_profile.dart';
import '../exam_slip_detail_screen.dart';
import 'exam_slip_list.dart';

class ExamSlipPortrait extends StatelessWidget {
  const ExamSlipPortrait({super.key, required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return ExamSlipList(
      onSelect: (s) => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ExamSlipDetailScreen(profile: profile, session: s),
        ),
      ),
    );
  }
}
