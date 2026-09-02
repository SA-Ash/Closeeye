import 'package:flutter/material.dart';

import '../space/presence.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'conversation.dart';

class ChatRow extends StatelessWidget {
  const ChatRow({super.key, required this.chat, required this.onTap});

  final Chat chat;
  final VoidCallback onTap;

  static const List<String> _days = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String get _when {
    final DateTime n = DateTime.now();
    final Duration d = n.difference(chat.opened);
    final String clock =
        '${chat.opened.hour % 12 == 0 ? 12 : chat.opened.hour % 12}:'
        '${chat.opened.minute.toString().padLeft(2, '0')} '
        '${chat.opened.hour < 12 ? 'AM' : 'PM'}';
    if (d.inDays == 0) return 'Today, $clock';
    if (d.inDays == 1) return 'Yesterday, $clock';
    if (d.inDays < 7) return '${_days[chat.opened.weekday - 1]}, $clock';
    return 'Last ${_days[chat.opened.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final bool family = chat.subject.family;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: family
                    ? Palette.disc
                    : Tints.of(0, chat.subject.member!.presence).face,
                shape: BoxShape.circle,
              ),
              child: family
                  ? Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Palette.orb,
                        shape: BoxShape.circle,
                      ),
                    )
                  : Text(
                      chat.subject.initial,
                      style: Fonts.person.copyWith(fontSize: 14),
                    ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    chat.title,
                    style: Fonts.rowTitle.copyWith(
                      fontSize: 15.5,
                      color: Palette.accent,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${chat.subject.name} · $_when',
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.keyboard_return_rounded,
              size: 17,
              color: Palette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}

Future<Chat?> openChatsSheet(BuildContext context, List<Chat> all) {
  return showModalBottomSheet<Chat>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext context) => _Sheet(all: all),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.all});

  final List<Chat> all;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final TextEditingController _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<Chat> get _hits {
    final String q = _q.text.trim().toLowerCase();
    if (q.isEmpty) return widget.all;
    return widget.all
        .where((Chat c) => c.title.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<Chat> hits = _hits;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height:
            (MediaQuery.sizeOf(context).height -
                MediaQuery.viewInsetsOf(context).bottom) *
            0.86,
        child: Column(
          children: <Widget>[
            const SizedBox(height: 12),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                20,
                Sizes.gutter,
                0,
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text('Earlier chats', style: Fonts.sheetTitle),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: Navigator.of(context).pop,
                    child: Container(
                      width: Sizes.closeD,
                      height: Sizes.closeD,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Palette.line),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Palette.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                16,
                Sizes.gutter,
                10,
              ),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: Palette.field,
                  borderRadius: BorderRadius.circular(Sizes.actRadius),
                  border: Border.all(color: Palette.line),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: Palette.inkFaint,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _q,
                        style: Fonts.option,
                        cursorColor: Palette.ink,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: 'Search all chats',
                          hintStyle: Fonts.ask,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.gutter,
                4,
                Sizes.gutter,
                6,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${hits.length} of ${widget.all.length} conversations',
                  style: Fonts.count,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  0,
                  Sizes.gutter,
                  Sizes.blockGap,
                ),
                itemCount: hits.length,
                itemBuilder: (BuildContext context, int i) => ChatRow(
                  chat: hits[i],
                  onTap: () => Navigator.of(context).pop(hits[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
