import type { FastifyInstance } from 'fastify'
import { z } from 'zod'

import { normalizePhone, publicUser, resolve } from '../auth/identities.js'
import { startOtp, verifyOtp } from '../auth/otp.js'
import { verifyApple, verifyGoogle } from '../auth/providers.js'
import { revokeToken, rotateSession, startSession } from '../auth/tokens.js'
import { db } from '../db/client.js'
import { users } from '../db/schema.js'
import { env } from '../env.js'
import { eq } from 'drizzle-orm'

const idToken = z.object({ idToken: z.string().min(1) })
const appleBody = idToken.extend({ name: z.string().trim().min(1).max(80).optional() })

const smsTarget = z.object({
  channel: z.literal('sms'),
  dial: z.string().regex(/^\+?\d{1,4}$/),
  phone: z.string().regex(/^\d{6,15}$/),
})
const emailTarget = z.object({
  channel: z.literal('email'),
  email: z.email().max(254),
})
const target = z.discriminatedUnion('channel', [smsTarget, emailTarget])
const verifyBody = z.discriminatedUnion('channel', [
  smsTarget.extend({ code: z.string().regex(/^\d{6}$/) }),
  emailTarget.extend({ code: z.string().regex(/^\d{6}$/) }),
])

/** One shape for both channels: what to send to, and who that turns out to be. */
const addressed = (t: z.infer<typeof target>) =>
  t.channel === 'sms'
    ? { dest: normalizePhone(t.dial, t.phone), channel: 'sms' as const }
    : { dest: t.email.trim().toLowerCase(), channel: 'email' as const }

export const authRoutes = async (app: FastifyInstance): Promise<void> => {
  app.post('/auth/google', async (req) => {
    const { idToken: token } = idToken.parse(req.body)
    const claim = await verifyGoogle(token)
    const user = await resolve({
      provider: 'google',
      subject: claim.subject,
      email: claim.email,
      emailVerified: claim.emailVerified,
      name: claim.name,
    })
    return { user: publicUser(user), ...(await startSession(user.id)) }
  })

  app.post('/auth/apple', async (req) => {
    const { idToken: token, name } = appleBody.parse(req.body)
    const claim = await verifyApple(token)
    const user = await resolve({
      provider: 'apple',
      subject: claim.subject,
      email: claim.email,
      emailVerified: claim.emailVerified,
      name: name ?? null,
    })
    return { user: publicUser(user), ...(await startSession(user.id)) }
  })

  app.post('/auth/otp/start', async (req) => {
    const { dest, channel } = addressed(target.parse(req.body))
    const code = await startOtp(channel, dest)
    return { sent: true, ...(env.OTP_ECHO ? { code } : {}) }
  })

  app.post('/auth/otp/verify', async (req) => {
    const body = verifyBody.parse(req.body)
    const { dest, channel } = addressed(body)
    await verifyOtp(channel, dest, body.code)

    const user = await resolve(
      channel === 'sms'
        ? { provider: 'phone', subject: dest, phone: dest }
        : { provider: 'email', subject: dest, email: dest, emailVerified: true },
    )
    return { user: publicUser(user), ...(await startSession(user.id)) }
  })

  app.post('/auth/refresh', async (req) => {
    const { refresh } = z.object({ refresh: z.string().min(1) }).parse(req.body)
    return rotateSession(refresh)
  })

  app.post('/auth/signout', async (req) => {
    const { refresh } = z.object({ refresh: z.string().min(1) }).parse(req.body)
    await revokeToken(refresh)
    return { signedOut: true }
  })
}

export const meRoutes = async (app: FastifyInstance): Promise<void> => {
  app.get('/me', async (req) => {
    const found = await db.query.users.findFirst({ where: eq(users.id, req.userId!) })
    if (!found) return { user: null }
    return { user: publicUser(found) }
  })

  app.patch('/me', async (req) => {
    const patch = z
      .object({ name: z.string().trim().min(1).max(80).optional() })
      .parse(req.body)
    const [updated] = await db
      .update(users)
      .set({ ...patch, updatedAt: new Date() })
      .where(eq(users.id, req.userId!))
      .returning()
    return { user: updated ? publicUser(updated) : null }
  })
}
