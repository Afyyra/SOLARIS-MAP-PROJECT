import '../services/firestore_service.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/break_record.dart';
import '../services/break_monitoring_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum GenderFilter { all, female, male }

/// One 30-minute bar in the "Peak times" chart.
class PeakBucket {
  const PeakBucket(this.start, this.count);
  final DateTime start;
  final int count;
}

/// Live data for the Active Out and Total Breaks pages.
///
/// Listens to `washroomBreaks` for the exam and ticks every second so
/// the timers on screen keep counting.
class BreakMonitoringViewModel extends ChangeNotifier {
  /// The break shown in the details pane (landscape).
  String? selectedBreakId;

  void selectBreak(String id) {
    selectedBreakId = id;
    notifyListeners();
  }

  Future<int> endAllSessions() =>
      BreakMonitoringService.instance.endSession(examId);

  Future<void> sendAlert(String examId, String message) => FirestoreService
      .instance
      .sendChatAlert(examId: examId, message: message);

  BreakMonitoringViewModel({
    required this.examId,
    this.quota = 2,
    this.overtimeLimit = const Duration(minutes: 15),
    this.courseCode = 'SCSJ3553',
    this.hall = 'DK8',

    /// Optional data source (used by tests). Defaults to Firestore.
    Stream<List<BreakRecord>>? source,
  }) {
    _sub =
        (source ?? BreakMonitoringService.instance.watchBreaksForExam(examId))
            .listen(
              (list) {
                _all = list;
                _loading = false;
                _error = null;
                notifyListeners();
              },
              onError: (Object e) {
                _loading = false;
                _error = e.toString();
                notifyListeners();
              },
            );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_all.any((b) => b.isActive)) notifyListeners();
    });
  }

  final String examId;
  final int quota;
  final Duration overtimeLimit;
  final String courseCode;
  final String hall;

  StreamSubscription<List<BreakRecord>>? _sub;
  Timer? _ticker;

  List<BreakRecord> _all = const [];
  bool _loading = true;
  String? _error;
  GenderFilter _filter = GenderFilter.all;

  bool get isLoading => _loading;
  String? get error => _error;
  GenderFilter get filter => _filter;
  DateTime get now => DateTime.now();

  void setFilter(GenderFilter f) {
    if (_filter == f) return;
    _filter = f;
    notifyListeners();
  }

  bool isOvertime(BreakRecord b) => b.isOvertime(now, overtimeLimit);

  // ─────────────── ACTIVE OUT (students outside now) ───────────────

  List<BreakRecord> get active => _all.where((b) => b.isActive).toList();

  List<BreakRecord> get activeFemale =>
      active.where((b) => b.isFemale).toList();
  List<BreakRecord> get activeMale => active.where((b) => !b.isFemale).toList();

  int get outNow => active.length;
  int get femaleOut => activeFemale.length;
  int get maleOut => activeMale.length;
  bool get femaleFull => femaleOut >= quota;
  bool get maleFull => maleOut >= quota;
  int get femaleFree => (quota - femaleOut).clamp(0, quota);
  int get maleFree => (quota - maleOut).clamp(0, quota);
  int get activeOvertime => active.where(isOvertime).length;

  Duration get longestActive => _longest(active);
  Duration get averageActive => _average(active);

  // ─────────────── TOTAL BREAKS (exam day) ───────────────

  List<BreakRecord> get today {
    final n = now;
    return _all
        .where(
          (b) =>
              b.outAt.year == n.year &&
              b.outAt.month == n.month &&
              b.outAt.day == n.day,
        )
        .toList();
  }

  int get totalToday => today.length;
  int get femaleToday => today.where((b) => b.isFemale).length;
  int get maleToday => today.where((b) => !b.isFemale).length;

  /// Completed breaks today, latest first.
  List<BreakRecord> get finished {
    final list = today.where((b) => !b.isActive).toList()
      ..sort((a, b) => b.inAt!.compareTo(a.inAt!));
    return list;
  }

  Duration get averageToday => _average(today);
  Duration get longestToday => _longest(today);
  int get overtimeToday => today.where(isOvertime).length;

  /// Departures grouped in 30-minute slots, from the first to the last
  /// departure of the day (at least 5 slots so the chart looks like the
  /// wireframe).
  List<PeakBucket> get peakTimes {
    final list = today;
    if (list.isEmpty) return const [];
    DateTime slot(DateTime t) =>
        DateTime(t.year, t.month, t.day, t.hour, t.minute < 30 ? 0 : 30);

    final first = slot(list.map((b) => b.outAt).reduce(_min));
    var last = slot(list.map((b) => b.outAt).reduce(_max));
    final minLast = first.add(const Duration(minutes: 30 * 4));
    if (last.isBefore(minLast)) last = minLast;

    final counts = <DateTime, int>{};
    for (final b in list) {
      final s = slot(b.outAt);
      counts[s] = (counts[s] ?? 0) + 1;
    }

    final buckets = <PeakBucket>[];
    for (
      var t = first;
      !t.isAfter(last);
      t = t.add(const Duration(minutes: 30))
    ) {
      buckets.add(PeakBucket(t, counts[t] ?? 0));
    }
    return buckets;
  }

  // ─────────────── helpers ───────────────

  Duration _longest(List<BreakRecord> list) {
    if (list.isEmpty) return Duration.zero;
    final n = now;
    return list.map((b) => b.elapsed(n)).reduce((a, b) => a > b ? a : b);
  }

  Duration _average(List<BreakRecord> list) {
    if (list.isEmpty) return Duration.zero;
    final n = now;
    final total = list.fold<int>(0, (s, b) => s + b.elapsed(n).inSeconds);
    return Duration(seconds: total ~/ list.length);
  }

  static DateTime _min(DateTime a, DateTime b) => a.isBefore(b) ? a : b;
  static DateTime _max(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

    // ─────────────── END SESSION (FR09 – Gestures) ───────────────

  /// Ends the current washroom break session for [examId] by stamping
  /// `inAt`, `endReason`, and `durationSeconds` on every active break
  /// (`inAt == null`). The Firestore listener in this ViewModel will
  /// automatically refresh Active Out / Total Breaks.
  Future<int> endSession() async {
    final db = FirebaseFirestore.instance;

    final openSnap = await db
        .collection('washroomBreaks')
        .where('examId', isEqualTo: examId)
        .where('inAt', isNull: true)
        .get();

    if (openSnap.docs.isEmpty) return 0;

    final batch = db.batch();
    final now = DateTime.now();

    for (final doc in openSnap.docs) {
      final data = doc.data();
      final outAtRaw = data['outAt'];
      final outAt = outAtRaw is Timestamp ? outAtRaw.toDate() : now;
      final diff = now.difference(outAt).inSeconds;

      batch.update(doc.reference, {
        'inAt': FieldValue.serverTimestamp(),
        'endReason': 'Session Ended',
        'endNote': 'Ended via swipe gesture',
        'durationSeconds': diff < 0 ? 0 : diff,
      });
    }

    await batch.commit();
    return openSnap.docs.length;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _sub?.cancel();
    super.dispose();
  }
  
}
