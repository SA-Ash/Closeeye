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

## Auth

There is a server now: `server/`, Node and Postgres. See `server/README.md`
for what it does and why, and `SETUP.md` for the accounts you have to create.
Nothing needs creating to run it — codes print to the server log until a real
provider is configured.

Everything the app can do with a session is the seven methods on `AuthApi` —
six for signing in, and `send` for every authenticated request after that. The
screens never touch HTTP or a provider SDK, which is what lets the whole flow
run under test: `CloseEyeApp(api: FakeAuthApi())` puts a fake at the root and
the same taps drive it with no server and no native sheet. `FakeAuthApi`
answers to `Auth.devCode`, which is the code the screens were built against
before there was anything behind them.

`Auth.devCode` is now only reachable through that fake. The real screens ask
the server, and the error they show is the sentence the server sent — there is
no second copy of "that code doesn't match" in the client to drift out of step
with the first.

**The provider's token is used once, at the door.** Google and Apple prove who
someone is; the session the app then holds is ours. That is what lets phone,
email, Google and Apple all end up in the same state, and it is why signing in
does not depend on Google being reachable a week later.

**Tokens go in the Keychain and the Android Keystore**, never
SharedPreferences, which is plain text on disk. `SecureVault` is the real one;
`MemoryVault` is what the tests use, since there is no Keychain under
`flutter test`.

**A session is treated as spent a minute before it truly expires**, so a
request cannot leave holding a token that dies while it is in flight.
`HttpAuthApi.send` renews once on a 401 and sends the request again — one
retry, never a loop.

**Only one refresh runs at a time.** Refresh tokens rotate, so a second
concurrent attempt would present a token the first has already spent, and the
server correctly reads that as theft and revokes everything. `_renewing` holds
the single in-flight future for every caller to wait on.

**`_Root` decides what the app opens on**, from whether there is a session on
the device. Signed in with a name, straight into the shell; signed in without
one, back onto Details, because a space that greets you by a name nobody has
is worse than the step you skipped. Nothing stored, onboarding, as before.

A number already on the account comes back **proved** — the phone field stays
locked. That is not a guess: the server only ever writes a number to `users`
from a route that verified it, so its presence is the proof.

**Not knowing is not the same as being signed out.** If the server cannot be
reached while checking, `_Root` offers to try again and keeps the tokens.
Signing someone out because their train went into a tunnel is not something
they can undo — they would have to find their phone and wait for a code.
`restore()` returns null only when the server actually refuses.

Two things left open, both deliberately:

- **`EmailScreen` is not reachable.** The email route works — server, client
  and `Dest.mail` all handle it — but no screen leads to that screen. Adding a
  "Continue with email" to sign-in is a design decision about the frame, so it
  is left alone.
- **Only auth persists.** `users` holds who someone is. Members, spaces and
  letters are still rebuilt in memory on every launch; that is the backend
  work that comes next, and `server/HANDOFF.md` is written for whoever picks
  it up.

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
