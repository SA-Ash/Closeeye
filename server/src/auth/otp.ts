import { createHash, randomInt, timingSafeEqual } from 'node:crypto'

import { and, desc, eq, gt, isNull, sql } from 'drizzle-orm'

import { db } from '../db/client.js'
import { otpCodes, type Channel } from '../db/schema.js'
import { env } from '../env.js'
import { sendEmail, sendSms } from '../senders/index.js'
import { AuthError } from './tokens.js'

/** How many codes one destination may ask for before it has to wait. */
const BURST = 5
const BURST_WINDOW_MIN = 15

const peppered = (code: string, dest: string): string =>
  createHash('sha256').update(`${code}:${dest}:${env.OTP_PEPPER}`).digest('hex')

/**
 * `randomInt` rather than `Math.random`: a predictable code is the same as
 * no code at all. Padded so every code is six digits — `004821` is a valid
 * code and must not be sent as `4821`.
 */
const freshCode = (): string => String(randomInt(0, 1_000_000)).padStart(6, '0')

export const startOtp = async (channel: Channel, dest: string): Promise<string> => {
  const since = new Date(Date.now() - BURST_WINDOW_MIN * 60 * 1000)
  const [recent] = await db
    .select({ n: sql<number>`count(*)::int` })
    .from(otpCodes)
    .where(
      and(
        eq(otpCodes.dest, dest),
        eq(otpCodes.channel, channel),
        gt(otpCodes.createdAt, since),
      ),
    )

  if ((recent?.n ?? 0) >= BURST) {
    throw new AuthError(
      'Too many codes requested. Wait a few minutes and try again.',
      429,
      'too_many_codes',
    )
  }

  const code = freshCode()
  const ttlMin = env.OTP_TTL_MIN

  // Asking for a new code retires the old one, so a late-arriving SMS can
  // never be used after the person has already requested another.
  await db
    .update(otpCodes)
    .set({ consumedAt: new Date() })
    .where(
      and(
        eq(otpCodes.dest, dest),
        eq(otpCodes.channel, channel),
        isNull(otpCodes.consumedAt),
      ),
    )

  await db.insert(otpCodes).values({
    channel,
    dest,
    codeHash: peppered(code, dest),
    expiresAt: new Date(Date.now() + ttlMin * 60 * 1000),
  })

  const send = channel === 'sms' ? sendSms : sendEmail
  await send({ to: dest, code, ttlMin })
  return code
}

/**
 * Checks a code and burns it. Every failure costs an attempt, and running
 * out of attempts kills the code rather than the account — the person can
 * ask for a new one, but an attacker cannot keep guessing at this one.
 */
export const verifyOtp = async (channel: Channel, dest: string, code: string): Promise<void> => {
  const row = await db.query.otpCodes.findFirst({
    where: and(
      eq(otpCodes.dest, dest),
      eq(otpCodes.channel, channel),
      isNull(otpCodes.consumedAt),
    ),
    orderBy: [desc(otpCodes.createdAt)],
  })

  if (!row) throw new AuthError('Ask for a code first', 400, 'no_code')

  if (row.expiresAt.getTime() < Date.now()) {
    throw new AuthError('That code has expired. Ask for a new one.', 400, 'code_expired')
  }

  if (row.attempts >= env.OTP_MAX_ATTEMPTS) {
    await db.update(otpCodes).set({ consumedAt: new Date() }).where(eq(otpCodes.id, row.id))
    throw new AuthError('Too many wrong tries. Ask for a new code.', 429, 'too_many_tries')
  }

  const given = Buffer.from(peppered(code, dest), 'hex')
  const known = Buffer.from(row.codeHash, 'hex')
  const ok = given.length === known.length && timingSafeEqual(given, known)

  if (!ok) {
    await db
      .update(otpCodes)
      .set({ attempts: row.attempts + 1 })
      .where(eq(otpCodes.id, row.id))
    throw new AuthError("That code doesn't match", 400, 'bad_code')
  }

  await db.update(otpCodes).set({ consumedAt: new Date() }).where(eq(otpCodes.id, row.id))
}
