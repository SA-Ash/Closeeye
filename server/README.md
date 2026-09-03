# Close Eye — server

Auth for the Flutter client. Node, Fastify, Drizzle, Postgres.

Google and Apple prove who someone is, once. This server turns that proof
into its own session, so a person who signed in with Google, with Apple, with
a number or with an address all end up holding the same kind of token and
every other route can stop caring which door they came through.

```sh
cd server
npm install
cp .env.example .env          # then fill in ACCESS_SECRET and OTP_PEPPER
npm run db:migrate
npm run dev
npm test
```

`ACCESS_SECRET` and `OTP_PEPPER` each want `openssl rand -base64 48`.
Changing `ACCESS_SECRET` signs everybody out, which is the point of having it
in one place.

## Endpoints

| | |
|---|---|
| `POST /auth/google` | `{ idToken }` → session |
| `POST /auth/apple` | `{ idToken, name? }` → session |
| `POST /auth/otp/start` | `{ channel, dial, phone }` or `{ channel, email }` |
| `POST /auth/otp/verify` | the same, plus `{ code }` → session |
| `POST /auth/refresh` | `{ refresh }` → session |
| `POST /auth/signout` | `{ refresh }` |
| `GET /me` | needs `Authorization: Bearer` |
| `PATCH /me` | `{ name }` |

A session is `{ user, access, refresh, expiresIn }`.

## Why it is shaped this way

**The provider's token is used once and thrown away.** It expires in an hour,
it cannot be revoked, it says nothing about spaces or membership, and the two
OTP routes have no such token at all. Verifying it at the door and issuing our
own is what makes one session format cover all four routes.

**Access tokens are short and stateless; refresh tokens are long and
recorded.** Verifying an access token is signature work with no database
round trip, which is what keeps every authenticated request cheap. The cost is
that revoking a session does not take effect until the access token runs out,
so it is deliberately kept to fifteen minutes.

**Refresh tokens rotate, and a second use of one revokes the whole family.**
The real client discards each refresh token the moment it spends it, so a
token presented twice means a copy is loose. There is no way to tell the thief
from the owner, so both are signed out. Losing a session beats leaving a
stolen one alive. The claim is a single conditional `UPDATE`, not a
read-then-write, so two requests racing with the same token cannot both win.

**An identity is only linked to an existing account by a verified email.**
This is the account-takeover hole. If an unverified address were enough,
anyone who could sign up somewhere with an address of their choosing could
type in someone else's and be handed their account. An unverified address gets
its own fresh account instead.

**Codes are hashed with a pepper, but the expiry and attempt counter are the
real defence.** Six digits is a million guesses; no hash saves you from that.
Five wrong tries kills the code, five codes in fifteen minutes stops the
destination asking for more, and asking for a new code retires the old one so
a late SMS cannot be used after the fact.

**Nothing unexpected reaches the client.** One error handler answers a flat
500 for anything that is not a deliberate `AuthError` or a schema complaint,
and logs the rest in full.

## Senders

`SMS_PROVIDER` and `EMAIL_PROVIDER` pick how a code is delivered. Both default
to `console`, which prints the code to the server log — every route works end
to end with no provider account, which is how the tests read codes back. The
console sender refuses to load when `NODE_ENV=production`, because a live
server quietly logging real codes would be worse than one that failed to boot.

Real options are `msg91` or `twilio` for SMS, and `resend` for email. Adding
another is one function in `src/senders/index.ts`.

## Layout

```
src/env.ts            every setting, validated at boot
src/db/schema.ts      users, identities, refresh_tokens, otp_codes
src/auth/tokens.ts    signing, rotation, revocation
src/auth/providers.ts Google and Apple token verification
src/auth/identities.ts find-or-create, and the linking rule
src/auth/otp.ts       codes, attempts, rate limits
src/routes/auth.ts    the endpoints
```
