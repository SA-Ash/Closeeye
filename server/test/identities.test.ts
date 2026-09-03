import assert from 'node:assert/strict'
import { after, beforeEach, describe, it } from 'node:test'

import { eq } from 'drizzle-orm'

import { normalizePhone, resolve } from '../src/auth/identities.js'
import { db } from '../src/db/client.js'
import { users } from '../src/db/schema.js'
import { closeDb, wipe } from './helpers.js'

const MAIL = 'sarah.menon@example.com'

describe('identities', () => {
  beforeEach(wipe)
  after(closeDb)

  it('writes numbers in one form however they arrive', () => {
    assert.equal(normalizePhone('+91', '9876543210'), '+919876543210')
    assert.equal(normalizePhone('91', '98765 43210'), '+919876543210')
  })

  it('returns the same account when the same person comes back', async () => {
    const first = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true })
    const again = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true })
    assert.equal(first.id, again.id)
    assert.equal((await db.select().from(users)).length, 1)
  })

  it('joins Google and Apple into one account when both vouch for the address', async () => {
    const viaGoogle = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true })
    const viaApple = await resolve({ provider: 'apple', subject: 'a-1', email: MAIL, emailVerified: true })
    assert.equal(viaGoogle.id, viaApple.id)
    assert.equal((await db.select().from(users)).length, 1)
  })

  it('will not hand over an account on an unverified address', async () => {
    const real = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true })

    // Someone signs up elsewhere claiming Sarah's address, and that provider
    // never checked it. They must land on their own empty account, not hers.
    const impostor = await resolve({ provider: 'apple', subject: 'a-evil', email: MAIL, emailVerified: false })

    assert.notEqual(real.id, impostor.id)
    assert.equal(impostor.email, null)
    assert.equal((await db.select().from(users)).length, 2)
  })

  it('recognises one number across sign-ins', async () => {
    const phone = normalizePhone('+91', '9876543210')
    const first = await resolve({ provider: 'phone', subject: phone, phone })
    const again = await resolve({ provider: 'phone', subject: phone, phone })
    assert.equal(first.id, again.id)
  })

  it('fills in a blank name but never overwrites a chosen one', async () => {
    const made = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true })
    assert.equal(made.name, null)

    const named = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true, name: 'Sarah Menon' })
    assert.equal(named.name, 'Sarah Menon')

    await db.update(users).set({ name: 'Amma' }).where(eq(users.id, made.id))

    const later = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true, name: 'Sarah Menon' })
    assert.equal(later.name, 'Amma', 'the name they chose survives the next sign-in')
  })

  it('treats a differently-cased address as the same address', async () => {
    const lower = await resolve({ provider: 'google', subject: 'g-1', email: MAIL, emailVerified: true })
    const upper = await resolve({ provider: 'apple', subject: 'a-1', email: 'Sarah.Menon@EXAMPLE.com', emailVerified: true })
    assert.equal(lower.id, upper.id)
  })
})
