import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ask/conversation.dart';
import '../ask/widgets/ask_dock.dart';
import '../family/widgets/bits.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'letter.dart';
import 'photo_view.dart';
import 'widgets/confirm.dart';
import 'widgets/letter_bits.dart';

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({
    super.key,
    required this.thread,
    required this.index,
    required this.pad,
    required this.onBack,
    required this.onProfile,
    required this.onWipe,
  });

  final Thread thread;
  final int index;
  final double pad;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final VoidCallback onWipe;

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  Letter? _picked;
  Letter? _replying;
  Letter? _playing;

  Thread get _t => widget.thread;

  bool get _locked => _t.waiting && _t.inviteUsed;

  void _post(String text, Attachment? file) {
    HapticFeedback.selectionClick();
    setState(() {
      if (file != null) {
        _t.posts.add(
          Letter(
            kind: file.kind == Kind.image
                ? Post.photo
                : file.kind == Kind.clip
                ? Post.voice
                : Post.doc,
            mine: true,
            at: DateTime.now(),
            title: file.name,
            meta: file.meta,
            path: file.path,
            length: const Duration(seconds: 12),
          ),
        );
      }
      if (text.isNotEmpty) {
        _t.posts.add(
          Letter(
            kind: Post.text,
            mine: true,
            at: DateTime.now(),
            text: text,
            reply: _replying,
          ),
        );
      }
      _replying = null;
      if (_t.waiting) _t.inviteUsed = true;
    });
  }

  Future<void> _menu() async {
    final String? out = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Palette.canvas,
      barrierColor: Palette.ink.withValues(alpha: 0.4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) => _Menu(muted: _t.muted),
    );
    if (out == null || !mounted) return;
    if (out == 'mute') {
      setState(() => _t.muted = !_t.muted);
      return;
    }
    if (out == 'wipe') await _confirmWipe();
  }

  Future<void> _confirmWipe() async {
    final Member? m = _t.member;
    final int n = _t.voices.length;
    final String kept = m == null
        ? ''
        : _t.waiting
        ? ' ${m.kin.their} invitation still stands.'
        : ' ${m.name} stays in your family.';
    final String held = n == 0
        ? 'Everything shared here'
        : m == null
        ? '$n voice letters and everything shared here'
        : '${m.kin.their} $n voice letters and everything shared here';

    final bool go = await askConfirm(
      context,
      title: 'Delete this chat?',
      body: '$held will be removed from your phone.$kept',
      keep: 'No, keep it',
      go: 'Yes, delete',
    );
    if (!go || !mounted) return;
    _t.posts.clear();
    widget.onWipe();
  }

  void _act(String what) {
    final Letter? l = _picked;
    if (l == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      switch (what) {
        case 'star':
          l.starred = !l.starred;
        case 'pin':
          l.pinned = !l.pinned;
        case 'reply':
          _replying = l;
        case 'drop':
          _t.posts.remove(l);
        case 'forward':
          _t.posts.add(
            Letter(
              kind: l.kind,
              mine: true,
              at: DateTime.now(),
              text: l.text,
              title: l.title,
              meta: l.meta,
              path: l.path,
              length: l.length,
            ),
          );
      }
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Letter? sel = _picked;

    return Column(
      children: <Widget>[
        if (sel != null)
          _SelBar(
            post: sel,
            onDo: _act,
            onClose: () => setState(() => _picked = null),
          )
        else
          _Head(
            thread: _t,
            index: widget.index,
            onBack: widget.onBack,
            onProfile: widget.onProfile,
            onMenu: _menu,
          ),
        if (_t.waiting) const _InviteNote(),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              Sizes.gutter,
              Sizes.blockGap,
              Sizes.gutter,
              Sizes.blockGap,
            ),
            children: <Widget>[
              if (_t.posts.isNotEmpty) const DayMark(label: 'TODAY'),
              for (final Letter l in _t.posts) ...<Widget>[
                _Row(
                  post: l,
                  thread: _t,
                  index: widget.index,
                  playing: _playing == l,
                  onPlay: () =>
                      setState(() => _playing = _playing == l ? null : l),
                  onHold: () => setState(() => _picked = l),
                  onOpen: () => openPhoto(context, l, _act),
                ),
                const SizedBox(height: Sizes.stackGap),
              ],
            ],
          ),
        ),
        if (_replying != null)
          _ReplyStrip(
            post: _replying!,
            onDrop: () => setState(() => _replying = null),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            Sizes.gutter,
            0,
            Sizes.gutter,
            widget.pad,
          ),
          child: _locked
              ? const _Spent()
              : AskDock(
                  hint: 'Message, or hold to speak',
                  busy: false,
                  onSubmit: _post,
                ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.post,
    required this.thread,
    required this.index,
    required this.playing,
    required this.onPlay,
    required this.onHold,
    required this.onOpen,
  });

  final Letter post;
  final Thread thread;
  final int index;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback onHold;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final Widget body = switch (post.kind) {
      Post.voice => VoiceBubble(post: post, playing: playing, onPlay: onPlay),
      Post.text => TextBubble(post: post),
      Post.photo => PhotoBubble(post: post, onOpen: onOpen),
      Post.doc => DocBubble(post: post),
    };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onHold,
      child: Row(
        mainAxisAlignment: post.mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          if (!post.mine && thread.member != null) ...<Widget>[
            Face(member: thread.member!, index: index, size: 30),
            const SizedBox(width: 10),
          ],
          Flexible(child: body),
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({
    required this.thread,
    required this.index,
    required this.onBack,
    required this.onProfile,
    required this.onMenu,
  });

  final Thread thread;
  final int index;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final Member? m = thread.member;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, 8),
      child: Row(
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: const SizedBox(
              width: 34,
              height: 44,
              child: Icon(Icons.arrow_back, size: 20, color: Palette.inkSoft),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: m == null ? null : onProfile,
            child: Row(
              children: <Widget>[
                if (m == null)
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.disc,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Palette.orb,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                else
                  Face(member: m, index: index, size: 38),
                const SizedBox(width: 11),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: m == null ? null : onProfile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    thread.name,
                    style: Fonts.rowTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    thread.waiting
                        ? "Invited · hasn't joined yet"
                        : m == null
                        ? 'Everyone who has joined'
                        : 'Checked in this morning',
                    style: thread.waiting
                        ? Fonts.rowSub.copyWith(color: Palette.gold)
                        : Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onMenu,
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.mintWash,
                shape: BoxShape.circle,
                border: Border.all(color: Palette.mintEdge),
              ),
              child: const Icon(
                Icons.more_horiz_rounded,
                size: 20,
                color: Palette.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelBar extends StatelessWidget {
  const _SelBar({
    required this.post,
    required this.onDo,
    required this.onClose,
  });

  final Letter post;
  final ValueChanged<String> onDo;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Palette.mintWash,
      padding: const EdgeInsets.fromLTRB(Sizes.gutter, 10, Sizes.gutter, 10),
      child: Row(
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const Icon(
              Icons.arrow_back,
              size: 20,
              color: Palette.accent,
            ),
          ),
          const SizedBox(width: 14),
          const Text('1', style: Fonts.rowTitle),
          const Spacer(),
          _Ico(Icons.reply_rounded, () => onDo('reply')),
          _Ico(
            post.starred ? Icons.star_rounded : Icons.star_border_rounded,
            () => onDo('star'),
          ),
          _Ico(Icons.shortcut_rounded, () => onDo('forward')),
          _Ico(
            post.pinned ? Icons.push_pin : Icons.push_pin_outlined,
            () => onDo('pin'),
          ),
          _Ico(Icons.delete_outline_rounded, () => onDo('drop'), red: true),
        ],
      ),
    );
  }
}

class _Ico extends StatelessWidget {
  const _Ico(this.icon, this.onTap, {this.red = false});

  final IconData icon;
  final VoidCallback onTap;
  final bool red;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 42,
        height: 40,
        child: Icon(icon, size: 20, color: red ? Palette.rust : Palette.accent),
      ),
    );
  }
}

class _ReplyStrip extends StatelessWidget {
  const _ReplyStrip({required this.post, required this.onDrop});

  final Letter post;
  final VoidCallback onDrop;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(Sizes.gutter, 0, Sizes.gutter, 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: Palette.mintWash,
        borderRadius: BorderRadius.circular(Sizes.actRadius),
        border: const Border(left: BorderSide(color: Palette.accent, width: 3)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'Replying to ${post.preview}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Fonts.rowSub.copyWith(color: Palette.accent),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDrop,
            child: const SizedBox(
              width: 34,
              height: 30,
              child: Icon(Icons.close_rounded, size: 17, color: Palette.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteNote extends StatelessWidget {
  const _InviteNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(Sizes.gutter, 4, Sizes.gutter, 0),
      padding: const EdgeInsets.all(Sizes.cardPad - 2),
      decoration: BoxDecoration(
        color: Palette.amber,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.amberEdge),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Eyebrow(label: 'ONE LETTER UNTIL THEY JOIN', tone: Palette.gold),
          SizedBox(height: 8),
          Text(
            'You can send one letter while they decide. The rest opens up '
            'when they accept.',
            style: Fonts.lead,
          ),
        ],
      ),
    );
  }
}

class _Spent extends StatelessWidget {
  const _Spent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          height: Sizes.askH,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: Palette.sand.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(Sizes.askRadius),
          ),
          child: const Text('Your one letter is with them', style: Fonts.ask),
        ),
        const SizedBox(height: Sizes.stackGap - 4),
        const Text(
          'Remind them instead — one gentle nudge, never more',
          style: Fonts.footer,
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.muted});

  final bool muted;

  @override
  Widget build(BuildContext context) {
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;

    return Padding(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 14, Sizes.gutter, pad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Item(
            icon: muted
                ? Icons.notifications_off
                : Icons.notifications_off_outlined,
            title: muted ? 'Unmute letters' : 'Mute letters',
            sub: 'Their letters still arrive',
            onTap: () => Navigator.of(context).pop('mute'),
          ),
          _Item(
            icon: Icons.search_rounded,
            title: 'Search this conversation',
            sub: 'Find a word or a name',
            onTap: () => Navigator.of(context).pop('find'),
          ),
          _Item(
            icon: Icons.delete_outline_rounded,
            title: 'Delete chat',
            sub: 'Their letters stay with them, not here',
            red: true,
            onTap: () => Navigator.of(context).pop('wipe'),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.red = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool red;

  @override
  Widget build(BuildContext context) {
    final Color tint = red ? Palette.rust : Palette.ink;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: red ? Palette.rust : Palette.inkMuted),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Fonts.rowTitle.copyWith(color: tint)),
                  const SizedBox(height: 2),
                  Text(sub, style: Fonts.rowSub),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
