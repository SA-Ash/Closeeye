import 'package:flutter/material.dart';

import '../auth/widgets/tappable.dart';
import '../space/member.dart';
import '../space/widgets/dashed_box.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'care.dart';
import 'kin.dart';
import 'space.dart';
import 'widgets/bits.dart';
import 'widgets/care_card.dart';

class PersonScreen extends StatelessWidget {
  const PersonScreen({
    super.key,
    required this.member,
    required this.index,
    required this.pad,
    required this.onBack,
    required this.onListen,
    required this.onReply,
    required this.onAsk,
    required this.onInvite,
    required this.onDrop,
    required this.onBoard,
    required this.onManage,
    required this.onPay,
    required this.memories,
    required this.reports,
    this.guest = false,
    this.elder = false,
    this.role = SpaceRole.owner,
    this.onCall,
    this.onMore,
    this.onGuardian,
  });

  final Member member;
  final int index;
  final double pad;
  final VoidCallback onBack;
  final VoidCallback onListen;
  final VoidCallback onReply;
  final VoidCallback onAsk;
  final VoidCallback onInvite;
  final VoidCallback onDrop;
  final ValueChanged<bool> onBoard;
  final VoidCallback onManage;
  final ValueChanged<PayMode> onPay;
  final int memories;
  final int reports;

  /// Viewing them inside a space someone else opened. Their care and their
  /// check-ins belong to that space, not to you.
  final bool guest;

  /// The person being looked after. They see the same rows, minus anything
  /// they would have to arrange or pay for.
  final bool elder;

  final SpaceRole role;
  final VoidCallback? onCall;
  final VoidCallback? onMore;
  final VoidCallback? onGuardian;

  Kin get kin => member.kin;

  @override
  Widget build(BuildContext context) {
    if (guest) return _guestView();

    final bool waiting = member.share == Share.pending;
    final String? clock = member.theirClock;

    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
      children: <Widget>[
        Row(
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: const SizedBox(
                height: Sizes.backH,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.arrow_back, size: 18, color: Palette.inkSoft),
                    SizedBox(width: 8),
                    Text('Family', style: Fonts.back),
                  ],
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDrop,
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Palette.rust.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: Palette.rust,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sizes.blockGap),
        Center(
          child: Face(member: member, index: index, size: Sizes.bigFace),
        ),
        const SizedBox(height: Sizes.brandGap),
        Text(member.name, style: Fonts.person, textAlign: TextAlign.center),
        const SizedBox(height: 7),
        if (waiting)
          Center(
            child: Pill(
              label: 'Invited · not joined yet',
              tone: Palette.gold,
              wash: Palette.amber,
              ink: Palette.gold,
            ),
          )
        else
          Text(member.story, style: Fonts.lead, textAlign: TextAlign.center),
        if (clock != null && !waiting) ...<Widget>[
          const SizedBox(height: 7),
          Text(
            "It's $clock for ${kin.obj}",
            style: Fonts.rowTitle.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: Sizes.blockGap),
        if (!waiting) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _Soft(label: 'Ask about ${kin.obj}', onTap: onAsk),
              ),
              const SizedBox(width: Sizes.stackGap - 2),
              Expanded(
                child: _Soft(label: 'Write back', onTap: onReply),
              ),
            ],
          ),
          const SizedBox(height: Sizes.blockGap + 2),
          // Care is the space owner's business, never the elder's.
          if (!elder) ...<Widget>[
            Text('${kin.their.toUpperCase()} CARE', style: Fonts.stamp),
            const SizedBox(height: Sizes.labelGap + 2),
            CareCard(member: member, onManage: onManage, onPay: onPay),
            const SizedBox(height: Sizes.blockGap),
          ],
        ],
        if (waiting || member.share != Share.none) ...<Widget>[
          _Card(member: member, onListen: onListen, onInvite: onInvite),
          const SizedBox(height: Sizes.stackGap - 4),
        ],
        ..._rows(context),
        const SizedBox(height: Sizes.blockGap),
        Text(
          waiting
              ? 'UNTIL ${kin.they.toUpperCase()} ${kin.joins.toUpperCase()}'
              : '${kin.their.toUpperCase()} RECENT DAYS',
          style: Fonts.stamp,
        ),
        const SizedBox(height: Sizes.labelGap + 4),
        Text(member.recent ?? '', style: Fonts.body.copyWith(fontSize: 16)),
      ],
    );
  }

  /// What a guest sees: a way to reach them, where their care actually
  /// lives, and what you are to this space. Nothing else is yours.
  Widget _guestView() {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
      children: <Widget>[
        Row(
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: SizedBox(
                height: Sizes.backH,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: Palette.inkSoft,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      member.name,
                      style: Fonts.back.copyWith(
                        color: Palette.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onMore,
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: Palette.inkMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sizes.blockGap - 4),
        Center(
          child: Face(member: member, index: index, size: Sizes.bigFace),
        ),
        const SizedBox(height: Sizes.brandGap),
        Text(member.name, style: Fonts.person, textAlign: TextAlign.center),
        const SizedBox(height: 7),
        Text(member.place, style: Fonts.lead, textAlign: TextAlign.center),
        const SizedBox(height: Sizes.blockGap),
        Row(
          children: <Widget>[
            Expanded(
              child: _Soft(label: 'Write to ${kin.obj}', onTap: onReply),
            ),
            const SizedBox(width: Sizes.stackGap - 2),
            Expanded(
              child: _Soft(label: 'Call', onTap: onCall ?? onReply),
            ),
          ],
        ),
        const SizedBox(height: Sizes.blockGap + 2),
        if (member.care.state == CareState.elsewhere) ...<Widget>[
          const Eyebrow(label: 'LOOKED AFTER ELSEWHERE', tone: Palette.gold),
          const SizedBox(height: Sizes.labelGap + 2),
          _Elsewhere(member: member),
          const SizedBox(height: Sizes.blockGap),
        ],
        const Text('IN THIS SPACE', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap - 4),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Here as',
                  style: Fonts.rowTitle.copyWith(fontSize: 17),
                ),
              ),
              Text(
                role.label,
                style: Fonts.rowTitle.copyWith(color: Palette.inkSoft),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _rows(BuildContext context) {
    final List<Widget> out = <Widget>[];

    void add(
      IconData icon,
      String title,
      String sub,
      VoidCallback tap, {
      bool on = true,
      Color? tone,
    }) {
      if (out.isNotEmpty) out.add(const Hair());
      out.add(
        ActionRow(
          icon: icon,
          title: title,
          sub: sub,
          onTap: tap,
          enabled: on,
          tone: tone,
        ),
      );
    }

    switch (member.share) {
      case Share.pending:
        add(
          Icons.campaign_outlined,
          'Read the code out to ${kin.obj}',
          'Often easier than a message',
          onInvite,
        );
        add(
          Icons.graphic_eq_rounded,
          'Write or record back',
          'Available once ${kin.lower} ${kin.joins}',
          onReply,
          on: false,
        );
        add(
          Icons.close_rounded,
          'Withdraw the invite',
          'Removes ${kin.obj} from your space',
          onDrop,
          tone: Palette.rust,
        );
      case Share.read:
        add(
          Icons.replay_rounded,
          'See it again',
          member.line ?? 'Earlier update',
          onListen,
        );
        add(
          Icons.graphic_eq_rounded,
          'Write or record back',
          "You haven't replied yet",
          onReply,
        );
        add(
          Icons.blur_circular_outlined,
          'Ask about ${member.name}',
          '${kin.their} week, in ${kin.owns} own words',
          onAsk,
        );
      case Share.none:
        add(
          Icons.graphic_eq_rounded,
          'Write or record back',
          'Break the silence first',
          onReply,
        );
        add(
          Icons.blur_circular_outlined,
          'Ask about ${member.name}',
          'Nothing shared yet to go on',
          onAsk,
          on: false,
        );
        if (!elder) {
          add(
            Icons.shield_outlined,
            'Request a Guardian visit',
            'Someone nearby looks in on ${kin.obj}',
            onGuardian ?? onManage,
          );
        }
      case Share.fresh:
        add(
          Icons.graphic_eq_rounded,
          'Write or record back',
          '${kin.they} reads on Sunday mornings',
          onReply,
        );
        add(
          Icons.blur_circular_outlined,
          'Ask about ${member.name}',
          'Only what ${kin.lower} chose to share',
          onAsk,
        );
        if (!elder) {
          add(
            Icons.shield_outlined,
            'Request a Guardian visit',
            'Someone nearby looks in on ${kin.obj}',
            onGuardian ?? onManage,
          );
        }
    }
    if (out.isNotEmpty) out.add(const Hair());
    out.add(
      _Board(
        icon: Icons.star_border_rounded,
        title: 'Memories',
        sub: 'Photos you starred from ${kin.obj}',
        count: member.joined ? '$memories' : null,
        onTap: () => onBoard(false),
      ),
    );
    out
      ..add(const Hair())
      ..add(
        _Board(
          icon: Icons.description_outlined,
          title: 'Reports',
          sub: 'Prescriptions and paperwork',
          count: member.joined ? '$reports' : null,
          onTap: () => onBoard(true),
        ),
      );
    return out;
  }
}

/// Where someone's care actually lives, when it is not here. The rule is
/// the point: a person is looked after in one space only.
class _Elsewhere extends StatelessWidget {
  const _Elsewhere({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    final Kin kin = member.kin;
    final Care care = member.care;

    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad + 2),
      decoration: BoxDecoration(
        color: Palette.amber,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.amberEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            '${care.by ?? 'Someone else'} arranges ${kin.owns} care',
            style: Fonts.cardTitle.copyWith(fontSize: 17.5),
          ),
          const SizedBox(height: Sizes.stackGap - 2),
          Text(
            "You can't add care for ${kin.obj}, and you won't see "
            '${kin.owns} check-ins or visit notes. A person can be looked '
            'after in one space only.',
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
          ),
          if (care.inSpace != null) ...<Widget>[
            const SizedBox(height: Sizes.blockGap - 6),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
              decoration: BoxDecoration(
                color: Palette.field,
                borderRadius: BorderRadius.circular(Sizes.actRadius),
                border: Border.all(color: Palette.amberEdge),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.mute,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      care.inSpace![0].toUpperCase(),
                      style: Fonts.face.copyWith(
                        fontSize: 12,
                        color: Palette.inkSoft,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Cared for in ${care.inSpace}',
                      style: Fonts.rowTitle.copyWith(fontSize: 15.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Half-width outlined action — the pair under the name.
class _Soft extends StatelessWidget {
  const _Soft({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.fieldH - 6,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: Border.all(color: Palette.line),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Fonts.option.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.icon,
    required this.title,
    required this.sub,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String sub;
  final String? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: Palette.inkMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Fonts.rowTitle),
                  const SizedBox(height: 3),
                  Text(sub, style: Fonts.rowSub),
                ],
              ),
            ),
            Text(count ?? '—', style: Fonts.count),
            const SizedBox(width: 10),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Palette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.member,
    required this.onListen,
    required this.onInvite,
  });

  final Member member;
  final VoidCallback onListen;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final Kin kin = member.kin;

    return switch (member.share) {
      Share.fresh => _Shell(
        wash: Palette.mintWash,
        edge: Palette.mintEdge,
        children: <Widget>[
          const Eyebrow(label: 'NEW · VOICE LETTER', tone: Palette.dot),
          const SizedBox(height: Sizes.labelGap + 2),
          Text(
            '${kin.they} sent you ${member.letterLen ?? ''}, '
            '${member.stamp ?? 'today'}',
            style: Fonts.comingTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          _Fill(
            label: 'Listen to ${kin.owns} letter',
            icon: Icons.play_arrow_rounded,
            onTap: onListen,
          ),
        ],
      ),
      Share.pending => _Shell(
        wash: Palette.amber,
        edge: Palette.amberEdge,
        children: <Widget>[
          Eyebrow(label: 'WAITING · ${member.stamp ?? ''}', tone: Palette.gold),
          const SizedBox(height: Sizes.labelGap + 2),
          Text(
            '${kin.their} invite is still pending',
            style: Fonts.comingTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          _Fill(label: 'Invite again', onTap: onInvite),
          const SizedBox(height: Sizes.helperGap + 2),
          const Center(
            child: Text('One gentle reminder never more', style: Fonts.footer),
          ),
        ],
      ),
      Share.read => _Shell(
        wash: Palette.field,
        edge: Palette.line,
        children: <Widget>[
          Eyebrow(
            label: 'READ · ${member.stamp ?? ''}',
            tone: Palette.inkFaint,
          ),
          const SizedBox(height: Sizes.labelGap + 2),
          Text(
            member.headline ?? '',
            style: Fonts.comingTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(member.detail ?? '', style: Fonts.lead),
        ],
      ),
      Share.none => _Dashed(
        children: <Widget>[
          const Eyebrow(label: 'NOTHING YET', tone: Palette.inkFaint),
          const SizedBox(height: Sizes.labelGap + 2),
          Text(
            "${kin.they}'s joined, but ${kin.hasnt} shared anything so far",
            style: Fonts.comingTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            '${kin.their} first check-in or voice letter will appear '
            'right here.',
            style: Fonts.lead,
          ),
        ],
      ),
    };
  }
}

class _Shell extends StatelessWidget {
  const _Shell({
    required this.wash,
    required this.edge,
    required this.children,
  });

  final Color wash;
  final Color edge;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad + 2),
      decoration: BoxDecoration(
        color: wash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Dashed extends StatelessWidget {
  const _Dashed({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DashedBox(
      radius: Sizes.cardRadius,
      child: Padding(
        padding: const EdgeInsets.all(Sizes.cardPad + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _Fill extends StatelessWidget {
  const _Fill({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: Sizes.fieldH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Palette.ink,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20, color: Palette.onInk),
              const SizedBox(width: 8),
            ],
            Text(label, style: Fonts.btn),
          ],
        ),
      ),
    );
  }
}
