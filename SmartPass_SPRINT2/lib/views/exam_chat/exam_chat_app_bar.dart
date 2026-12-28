import 'package:material_ui/material_ui.dart';

import '../exam_chat_view.dart';

AppBar examChatAppBar(String courseCode, String courseName) {
  return AppBar(
        backgroundColor: kExamChatMaroon,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              courseCode,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            Text(
              courseName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      );
}
