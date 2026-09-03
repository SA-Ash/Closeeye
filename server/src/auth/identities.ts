import { and, eq } from 'drizzle-orm'

import { db } from '../db/client.js'
import { identities, users, type Provider, type User } from '../db/schema.js'

export type Arrival = {
  provider: Provider
  /** The provider's stable id: Google/Apple `sub`, or the number/address itself. */
  subject: string
  email?: string | null
  /** Whether the provider actually vouched for that address. */
  emailVerified?: boolean
  phone?: string | null
  name?: string | null
}

export const normalizeEmail = (raw: string): string => raw.trim().toLowerCase()

/**
 * Store numbers one way — `+919876543210` — so the same person arriving by
 * Google and by SMS is recognised as one account rather than two.
 */
export const normalizePhone = (dial: string, local: string): string =>
  `${dial.startsWith('+') ? dial : `+${dial}`}${local.replace(/\D/g, '')}`

/**
 * Find or create the account behind a proof of identity.
 *
 * The linking rule is the security-sensitive part. An identity is joined to
 * an existing account by email ONLY when the provider verified that address.
 * Without that check, anyone able to sign up somewhere with an unverified
 * address of their choosing could type in someone else's email and be handed
 * their account. So an unverified address gets a fresh account instead.
 */
export const resolve = async (arrival: Arrival): Promise<User> => {
  const email = arrival.email ? normalizeEmail(arrival.email) : null

  return db.transaction(async (tx) => {
    const existing = await tx.query.identities.findFirst({
      where: and(
        eq(identities.provider, arrival.provider),
        eq(identities.subject, arrival.subject),
      ),
      with: { user: true },
    })

    if (existing) {
      const known = existing.user
      // Backfill only what is still blank; never overwrite a name the person
      // edited on the Details screen with the one Google has on file.
      const patch: Partial<User> = {}
      if (!known.name && arrival.name) patch.name = arrival.name
      if (!known.email && email && arrival.emailVerified) patch.email = email
      if (!known.phone && arrival.phone) patch.phone = arrival.phone
      if (Object.keys(patch).length === 0) return known

      const [updated] = await tx
        .update(users)
        .set({ ...patch, updatedAt: new Date() })
        .where(eq(users.id, known.id))
        .returning()
      return updated ?? known
    }

    let account: User | undefined

    if (arrival.phone) {
      account = await tx.query.users.findFirst({ where: eq(users.phone, arrival.phone) })
    }
    if (!account && email && arrival.emailVerified) {
      account = await tx.query.users.findFirst({ where: eq(users.email, email) })
    }

    if (!account) {
      const [created] = await tx
        .insert(users)
        .values({
          email: arrival.emailVerified ? email : null,
          phone: arrival.phone ?? null,
          name: arrival.name ?? null,
        })
        .returning()
      account = created
    }

    if (!account) throw new Error('Could not create an account')

    await tx
      .insert(identities)
      .values({
        userId: account.id,
        provider: arrival.provider,
        subject: arrival.subject,
        email,
      })
      .onConflictDoNothing()

    return account
  })
}

export const publicUser = (u: User) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  phone: u.phone,
  createdAt: u.createdAt.toISOString(),
})
