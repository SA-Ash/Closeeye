import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/cta_button.dart';
import '../auth/widgets/tappable.dart';
import '../space/member.dart';
import '../space/presence.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'chats_sheet.dart';
import 'conversation.dart';

class AskIntro extends StatefulWidget {
  const AskIntro({
    super.key,
    required this.people,
    required this.past,
    required this.pad,
    required this.onStart,
    required this.onResume,
  });

  final List<Member> people;
  final List<Chat> past;
  final double pad;
  final ValueChanged<Subject> onStart;
  final ValueChanged<Chat> onResume;

  @override
  State<AskIntro> createState() => _AskIntroState();
}

class _AskIntroState extends State<AskIntro> {
  final TextEditingController _q = TextEditingController();
  Subject _pick = const Subject.family();
  bool _open = false;

  List<Member> get _joined =>
      widget.people.where((Member m) => m.joined).toList();

  List<Chat> get _hits {
    final String q = _q.text.trim().toLowerCase();
    if (q.isEmpty) return widget.past;
    return widget.past
        .where((Chat c) => c.title.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Chat> shown = _hits.take(5).toList();

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              Sizes.gutter,
              Sizes.stepGapY,
              Sizes.gutter,
              Sizes.blockGap,
            ),
            children: <Widget>[
              const Text('ASK', style: Fonts.stamp),
              const SizedBox(height: Sizes.labelGap + 2),
              const Text('Who is this\nquestion about?', style: Fonts.title),
              const SizedBox(height: Sizes.titleGap),
              Text(
                'Anything you ask about a person stays inside your circle.',
                style: Fonts.lead.copyWith(color: Palette.accent),
              ),
              const SizedBox(height: Sizes.blockGap),
              _Choice(
                on: _pick.family,
                title: 'Whole Family',
                sub: 'Know about everyone.',
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _pick = const Subject.family();
                    _open = false;
                  });
                },
              ),
              const SizedBox(height: Sizes.blockGap - 6),
              const Text('WHO IS IT ABOUT', style: Fonts.stamp),
              const SizedBox(height: Sizes.labelGap),
              _Picker(
                pick: _pick,
                open: _open,
                people: _joined,
                waiting: widget.people.where((Member m) => !m.joined).toList(),
                onToggle: () => setState(() => _open = !_open),
                onPick: (Member m) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _pick = Subject(m);
                    _open = false;
                  });
                },
              ),
              const SizedBox(height: Sizes.blockGap),
              const ColoredBox(
                color: Palette.line,
                child: SizedBox(height: 1, width: double.infinity),
              ),
              const SizedBox(height: Sizes.blockGap - 6),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: Palette.inkFaint,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('EARLIER CHATS', style: Fonts.stamp),
                  ),
                  Text(
                    '${widget.past.length} of ${widget.past.length} '
                    'conversations',
                    style: Fonts.count,
                  ),
                ],
              ),
              const SizedBox(height: Sizes.stackGap),
              Container(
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
                          hintText: 'Search earlier chats',
                          hintStyle: Fonts.ask,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sizes.stackGap - 4),
              for (final Chat c in shown)
                ChatRow(chat: c, onTap: () => widget.onResume(c)),
              if (widget.past.length > shown.length) ...<Widget>[
                const SizedBox(height: Sizes.stackGap),
                Center(
                  child: Tappable(
                    onTap: () async {
                      final Chat? c = await openChatsSheet(
                        context,
                        widget.past,
                      );
                      if (c != null) widget.onResume(c);
                    },
                    label: 'See all earlier chats',
                    child: Container(
                      height: Sizes.actH,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Palette.mintWash,
                        borderRadius: BorderRadius.circular(Sizes.actH / 2),
                        border: Border.all(color: Palette.mintEdge),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'See all ${widget.past.length} earlier chats',
                            style: Fonts.chip.copyWith(color: Palette.accent),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.expand_more,
                            size: 17,
                            color: Palette.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            Sizes.gutter,
            0,
            Sizes.gutter,
            widget.pad,
          ),
          child: CtaButton(
            label: 'Start asking',
            ready: true,
            onTap: () => widget.onStart(_pick),
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.on,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final bool on;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: title,
      child: Container(
        padding: const EdgeInsets.all(Sizes.cardPad),
        decoration: BoxDecoration(
          color: on ? Palette.mintWash : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: on ? Palette.dot : Palette.line),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? Palette.disc : Colors.transparent,
                border: on
                    ? null
                    : Border.all(color: Palette.track, width: 1.6),
              ),
              child: on
                  ? Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Palette.orb,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Fonts.rowTitle),
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    style: Fonts.rowSub.copyWith(
                      color: on ? Palette.accent : Palette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({
    required this.pick,
    required this.open,
    required this.people,
    required this.waiting,
    required this.onToggle,
    required this.onPick,
  });

  final Subject pick;
  final bool open;
  final List<Member> people;
  final List<Member> waiting;
  final VoidCallback onToggle;
  final ValueChanged<Member> onPick;

  @override
  Widget build(BuildContext context) {
    final Member? m = pick.member;

    return Container(
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: m != null ? Palette.ink : Palette.line),
      ),
      child: Column(
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(Sizes.cardPad - 2),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: m == null
                          ? Palette.sand.withValues(alpha: 0.5)
                          : Tints.of(0, m.presence).face,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      m?.initial ?? '?',
                      style: Fonts.person.copyWith(
                        fontSize: 15,
                        color: m == null ? Palette.inkFaint : Palette.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          m?.name ?? 'Choose someone',
                          style: m == null
                              ? Fonts.rowTitle.copyWith(color: Palette.inkMuted)
                              : Fonts.rowTitle,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          m == null ? 'One person, privately' : pick.line,
                          style: Fonts.rowSub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: Palette.inkFaint,
                  ),
                ],
              ),
            ),
          ),
          if (open) ...<Widget>[
            const ColoredBox(
              color: Palette.line,
              child: SizedBox(height: 1, width: double.infinity),
            ),
            for (int i = 0; i < people.length; i++)
              _Person(
                member: people[i],
                index: i,
                on: people[i] == m,
                onTap: () => onPick(people[i]),
              ),
            for (final Member w in waiting)
              _Person(member: w, index: 3, on: false, onTap: null),
          ],
        ],
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({
    required this.member,
    required this.index,
    required this.on,
    required this.onTap,
  });

  final Member member;
  final int index;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool live = onTap != null;
    final Tint tint = Tints.of(index, member.presence);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        color: on ? Palette.mintWash : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: <Widget>[
            Opacity(
              opacity: live ? 1 : 0.45,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.face,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  member.initial,
                  style: Fonts.person.copyWith(fontSize: 14, color: tint.ink),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.name,
                    style: Fonts.rowTitle.copyWith(
                      fontSize: 15.5,
                      color: live ? Palette.ink : Palette.inkFaint,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    live
                        ? '${member.kin.label} · ${member.city ?? ''} · '
                              'connected'
                        : '${member.kin.label} · invite not accepted',
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
