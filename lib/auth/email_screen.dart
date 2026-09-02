import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'widgets/cta_button.dart';

class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key, required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  static final RegExp _shape = RegExp(r'^[^@\s]+@[^@\s.]+\.[^@\s]{2,}$');

  final TextEditingController _mail = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mail.addListener(_sync);
  }

  @override
  void dispose() {
    _mail
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  void _sync() => setState(() {});

  bool get _ready => _shape.hasMatch(_mail.text.trim());

  void _next() {
    if (!_ready) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    widget.onSubmit(_mail.text.trim());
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
          child: AutofillGroup(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: Navigator.of(context).pop,
                      child: const SizedBox(
                        height: Sizes.backH,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.arrow_back,
                              size: 18,
                              color: Palette.inkSoft,
                            ),
                            SizedBox(width: 8),
                            Text('Back', style: Fonts.back),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Sizes.stepGapY),
                  const Text('STEP 1 OF 2', style: Fonts.step),
                  const SizedBox(height: Sizes.labelGap + 4),
                  const Text(
                    'What email\nshould we use?',
                    style: Fonts.headline,
                  ),
                  const SizedBox(height: Sizes.bodyGap),
                  const Text(
                    'We send a six-digit code there. No password to remember.',
                    style: Fonts.hint,
                  ),
                  const SizedBox(height: Sizes.otpGroupGap),
                  const Text('EMAIL ADDRESS', style: Fonts.label),
                  const SizedBox(height: Sizes.labelGap),
                  Container(
                    height: Sizes.fieldH,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Sizes.fieldPad,
                    ),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: Palette.field,
                      borderRadius: BorderRadius.circular(Sizes.fieldRadius),
                      border: Border.all(color: Palette.line),
                    ),
                    child: TextField(
                      controller: _mail,
                      autofocus: true,
                      style: Fonts.input,
                      cursorColor: Palette.ink,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      autofillHints: const <String>[AutofillHints.email],
                      onSubmitted: (_) => _next(),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: 'you@example.com',
                        hintStyle: Fonts.input.copyWith(
                          color: Palette.inkFaint,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Sizes.otpGroupGap),
                  CtaButton(
                    label: 'Send me a code',
                    ready: _ready,
                    onTap: _next,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
