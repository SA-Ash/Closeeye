import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ask/ask_intro.dart';
import '../ask/chat_screen.dart';
import '../ask/chats_sheet.dart';
import '../ask/conversation.dart';
import '../ask/reach.dart';
import '../elder/home_screen.dart';
import '../elder/invitation.dart';
import '../elder/invite_screen.dart';
import '../ask/widgets/ask_dock.dart';
import '../family/add_sheet.dart';
import '../family/care.dart';
import '../family/care_screen.dart';
import '../family/family_screen.dart';
import '../family/invite.dart';
import '../family/kin.dart';
import '../family/pay_screen.dart';
import '../family/person_screen.dart';
import '../family/space.dart';
import '../family/space_sheet.dart';
import '../family/starting_screen.dart';
import '../letters/board_screen.dart';
import '../letters/letter.dart';
import '../letters/letters_screen.dart';
import '../letters/pick_sheet.dart';
import '../letters/thread_screen.dart';
import '../letters/widgets/confirm.dart';
import '../setup/profile.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import '../voice/voice_sheet.dart';
import '../you/delete_sheet.dart';
import '../you/edit_screen.dart';
import '../you/membership.dart';
import '../you/membership_screen.dart';
import '../you/policy_screen.dart';
import '../you/renew_screen.dart';
import '../you/restoring_screen.dart';
import '../you/speaks_sheet.dart';
import '../you/support_screen.dart';
import '../you/you_screen.dart';
import 'billing.dart';
import 'demo.dart';
import 'home_screen.dart';
import 'member.dart';
import 'widgets/space_bar.dart';

class SpaceShell extends StatefulWidget {
  const SpaceShell({super.key, required this.profile, this.onSignOut});

  final Profile profile;

  /// Leaves the space entirely — signing out, or closing the account.
  final VoidCallback? onSignOut;

  @override
  State<SpaceShell> createState() => _SpaceShellState();
}

/// Where the care flow has got to for the person currently open.
enum CareView { none, manage, pay, starting }

/// Which screen the You tab is showing.
enum YouView {
  root,
  edit,
  membership,
  renew,
  restoring,
  support,
  privacy,
  terms,
}

class _SpaceShellState extends State<SpaceShell> {
  SpaceTab _tab = SpaceTab.home;
  int? _open;
  Chat? _chat;
  Thread? _thread;
  bool? _board;
  CareView _view = CareView.none;
  PayMode _mode = PayMode.start;
  bool _viaManage = false;
  int _paid = 0;
  YouView _you = YouView.root;
  int _spent = 0;
  PayWay _way = PayWay.upi;
  bool _switching = false;
  bool _reading = false;

  Profile get _p => widget.profile;

  /// Letters, Ask and Home are always about your own space.
  List<Member> get _members => _p.members;

  /// The Family tab follows whichever space you are looking at.
  Space get _space => _p.space;
  List<Member> get _here => _space.people;

  String get _first {
    final String n = _p.name.trim();
    return n.isEmpty ? 'there' : n.split(' ').first;
  }

  Future<void> _add() async {
    HapticFeedback.selectionClick();
    final Member? m = await openAddSheet(context, _p.dial);
    if (m == null || !mounted) return;
    setState(() => _members.add(m));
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
        ..letterLen = _clock(sent.length)
        ..letterAgo = 'just now'
        ..stamp = 'just now'
        ..brief = null
        ..read = false;
    });
  }

  Future<void> _reply(Member m) async {
    HapticFeedback.selectionClick();
    await openVoiceSheet(
      context,
      member: m,
      you: _first,
      start: VoiceMode.reply,
    );
  }

  Future<void> _invite(Member m) async {
    HapticFeedback.selectionClick();
    await Invite.send(name: m.name, kin: m.kin, link: m.link);
  }

  Future<void> _remove(Member m) async {
    final bool waiting = !m.joined;
    final bool go = await askConfirm(
      context,
      title: waiting
          ? "Withdraw ${m.name}'s invitation?"
          : 'Remove ${m.name} from your circle?',
      body: waiting
          ? '${m.kin.their} code stops working and ${m.kin.lower} '
                '${m.kin.plural ? "disappear" : "disappears"} from your space. '
                'You can invite ${m.kin.obj} again any time.'
          : '${m.kin.they} ${m.kin.plural ? "stop" : "stops"} seeing your '
                'space and you stop seeing ${m.kin.owns}. Anything '
                '${m.kin.lower} sent you stays on your phone.',
      keep: 'No, keep',
      go: waiting ? 'Yes, withdraw' : 'Yes, remove',
      foot: waiting
          ? 'Nothing was ever shared with ${m.kin.obj}'
          : '${m.kin.they} ${m.kin.plural ? "are" : "is"} not told — '
                '${m.kin.lower} simply ${m.kin.plural ? "stop" : "stops"} '
                'appearing',
    );
    if (!go || !mounted) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _p.threads.removeWhere((Thread t) => t.member == m);
      _members.remove(m);
      _open = null;
      _board = null;
      _view = CareView.none;
    });
  }

  void _openPay(PayMode mode, {required bool fromManage}) {
    HapticFeedback.selectionClick();
    setState(() {
      _mode = mode;
      _viaManage = fromManage;
      _view = CareView.pay;
    });
  }

  /// The money went through. The plan is live from here, and the person it is
  /// for is told none of it.
  void _settle(Member m, Term term, bool auto) {
    setState(() {
      m.care
        ..term = term
        ..auto = auto
        ..state = CareState.active
        ..until = null
        ..by = null
        ..byRole = null
        ..note = null
        ..renews = careDate(nextCharge(term));
      _paid = m.care.priceOf;
      _view = CareView.starting;
    });
  }

  Future<void> _pause(Member m) async {
    final Kin k = m.kin;
    final DateTime back = nextCharge(Term.monthly);
    final bool go = await askConfirm(
      context,
      title: "Pause ${m.name}'s care?",
      body:
          'Guardian visits stop until you resume, and nothing is charged '
          'while it is paused. ${k.their} check-ins and letters carry on '
          'exactly as they are.',
      keep: 'No, keep it running',
      go: 'Yes, pause',
      foot: '${k.they} is never told',
    );
    if (!go || !mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      m.care
        ..state = CareState.paused
        ..until = careDate(back)
        ..note = null;
      _view = CareView.none;
    });
  }

  Future<void> _cancel(Member m) async {
    final Kin k = m.kin;
    final bool go = await askConfirm(
      context,
      title: "Cancel ${m.name}'s care?",
      body:
          'Guardian visits stop at the end of what you have paid for. '
          '${k.their} check-ins and letters carry on. You can start it again '
          'any time.',
      keep: 'No, keep it',
      go: 'Yes, cancel',
      foot: '${k.they} is never told',
    );
    if (!go || !mounted) return;
    HapticFeedback.heavyImpact();
    setState(() {
      m.care
        ..state = CareState.ended
        ..until = null
        ..renews = careDate(DateTime.now());
      _view = CareView.none;
    });
  }

  /// A Guardian visit is part of a care plan. Someone already covered goes
  /// to the plan; someone who is not is offered one.
  void _guardian(Member m) {
    HapticFeedback.selectionClick();
    if (m.care.mine) {
      setState(() => _view = CareView.manage);
      return;
    }
    _openPay(PayMode.start, fromManage: false);
  }

  Future<void> _switchSpace() async {
    setState(() => _switching = true);
    final SpacePick? picked = await openSpaceSheet(context, _p);
    if (!mounted) return;
    setState(() => _switching = false);
    if (picked == null) return;

    if (picked.join) {
      await _joinSpace();
      return;
    }
    if (picked.index == _p.spaceAt) return;
    HapticFeedback.selectionClick();
    setState(() {
      _p.spaceAt = picked.index;
      _open = null;
      _board = null;
      _view = CareView.none;
    });
  }

  Future<void> _joinSpace() async {
    if (!_p.canJoin) return;
    final Member? made = await openAddSheet(context, _p.dial);
    if (made == null || !mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _p.spaces.add(
        Space(
          owner: made.name.split(' ').first,
          note: made.city == null ? null : 'Joined from ${made.city}',
          people: <Member>[made],
        ),
      );
      _p.spaceAt = _p.spaces.length - 1;
      _open = null;
    });
  }

  /// A guest can leave a space or report it. They cannot remove anyone from
  /// it — that is the owner's to do.
  Future<void> _guestMenu(Member m) async {
    HapticFeedback.selectionClick();
    final bool go = await askConfirm(
      context,
      title: 'Leave ${_space.owner}’s space?',
      body:
          'You stop seeing who is present and can no longer write here. '
          '${_space.owner} is not told, and you can rejoin with a code.',
      keep: 'No, stay',
      go: 'Yes, leave',
      foot: 'Nothing of yours is deleted',
    );
    if (!go || !mounted) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _p.spaces.remove(_space);
      _p.spaceAt = 0;
      _open = null;
      _board = null;
      _view = CareView.none;
    });
  }

  /// Demo affordances. Two taps on the avatar fills the family side with
  /// sample people; three opens the app as the person being looked after.
  /// Wire these to the real signal — account kind — when there is one.
  void _seedUser() => _seed(elder: false);

  void _seedElder() => _seed(elder: true);

  void _seed({required bool elder}) {
    HapticFeedback.heavyImpact();
    setState(() {
      _p
        ..elder = false
        ..invite = null
        ..checkedIn = null;
      if (elder) {
        Demo.elder(_p);
      } else {
        Demo.fill(_p);
      }
      _tab = SpaceTab.home;
      _open = null;
      _board = null;
      _thread = null;
      _chat = null;
      _reading = false;
      _view = CareView.none;
      _you = YouView.root;
    });
  }

  void _checkIn(String how) {
    setState(() => _p.checkedIn = how);
  }

  /// Their own words instead of a button — the same recorder, addressed to
  /// everyone who has joined.
  Future<void> _speakCheckIn() async {
    HapticFeedback.selectionClick();
    await _record();
  }

  void _answer(Invitation ask, Asked how) {
    setState(() {
      ask.state = how;
      _reading = false;
      if (how == Asked.accepted) {
        _p.spaces.add(
          Space(owner: ask.from, note: ask.relation, people: <Member>[]),
        );
      }
    });
  }

  /// A letter with no recipient yet: record first, choose after, or the
  /// other way round.
  Future<void> _record() async {
    HapticFeedback.selectionClick();
    final VoiceResult? made = await openVoiceSheet(
      context,
      you: _first,
      start: VoiceMode.compose,
      people: _members,
    );
    if (made == null || !mounted) return;

    final Member? to = made.to?.member;
    setState(() {
      final Thread t = _p.threadFor(to);
      t.posts.add(
        Letter(
          kind: Post.voice,
          mine: true,
          at: DateTime.now(),
          length: made.length,
        ),
      );
      _thread = t;
      _tab = SpaceTab.letters;
    });
  }

  Future<void> _startLetter() async {
    HapticFeedback.selectionClick();
    final PickResult? picked = await openPickSheet(context, _members);
    if (picked == null || !mounted) return;
    if (picked.fresh) {
      final Member? m = await openAddSheet(context, _p.dial);
      if (m == null || !mounted) return;
      setState(() {
        _members.add(m);
        final Thread t = _p.threadFor(m);
        final String? note = m.note;
        if (note != null) {
          t.posts.add(
            Letter(kind: Post.text, mine: true, at: DateTime.now(), text: note),
          );
          t.inviteUsed = true;
        }
        _thread = t;
      });
      return;
    }
    setState(() => _thread = _p.threadFor(picked.member));
  }

  @override
  Widget build(BuildContext context) {
    final double safe = math.max(
      Sizes.bottomPad,
      MediaQuery.viewPaddingOf(context).bottom + 8,
    );
    final double keys = MediaQuery.viewInsetsOf(context).bottom;
    final bool typing = keys > 0;
    final double navRoom = Sizes.navH + Sizes.orbRise + safe + 24;
    final bool onHome = _tab == SpaceTab.home;
    final double pad = typing
        ? 10
        : onHome
        ? navRoom + Sizes.askH + 16
        : navRoom;

    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(_p.prefs.textScale)),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Palette.canvas,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Palette.canvas,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: <Widget>[
                AnimatedSwitcher(
                  duration: Motion.handoff,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  child: KeyedSubtree(
                    key: ValueKey<String>(
                      '$_tab-${_p.spaceAt}-${_open ?? -1}-$_view-'
                      '${_board ?? ''}-$_you-${_chat?.opened}',
                    ),
                    child: _body(pad),
                  ),
                ),
                if (onHome)
                  Positioned(
                    left: Sizes.gutter,
                    right: Sizes.gutter,
                    bottom: typing
                        ? safe
                        : safe + Sizes.navH + Sizes.orbRise + Sizes.stackGap,
                    child: AskDock(
                      hint: _askHint,
                      busy: false,
                      onSubmit: _fromHome,
                    ),
                  ),
                if (!typing)
                  Positioned(
                    left: Sizes.gutter - 8,
                    right: Sizes.gutter - 8,
                    bottom: safe,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SpaceNav(
                          tab: _tab,
                          unread: _p.unread,
                          onTab: (SpaceTab t) => setState(() {
                            _tab = t;
                            _open = null;
                            _board = null;
                            _thread = null;
                            _view = CareView.none;
                            _you = YouView.root;
                          }),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _askHint {
    if (_members.isEmpty) return 'Ask what Close Eye can do…';
    if (_members.any((Member m) => m.joined)) return 'Ask Close Eye anything…';
    return 'Ask about caring for ${_members.first.name}…';
  }

  Widget _body(double pad) {
    switch (_tab) {
      case SpaceTab.home:
        if (_p.elder) {
          final Invitation? ask = _p.invite;
          if (_reading && ask != null) {
            return InviteScreen(
              invite: ask,
              pad: pad,
              onAccept: () => _answer(ask, Asked.accepted),
              onDecline: () => _answer(ask, Asked.declined),
            );
          }
          return ElderHome(
            profile: _p,
            pad: pad,
            onCheckIn: _checkIn,
            onSpeak: _speakCheckIn,
            onOpenInvite: () => setState(() => _reading = true),
            onListen: _listen,
            onWrite: _reply,
            onSeedUser: _seedUser,
            onSeedElder: _seedElder,
          );
        }
        return HomeScreen(
          profile: _p,
          pad: pad,
          onChanged: _refresh,
          onAsk: _askAbout,
          onSeedUser: _seedUser,
          onSeedElder: _seedElder,
        );
      case SpaceTab.family:
        final int? i = _open;
        if (i != null && i < _here.length) {
          final Member m = _here[i];
          switch (_view) {
            case CareView.manage:
              return CareScreen(
                member: m,
                index: i,
                pad: pad,
                onBack: () => setState(() => _view = CareView.none),
                onPay: (PayMode mode) => _openPay(mode, fromManage: true),
                onPause: () => _pause(m),
                onCancel: () => _cancel(m),
              );
            case CareView.pay:
              return PayScreen(
                member: m,
                mode: _mode,
                pad: pad,
                onBack: () => setState(
                  () => _view = _viaManage ? CareView.manage : CareView.none,
                ),
                onPaid: (Term term, bool auto) => _settle(m, term, auto),
              );
            case CareView.starting:
              return StartingScreen(
                member: m,
                mode: _mode,
                paid: _paid,
                pad: pad,
                email: _p.identity.email,
                onDone: () => setState(() => _view = CareView.none),
              );
            case CareView.none:
              break;
          }
          final bool? board = _board;
          if (board != null) {
            return BoardScreen(
              member: m,
              thread: _p.threadFor(m),
              pad: pad,
              reports: board,
              onBack: () => setState(() => _board = null),
            );
          }
          return PersonScreen(
            member: m,
            index: i,
            pad: pad,
            guest: !_space.mine,
            elder: _p.elder,
            role: _space.role,
            onBack: () => setState(() => _open = null),
            onListen: () => _listen(m),
            onReply: () => _reply(m),
            onAsk: () => _askAbout(m),
            onInvite: () => _invite(m),
            onDrop: () => _remove(m),
            onCall: () => Reach.open(context, m),
            onMore: () => _guestMenu(m),
            onBoard: (bool r) => setState(() => _board = r),
            onManage: () => setState(() => _view = CareView.manage),
            onPay: (PayMode mode) => _openPay(mode, fromManage: false),
            onGuardian: () => _guardian(m),
            memories: _p.threadFor(m).memories.length,
            reports: _p.threadFor(m).docs.length,
          );
        }
        return FamilyScreen(
          space: _space,
          pad: pad,
          switching: _switching,
          onSwitch: _switchSpace,
          elder: _p.elder,
          invite: _p.invite,
          onClearNote: () => setState(() => _p.invite?.noted = true),
          onAdd: _add,
          onOpen: (int k) => setState(() => _open = k),
          onListen: _listen,
          onReply: _reply,
        );
      case SpaceTab.ask:
        final Chat? c = _chat;
        if (c == null) {
          return AskIntro(
            people: _members,
            past: _p.chats,
            pad: pad,
            onStart: _startChat,
            onResume: (Chat old) => setState(() => _chat = old),
          );
        }
        return ChatScreen(
          key: ValueKey<Chat>(c),
          chat: c,
          people: _members,
          pad: pad,
          onSwitch: _startChat,
          onHistory: _history,
        );
      case SpaceTab.letters:
        final Thread? open = _thread;
        if (open != null) {
          return ThreadScreen(
            thread: open,
            index: _members.indexOf(open.member ?? _members.first),
            pad: pad,
            onBack: () => setState(() => _thread = null),
            onProfile: () {},
            onWipe: () => setState(() => _thread = null),
          );
        }
        return LettersScreen(
          threads: _p.threads,
          people: _members,
          pad: pad,
          onOpen: (Thread t) => setState(() {
            t.unread = 0;
            _thread = t;
          }),
          onStart: _startLetter,
          onRecord: _record,
        );
      case SpaceTab.you:
        return _youBody(pad);
    }
  }

  Widget _youBody(double pad) {
    switch (_you) {
      case YouView.edit:
        return EditScreen(
          profile: _p,
          pad: pad,
          onBack: () => setState(() => _you = YouView.root),
          onSaved: () => setState(() => _you = YouView.root),
        );
      case YouView.membership:
        return MembershipScreen(
          profile: _p,
          pad: pad,
          elder: _p.elder,
          onBack: () => setState(() => _you = YouView.root),
          onRenew: () => setState(() => _you = YouView.renew),
          onCancel: _endMembership,
        );
      case YouView.renew:
        return RenewScreen(
          membership: _p.membership,
          pad: pad,
          onBack: () => setState(() => _you = YouView.membership),
          onPaid: _renewed,
        );
      case YouView.restoring:
        return RestoringScreen(
          names: _p.circleNames,
          paid: _spent,
          way: _way,
          pad: pad,
          email: _p.email,
          onDone: () => setState(() => _you = YouView.root),
        );
      case YouView.support:
        return SupportScreen(
          pad: pad,
          onBack: () => setState(() => _you = YouView.root),
        );
      case YouView.privacy:
      case YouView.terms:
        return PolicyScreen(
          doc: _you == YouView.privacy ? privacyDoc : termsDoc,
          pad: pad,
          onBack: () => setState(() => _you = YouView.root),
        );
      case YouView.root:
        return YouScreen(
          profile: _p,
          pad: pad,
          onEdit: () => setState(() => _you = YouView.edit),
          onMembership: () => setState(() => _you = YouView.membership),
          onSpeaks: _speaks,
          onSupport: () => setState(() => _you = YouView.support),
          onPrivacy: () => setState(() => _you = YouView.privacy),
          onTerms: () => setState(() => _you = YouView.terms),
          onSignOut: _signOut,
          onDelete: _deleteAccount,
          onChanged: _refresh,
        );
    }
  }

  Future<void> _speaks() async {
    HapticFeedback.selectionClick();
    await openSpeaksSheet(context, _p.prefs, _refresh);
    if (mounted) setState(() {});
  }

  /// Paid again — the space comes back with everyone and everything in it.
  void _renewed(Term term, PayWay way) {
    setState(() {
      _p.membership
        ..term = term
        ..standing = Standing.active
        ..renews = careDate(nextCharge(term));
      _spent = _p.membership.priceOf;
      _way = way;
      _you = YouView.restoring;
    });
  }

  Future<void> _endMembership() async {
    final bool go = await askConfirm(
      context,
      title: 'Cancel your membership?',
      body:
          'Guardian visits stop and daily check-ins pause at the end of '
          'what you have paid for. Nothing is deleted — everyone stays, and '
          'every letter is kept until you come back.',
      keep: 'No, keep it',
      go: 'Yes, cancel',
      foot: 'No one in your space is told',
    );
    if (!go || !mounted) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _p.membership
        ..standing = Standing.ended
        ..freeUntil = careDate(DateTime.now())
        ..renews = null;
      _you = YouView.root;
    });
  }

  Future<void> _signOut() async {
    final bool go = await askConfirm(
      context,
      title: 'Sign out?',
      body:
          'Your space, your people and every letter stay exactly as they '
          'are. Sign back in whenever you like.',
      keep: 'No, stay',
      go: 'Yes, sign out',
    );
    if (!go || !mounted) return;
    HapticFeedback.mediumImpact();
    widget.onSignOut?.call();
  }

  Future<void> _deleteAccount() async {
    HapticFeedback.selectionClick();
    final bool go = await openDeleteSheet(
      context,
      people: _p.circleNames,
      voice: _p.voiceCount,
    );
    if (!go || !mounted) return;
    setState(() {
      _p.members.clear();
      _p.threads.clear();
      _p.signals.clear();
      _p.notes.clear();
      _p.chats.clear();
    });
    widget.onSignOut?.call();
  }

  void _fromHome(String text, Attachment? file) {
    HapticFeedback.selectionClick();
    final Chat? live = _chat;
    if (live != null && live.turns.isNotEmpty && !_p.chats.contains(live)) {
      _p.chats.insert(0, live);
    }
    setState(() {
      _chat =
          Chat(
              subject: const Subject.family(),
              opened: DateTime.now(),
              origin: 'FROM HOME',
            )
            ..seedText = text
            ..seedFile = file;
      _tab = SpaceTab.ask;
    });
  }

  void _askAbout(Member? m) {
    _startChat(m == null ? const Subject.family() : Subject(m));
    setState(() => _tab = SpaceTab.ask);
  }

  void _startChat(Subject who) {
    HapticFeedback.selectionClick();
    final Chat? live = _chat;
    if (live != null && live.turns.isNotEmpty && !_p.chats.contains(live)) {
      _p.chats.insert(0, live);
    }
    setState(() => _chat = Chat(subject: who, opened: DateTime.now()));
  }

  Future<void> _history() async {
    final Chat? picked = await openChatsSheet(context, _p.chats);
    if (picked == null || !mounted) return;
    setState(() => _chat = picked);
  }

  static String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  void _refresh() => setState(() {});
}
