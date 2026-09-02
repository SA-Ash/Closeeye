# Close Eye — family

Flutter client for Close Eye. Currently: the three-slide onboarding built to the
`2a` frame.

```sh
flutter pub get
flutter run
flutter test
```

## Conventions

**No comments in `lib/` or `test/`.** Names and structure carry the meaning; the
"why" lives in this file. Identifiers stay short but readable.

## Layout

Everything visual is a constant in `lib/theme/` — `palette.dart`, `sizes.dart`,
`fonts.dart`, `motion.dart`. Nothing outside that folder hardcodes a colour, a
gap or a duration. The values were measured off the reference mockup:

| | |
|---|---|
| `Palette.canvas` | `#F7F3EB` |
| `Palette.ink` | `#16241D` |
| Step bar | 3 × 26×4px, 6px gaps, 2px radius |
| `Sizes.gutter` | 26px |
| Plate | 250px tall, 12px radius, 45° hatch at 28px pitch |
| Headline / body | 30px @ 1.32 / 18px @ 1.6 |
| Button | 60px tall, 16px radius |

The frame's rule is that **every block has a fixed height**, so changing slides
never reflows anything. `Sizes.headlineH` fits two headline lines, `Sizes.bodyH`
fits three body lines; shorter copy just leaves the box partly empty. If a
headline ever needs a third line, raise the constant rather than letting the box
size to its content — otherwise the body and button jump between slides.

The plate is the one deliberate exception: it is `Flexible`, so on a short
handset it gives up height before the copy can clip.

## Motion

One source of truth for "where are we": the `PageView`'s scroll offset,
republished as a fractional page number through a `ValueNotifier`. Every moving
part reads from it and nothing owns a private `AnimationController`, so nothing
can drift out of sync.

- **`StepBar`** — segment `n` is filled by `page - n`, clamped to 0..1. At
  `page = 1.4` steps one and two are solid and step three is 40% inked. That is
  why it looks smooth: it is not animating *towards* a state, it *is* the scroll
  offset. It tracks a dragging finger 1:1 and rides the same easing curve as the
  page when Continue is tapped.
- **`SlideView`** — plate and copy take a second, smaller translation on top of
  the page's own, moving at 90% and 70% of page speed. The difference reads as
  depth.
- **`FadeText`** — button label and footer cross-fade on the same offset.
  Weights are merged per unique string, so "Continue" holds solid across slides
  1→2 and only dissolves when the word actually changes. Opacity is the square
  root of the weight: two 50% layers composite to 75%, which reads as a grey dip
  through the crossover, and the root pushes the pair back to ~91%.
- **`SkipButton`** — fades out across the last transition and stops taking taps.

Three limits in `motion.dart` that were found by rendering mid-transition frames
and looking at them, not by taste:

- `plateLag = 0.10`. Push it much higher and the outgoing and incoming cards
  close the 26px gutter between them, and two cards read as one band.
- The plate **never fades**. Two half-opacity cards overlapping composite into a
  muddy full-bleed slab with its rounded corners swallowed. Full ink, slide, and
  a 4% recede instead.
- `fade = 2.2` on the copy — gone by 45% of travel. Anything gentler leaves two
  headlines legible at once and they double-strike into grey.

## Placeholders

- `Plate` stands in for real artwork. Swap the `CustomPaint` for an `Image` and
  drop `Slide.note`; its height is a constant the rest of the column is measured
  against, so nothing else moves.
- `HomeScreen` is where `onDone` lands. Both "Get Started" and "Skip" go there
  via `FadeRoute` rather than a lateral push — sliding horizontally out of
  onboarding would read as a fourth slide.
- `Fonts.family` is `null`, so the platform UI font is used. To match the
  frame's geometric sans, add the files to `assets/fonts/`, declare them under
  `flutter: fonts:` in `pubspec.yaml`, and set that one constant.
