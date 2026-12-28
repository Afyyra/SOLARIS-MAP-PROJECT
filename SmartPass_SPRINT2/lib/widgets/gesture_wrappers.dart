import 'package:material_ui/material_ui.dart';

/// FR09: Swipe right-to-left to reveal "End Session".
/// NFR4: Destructive action requires confirmation.
class SwipeEndSession extends StatelessWidget {
  final Future<void> Function() onEndSession;
  final Widget child;

  const SwipeEndSession({
    super.key,
    required this.onEndSession,
    required this.child,
  });

  Future<bool> _confirm(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End Session?'),
        content: const Text(
          'This will close the current examination session. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End Session'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: const ValueKey('swipe_end_session'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        final ok = await _confirm(context);
        if (ok) await onEndSession();
        return false; // keep widget; only fire the callback
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: Colors.red.shade700,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.logout, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'End Session',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      child: child,
    );
  }
}

/// FR10: Long-press to alert another invigilator through chat.
class LongPressAlert extends StatelessWidget {
  final String title;
  final Future<void> Function(String message) onSendAlert;
  final Widget child;

  const LongPressAlert({
    super.key,
    required this.title,
    required this.onSendAlert,
    required this.child,
  });

  Future<void> _openSheet(BuildContext context) async {
    final controller = TextEditingController();
    const presets = [
      'Please assist at my station',
      'Student needs help',
      'Requesting backup',
      'Suspicious activity detected',
    ];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Alert Invigilator — $title',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets
                  .map((m) => ActionChip(
                        label: Text(m),
                        onPressed: () => controller.text = m,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('Send Alert'),
                onPressed: () async {
                  final msg = controller.text.trim();
                  if (msg.isEmpty) return;
                  await onSendAlert(msg);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _openSheet(context),
      child: child,
    );
  }
}

/// FR11: Student card that expands and scrolls to show more info
/// without navigating to another page.
class ExpandableStudentCard extends StatefulWidget {
  final Widget header;
  final List<Widget> details;
  final double maxDetailHeight;

  const ExpandableStudentCard({
    super.key,
    required this.header,
    required this.details,
    this.maxDetailHeight = 180,
  });

  @override
  State<ExpandableStudentCard> createState() => _ExpandableStudentCardState();
}

class _ExpandableStudentCardState extends State<ExpandableStudentCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.header,
        // A clear button under the card to show or hide the details.
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(
                _expanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: 22,
              ),
              label: Text(_expanded ? 'Hide info' : 'More info'),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: _expanded
              ? ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: widget.maxDetailHeight),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: widget.details,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Small reusable row for the expanded card details.
class GestureDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const GestureDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}