import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../services/exam_chat_service.dart';

class ExamChatViewModel extends ChangeNotifier {
  ExamChatViewModel(String examId) : _service = ExamChatService(examId) {
    messages = _service.messages();
  }

  final ExamChatService _service;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> messages;

  /// Kept here so typed text is not lost when the phone rotates.
  final messageController = TextEditingController();

  String? get currentUid => _service.currentUid;
  bool isSending = false;

  /// The overtime student shown beside the chat in landscape.
  String? selectedBreakId;

  void selectBreak(String id) {
    selectedBreakId = id;
    notifyListeners();
  }

  /// Returns an error message, or null when it worked.
  Future<String?> send() async {
    final text = messageController.text.trim();
    if (text.isEmpty || isSending) return null;
    isSending = true;
    notifyListeners();
    try {
      await _service.send(text);
      messageController.clear();
      return null;
    } catch (e) {
      return 'Unable to send message: $e';
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
