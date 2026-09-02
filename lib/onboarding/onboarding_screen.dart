import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/fonts.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'slides.dart';
import 'widgets/fade_text.dart';
import 'widgets/primary_button.dart';
import 'widgets/skip_button.dart';
import 'widgets/slide_view.dart';
import 'widgets/step_bar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pager = PageController();
  final ValueNotifier<double> _page = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _pager.addListener(_sync);
  }

  @override
  void dispose() {
    _pager
      ..removeListener(_sync)
      ..dispose();
    _page.dispose();
    super.dispose();
  }

  void _sync() {
    if (!_pager.hasClients || !_pager.position.haveDimensions) return;
    _page.value = _pager.page ?? 0;
  }

  void _next() {
    final int next = _page.value.round() + 1;
    if (next >= slides.length) {
      widget.onDone();
      return;
    }
    HapticFeedback.selectionClick();
    _pager.animateToPage(next, duration: Motion.page, curve: Motion.pageCurve);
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
              _Header(page: _page, onSkip: widget.onDone),
              Expanded(
                child: PageView.builder(
                  controller: _pager,
                  itemCount: slides.length,
                  physics: const PageScrollPhysics(),
                  itemBuilder: (BuildContext context, int i) {
                    return ValueListenableBuilder<double>(
                      valueListenable: _page,
                      builder: (BuildContext context, double page, _) {
                        return SlideView(slide: slides[i], offset: page - i);
                      },
                    );
                  },
                ),
              ),
              _Footer(page: _page, pad: pad, onTap: _next),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.page, required this.onSkip});

  final ValueNotifier<double> page;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Sizes.headerH,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sizes.gutter),
        child: ValueListenableBuilder<double>(
          valueListenable: page,
          builder: (BuildContext context, double v, _) {
            return Row(
              children: <Widget>[
                StepBar(progress: v, steps: slides.length),
                const Spacer(),
                SkipButton(
                  opacity: (1 - (v - slides.length + 2)).clamp(0.0, 1.0),
                  onTap: onSkip,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.page, required this.pad, required this.onTap});

  final ValueNotifier<double> page;
  final double pad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 0, Sizes.gutter, pad),
      child: ValueListenableBuilder<double>(
        valueListenable: page,
        builder: (BuildContext context, double v, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PrimaryButton(
                labels: <String>[for (final Slide s in slides) s.cta],
                page: v,
                onTap: onTap,
              ),
              const SizedBox(height: Sizes.footerGap),
              SizedBox(
                height: Sizes.footerH,
                child: FadeText(
                  values: <String>[for (final Slide s in slides) s.footer],
                  page: v,
                  style: Fonts.footer,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
