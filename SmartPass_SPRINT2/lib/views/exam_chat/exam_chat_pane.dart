import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../theme/app_palette.dart';
import '../../viewmodels/exam_chat_viewmodel.dart';
import '../exam_chat_view.dart';

/// Messages and the typing box, used by portrait and landscape.
class ExamChatPane extends StatelessWidget {
  const ExamChatPane({super.key});

  String _formatTime(BuildContext context, Timestamp? timestamp) {
    if (timestamp == null) return '';

    final date = timestamp.toDate();

    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExamChatViewModel>();

    Future<void> send() async {
      final messenger = ScaffoldMessenger.of(context);
      final error = await vm.send();
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(error)));
      }
    }

    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          Expanded(
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: vm.messages,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: kExamChatMaroon,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  print('CHAT MESSAGE ERROR: ${snapshot.error}');

                  return const Center(
                    child: Text(
                      'Unable to load messages.',
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                }

                final messages = snapshot.data?.docs ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            size: 55,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No messages yet',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Start the conversation with your '
                            'fellow invigilators.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppPalette.textSoft,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();

                    final isMine =
                        data['senderUid'] == vm.currentUid;

                    final senderName =
                        data['senderName']?.toString() ??
                            'Invigilator';

                    final message =
                        data['message']?.toString() ?? '';

                    final timestamp =
                        data['sentAt'] as Timestamp?;

                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              box.maxWidth *
                                  0.78,
                        ),
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMine
                              ? kExamChatMaroon
                              : AppPalette.fill,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            if (!isMine) ...[
                              Text(
                                senderName,
                                style: TextStyle(
                                  color: AppPalette.accent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 5),
                            ],
                            Text(
                              message,
                              style: TextStyle(
                                color: isMine
                                    ? Colors.white
                                    : AppPalette.text,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(
                                _formatTime(context, timestamp),
                                style: TextStyle(
                                  color: isMine
                                      ? Colors.white70
                                      : AppPalette.textSoft,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: AppPalette.surface,
              border: Border(
                top: BorderSide(
                  color: AppPalette.divider,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: vm.messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        filled: true,
                        fillColor: AppPalette.fill,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: vm.isSending ? null : send,
                    style: IconButton.styleFrom(
                      backgroundColor: kExamChatMaroon,
                      foregroundColor: Colors.white,
                    ),
                    icon: vm.isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
