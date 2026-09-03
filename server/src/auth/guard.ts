import type { FastifyReply, FastifyRequest } from 'fastify'

import { AuthError, verifyAccess } from './tokens.js'

declare module 'fastify' {
  interface FastifyRequest {
    userId?: string
  }
}

/**
 * Verifying the access token is pure signature work — no database round trip
 * on the hot path. That is the whole point of the short expiry: a revoked
 * session stays usable until the token runs out, so the window is kept small
 * rather than checked away.
 */
export const guard = async (req: FastifyRequest, _reply: FastifyReply): Promise<void> => {
  const header = req.headers.authorization
  if (!header?.startsWith('Bearer ')) {
    throw new AuthError('Send a bearer token')
  }
  req.userId = await verifyAccess(header.slice('Bearer '.length).trim())
}
