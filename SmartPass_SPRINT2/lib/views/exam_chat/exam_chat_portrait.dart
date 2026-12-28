import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import 'exam_chat_app_bar.dart';
import 'exam_chat_pane.dart';

class ExamChatPortrait extends StatelessWidget {
  const ExamChatPortrait({
    super.key,
    required this.courseCode,
    required this.courseName,
  });
  final String courseCode;
  final String courseName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.surface,
      appBar: examChatAppBar(courseCode, courseName),
      body: const ExamChatPane(),
    );
  }
}
