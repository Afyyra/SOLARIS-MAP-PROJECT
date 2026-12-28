import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/break_monitoring_viewmodel.dart';
import '../viewmodels/exam_chat_viewmodel.dart';
import 'exam_chat/exam_chat_landscape.dart';
import 'exam_chat/exam_chat_portrait.dart';

const kExamChatMaroon = Color(0xFF990000);

/// Picks the portrait or landscape class from the orientation.
class ExamChatView extends StatelessWidget {
  const ExamChatView({
    super.key,
    required this.examId,
    required this.courseCode,
    required this.courseName,
  });

  final String examId;
  final String courseCode;
  final String courseName;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExamChatViewModel(examId)),
        ChangeNotifierProvider(
          create: (_) => BreakMonitoringViewModel(examId: examId),
        ),
      ],
      child: Builder(
        builder: (context) {
          if (context.read<ExamChatViewModel>().currentUid == null) {
            return const Scaffold(
              body: Center(child: Text('Please log in to access this chat.')),
            );
          }
          return MediaQuery.orientationOf(context) == Orientation.landscape
              ? ExamChatLandscape(
                  courseCode: courseCode,
                  courseName: courseName,
                )
              : ExamChatPortrait(
                  courseCode: courseCode,
                  courseName: courseName,
                );
        },
      ),
    );
  }
}
