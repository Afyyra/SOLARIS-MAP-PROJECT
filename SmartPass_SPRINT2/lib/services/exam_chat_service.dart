import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// All Firebase work for one exam chat room.
class ExamChatService {
  ExamChatService(this.examId);
  final String examId;

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _messages =>
      _db.collection('exams').doc(examId).collection('messages');

  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> messages() =>
      _messages.orderBy('sentAt', descending: false).snapshots();

  Future<void> send(String message) async {
    final uid = currentUid;
    if (uid == null) return;
    final userDoc = await _db.collection('users').doc(uid).get();
    final senderName = userDoc.data()?['name']?.toString() ?? 'Invigilator';

    final batch = _db.batch();
    batch.set(_messages.doc(), {
      'senderUid': uid,
      'senderName': senderName,
      'message': message,
      'sentAt': FieldValue.serverTimestamp(),
    });
    batch.update(_messages.parent!, {
      'lastMessage': message,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageSenderId': uid,
    });
    await batch.commit();
  }
}
