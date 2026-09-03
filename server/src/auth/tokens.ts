import { createHash, randomBytes, randomUUID } from 'node:crypto'

import { and, eq, isNull, sql } from 'drizzle-orm'
import { SignJWT, jwtVerify } from 'jose'

import { db } from '../db/client.js'
import { refreshTokens } from '../db/schema.js'
import { env } from '../env.js'

const secret = new TextEncoder().encode(env.ACCESS_SECRET)
const ISSUER = 'closeeye'

export class AuthError extends Error {
  constructor(
    message: string,
    readonly status = 401,
    readonly code = 'unauthorized',
  ) {
    super(message)
  }
}

export type Session = {
  access: string
  refresh: string
  expiresIn: number
}

/**
 * Refresh tokens are 256 bits of randomness, so the stored hash only has to
 * stop a database leak being replayed — there is nothing to brute-force.
 * That is why this is a bare SHA-256 and not argon2: the secret is already
 * uniformly random, and a slow hash would only cost us latency per request.
 */
const fingerprint = (token: string): string =>
  createHash('sha256').update(token).digest('hex')

export const signAccess = async (userId: string): Promise<string> =>
  new SignJWT({ typ: 'access' })
    .setProtectedHeader({ alg: 'HS256' })
    .setSubject(userId)
    .setIssuer(ISSUER)
    .setIssuedAt()
    .setExpirationTime(`${env.ACCESS_TTL_MIN}m`)
    .sign(secret)

export const verifyAccess = async (token: string): Promise<string> => {
  try {
    const { payload } = await jwtVerify(token, secret, { issuer: ISSUER })
    if (payload.typ !== 'access' || !payload.sub) {
      throw new AuthError('Not an access token')
    }
    return payload.sub
  } catch (cause) {
    if (cause instanceof AuthError) throw cause
    throw new AuthError('Access token is not valid')
  }
}

const refreshExpiry = (): Date =>
  new Date(Date.now() + env.REFRESH_TTL_DAYS * 24 * 60 * 60 * 1000)

const mintRefresh = async (userId: string, familyId: string): Promise<string> => {
  const token = randomBytes(32).toString('base64url')
  await db.insert(refreshTokens).values({
    userId,
    familyId,
    tokenHash: fingerprint(token),
    expiresAt: refreshExpiry(),
  })
  return token
}

/** A fresh sign-in: a new rotation family with no history behind it. */
export const startSession = async (userId: string): Promise<Session> => {
  const familyId = randomUUID()
  const [access, refresh] = await Promise.all([
    signAccess(userId),
    mintRefresh(userId, familyId),
  ])
  return { access, refresh, expiresIn: env.ACCESS_TTL_MIN * 60 }
}

/**
 * Exchange a refresh token for a new pair.
 *
 * The claim is a single conditional UPDATE rather than a read-then-write, so
 * two requests racing with the same token cannot both succeed — exactly one
 * sees a row come back.
 *
 * A token that exists but could not be claimed has already been spent. Since
 * the real client discards each token the moment it uses it, a second use
 * means a copy is loose, so the entire family is revoked and the person is
 * signed out on every device. Losing a session beats letting a thief keep one.
 */
export const rotateSession = async (token: string): Promise<Session> => {
  const hash = fingerprint(token)

  const claimed = await db
    .update(refreshTokens)
    .set({ usedAt: new Date() })
    .where(
      and(
        eq(refreshTokens.tokenHash, hash),
        isNull(refreshTokens.usedAt),
        isNull(refreshTokens.revokedAt),
        sql`${refreshTokens.expiresAt} > now()`,
      ),
    )
    .returning()

  const row = claimed[0]
  if (!row) {
    const spent = await db.query.refreshTokens.findFirst({
      where: eq(refreshTokens.tokenHash, hash),
    })
    if (spent?.usedAt) {
      await revokeFamily(spent.familyId)
      throw new AuthError('Refresh token was already used', 401, 'token_reuse')
    }
    throw new AuthError('Refresh token is not valid')
  }

  const [access, refresh] = await Promise.all([
    signAccess(row.userId),
    mintRefresh(row.userId, row.familyId),
  ])
  return { access, refresh, expiresIn: env.ACCESS_TTL_MIN * 60 }
}

export const revokeFamily = async (familyId: string): Promise<void> => {
  await db
    .update(refreshTokens)
    .set({ revokedAt: new Date() })
    .where(and(eq(refreshTokens.familyId, familyId), isNull(refreshTokens.revokedAt)))
}

/** Signing out: kill this one chain, leaving other devices alone. */
export const revokeToken = async (token: string): Promise<void> => {
  const found = await db.query.refreshTokens.findFirst({
    where: eq(refreshTokens.tokenHash, fingerprint(token)),
  })
  if (found) await revokeFamily(found.familyId)
}

export const revokeUser = async (userId: string): Promise<void> => {
  await db
    .update(refreshTokens)
    .set({ revokedAt: new Date() })
    .where(and(eq(refreshTokens.userId, userId), isNull(refreshTokens.revokedAt)))
}
