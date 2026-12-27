import 'package:flutter_test/flutter_test.dart';
import 'package:smart_pass/models/break_record.dart';
import 'package:smart_pass/utils/scan_parser.dart';
import 'package:smart_pass/viewmodels/qr_scan_viewmodel.dart';

QrScanViewModel make({BreakRecord? active, String status = 'success'}) =>
    QrScanViewModel(
      lookupStudent: (m) async => m == 'A24CS0160' ? {'name': 'Aina'} : null,
      findActiveBreak: (e, m) async => active,
      checkOut: (m, s) async => status,
      checkIn: (r) async => true,
    );

void main() {
  test('parseMatric accepts matric numbers only', () {
    expect(parseMatric(' a24cs0160 '), 'A24CS0160');
    expect(parseMatric('https://example.com'), isNull);
    expect(parseMatric('12345'), isNull);
    expect(parseMatric(null), isNull);
  });

  test('a barcode scan finds the student and checks them out', () async {
    final vm = make();
    await vm.onCode('A24CS0160', ScanKind.barcode);
    expect(vm.stage, ScanStage.found);
    expect(vm.kind, ScanKind.barcode);
    expect(vm.studentName, 'Aina');

    await vm.checkOut(seat: '12', metalDetector: false);
    expect(vm.stage, ScanStage.found);

    await vm.checkOut(seat: '12', metalDetector: true);
    expect(vm.success, isTrue);
  });

  test('a student who is already out is checked in', () async {
    final vm = make(
      active: BreakRecord(
        id: 'b1',
        examId: 'demo-exam-123',
        studentId: 'A24CS0160',
        studentName: 'Aina',
        seatNumber: '12',
        gender: 'Female',
        hall: 'DK8',
        approvedBy: 'Recorder',
        metalDetectorChecked: true,
        outAt: DateTime.now(),
      ),
    );
    await vm.onCode('A24CS0160', ScanKind.qr);
    await vm.checkIn();
    expect(vm.success, isTrue);
  });

  test('full quota and unknown student are reported', () async {
    final full = make(status: 'limit_reached');
    await full.onCode('A24CS0160', ScanKind.qr);
    await full.checkOut(seat: '12', metalDetector: true);
    expect(full.success, isFalse);
    expect(full.message, contains('waiting list'));

    final unknown = make();
    await unknown.onCode('A99XX9999', ScanKind.qr);
    expect(unknown.stage, ScanStage.done);
    expect(unknown.success, isFalse);
  });
}
