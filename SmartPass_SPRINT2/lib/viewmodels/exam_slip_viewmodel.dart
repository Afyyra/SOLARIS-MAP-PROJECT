import 'package:material_ui/material_ui.dart';

import '../models/exam_slip_data.dart';

/// Remembers the chosen session, also after rotating.
class ExamSlipViewModel extends ChangeNotifier {
  SlipSession? selected;

  void select(SlipSession session) {
    selected = session;
    notifyListeners();
  }
}
