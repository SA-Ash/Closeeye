import assert from 'node:assert/strict'
import { after, before, beforeEach, describe, it } from 'node:test'

import { eq } from 'drizzle-orm'

import { AuthError, revokeUser, rotateSession, startSession, verifyAccess } from '../src/auth/tokens.js'
import { db } from '../src/db/client.js'
import { refreshTokens, users } from '../src/db/schema.js'
import { closeDb, wipe } from './helpers.js'

let userId: string

describe('tokens', () => {
  before(async () => {
    await wipe()
  })
  beforeEach(async () => {
    await wipe()
    const [made] = await db.insert(users).values({ name: 'Sarah Menon' }).returning()
    userId = made!.id
  })
  after(closeDb)

  it('issues an access token that names the user it belongs to', async () => {
    const session = await startSession(userId)
    assert.equal(await verifyAccess(session.access), userId)
  })

  it('refuses a token it did not sign', async () => {
    const session = await startSession(userId)
    const tampered = `${session.access.slice(0, -3)}xyz`
    await assert.rejects(() => verifyAccess(tampered), AuthError)
  })

  it('hands back a different refresh token every rotation', async () => {
    const first = await startSession(userId)
    const second = await rotateSession(first.refresh)
    assert.notEqual(first.refresh, second.refresh)
    assert.equal(await verifyAccess(second.access), userId)
  })

  it('keeps the rotated token inside the same family', async () => {
    const first = await startSession(userId)
    await rotateSession(first.refresh)
    const rows = await db.select().from(refreshTokens).where(eq(refreshTokens.userId, userId))
    assert.equal(rows.length, 2)
    assert.equal(rows[0]!.familyId, rows[1]!.familyId)
  })

  it('treats a second use of one token as theft and revokes the family', async () => {
    const first = await startSession(userId)
    const second = await rotateSession(first.refresh)

    await assert.rejects(
      () => rotateSession(first.refresh),
      (e: AuthError) => e.code === 'token_reuse',
    )

    // The thief's replay is refused, and so is the honest client's live
    // token — the whole chain goes down rather than guessing which is which.
    await assert.rejects(() => rotateSession(second.refresh), AuthError)
    const rows = await db.select().from(refreshTokens).where(eq(refreshTokens.userId, userId))
    assert.ok(rows.every((r) => r.revokedAt !== null))
  })

  it('lets exactly one of two racing refreshes win', async () => {
    const first = await startSession(userId)
    const results = await Promise.allSettled([
      rotateSession(first.refresh),
      rotateSession(first.refresh),
    ])
    const won = results.filter((r) => r.status === 'fulfilled')
    assert.equal(won.length, 1)
  })

  it('signs a user out of everything at once', async () => {
    const a = await startSession(userId)
    const b = await startSession(userId)
    await revokeUser(userId)
    await assert.rejects(() => rotateSession(a.refresh), AuthError)
    await assert.rejects(() => rotateSession(b.refresh), AuthError)
  })
})
