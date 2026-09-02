import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/fade_route.dart';
import '../auth/widgets/cta_button.dart';
import '../family/invite_screen.dart';
import '../auth/widgets/rule.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'countries.dart';
import 'location.dart';
import 'profile.dart';
import 'widgets/country_picker.dart';
import 'widgets/field_block.dart';
import 'widgets/locate_card.dart';
import 'widgets/plain_field.dart';
import 'widgets/progress_header.dart';

class PlaceScreen extends StatefulWidget {
  const PlaceScreen({super.key, required this.profile, required this.onDone});

  final Profile profile;
  final ValueChanged<Profile> onDone;

  @override
  State<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<PlaceScreen> {
  /// Signing in by phone already proved the number; every other route
  /// still has to confirm it, which adds a step to the bar.
  bool get _verify => !widget.profile.identity.lockedPhone;

  late final TextEditingController _city = TextEditingController(
    text: widget.profile.city,
  );
  late final TextEditingController _region = TextEditingController(
    text: widget.profile.region,
  );
  String _country = '';
  bool _busy = false;
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _country = widget.profile.country;
    _city.addListener(_sync);
    _region.addListener(_sync);
  }

  @override
  void dispose() {
    _city
      ..removeListener(_sync)
      ..dispose();
    _region
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() => setState(() {});

  bool get _ready =>
      _city.text.trim().isNotEmpty &&
      _region.text.trim().isNotEmpty &&
      _country.isNotEmpty;

  Future<void> _locate() async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final FixResult res = await Locator.read();
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case FixOk(:final double lat, :final double lon):
        HapticFeedback.selectionClick();
        widget.profile
          ..lat = lat
          ..lon = lon;
        if (res.city.isNotEmpty) _city.text = res.city;
        if (res.region.isNotEmpty) _region.text = res.region;
        final String? hit = Countries.match(res.country);
        setState(() {
          if (hit != null) _country = hit;
          _filled = res.named;
        });
        if (!res.named) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Saved your coordinates. Enter your city below.'),
            ),
          );
        }
      case FixFail(:final String message):
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _next() {
    if (!_ready) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    widget.profile
      ..city = _city.text.trim()
      ..region = _region.text.trim()
      ..country = _country;
    Navigator.of(context).push(
      FadeRoute<void>(
        child: InviteScreen(profile: widget.profile, onDone: widget.onDone),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double pad = math.max(
      Sizes.bottomPad,
      MediaQuery.viewPaddingOf(context).bottom + 8,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Palette.canvas,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Palette.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  8,
                  Sizes.gutter,
                  0,
                ),
                child: ProgressHeader(
                  from: Steps.before(SetupStep.place, verify: _verify),
                  to: Steps.at(SetupStep.place, verify: _verify),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Sizes.gutter,
                    Sizes.stepGapY,
                    Sizes.gutter,
                    Sizes.blockGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text('Where you live', style: Fonts.title),
                      const SizedBox(height: Sizes.titleGap),
                      const Text(
                        'Your family sees the address.',
                        style: Fonts.lead,
                      ),
                      const SizedBox(height: Sizes.headlineGap - 8),
                      LocateCard(busy: _busy, filled: _filled, onTap: _locate),
                      const SizedBox(height: Sizes.ruleGap),
                      const Rule(label: 'OR ENTER IT'),
                      const SizedBox(height: Sizes.ruleGap),
                      FieldBlock(
                        label: 'CITY',
                        child: PlainField(ctrl: _city, hint: 'e.g. Chennai'),
                      ),
                      const SizedBox(height: Sizes.blockGap),
                      FieldBlock(
                        label: 'STATE OR REGION',
                        child: PlainField(
                          ctrl: _region,
                          hint: 'e.g. Tamil Nadu',
                        ),
                      ),
                      const SizedBox(height: Sizes.blockGap),
                      FieldBlock(
                        label: 'COUNTRY',
                        helper:
                            'City only. Your street address is never asked '
                            'for or stored.',
                        child: CountryField(
                          value: _country,
                          onPick: (String c) => setState(() => _country = c),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Sizes.gutter,
                  0,
                  Sizes.gutter,
                  pad,
                ),
                child: Column(
                  children: <Widget>[
                    CtaButton(label: 'Continue', ready: _ready, onTap: _next),
                    const SizedBox(height: Sizes.footerGap),
                    SizedBox(
                      height: Sizes.footerH,
                      child: Text(
                        _ready
                            ? 'Next: add your family'
                            : 'Fill in city, region and country to continue',
                        style: Fonts.footer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
