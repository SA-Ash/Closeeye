import '../auth/config.dart';
import '../auth/identity.dart';
import '../space/member.dart';
import '../ask/conversation.dart';
import '../letters/letter.dart';
import '../elder/invitation.dart';
import '../family/space.dart';
import '../space/signal.dart';
import '../you/membership.dart';
import '../you/prefs.dart';

class Profile {
  Profile({required this.identity})
    : name = identity.name ?? '',
      phone = identity.phone ?? '',
      dial = identity.dial ?? Auth.dialCode;

  final Identity identity;

  String name;
  String phone;
  String dial;
  String city = '';

  /// A picture you chose for yourself. Local file path, never uploaded.
  String? photo;

  /// Whether this account is the person being looked after rather than the
  /// person doing the looking. It changes Home and Family, not Letters.
  bool elder = false;

  /// Someone asking to have you in their space, if anyone has.
  Invitation? invite;

  /// How today's check-in was answered, if it has been.
  String? checkedIn;
  String region = '';
  String country = '';
  double? lat;
  double? lon;
  final List<Member> members = <Member>[];

  /// Your own space, then every space you have joined. Index 0 is always
  /// yours and holds [members] itself, so adding someone there is one list.
  final List<Space> spaces = <Space>[];
  int spaceAt = 0;
  final List<Signal> signals = <Signal>[];
  final List<Note> notes = <Note>[];
  final List<Chat> chats = <Chat>[];
  final List<Thread> threads = <Thread>[];
  final List<Visit> visits = <Visit>[];

  /// Choices made on the You tab — appearance, and how Close Eye speaks.
  final Prefs prefs = Prefs();

  /// What covers the whole space, separate from any one person's care plan.
  final Membership membership = Membership();

  String? get email => identity.email;

  String get pretty => phone.length == Auth.phoneLen
      ? '$dial ${phone.substring(0, 5)} ${phone.substring(5)}'
      : '$dial $phone';

  Space get space {
    if (spaces.isEmpty) {
      spaces.add(Space(owner: _first, people: members, mine: true));
    }
    return spaces[spaceAt.clamp(0, spaces.length - 1)];
  }

  Space get own => spaces.isEmpty ? space : spaces.first;

  int get joined => spaces.where((Space s) => !s.mine).length;

  bool get canJoin => joined < Space.joinCap;

  String get _first {
    final String n = name.trim();
    return n.isEmpty ? 'Your' : n.split(' ').first;
  }

  Thread threadFor(Member? m) {
    for (final Thread t in threads) {
      if (t.member == m) return t;
    }
    final Thread made = Thread(member: m, opened: DateTime.now());
    threads.add(made);
    return made;
  }

  int get unread =>
      threads.fold(0, (int a, Thread t) => a + (t.unread > 0 ? 1 : 0));

  /// `Amma, Nanna and Priya` — the people the space is holding, at most
  /// three of them, for a sentence about all of them at once.
  String get circleNames {
    final List<String> live = members
        .where((Member m) => m.joined)
        .take(3)
        .map((Member m) => m.name)
        .toList();
    if (live.isEmpty) return 'Everyone in your space';
    if (live.length == 1) return live.first;
    final String last = live.removeLast();
    return '${live.join(', ')} and $last';
  }

  int get voiceCount => threads.fold(
    0,
    (int a, Thread t) =>
        a + t.posts.where((Letter l) => l.kind == Post.voice).length,
  );

  bool get placed => city.isNotEmpty && region.isNotEmpty && country.isNotEmpty;
}
