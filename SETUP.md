# What you have to create

The code is finished; these are the accounts and keys only you can make. None
of it blocks local development — with the console senders and no OAuth
credentials, the phone and email routes already work end to end.

Work down this list in whatever order suits. Each block says what it unlocks.

---

## 1. Nothing at all → phone and email sign-in, locally

Already true. Postgres 16 is running, `closeeye` and `closeeye_test` exist,
and `SMS_PROVIDER=console` prints codes to the server log.

```sh
cd server && npm run dev                                  # codes appear here
flutter run --dart-define-from-file=dart_defines.json     # in another terminal
```

The Google client ids live in `dart_defines.json` rather than in a long
command line. They are not secrets — a client id is public by design and ships
inside the app binary — so the file is committed and your team gets it for
free. The only per-machine value in it is `CLOSEEYE_API`.

On the **Android emulator**, `localhost` is the emulator itself, so there is a
second file pointing at the host machine:

```sh
flutter run --dart-define-from-file=dart_defines.android.json
```

### On a real phone, you need HTTPS

The iOS **simulator** reaches `http://localhost:8080` fine — App Transport
Security exempts loopback, and the integration tests rely on that. Everything
else is blocked. iOS ATS refuses plain HTTP to any real address, and Android
blocks cleartext outright at `targetSdk` 28 and above, which Flutter has been
on for years. So a real phone cannot reach `http://<your-laptop>:8080`, and
the Android emulator cannot reach `http://10.0.2.2:8080` either. Neither
failure is obvious from inside the app.

Rather than teaching both platforms to accept cleartext — which is a setting
you then have to remember to remove — put the local server behind a public
HTTPS address:

```sh
cd server && npm run dev        # leave running
./scripts/tunnel.sh             # in another terminal, leave running
flutter run --dart-define-from-file=dart_defines.tunnel.json
```

The script checks the server is actually up, waits for Cloudflare to hand it
an address, and writes `dart_defines.tunnel.json` with the client ids copied
across and `CLOSEEYE_API` pointed at it. Needs `brew install cloudflared` and
no account.

The address is different every run and dies with the script, which is why
that file is gitignored. It is also public while it is up — unguessable, but
anyone holding the URL can reach your dev server, so do not leave it running
overnight.

Codes still print in the terminal running the server, not the tunnel.

---

## 2. Google Cloud → "Continue with Google"

**Done.** All three clients exist under project `101471138777`, the server
accepts all three audiences, `dart_defines.json` passes the right two to the
app, and the reversed iOS client id is in `ios/Runner/Info.plist`. What is
recorded below is what was done, in case it has to be redone.

Free. Twenty minutes.

1. <https://console.cloud.google.com> → new project.
2. **APIs & Services → OAuth consent screen** → External → fill in app name
   and support email.
3. **Credentials → Create credentials → OAuth client ID**, three times:

   | Type | What you need to give it | What you get back |
   |---|---|---|
   | **Web application** | nothing | the **web client id** |
   | **iOS** | bundle id `com.closeeye.closeeyeFamily` | the **iOS client id** |
   | **Android** | package `com.closeeye.closeeye_family` + SHA-1 | *(no id used directly)* |

   The Android SHA-1 for debug builds:

   ```sh
   keytool -list -v -keystore ~/.android/debug.keystore \
     -alias androiddebugkey -storepass android -keypass android
   ```

   Add your release signing certificate's SHA-1 too when you ship.

4. **This is the part that catches people.** The two platforms do not put the
   same value in the token's `aud`:

   | Platform | `aud` on the token it sends you |
   |---|---|
   | Android | the **web** client id (what it was given as `serverClientId`) |
   | iOS | the **iOS** client id |

   So the server has to accept both. `GOOGLE_CLIENT_IDS` is a list for exactly
   this reason — listing both is correct, not lazy. A client id in that list
   only means "a token minted for this app is acceptable"; it grants nothing
   on its own.

   ```sh
   # server/.env — both, comma separated, no spaces
   GOOGLE_CLIENT_IDS=<WEB client id>,<iOS client id>
   ```

   ```sh
   flutter run \
     --dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB client id> \
     --dart-define=GOOGLE_CLIENT_ID=<iOS client id>
   ```

   An `aud` mismatch is what a rejected-but-apparently-correct Google token
   almost always turns out to be. To see the actual value, paste the token
   into <https://jwt.io> — `aud` is in the payload, and whatever is there must
   appear in `GOOGLE_CLIENT_IDS`.

5. iOS also needs the reversed iOS client id as a URL scheme in
   `ios/Runner/Info.plist` — Google's console shows you the exact string.

---

## 3. Apple Developer, $99/year → "Continue with Apple"

Not optional if you ship to the App Store: Apple requires Sign in with Apple
in any app offering third-party sign-in.

1. Enrol at <https://developer.apple.com/programs/>.
2. **Certificates, IDs & Profiles → Identifiers →** your App ID → tick
   **Sign In with Apple**.
3. In Xcode: **Signing & Capabilities → + Capability → Sign In with Apple**.
4. `APPLE_CLIENT_IDS=<your bundle id>` in `server/.env`. On native iOS the
   token's `aud` is the bundle id, so that is all the server needs.
5. Only if you later add Android or web: create a **Services ID** and a key,
   and add that Services ID to `APPLE_CLIENT_IDS` as well.

Note the app already sends Apple's name field up on first consent. Apple
returns it exactly once and never again, so if it is dropped there is no way
to ask for it back.

---

## 4. MSG91 or Twilio → real SMS to Indian numbers

**Start this first if you want it — it has the longest lead time.**

Sending to Indian numbers requires **DLT registration** with TRAI: you
register your business entity, your sender header, and the exact text of every
template, before any message is delivered. It takes days to weeks and needs a
registered entity. Providers reject unregistered templates outright.

- **MSG91** — built for the Indian market and handles DLT paperwork with you.
  Set `SMS_PROVIDER=msg91`, `MSG91_AUTH_KEY`, `MSG91_TEMPLATE_ID`.
- **Twilio** — the trial can text *verified* numbers immediately, which is
  enough to test on your own phone before DLT clears. Set
  `SMS_PROVIDER=twilio`, `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`,
  `TWILIO_FROM`.

Until then `SMS_PROVIDER=console` is a complete, working route.

---

## 5. Resend → real email codes

The easy one. Free tier, minutes.

1. <https://resend.com> → API key.
2. `EMAIL_PROVIDER=resend`, `RESEND_API_KEY=...`.
3. `RESEND_FROM` defaults to `onboarding@resend.dev`, which sends without a
   domain. Verify your own domain before real users see it.

---

## Before this faces real users

- [ ] `NODE_ENV=production` — the server refuses to boot with a console sender
      set, so codes cannot end up in a log instead of a phone.
- [ ] `ACCESS_SECRET` and `OTP_PEPPER` from the deploy environment, never the
      repo. `server/.env` is gitignored; keep it that way.
- [ ] Postgres somewhere with backups, over TLS.
- [ ] `CLOSEEYE_API` pointed at https. Tokens over plain http are readable in
      transit.
- [ ] Google's OAuth consent screen moved from Testing to Published.
