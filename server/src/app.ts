import cors from '@fastify/cors'
import rateLimit from '@fastify/rate-limit'
import Fastify, { type FastifyInstance } from 'fastify'
import { ZodError } from 'zod'

import { guard } from './auth/guard.js'
import { AuthError } from './auth/tokens.js'
import { env } from './env.js'
import { authRoutes, meRoutes } from './routes/auth.js'

export const buildApp = async (): Promise<FastifyInstance> => {
  const app = Fastify({
    logger: env.NODE_ENV === 'test' ? false : { level: 'info' },
    trustProxy: true,
  })

  await app.register(cors, { origin: true })
  await app.register(rateLimit, { max: 120, timeWindow: '1 minute' })

  /**
   * One place decides what reaches the client. Anything that is not a
   * deliberate AuthError or a schema complaint is logged in full and
   * answered with a flat 500 — an unexpected failure should never describe
   * the server's internals to whoever provoked it.
   */
  app.setErrorHandler((error, req, reply) => {
    if (error instanceof AuthError) {
      return reply.status(error.status).send({ error: error.code, message: error.message })
    }
    if (error instanceof ZodError) {
      return reply.status(400).send({
        error: 'bad_request',
        message: 'That request was not shaped correctly.',
        issues: error.issues.map((i) => ({ path: i.path.join('.'), message: i.message })),
      })
    }
    if ((error as { statusCode?: number }).statusCode === 429) {
      return reply.status(429).send({
        error: 'rate_limited',
        message: 'Too many requests. Slow down for a minute.',
      })
    }
    req.log.error({ err: error }, 'unhandled')
    return reply.status(500).send({ error: 'server_error', message: 'Something went wrong.' })
  })

  app.get('/health', async () => ({ ok: true }))

  await app.register(authRoutes)
  await app.register(async (scoped) => {
    scoped.addHook('preHandler', guard)
    await meRoutes(scoped)
  })

  return app
}
