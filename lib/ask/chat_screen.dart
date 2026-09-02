import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../family/invite.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'conversation.dart';
import 'reach.dart';
import 'widgets/ask_dock.dart';
import 'widgets/chat_bits.dart';
import 'widgets/person_menu.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chat,
    required this.people,
    required this.pad,
    required this.onSwitch,
    required this.onHistory,
  });

  final Chat chat;
  final List<Member> people;
  final double pad;
  final ValueChanged<Subject> onSwitch;
  final VoidCallback onHistory;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scroll = ScrollController();

  bool _busy = false;
  String _note = '';
  int _fresh = 0;
  bool _away = false;

  Chat get _chat => widget.chat;
  Subject get _who => _chat.subject;
  List<Turn> get _turns => _chat.turns;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_watch);
    final String? seed = _chat.seedText;
    if (seed != null) {
      final Attachment? file = _chat.seedFile;
      _chat
        ..seedText = null
        ..seedFile = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(seed, file));
    }
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_watch)
      ..dispose();
    super.dispose();
  }

  void _watch() {
    if (!_scroll.hasClients) return;
    final bool away = _scroll.offset < _scroll.position.maxScrollExtent - 140;
    if (away == _away) return;
    setState(() {
      _away = away;
      if (!away) _fresh = 0;
    });
  }

  void _toBottom() {
    setState(() => _fresh = 0);
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _send(String text, Attachment? file) async {
    if (text.isEmpty || _busy) return;
    HapticFeedback.selectionClick();
    final Attachment? keep = file != null && file.ok ? file : null;

    setState(() {
      _turns.add(Turn.mine(text: text, file: keep));
      _busy = true;
      _note = _who.family
          ? 'Reading the family check-ins…'
          : 'Reading ${_who.member!.kin.owns} check-ins…';
      if (_away) _fresh++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_away) _toBottom();
    });

    await Future<void>.delayed(const Duration(milliseconds: 1900));
    if (!mounted) return;

    setState(() {
      _turns.add(Turn.theirs(_reply(text)));
      _busy = false;
      if (_away) _fresh++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_away) _toBottom();
    });
  }

  Answer _reply(String q) {
    final Member? m = _who.member;
    if (m == null) {
      return const Answer(
        text:
            'Everyone has checked in this week. Nanna was the quietest, '
            'with two short notes and no voice letters.',
        source: 'From this week of check-ins across your circle',
        share: 'Tell the family',
      );
    }
    return Answer(
      text:
          '${m.name} seems well. A quiet morning, and ${m.kin.lower} mentioned '
          'wanting to visit the temple this weekend. '
          '${m.kin.their} appointment is Friday at 4:30 pm.',
      source: 'From ${m.kin.owns} check-in today and ${m.kin.owns} calendar',
      call: 'Call ${m.name}',
      share: 'Tell the family',
    );
  }

  List<String> get _next => _who.family
      ? <String>[
          'Who needs me this week?',
          'Has anyone missed a check-in?',
          'What is coming up?',
        ]
      : <String>[
          'What did ${_who.member!.kin.lower} say this afternoon?',
          'How has ${_who.member!.kin.owns} week been?',
          'Is anything coming up?',
        ];

  Future<void> _call() async {
    final Member? m = _who.member;
    if (m == null) return;
    await Reach.open(context, m);
  }

  Future<void> _share() async {
    final Member? m = _who.member;
    await Invite.send(
      name: m?.name ?? 'the family',
      kin: m?.kin ?? widget.people.first.kin,
      link: 'https://closeeye.app/s/${_chat.opened.millisecondsSinceEpoch}',
    );
  }

  Future<void> _pickPerson() async {
    final Subject? next = await openPersonMenu(
      context,
      people: widget.people,
      current: _who,
    );
    if (next == null || !mounted) return;
    if (next.same(_who)) return;
    widget.onSwitch(next);
  }

  @override
  Widget build(BuildContext context) {
    final bool blank = _turns.isEmpty && !_busy;
    final bool typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Column(
      children: <Widget>[
        _Header(who: _who, onPick: _pickPerson, onHistory: widget.onHistory),
        Expanded(
          child: Stack(
            children: <Widget>[
              ListView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  Sizes.blockGap,
                  Sizes.gutter,
                  Sizes.blockGap,
                ),
                children: <Widget>[if (blank) ..._intro() else ..._thread()],
              ),
              if (_away)
                Positioned(
                  right: Sizes.gutter,
                  bottom: 12,
                  child: JumpButton(fresh: _fresh, onTap: _toBottom),
                ),
            ],
          ),
        ),
        if (!blank && !typing) ...<Widget>[
          AskNext(items: _next, onPick: (String s) => _send(s, null)),
          const SizedBox(height: Sizes.stackGap),
        ],
        Padding(
          padding: EdgeInsets.fromLTRB(
            Sizes.gutter,
            0,
            Sizes.gutter,
            widget.pad,
          ),
          child: AskDock(
            hint: _turns.isEmpty
                ? 'Ask, or hold to speak'
                : 'Ask something else',
            busy: _busy,
            onSubmit: _send,
          ),
        ),
      ],
    );
  }

  List<Widget> _intro() {
    final Member? m = _who.member;
    return <Widget>[
      Container(
        padding: const EdgeInsets.all(Sizes.cardPad),
        decoration: BoxDecoration(
          color: Palette.field,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: Palette.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Palette.dot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  m == null
                      ? 'WHAT THEY SHARE'
                      : 'WHAT ${m.kin.they.toUpperCase()} SHARES',
                  style: Fonts.stamp,
                ),
              ],
            ),
            const SizedBox(height: Sizes.labelGap + 2),
            Text(
              m == null
                  ? 'Check-ins, voice letters, and the dates everyone has put '
                        'in their calendars.'
                  : 'Daily check-ins, voice letters, and the dates '
                        '${m.kin.lower} has put in ${m.kin.owns} calendar.',
              style: Fonts.body.copyWith(fontSize: 16, color: Palette.accent),
            ),
          ],
        ),
      ),
      const SizedBox(height: Sizes.headlineGap),
      Row(
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Palette.dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Text('TODAY YOU MIGHT ASK', style: Fonts.stamp),
        ],
      ),
      const SizedBox(height: Sizes.stackGap),
      for (final String s in _seeds()) ...<Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _send(s, null),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    s,
                    style: Fonts.rowTitle.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Palette.accent,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  size: 17,
                  color: Palette.accent,
                ),
              ],
            ),
          ),
        ),
        const ColoredBox(
          color: Palette.line,
          child: SizedBox(height: 1, width: double.infinity),
        ),
      ],
    ];
  }

  List<String> _seeds() {
    final Member? m = _who.member;
    if (m == null) {
      return <String>[
        'Who needs me this week?',
        'Has anyone missed a check-in?',
        'What is coming up for everyone?',
        'Is anyone unusually quiet?',
      ];
    }
    return <String>[
      'What did ${m.kin.lower} say this afternoon?',
      'How has ${m.kin.owns} week been?',
      'Is anything coming up for ${m.kin.obj}?',
      'Should someone look in on ${m.kin.obj}?',
    ];
  }

  List<Widget> _thread() {
    final List<Widget> out = <Widget>[];
    final String? from = _chat.origin;
    if (from != null) {
      out
        ..add(Center(child: Text('JUST NOW · $from', style: Fonts.stamp)))
        ..add(const SizedBox(height: Sizes.blockGap));
    }
    for (int i = 0; i < _turns.length; i++) {
      final Turn t = _turns[i];
      if (i > 0) out.add(const SizedBox(height: Sizes.blockGap));
      if (t.mine) {
        out.add(MineBubble(turn: t));
      } else {
        out.add(AnswerBlock(answer: t.answer!, onCall: _call, onShare: _share));
      }
    }
    if (_busy) {
      out
        ..add(const SizedBox(height: Sizes.blockGap))
        ..add(Thinking(note: _note));
    }
    return out;
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.who,
    required this.onPick,
    required this.onHistory,
  });

  final Subject who;
  final VoidCallback onPick;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPick,
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Palette.field,
                  borderRadius: BorderRadius.circular(Sizes.actRadius + 2),
                  border: Border.all(color: Palette.line),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: who.family ? Palette.disc : Palette.mintFace,
                        shape: BoxShape.circle,
                      ),
                      child: who.family
                          ? Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Palette.orb,
                                shape: BoxShape.circle,
                              ),
                            )
                          : Text(
                              who.initial,
                              style: Fonts.person.copyWith(fontSize: 15),
                            ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            who.title,
                            style: Fonts.rowTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Palette.dot,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Private to your circle',
                                style: Fonts.rowSub.copyWith(
                                  color: Palette.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.expand_more,
                      size: 18,
                      color: Palette.inkFaint,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: Sizes.rowGap),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onHistory,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.field,
                borderRadius: BorderRadius.circular(Sizes.actRadius + 2),
                border: Border.all(color: Palette.line),
              ),
              child: const Icon(
                Icons.schedule_rounded,
                size: 20,
                color: Palette.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
