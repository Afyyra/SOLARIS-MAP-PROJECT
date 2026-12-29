import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/break_record.dart';
import 'firestore_service.dart';

/// Firestore access for Real-Time Break Monitoring
/// (Active Out, Total Breaks, Break Detail).
///
/// Uses the same `washroomBreaks` collection that Manual Check-In writes to.
class BreakMonitoringService {
  BreakMonitoringService._();
  static final BreakMonitoringService instance = BreakMonitoringService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _breaks =>
      _db.collection('washroomBreaks');

  /// READ – every break for an exam, live. Sorted on the device so no
  /// composite index is needed.
  Stream<List<BreakRecord>> watchBreaksForExam(String examId) {
    return _breaks.where('examId', isEqualTo: examId).snapshots().map((s) {
      final list = s.docs.map(BreakRecord.fromDoc).toList()
        ..sort((a, b) => a.outAt.compareTo(b.outAt));
      return list;
    });
  }

  /// READ – one break, live.
  Stream<BreakRecord?> watchBreak(String breakId) {
    return _breaks
        .doc(breakId)
        .snapshots()
        .map((doc) => doc.exists ? BreakRecord.fromDoc(doc) : null);
  }

  /// READ – the student's current (still open) break in this exam.
  /// Used when the dashboard only knows the matric number.
  Stream<BreakRecord?> watchActiveBreakForStudent(
    String examId,
    String matric,
  ) {
    final wanted = matric.trim().toUpperCase();
    return _breaks.where('examId', isEqualTo: examId).snapshots().map((s) {
      final active = s.docs
          .map(BreakRecord.fromDoc)
          .where((b) => b.isActive && b.studentId.toUpperCase() == wanted)
          .toList();
      if (active.isEmpty) return null;
      active.sort((a, b) => b.outAt.compareTo(a.outAt));
      return active.first;
    });
  }

  /// UPDATE – note or flag typed on the Break Detail page.
  Future<void> updateNote(String breakId, String note) {
    return _breaks.doc(breakId).update({
      'note': note,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// UPDATE – end ONE student's break (student is back in the hall).
  /// Used on the Break Detail page.
  Future<bool> endBreak({
    required String breakId,
    required String reason,
    required String note,
    required Duration overtimeLimit,
  }) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return _db.runTransaction<bool>((tx) async {
      final ref = _breaks.doc(breakId);
      final snap = await tx.get(ref);
      if (!snap.exists) return false;
      final current = BreakRecord.fromDoc(snap);
      if (!current.isActive) return false;

      final now = DateTime.now();
      final duration = now.difference(current.outAt);
      final overtime = duration > overtimeLimit;

      tx.update(ref, {
        'inAt': Timestamp.fromDate(now),
        'durationSeconds': duration.inSeconds,
        'endReason': reason,
        'endNote': note,
        'flag': overtime ? 'Overtime' : current.flag,
        'endedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    });
  }

  // ===== [GESTURE-1] UNDO A SWIPED "END SESSION" =====
  /// Re-opens the break. [before] is the record as it was before ending.
  Future<void> undoEndBreak(BreakRecord before) {
    return _breaks.doc(before.id).update({
      'inAt': null,
      'durationSeconds': FieldValue.delete(),
      'endReason': FieldValue.delete(),
      'endNote': FieldValue.delete(),
      'endedBy': FieldValue.delete(),
      'flag': before.flag,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// UPDATE – FR09 (Gestures): End the ENTIRE washroom break session
  /// for [examId] by closing every active break (`inAt == null`).
  /// Returns the number of active breaks that were closed.
    Future<int> endSession(String examId) async {
    if (examId.isEmpty) return 0;

    final snap = await _breaks.where('examId', isEqualTo: examId).get();

    // Filter in Dart so it works even if `inAt` is missing vs explicit null.
    final activeDocs = snap.docs
        .where((doc) => BreakRecord.fromDoc(doc).isActive)
        .toList();

    if (activeDocs.isEmpty) return 0;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    final batch = _db.batch();
    final now = DateTime.now();

    for (final doc in activeDocs) {
      final current = BreakRecord.fromDoc(doc);
      final diff = now.difference(current.outAt).inSeconds;
      final overtime = diff > const Duration(minutes: 15).inSeconds;

      batch.update(doc.reference, {
        'inAt': Timestamp.fromDate(now),
        'durationSeconds': diff < 0 ? 0 : diff,
        'endReason': 'Session Ended',
        'endNote': 'Ended via swipe gesture',
        'flag': overtime ? 'Overtime' : current.flag,
        'endedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    return activeDocs.length;
  }
  
  /// CREATE – overtime alert for the other invigilator.
  Future<void> sendOvertimeAlert(BreakRecord b, Duration elapsed) async {
    final user = FirebaseAuth.instance.currentUser;
    final batch = _db.batch();
    batch.set(_db.collection('breakAlerts').doc(), {
      'examId': b.examId,
      'breakId': b.id,
      'studentId': b.studentId,
      'studentName': b.studentName,
      'seatNumber': b.seatNumber,
      'hall': b.hall,
      'elapsedSeconds': elapsed.inSeconds,
      'message':
          '${b.studentName} (${b.studentId}, Seat ${b.seatNumber}) is over the '
          'time limit. Please check on the student.',
      'senderId': user?.uid,
      'senderEmail': user?.email,
      'createdAt': FieldValue.serverTimestamp(),
      'read': false,
    });
    batch.update(_breaks.doc(b.id), {
      'flag': 'Overtime',
      'alertSent': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();

    // Also post it in the exam chat, where the other invigilator will see it.
    try {
      await FirestoreService.instance.sendChatAlert(
        examId: b.examId,
        message:
            '${b.studentName} (${b.studentId}, Seat ${b.seatNumber}) is over '
            'the time limit. Please check on the student.',
      );
    } catch (e) {
      throw 'Alert saved, but it could not be posted to the exam chat: $e';
    }
  }
}