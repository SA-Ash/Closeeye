import assert from 'node:assert/strict'
import { after, beforeEach, describe, it } from 'node:test'

import { eq } from 'drizzle-orm'

import { AuthError, } from '../src/auth/tokens.js'
import { startOtp, verifyOtp } from '../src/auth/otp.js'
import { db } from '../src/db/client.js'
import { otpCodes } from '../src/db/schema.js'
import { captureCode, closeDb, wipe } from './helpers.js'

const DEST = '+919876543210'

describe('otp', () => {
  beforeEach(wipe)
  after(closeDb)

  it('accepts the code it sent', async () => {
    const code = await captureCode(() => startOtp('sms', DEST))
    await verifyOtp('sms', DEST, code)
  })

  it('burns the code so it cannot be used twice', async () => {
    const code = await captureCode(() => startOtp('sms', DEST))
    await verifyOtp('sms', DEST, code)
    await assert.rejects(() => verifyOtp('sms', DEST, code), AuthError)
  })

  it('rejects a wrong code and counts the attempt', async () => {
    const code = await captureCode(() => startOtp('sms', DEST))
    const wrong = code === '000000' ? '111111' : '000000'

    await assert.rejects(
      () => verifyOtp('sms', DEST, wrong),
      (e: AuthError) => e.code === 'bad_code',
    )

    const row = await db.query.otpCodes.findFirst({ where: eq(otpCodes.dest, DEST) })
    assert.equal(row?.attempts, 1)
  })

  it('gives up on the code after too many wrong tries', async () => {
    const code = await captureCode(() => startOtp('sms', DEST))
    const wrong = code === '000000' ? '111111' : '000000'

    for (let i = 0; i < 5; i++) {
      await assert.rejects(() => verifyOtp('sms', DEST, wrong))
    }

    // Even the correct code is dead now — the attacker cannot keep guessing,
    // and the real person asks for a new one.
    await assert.rejects(
      () => verifyOtp('sms', DEST, code),
      (e: AuthError) => e.code === 'too_many_tries',
    )
  })

  it('refuses a code that has expired', async () => {
    const code = await captureCode(() => startOtp('sms', DEST))
    await db
      .update(otpCodes)
      .set({ expiresAt: new Date(Date.now() - 1000) })
      .where(eq(otpCodes.dest, DEST))

    await assert.rejects(
      () => verifyOtp('sms', DEST, code),
      (e: AuthError) => e.code === 'code_expired',
    )
  })

  it('retires the previous code when a new one is asked for', async () => {
    const first = await captureCode(() => startOtp('sms', DEST))
    const second = await captureCode(() => startOtp('sms', DEST))

    assert.notEqual(first, second)
    await assert.rejects(() => verifyOtp('sms', DEST, first), AuthError)
    await verifyOtp('sms', DEST, second)
  })

  it('stops one number asking for codes forever', async () => {
    for (let i = 0; i < 5; i++) {
      await captureCode(() => startOtp('sms', DEST))
    }
    await assert.rejects(
      () => startOtp('sms', DEST),
      (e: AuthError) => e.code === 'too_many_codes',
    )
  })

  it('never stores the code itself', async () => {
    const code = await captureCode(() => startOtp('sms', DEST))
    const row = await db.query.otpCodes.findFirst({ where: eq(otpCodes.dest, DEST) })
    assert.ok(row)
    assert.ok(!row.codeHash.includes(code))
    assert.equal(row.codeHash.length, 64)
  })
})
