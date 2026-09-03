# Working on Close Eye

Authentication is finished. This is what you need to build on top of it, and
the things that will waste your afternoon if nobody tells you.

You should not have to read `src/auth/` at all.

---

## Where the boundary is

**Done, and verified against real servers and real devices:**

| Route | State |
|---|---|
| Phone OTP | Working. Driven end to end by `integration_test/` on a simulator. |
| Google | Working. Verified on Android with a real Google token and a real session. |
| Email OTP | Server and client both work and are tested — but no screen navigates to `EmailScreen`, so it is unreachable in the app. |
| Apple | Code complete, server configured. Needs a paid Apple developer account to test. |
| Real SMS | Not wired. Codes print to the server log. DLT registration is weeks of lead time — see `SETUP.md`. |

**Not done, and yours:** everything else. `users` knows who somebody is.
Members, spaces, letters, chats and signals are still rebuilt in memory on
every launch and vanish when the app closes. That is the work this document
is for.

---

## What auth gives you

Every request that reaches your route has been through the guard, so
`req.userId` is a verified user id. There is no "check they are logged in"
step for you to write, and no way for a request to reach your handler
without one.

```ts
app.get('/letters', async (req) => {
  req.userId  // string — a uuid, already verified. Never undefined here.
})
```

That id is the primary key of `users`. Foreign-key your tables to it.

---

## Adding a route

Four steps. Say you are adding letters.

**1. A table, in `src/db/schema.ts`:**

```ts
export const letters = pgTable('letters', {
  id: uuid('id').primaryKey().defaultRandom(),
  userId: uuid('user_id')
    .notNull()
    .references(() => users.id, { onDelete: 'cascade' }),
  body: text('body').notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
})
```

`onDelete: 'cascade'` matters. When somebody closes their account their rows
should go with it, and the cascade means nobody has to remember.

**2. A route file, `src/routes/letters.ts`:**

```ts
import { eq } from 'drizzle-orm'
import type { FastifyInstance } from 'fastify'
import { z } from 'zod'

import { db } from '../db/client.js'
import { letters } from '../db/schema.js'

export const letterRoutes = async (app: FastifyInstance): Promise<void> => {
  app.get('/letters', async (req) => {
    const mine = await db
      .select()
      .from(letters)
      .where(eq(letters.userId, req.userId!))
    return { letters: mine }
  })

  app.post('/letters', async (req) => {
    const { body } = z.object({ body: z.string().min(1).max(4000) }).parse(req.body)
    const [made] = await db
      .insert(letters)
      .values({ userId: req.userId!, body })
      .returning()
    return { letter: made }
  })
}
```

Parse the body with zod. A `ZodError` is already turned into a clean 400 by
the error handler in `src/app.ts`; you do not need a try/catch.

**3. Register it inside the guarded scope, in `src/app.ts`:**

```ts
await app.register(async (scoped) => {
  scoped.addHook('preHandler', guard)
  await meRoutes(scoped)
  await letterRoutes(scoped)     // <- here, not next to authRoutes
})
```

Routes registered outside that block are **public**. `authRoutes` is out
there because signing in is how you get a token in the first place. Yours
almost certainly belongs inside.

**4. Migrate:**

```sh
npm run db:generate     # writes drizzle/NNNN_*.sql — read it before applying
npm run db:migrate
```

Commit the generated SQL. Never edit a migration that has already run
anywhere; add another.

*(This example is not hypothetical — it was compiled against the real
project before being written down.)*

---

## The line between us

**Auth owns** `users`, `identities`, `refresh_tokens`, `otp_codes`, and
everything in `src/auth/`. `users` holds `id`, `email`, `phone`, `name` —
what is needed to know who somebody is.

**You own** everything else. Profile-ish fields — city, country,
coordinates, whether they are the elder — are yours; put them in your own
table keyed to `users.id` rather than adding columns to `users`. That keeps
a schema change on your side from touching sign-in.

Three things that will bite:

- **Never take a user id from the request.** `req.body.userId` is whatever
  the caller typed. `req.userId` is what the token proved. Reading somebody
  else's letters is one careless `where` clause away.
- **Do not add your own auth check.** If your route is inside the guarded
  scope it is already protected; a second check that disagrees is a bug
  waiting to happen.
- **`req.userId` is typed `string | undefined`** because Fastify decorates
  every request. Inside the guarded scope it is always set — `req.userId!`
  is correct there and only there.

A note on `users.phone`: it is only ever written from a route that verified
it. Its presence is proof the number is real, and the app relies on that to
decide whether to lock the phone field. Do not write to it from your code.

---

## Calling it from the app

Everything authenticated goes through `AuthApi.send`. It attaches the token
and, if it has just expired, renews once and retries — so you never handle a
401 yourself.

```dart
final AuthApi api = AuthScope.of(context);
final http.Response res = await api.send('GET', '/letters');
final Map<String, dynamic> json = jsonDecode(res.body) as Map<String, dynamic>;
```

With a body:

```dart
await api.send('POST', '/letters', body: <String, dynamic>{'body': text});
```

`send` throws `AuthFailure` when there is no session, or when the server
could not be reached. `AuthFailure.message` is written to be shown to a
person as-is.

In tests, use `FakeAuthApi` and set `answers` rather than standing up a
server:

```dart
final FakeAuthApi api = FakeAuthApi.signedIn(named: 'Sarah Menon')
  ..answers = (String method, String path, Map<String, dynamic>? body) async =>
      http.Response('{"letters":[]}', 200);
```

`test/auth_handoff_test.dart` pins this pattern, so if the seam changes shape
a test fails rather than this document quietly going stale.

---

## Running it

```sh
cd server
npm install
cp .env.example .env       # fill ACCESS_SECRET and OTP_PEPPER: openssl rand -base64 48
createdb closeeye
npm run db:migrate
npm run dev
```

Then the app, in another terminal:

```sh
flutter run --dart-define-from-file=dart_defines.json          # iOS simulator
flutter run --dart-define-from-file=dart_defines.android.json  # Android emulator
```

Two files because the Android emulator reaches the host machine at
`10.0.2.2`, not `localhost`. They also carry the Google client ids, which are
public by design and therefore committed.

Codes print in the terminal running the server — `SMS_PROVIDER=console` means
no Twilio account is needed to sign in locally. Sign in on the app, read the
six digits off the log.

### On a real phone

Neither platform will make a plain HTTP request, so the dev server has to be
reachable over HTTPS:

```sh
./scripts/tunnel.sh    # needs: brew install cloudflared
flutter run --dart-define-from-file=dart_defines.tunnel.json
```

The script waits for an address, writes that defines file, and checks it
answers. The address changes every run and the tunnel is public while it is
up, so do not leave it running overnight.

---

## Testing

```sh
npm test                       # 35 server tests
flutter test                   # 68 widget and unit tests
flutter analyze
```

Server tests want their own database:

```sh
createdb closeeye_test
DATABASE_URL=postgres://$USER@localhost:5432/closeeye_test npm run db:migrate
```

`wipe()` from `test/helpers.ts` truncates between cases. Files run with
`--test-concurrency=1` because they share that one database.

There are also integration tests that drive the real app on a simulator
against a real server. They need the code back in the response rather than
off a log the device cannot read:

```sh
cd server && OTP_ECHO=true npm run dev
flutter test integration_test -d <device id> --dart-define-from-file=dart_defines.json
```

`OTP_ECHO` is off unless set, and the server **refuses to boot** with it on
in production — it hands a live sign-in code to anyone who asks, which is the
entire security of that route.

---

## Things that will waste your afternoon

All of these were hit and fixed. They are written down so the next person
does not rediscover them.

### The Android SDK needs a symlink, per machine

`flutter_secure_storage` compiles against API 37. Google no longer ships a
plain `android-37` platform — only `android-37.0` — but Gradle resolves
`compileSdk = 37` to the directory name `android-37`. The build fails with
`Failed to find target with hash string 'android-37'`.

```sh
ln -sfn "$ANDROID_HOME/platforms/android-37.0" "$ANDROID_HOME/platforms/android-37"
```

This is machine setup, not repo state, so **every developer has to do it.**
`sdkmanager` will warn about a package in an "inconsistent location"
afterwards; that warning is harmless.

Relatedly, `android/app/build.gradle.kts` pins `compileSdk = 37` instead of
`flutter.compileSdkVersion`, because Flutter's default is 36 and the plugin
refuses to be consumed by anything older. `targetSdk` is untouched, so no
runtime behaviour changed.

### Android blocks plain HTTP

Cleartext has been off by default since `targetSdk` 28. Without a config the
emulator cannot reach the dev server and the error is not visible from inside
the app. `android/app/src/debug/` carries a network security config allowing
cleartext to `10.0.2.2`, `localhost` and `127.0.0.1` only. It lives under
`src/debug`, so it cannot reach a release build. A LAN address is not in that
list — use the tunnel for real devices.

iOS is the same story except that App Transport Security exempts loopback, so
`localhost` works on the simulator and nothing else does.

### iOS deployment target is 14, not 13

`file_picker_darwin` sets the floor. Both `ios/Podfile` and the three
`IPHONEOS_DEPLOYMENT_TARGET` entries in the Xcode project were raised. If
`pod install` starts complaining about a plugin needing a higher minimum,
that is the same problem with a new plugin.

### Google sign-in needs a real emulator

It will not work on a `google_apis` system image. Those ship a Play Services
from years ago that cannot be updated, and `google_sign_in` 7.x needs
Credential Manager. The failure is unhelpful — "no matching credentials" —
and looks exactly like a misconfigured client id.

You need all three:

1. a **`google_apis_playstore`** image (has the real Play Store, so Play
   Services can update itself),
2. a Google account added on the device — Settings, Add account. Accounts do
   not carry between AVDs,
3. Play Services recent enough. 23.x fails, 26.x works.

If it still fails, the app logs the real reason in debug —
`google sign-in failed: <code> — <description>` — rather than the generic
message shown on screen.

### Which Google client id goes where

Three exist and they are not interchangeable. Android sends a token whose
`aud` is the **web** client id; iOS sends one whose `aud` is the **iOS**
client id. The server's `GOOGLE_CLIENT_IDS` therefore lists both. The Android
client id is never used directly — Google matches the app by package name and
signing SHA-1.

If a token is rejected, decode it at jwt.io and read `aud`; whatever is there
must appear in `GOOGLE_CLIENT_IDS`. `SETUP.md` has the full table.

---

## Where things are

```
server/src/app.ts            plugins, error handler, route registration
server/src/db/schema.ts      every table
server/src/routes/auth.ts    sign-in and /me — you should not need to touch this
server/src/auth/guard.ts     what puts req.userId there
server/README.md             why auth is built the way it is
SETUP.md                     accounts to create: Google, Apple, SMS, email
scripts/tunnel.sh            public HTTPS for testing on a real phone

lib/auth/api/                the app's whole auth surface
lib/app/app.dart             decides what the app opens on
integration_test/            real app, real server, real device
```
