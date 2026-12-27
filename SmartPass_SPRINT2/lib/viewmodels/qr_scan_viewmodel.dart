import 'package:material_ui/material_ui.dart';

import '../models/break_record.dart';
import '../services/break_monitoring_service.dart';
import '../services/firestore_service.dart';
import '../utils/scan_parser.dart';
import 'invigilator_dashboard_viewmodel.dart' show kBreakExamId;
import 'manual_check_in_viewmodel.dart';

/// Which kind of symbol the camera read.
enum ScanKind { qr, barcode }

/// scanning -> looking -> found -> saving -> done
enum ScanStage { scanning, looking, found, saving, done }

typedef StudentLookup = Future<Map<String, dynamic>?> Function(String matric);
typedef ActiveBreakLookup =
    Future<BreakRecord?> Function(String examId, String matric);
typedef CheckOut = Future<String> Function(String matric, String seat);
typedef CheckIn = Future<bool> Function(BreakRecord record);

/// Sprint 3 - Camera, QR and barcode scanning (FR05, FR06, FR07).
///
/// "Check out" = the student leaves the hall (a new washroom break).
/// "Check in"  = the student is back (the open break is ended).
/// Which one is offered depends on whether the student already has an open
/// break. The Firebase calls can be replaced in tests.
class QrScanViewModel extends ChangeNotifier {
  QrScanViewModel({
    this.examId = kBreakExamId,
    StudentLookup? lookupStudent,
    ActiveBreakLookup? findActiveBreak,
    CheckOut? checkOut,
    CheckIn? checkIn,
  }) {
    _lookupStudent =
        lookupStudent ??
        (m) => FirestoreService.instance.getStudentByMatric(m);
    _findActiveBreak =
        findActiveBreak ??
        (e, m) => BreakMonitoringService.instance
            .watchActiveBreakForStudent(e, m)
            .first;
    _checkOut = checkOut ?? _saveCheckOut;
    _checkIn = checkIn ?? _saveCheckIn;
  }

  final String examId;
  late final StudentLookup _lookupStudent;
  late final ActiveBreakLookup _findActiveBreak;
  late final CheckOut _checkOut;
  late final CheckIn _checkIn;

  ScanStage _stage = ScanStage.scanning;
  ScanKind? _kind;
  String? _matric;
  String _studentName = '';
  BreakRecord? _activeBreak;
  String? _message;
  bool _success = false;
  bool _disposed = false;

  ScanStage get stage => _stage;
  ScanKind? get kind => _kind;
  String? get matric => _matric;
  String get studentName => _studentName;
  BreakRecord? get activeBreak => _activeBreak;
  String? get message => _message;
  bool get success => _success;

  /// Called for every code the camera sees. Ignored while a result is open,
  /// so one slip held in front of the camera is handled only once.
  Future<void> onCode(String? raw, ScanKind kind) async {
    if (_stage != ScanStage.scanning) return;

    final matric = parseMatric(raw);
    if (matric == null) {
      const hint = 'That code is not a student matric number.';
      if (_message != hint) {
        _message = hint;
        _notify();
      }
      return;
    }

    _kind = kind;
    _matric = matric;
    _message = null;
    _stage = ScanStage.looking;
    _notify();

    try {
      final student = await _lookupStudent(matric);
      if (student == null) {
        _finish(false, 'No student account for $matric.');
        return;
      }
      _studentName = (student['name'] as String?) ?? 'Unknown Name';
      _activeBreak = await _findActiveBreak(examId, matric);
      _stage = ScanStage.found;
      _notify();
    } catch (e) {
      _finish(false, 'Could not look up $matric: $e');
    }
  }

  /// Student leaves the hall.
  Future<void> checkOut({
    required String seat,
    required bool metalDetector,
  }) async {
    if (_stage != ScanStage.found || _activeBreak != null) return;
    if (seat.trim().isEmpty || !metalDetector) {
      _message = 'Enter the seat number and do the metal detector check.';
      _notify();
      return;
    }
    _stage = ScanStage.saving;
    _message = null;
    _notify();
    try {
      final status = await _checkOut(_matric!, seat.trim());
      switch (status) {
        case 'success':
          _finish(true, '$_studentName is checked out.');
        case 'limit_reached':
          _finish(false, 'Limit reached. $_studentName is on the waiting list.');
        default:
          _finish(false, 'No student account for $_matric.');
      }
    } catch (e) {
      _finish(false, 'Could not save: $e');
    }
  }

  /// Student is back in the hall.
  Future<void> checkIn() async {
    final record = _activeBreak;
    if (_stage != ScanStage.found || record == null) return;
    _stage = ScanStage.saving;
    _notify();
    try {
      final ended = await _checkIn(record);
      _finish(
        ended,
        ended
            ? '$_studentName is back in the hall.'
            : 'This break was already ended.',
      );
    } catch (e) {
      _finish(false, 'Could not save: $e');
    }
  }

  /// Back to the camera for the next student.
  void reset() {
    _stage = ScanStage.scanning;
    _kind = null;
    _matric = null;
    _studentName = '';
    _activeBreak = null;
    _message = null;
    _success = false;
    _notify();
  }

  void _finish(bool success, String message) {
    _success = success;
    _message = message;
    _stage = ScanStage.done;
    _notify();
  }

  /// Reuses the Manual Check-In rules (gender quota and waiting list).
  Future<String> _saveCheckOut(String matric, String seat) async {
    final manual = ManualCheckInViewModel();
    await manual.submitCheckIn(
      examId: examId,
      matric: matric,
      seat: seat,
      metalDetector: true,
      maxQuota: 2,
    );
    final status = manual.successStatus;
    final error = manual.error;
    manual.dispose();
    if (error != null) throw error;
    return status!;
  }

  Future<bool> _saveCheckIn(BreakRecord record) {
    const limit = Duration(minutes: 15);
    final late = record.elapsed(DateTime.now()) > limit;
    return BreakMonitoringService.instance.endBreak(
      breakId: record.id,
      reason: late ? 'Overtime' : 'Returned early',
      note: 'Scanned back in',
      overtimeLimit: limit,
    );
  }

  // The page can be closed while Firebase is still answering.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
