import 'package:material_ui/material_ui.dart';

enum InvigilatorRole { hallInvigilator, observer }

class ActiveStudent {
  final String name;
  final String matric;
  final String timer;
  final bool overTime;
  final bool isFemale;
  final String breakId; // [GESTURE-1] which break to end
  final String seat; // [GESTURE-3] shown after swiping

  const ActiveStudent({
    required this.name,
    required this.matric,
    required this.timer,
    this.breakId = '',
    this.seat = '',
    this.overTime = false,
    this.isFemale = false,
  });
}

class WaitingStudent {
  final String name;
  final String matric;
  final String seat;
  final bool isFemale;

  const WaitingStudent({
    required this.name,
    required this.matric,
    required this.seat,
    this.isFemale = false,
  });
}

class DashboardAction {
  final String label;
  final IconData icon;
  final int badge;

  const DashboardAction(this.label, this.icon, {this.badge = 0});
}
