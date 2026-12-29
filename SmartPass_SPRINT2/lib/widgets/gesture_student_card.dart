import 'package:material_ui/material_ui.dart';

import '../models/invigilator_model.dart';
import '../theme/app_palette.dart';

const _maroon = Color(0xFF990000);

/// One student card on the invigilator dashboard. All three gestures live here.
///
/// [GESTURE-1] Swipe left  -> "End Session" button
/// [GESTURE-2] Long press  -> "Alert Others" popup
/// [GESTURE-3] Swipe right (or scroll up) -> gender and seat number
class GestureStudentCard extends StatefulWidget {
  const GestureStudentCard({
    super.key,
    required this.student,
    required this.onOpen,
    required this.onEndSession,
    required this.onAlert,
  });

  final ActiveStudent student;
  final VoidCallback onOpen;
  final Future<void> Function() onEndSession;
  final Future<void> Function() onAlert;

  @override
  State<GestureStudentCard> createState() => _GestureStudentCardState();
}

class _GestureStudentCardState extends State<GestureStudentCard> {
  final _pages = PageController();
  bool _showEnd = false;
  double _dragX = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  // ===== [GESTURE-1 & 3] HORIZONTAL SWIPE =====
  void _onSwipeEnd(DragEndDetails _) {
    if (_dragX < -30) {
      // Left: reveal End Session (GESTURE-1).
      setState(() => _showEnd = true);
    } else if (_dragX > 30) {
      if (_showEnd) {
        setState(() => _showEnd = false); // Right: hide the button again.
      } else {
        // Right: flip between name and details (GESTURE-3).
        _pages.animateToPage(
          (_pages.page ?? 0) < 0.5 ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  // ===== [GESTURE-1] CONFIRM, THEN END THIS STUDENT'S SESSION =====
  Future<void> _confirmEnd() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End session?'),
        content: Text('Mark ${widget.student.name} as back in the hall.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End Session'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _showEnd = false);
    if (ok == true) await widget.onEndSession();
  }

  // ===== [GESTURE-2] LONG PRESS: DIM SCREEN + "ALERT OTHERS" =====
  Future<void> _showAlertPopup() async {
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero);
    final width = box.size.width;

    final send = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      useSafeArea: false,
      builder: (ctx) => Stack(
        children: [
          Positioned(
            left: origin.dx,
            top: origin.dy,
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Copy of the pressed card, so it stays bright.
                Material(
                  color: AppPalette.fill,
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        _avatar(),
                        Expanded(child: _info(_nameLines())),
                        _timer(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Material(
                  color: AppPalette.fill,
                  elevation: 6,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(ctx, true),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(12, 12, 28, 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error, size: 24),
                          SizedBox(width: 10),
                          Text('Alert Others'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (send == true) await widget.onAlert();
  }

  Widget _avatar() => Padding(
    padding: const EdgeInsets.all(8),
    child: Stack(
      children: [
        const Icon(Icons.account_circle_outlined, size: 36),
        if (widget.student.overTime)
          const Icon(Icons.circle, size: 11, color: _maroon),
      ],
    ),
  );

  List<String> _nameLines() => [widget.student.name, widget.student.matric];

  Widget _info(List<String> lines) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        lines[0],
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
      Text(lines[1], maxLines: 1, style: const TextStyle(fontSize: 11)),
    ],
  );

  Widget _timer() => _box(
    _maroon,
    Row(
      children: [
        const Icon(Icons.access_time, color: Colors.white, size: 22),
        const SizedBox(width: 6),
        Text(
          widget.student.timer,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
      ],
    ),
  );

  Widget _box(Color color, Widget child) => Container(
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _dragX = 0,
      onHorizontalDragUpdate: (d) => _dragX += d.delta.dx,
      onHorizontalDragEnd: _onSwipeEnd,
      onLongPress: _showAlertPopup, // [GESTURE-2]
      child: Material(
        color: AppPalette.fill,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _showEnd
              ? () => setState(() => _showEnd = false)
              : widget.onOpen,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                _avatar(),
                // ===== [GESTURE-3] SCROLL INSIDE THE CARD =====
                Expanded(
                  child: PageView(
                    controller: _pages,
                    scrollDirection: Axis.vertical,
                    children: [
                      _info(_nameLines()),
                      _info([
                        s.isFemale ? 'Female' : 'Male',
                        'Seat No. : ${s.seat}',
                      ]),
                    ],
                  ),
                ),
                // ===== [GESTURE-1] TIMER BECOMES "END SESSION" =====
                if (_showEnd)
                  GestureDetector(
                    onTap: _confirmEnd,
                    child: _box(
                      const Color(0xFF666666),
                      const Center(
                        child: Text(
                          '<<  End\n      Session',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ),
                  )
                else
                  _timer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
