import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../family/add_sheet.dart';
import '../family/invite.dart';
import '../setup/profile.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import '../voice/voice_sheet.dart';
import 'member.dart';
import 'presence.dart';
import 'plan_sheet.dart';
import 'signal.dart';
import 'widgets/coming_card.dart';
import 'widgets/demo_tap.dart';
import 'widgets/people_row.dart';
import 'widgets/signal_card.dart';
import 'widgets/space_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.pad,
    required this.onChanged,
    required this.onAsk,
    required this.onSeedUser,
    required this.onSeedElder,
  });

  final Profile profile;
  final double pad;
  final VoidCallback onChanged;
  final ValueChanged<Member?> onAsk;

  /// Demo affordances on the avatar: two taps fills this side with sample
  /// people, three taps opens the app as the person being looked after.
  final VoidCallback onSeedUser;
  final VoidCallback onSeedElder;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _days = <String>[
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];
  static const List<String> _months = <String>[
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  Profile get _p => widget.profile;
  List<Member> get _members => _p.members;
  List<Signal> get _signals => _p.signals;
  List<Note> get _notes => _p.notes;

  String get _first {
    final String n = _p.name.trim();
    return n.isEmpty ? 'there' : n.split(' ').first;
  }

  String get _part {
    final int h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  String get _stamp {
    final DateTime n = DateTime.now();
    return '${_days[n.weekday - 1]} ${n.day} ${_months[n.month - 1]} · '
        '${_part.toUpperCase()}';
  }

  Member? get _lead {
    for (final Member m in _members) {
      if (m.hasLetter) return m;
    }
    return _members.isEmpty ? null : _members.first;
  }

  String get _summary {
    if (_members.isEmpty) return 'Your space is ready · no one added yet';
    final int n = _members.length;
    final String who = n == 1 ? '1 person' : '$n people';
    final int live = _members.where((Member m) => m.presence.isLive).length;
    if (live == 0) return '$who in your space · none active yet';
    return '$who in your space · $live active today';
  }

  Future<void> _add() async {
    HapticFeedback.selectionClick();
    final Member? m = await openAddSheet(context, _p.dial);
    if (m == null || !mounted) return;
    setState(() => _members.add(m));
  }

  Future<void> _again(Member m) async {
    HapticFeedback.selectionClick();
    await Invite.send(name: m.name, kin: m.kin, link: m.link);
  }

  Future<void> _listen(Member m) async {
    HapticFeedback.selectionClick();
    final VoiceResult? sent = await openVoiceSheet(
      context,
      member: m,
      you: _first,
    );
    if (sent == null || !mounted) return;
    setState(() {
      m
        ..letterPath = sent.path
        ..letter = sent.length
        ..letterAgo = 'just now'
        ..brief = null;
      _notes.insert(
        0,
        Note(
          icon: Icons.graphic_eq_rounded,
          text: 'You replied to ${m.name}',
          when: 'just now',
        ),
      );
    });
  }

  Future<void> _act(Signal s) async {
    HapticFeedback.selectionClick();
    if (s.plan == null) {
      setState(() => _signals.remove(s));
      return;
    }
    final String? picked = await openPlanSheet(context, s);
    if (picked == null || !mounted) return;
    if (picked == 'speak') {
      setState(() => _signals.remove(s));
      widget.onAsk(s.about);
      return;
    }
    setState(() {
      _signals.remove(s);
      _notes.insert(
        0,
        Note(
          icon: Icons.check_rounded,
          text: picked == 'speak'
              ? 'You asked Close Eye to help with ${s.title.toLowerCase()}'
              : '$picked — set up',
          when: 'just now',
        ),
      );
    });
  }

  void _ignore(Signal s) {
    HapticFeedback.selectionClick();
    setState(() => _signals.remove(s));
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final Member? lead = _lead;
    final bool bare = _signals.isEmpty && _notes.isEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        Sizes.gutter,
        Sizes.stepGapY,
        Sizes.gutter,
        widget.pad,
      ),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(_stamp, style: Fonts.stamp),
                  const SizedBox(height: Sizes.labelGap + 4),
                  Text('Good $_part,\n$_first', style: Fonts.hello),
                ],
              ),
            ),
            DemoTap(
              onDouble: widget.onSeedUser,
              onTriple: widget.onSeedElder,
              child: Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.disc,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _first[0].toUpperCase(),
                  style: Fonts.person.copyWith(
                    fontSize: 19,
                    color: Palette.orb,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sizes.titleGap + 6),
        Text(_summary, style: Fonts.lead),
        const SizedBox(height: Sizes.blockGap),
        PeopleRow(you: _first, members: _members, onAdd: _add),
        const SizedBox(height: Sizes.blockGap),
        if (lead == null)
          SpacePanel.blank(onAdd: _add)
        else if (lead.hasLetter)
          SpacePanel.letter(m: lead, onListen: () => _listen(lead))
        else
          SpacePanel.waiting(m: lead, now: now, onInvite: () => _again(lead)),
        const SizedBox(height: Sizes.blockGap + 6),
        Text(
          bare ? 'WHAT WILL SHOW UP HERE' : 'WORTH KNOWING TODAY',
          style: Fonts.stamp,
        ),
        const SizedBox(height: Sizes.blockGap - 6),
        if (bare) ...<Widget>[
          ComingCard(
            title: lead == null
                ? 'Their check-ins'
                : '${lead.kin.their} check-ins',
            body: lead == null
                ? 'A quiet "I\'m well" — nothing more, unless they want'
                : 'A quiet "I\'m well" — nothing more, unless '
                      '${lead.kin.lower} ${lead.kin.wants}',
          ),
          const SizedBox(height: Sizes.stackGap),
          ComingCard(
            title: lead == null ? 'Things worth noticing' : 'Voice letters',
            body: lead == null
                ? 'Birthdays, changes in routine, gentle observations'
                : 'Recorded when ${lead.kin.lower} '
                      '${lead.kin.feels} like talking',
          ),
        ],
        for (final Signal s in _signals) ...<Widget>[
          SignalCard(
            signal: s,
            onAccept: () => _act(s),
            onDismiss: () => _ignore(s),
          ),
          const SizedBox(height: Sizes.stackGap),
        ],
        if (_notes.isNotEmpty) ...<Widget>[
          const SizedBox(height: Sizes.stackGap),
          for (final Note n in _notes) ...<Widget>[
            const ColoredBox(
              color: Palette.line,
              child: SizedBox(height: 1, width: double.infinity),
            ),
            NoteRow(note: n),
          ],
        ],
        if (lead != null && !lead.joined) ...<Widget>[
          const SizedBox(height: Sizes.blockGap),
          Row(
            children: <Widget>[
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: Palette.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Invite sent to ${lead.name}',
                  style: Fonts.lead.copyWith(color: Palette.inkSoft),
                ),
              ),
              Text(lead.ago(now), style: Fonts.count),
            ],
          ),
        ],
      ],
    );
  }
}
